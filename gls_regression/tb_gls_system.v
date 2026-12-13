`timescale 1ns / 1ps
// ==============================================================================
// TESTBENCH: tb_gls_system
// DESCRIPTION: Post-Route 100 MHz GLS Verification for System, Traps, IRQ & APB
//              - Compatible with flattened netlist (no internal RTL wire probes)
//              - Exercises:
//                1. CSR mtval / mtvec / mcause / mepc / mie / mstatus read/write
//                2. Illegal instruction trap on DIV opcode
//                3. EBREAK trap
//                4. Async external interrupt i_ext_irq (via APB trigger + sync_2ff) & MRET
//                5. SRAM Out-Of-Bounds Load Access Fault (mcause = 5, mtval = 0x800)
//                6. APB MMIO Store & Load with 2-cycle wait states (i_apb_pready = 0)
// ==============================================================================

module tb_gls_system;

    reg clk;
    reg rst_n;
    reg ext_irq;
    reg timer_irq;

    wire [31:0] apb_paddr, apb_pwdata;
    wire [3:0]  apb_pstrb;
    wire        apb_pwrite, apb_psel, apb_penable;
    reg  [31:0] apb_prdata;
    reg         apb_pready;
    reg         apb_pslverr;

    // External APB Slave + IRQ Controller (2-cycle wait-state on 0x4000_0000)
    // - Write 0x4000_0004: schedules ext_irq <= 1 after 2 cycles
    // - Write 0x4000_0008: clears ext_irq <= 0 (used by trap handler)
    reg [2:0]  r_apb_wait;
    reg [31:0] r_apb_mem;
    reg [1:0]  r_irq_arm_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_apb_wait    <= 3'd0;
            apb_pready    <= 1'b0;
            apb_prdata    <= 32'd0;
            apb_pslverr   <= 1'b0;
            r_apb_mem     <= 32'hFEED_FACE;
            ext_irq       <= 1'b0;
            r_irq_arm_cnt <= 2'd0;
        end else begin
            if (r_irq_arm_cnt != 2'd0) begin
                if (r_irq_arm_cnt == 2'd1) begin
                    ext_irq       <= 1'b1;
                    r_irq_arm_cnt <= 2'd0;
                end else begin
                    r_irq_arm_cnt <= r_irq_arm_cnt - 2'd1;
                end
            end

            if (apb_psel && apb_penable) begin
                if (r_apb_wait < 3'd2) begin
                    r_apb_wait <= r_apb_wait + 3'd1;
                    apb_pready <= 1'b0;
                end else begin
                    apb_pready <= 1'b1;
                    r_apb_wait <= 3'd0;
                    if (apb_pwrite) begin
                        if (apb_paddr == 32'h4000_0000) begin
                            r_apb_mem <= apb_pwdata;
                        end else if (apb_paddr == 32'h4000_0004) begin
                            r_irq_arm_cnt <= 2'd2;
                        end else if (apb_paddr == 32'h4000_0008) begin
                            ext_irq       <= 1'b0;
                            r_irq_arm_cnt <= 2'd0;
                        end
                    end else begin
                        apb_prdata <= r_apb_mem;
                    end
                end
            end else begin
                r_apb_wait <= 3'd0;
                apb_pready <= 1'b0;
            end
        end
    end

    // External APB slave & IRQ t_co output delay (2.0 ns > 1.241 ns post-CTS clock insertion delay),
    // honoring functional.sdc set_input_delay [-min 0.5, -max 2.0] and giving +0.91 ns Hold margin on o_apb_penable_reg
    // and +1.63 ns half-cycle Setup margin on ICGX4/E across both -maxdelays and -mindelays.
    wire        apb_pready_bus;
    wire [31:0] apb_prdata_bus;
    wire        apb_pslverr_bus;
    wire        ext_irq_bus;

    assign #2.0 apb_pready_bus  = apb_pready;
    assign #2.0 apb_prdata_bus  = apb_prdata;
    assign #2.0 apb_pslverr_bus = apb_pslverr;
    assign #2.0 ext_irq_bus     = ext_irq;

    riscv_core_top u_CPU (
        .i_clk         (clk),
        .i_rst_n       (rst_n),
        .i_ext_irq     (ext_irq_bus),
        .i_timer_irq   (timer_irq),
        .o_apb_paddr   (apb_paddr),
        .o_apb_pwrite  (apb_pwrite),
        .o_apb_pstrb   (apb_pstrb),
        .o_apb_psel    (apb_psel),
        .o_apb_penable (apb_penable),
        .o_apb_pwdata  (apb_pwdata),
        .i_apb_prdata  (apb_prdata_bus),
        .i_apb_pready  (apb_pready_bus),
        .i_apb_pslverr (apb_pslverr_bus)
    );

    initial begin
        clk = 1'b0;
        forever #5.0 clk = ~clk;
    end

`ifdef USE_SDF
    initial begin
        $display("[GLS-SYS] Annotating SDF: backend_flow/outputs/innovus/riscv_core_top_postroute.sdf");
        $sdf_annotate("backend_flow/outputs/innovus/riscv_core_top_postroute.sdf", u_CPU, , , "TOOL_CONTROL");
    end
`endif

    function [31:0] enc_sw;
        input [4:0]  rs2, rs1;
        input [11:0] imm12;
        enc_sw = {imm12[11:5], rs2, rs1, 3'b010, imm12[4:0], 7'b0100011};
    endfunction

    function [31:0] enc_lui;
        input [4:0]  rd;
        input [19:0] imm20;
        enc_lui = {imm20, rd, 7'b0110111};
    endfunction

    function [31:0] enc_addi;
        input [4:0]  rd, rs1;
        input [11:0] imm12;
        enc_addi = {imm12, rs1, 3'b000, rd, 7'b0010011};
    endfunction

    integer k;
    integer idx;
    integer err_cnt = 0;
    integer pass_cnt = 0;
    integer cycle_cnt = 0;

    task check_mem_eq;
        input [9:0]    word_idx;
        input [31:0]   exp_val;
        input [1023:0] label;
        begin
            if (u_CPU.u_sram_2kb.mem[word_idx] === exp_val) begin
                $display("  [PASS] %-40s | mem[%0d] = 0x%08h", label, word_idx, u_CPU.u_sram_2kb.mem[word_idx]);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("  [FAIL] %-40s | mem[%0d] Got: 0x%08h, Exp: 0x%08h",
                         label, word_idx, u_CPU.u_sram_2kb.mem[word_idx], exp_val);
                err_cnt = err_cnt + 1;
            end
        end
    endtask

    initial begin
        for (k = 0; k < 512; k = k + 1) begin
            u_CPU.u_sram_2kb.mem[k] = 32'd0;
        end
        timer_irq = 1'b0;

        // -----------------------------------------------------------------
        // MAIN PROGRAM (mem[0..])
        // NOTE: Initialize t6(x31) = 0 cleanly since DFFX1 starts as X in GLS
        // -----------------------------------------------------------------
        idx = 0;
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000f93; idx = idx + 1; // li   t6(x31), 0 (trap counter = 0)
        u_CPU.u_sram_2kb.mem[idx] = 32'h10000093; idx = idx + 1; // li   x1, 0x100
        u_CPU.u_sram_2kb.mem[idx] = 32'h30509073; idx = idx + 1; // csrw mtvec, x1
        u_CPU.u_sram_2kb.mem[idx] = 32'h12300113; idx = idx + 1; // li   x2, 0x123
        u_CPU.u_sram_2kb.mem[idx] = 32'h34311073; idx = idx + 1; // csrw mtval, x2
        u_CPU.u_sram_2kb.mem[idx] = 32'h343021f3; idx = idx + 1; // csrr x3, mtval (0x123)

        // Check mtvec direct mode masking (0x101 -> traps still vector to 0x100)
        u_CPU.u_sram_2kb.mem[idx] = 32'h10100213; idx = idx + 1; // li   x4, 0x101
        u_CPU.u_sram_2kb.mem[idx] = 32'h30521073; idx = idx + 1; // csrw mtvec, x4

        // Trap 1: Illegal instruction DIV
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000293; idx = idx + 1; // li   x5, 0
        u_CPU.u_sram_2kb.mem[idx] = 32'h01400313; idx = idx + 1; // li   x6, 20
        u_CPU.u_sram_2kb.mem[idx] = 32'h00400393; idx = idx + 1; // li   x7, 4
        u_CPU.u_sram_2kb.mem[idx] = 32'h027342b3; idx = idx + 1; // div  x5, x6, x7 (trap!)
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop

        // Trap 2: EBREAK
        u_CPU.u_sram_2kb.mem[idx] = 32'h00100073; idx = idx + 1; // ebreak (trap!)
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop

        // Trap 3: Enable interrupts & trigger external IRQ via APB MMIO write to 0x4000_0004
        u_CPU.u_sram_2kb.mem[idx] = 32'h10000093; idx = idx + 1; // li   x1, 0x100
        u_CPU.u_sram_2kb.mem[idx] = 32'h30509073; idx = idx + 1; // csrw mtvec, x1
        u_CPU.u_sram_2kb.mem[idx] = 32'h18000413; idx = idx + 1; // li   x8, 0x180 (word 96)
        u_CPU.u_sram_2kb.mem[idx] = 32'h07700493; idx = idx + 1; // li   x9, 0x77
        u_CPU.u_sram_2kb.mem[idx] = 32'h00001637; idx = idx + 1; // lui  x12, 1
        u_CPU.u_sram_2kb.mem[idx] = 32'h80060613; idx = idx + 1; // addi x12, x12, -2048 (0x800 MEIE)
        u_CPU.u_sram_2kb.mem[idx] = 32'h30461073; idx = idx + 1; // csrw mie, x12
        u_CPU.u_sram_2kb.mem[idx] = 32'h00800693; idx = idx + 1; // li   x13, 8 (MIE)
        u_CPU.u_sram_2kb.mem[idx] = 32'h3006a073; idx = idx + 1; // csrs mstatus, x13

        u_CPU.u_sram_2kb.mem[idx] = 32'h40000b37; idx = idx + 1; // lui  x22, 0x40000
        u_CPU.u_sram_2kb.mem[idx] = 32'h00100b93; idx = idx + 1; // li   x23, 1
        u_CPU.u_sram_2kb.mem[idx] = 32'h017b2223; idx = idx + 1; // sw   x23, 4(x22) -> trigger ext_irq!
        u_CPU.u_sram_2kb.mem[idx] = 32'h00942023; idx = idx + 1; // sw   x9, 0(x8)   -> RAM[0x180] = 0x77
        // Allow sync_2ff latency (~5 cycles) for ext_irq to latch and jump to handler
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop
        u_CPU.u_sram_2kb.mem[idx] = 32'h08800513; idx = idx + 1; // addi x10, x0, 0x88 (runs after MRET)
        u_CPU.u_sram_2kb.mem[idx] = 32'h3006b073; idx = idx + 1; // csrc mstatus, x13 (disable IRQ)

        // Trap 4: Out-Of-Bounds SRAM Load Access Fault (0x800 -> mcause=5, mtval=0x800)
        u_CPU.u_sram_2kb.mem[idx] = 32'h00001a37; idx = idx + 1; // lui  x20, 1
        u_CPU.u_sram_2kb.mem[idx] = 32'h800a0a13; idx = idx + 1; // addi x20, x20, -2048 (0x800)
        u_CPU.u_sram_2kb.mem[idx] = 32'h000a2a83; idx = idx + 1; // lw   x21, 0(x20) (trap!)
        u_CPU.u_sram_2kb.mem[idx] = 32'h00000013; idx = idx + 1; // nop

        // APB MMIO Store & Load at 0x4000_0000 with 2-cycle wait-state
        u_CPU.u_sram_2kb.mem[idx] = 32'h40000b37; idx = idx + 1; // lui  x22, 0x40000
        u_CPU.u_sram_2kb.mem[idx] = 32'h0000dbb7; idx = idx + 1; // lui  x23, 0xD
        u_CPU.u_sram_2kb.mem[idx] = 32'hafeb8b93; idx = idx + 1; // addi x23, x23, -1282 (0xCAFE)
        u_CPU.u_sram_2kb.mem[idx] = 32'h017b2023; idx = idx + 1; // sw   x23, 0(x22)
        u_CPU.u_sram_2kb.mem[idx] = 32'h000b2c03; idx = idx + 1; // lw   x24, 0(x22)

        // Save all verification values to SRAM mem[192..198] (Base x16 = 0x300)
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd16, 5'd0, 12'h300);      idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd3,  5'd16, 12'h000);       idx = idx + 1; // mem[192]: x3  = 0x123
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd5,  5'd16, 12'h004);       idx = idx + 1; // mem[193]: x5  = 0
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd10, 5'd16, 12'h008);       idx = idx + 1; // mem[194]: x10 = 0x88
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd28, 5'd16, 12'h00C);       idx = idx + 1; // mem[195]: t3(mcause) = 5
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd30, 5'd16, 12'h010);       idx = idx + 1; // mem[196]: t5(mtval)  = 0x800
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd24, 5'd16, 12'h014);       idx = idx + 1; // mem[197]: x24(APB)   = 0xCAFE
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd31, 5'd16, 12'h018);       idx = idx + 1; // mem[198]: t6(traps)  = 4

        // Write completion sentinel 0x600DCAFE to mem[255] (0x3FC) & hang
        u_CPU.u_sram_2kb.mem[idx] = enc_lui(5'd17, 20'h600DD);           idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd17, 5'd17, -12'sd1282);  idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd17, 5'd0, 12'h3FC);        idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = 32'h0000006F;                        idx = idx + 1; // jal x0, 0

        // -----------------------------------------------------------------
        // TRAP HANDLER AT 0x100 (Word 64 .. Word 76)
        // -----------------------------------------------------------------
        u_CPU.u_sram_2kb.mem[64] = 32'h34202e73; // 0x100: csrr t3(x28), mcause
        u_CPU.u_sram_2kb.mem[65] = 32'h34102ef3; // 0x104: csrr t4(x29), mepc
        u_CPU.u_sram_2kb.mem[66] = 32'h34302f73; // 0x108: csrr t5(x30), mtval
        u_CPU.u_sram_2kb.mem[67] = 32'h001f8f93; // 0x10C: addi t6(x31), t6, 1
        u_CPU.u_sram_2kb.mem[68] = 32'h000e4a63; // 0x110: bltz t3, +20 (0x124 clear_irq)
        u_CPU.u_sram_2kb.mem[69] = 32'h004e8e93; // 0x114: addi t4, t4, 4 (advance mepc past fault)
        u_CPU.u_sram_2kb.mem[70] = 32'h341e9073; // 0x118: csrw mepc, t4
        u_CPU.u_sram_2kb.mem[71] = 32'h00000013; // 0x11C: nop
        u_CPU.u_sram_2kb.mem[72] = 32'h30200073; // 0x120: mret
        // 0x124: Clear external IRQ via APB write to 0x4000_0008, wait 3 cycles for sync_2ff to clear, then mret
        u_CPU.u_sram_2kb.mem[73] = 32'h40000b37; // 0x124: lui  x22, 0x40000
        u_CPU.u_sram_2kb.mem[74] = 32'h000b2423; // 0x128: sw   x0, 8(x22) (clear ext_irq)
        u_CPU.u_sram_2kb.mem[75] = 32'h00000013; // 0x12C: nop
        u_CPU.u_sram_2kb.mem[76] = 32'h00000013; // 0x130: nop
        u_CPU.u_sram_2kb.mem[77] = 32'h00000013; // 0x134: nop
        u_CPU.u_sram_2kb.mem[78] = 32'h30200073; // 0x138: mret

        $display("============================================================");
        $display("  POST-ROUTE 100 MHz GLS: CSR, TRAPS, EXT_IRQ & APB MMIO    ");
        $display("============================================================");

        rst_n = 1'b0;
        #30;
        @(negedge clk); // Release async reset on negedge clk (~4.3 ns removal & ~5.7 ns recovery margin vs post-CTS CK)
        rst_n = 1'b1;

        #100000; // 10,000 cycles guard
        $display("[GLS-SYS TIMEOUT] Sentinel mem[255]=0x%08h | traps mem[198]=0x%08h",
                 u_CPU.u_sram_2kb.mem[255], u_CPU.u_sram_2kb.mem[198]);
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n === 1'b1) begin
            cycle_cnt = cycle_cnt + 1;
            if (u_CPU.u_sram_2kb.mem[255] === 32'h600D_CAFE) begin
                repeat (5) @(posedge clk);
                check_mem_eq(10'd96,  32'h0000_0077, "SW committed before async ext_irq");
                check_mem_eq(10'd192, 32'h0000_0123, "CSR mtval Write/Read");
                check_mem_eq(10'd193, 32'h0000_0000, "Illegal DIV trapped (x5=0)");
                check_mem_eq(10'd194, 32'h0000_0088, "Post-IRQ MRET resume (x10=0x88)");
                check_mem_eq(10'd195, 32'h0000_0005, "SRAM OOB mcause=5 (Load Fault)");
                check_mem_eq(10'd196, 32'h0000_0800, "SRAM OOB mtval=0x800");
                check_mem_eq(10'd197, 32'h0000_CAFE, "APB MMIO Write/Read + Wait States");
                check_mem_eq(10'd198, 32'h0000_0004, "Total Traps (DIV,EBREAK,IRQ,OOB=4)");

                $display("------------------------------------------------------------");
                $display("  SUMMARY: %0d PASSED, %0d FAILED (in %0d cycles)", pass_cnt, err_cnt, cycle_cnt);
                if (err_cnt == 0) begin
                    $display("[GLS-SYS 100MHz PASS] All CSR, Trap, IRQ & APB checks passed!");
                end else begin
                    $display("[GLS-SYS 100MHz FAIL] %0d mismatches found!", err_cnt);
                end
                $finish;
            end
        end
    end

endmodule
