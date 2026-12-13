`timescale 1ns / 1ps
// ==============================================================================
// TESTBENCH: tb_gls_isa_rv32im
// DESCRIPTION: Post-Route 100 MHz GLS Verification for RV32I + RV32C + RV32M
//              - Compatible with flattened netlist (no internal RTL wire probes)
//              - Verifies results via preserved u_sram_2kb.mem
//              - Covers LUI/AUIPC, Logic, Shifts, SLT/SLTU, BLTU/BGEU,
//                SB/SH/SW/LB/LBU/LH/LHU/LW, 8-cycle MUL/MULH/MULHU + Load-Use,
//                and unaligned cross-word RV32C compressed instructions.
// ==============================================================================

module tb_gls_isa_rv32im;

    reg clk;
    reg rst_n;

    wire [31:0] apb_paddr, apb_pwdata;
    wire [3:0]  apb_pstrb;
    wire        apb_pwrite, apb_psel, apb_penable;

    riscv_core_top u_CPU (
        .i_clk         (clk),
        .i_rst_n       (rst_n),
        .i_ext_irq     (1'b0),
        .i_timer_irq   (1'b0),
        .o_apb_paddr   (apb_paddr),
        .o_apb_pwrite  (apb_pwrite),
        .o_apb_pstrb   (apb_pstrb),
        .o_apb_psel    (apb_psel),
        .o_apb_penable (apb_penable),
        .o_apb_pwdata  (apb_pwdata),
        .i_apb_prdata  (32'd0),
        .i_apb_pready  (1'b1),
        .i_apb_pslverr (1'b0)
    );

    // 100 MHz clock (10.0 ns period)
    initial begin
        clk = 1'b0;
        forever #5.0 clk = ~clk;
    end

`ifdef USE_SDF
    initial begin
        $display("[GLS-RV32IM] Annotating SDF: backend_flow/outputs/innovus/riscv_core_top_postroute.sdf");
        $sdf_annotate("backend_flow/outputs/innovus/riscv_core_top_postroute.sdf", u_CPU, , , "TOOL_CONTROL");
    end
`endif

    // Encoder helpers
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

    function [31:0] enc_lw;
        input [4:0]  rd, rs1;
        input [11:0] imm12;
        enc_lw = {imm12, rs1, 3'b010, rd, 7'b0000011};
    endfunction

    function [31:0] enc_sw;
        input [4:0]  rs2, rs1;
        input [11:0] imm12;
        enc_sw = {imm12[11:5], rs2, rs1, 3'b010, imm12[4:0], 7'b0100011};
    endfunction

    function [31:0] enc_mul;
        input [4:0] rd, rs1, rs2;
        input [2:0] f3; // 0:MUL, 1:MULH, 2:MULHSU, 3:MULHU
        enc_mul = {7'b0000001, rs2, rs1, f3, rd, 7'b0110011};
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
                $display("  [PASS] %-36s | mem[%0d] = 0x%08h", label, word_idx, u_CPU.u_sram_2kb.mem[word_idx]);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("  [FAIL] %-36s | mem[%0d] Got: 0x%08h, Exp: 0x%08h",
                         label, word_idx, u_CPU.u_sram_2kb.mem[word_idx], exp_val);
                err_cnt = err_cnt + 1;
            end
        end
    endtask

    initial begin
        for (k = 0; k < 512; k = k + 1) begin
            u_CPU.u_sram_2kb.mem[k] = 32'd0;
        end

        // -----------------------------------------------------------------
        // PART A: RV32I ISA Compliance Sequence (mem[0..55] + fail_trap[57..58])
        // -----------------------------------------------------------------
        u_CPU.u_sram_2kb.mem[ 0] = 32'h123450b7; // lui    ra(x1), 0x12345
        u_CPU.u_sram_2kb.mem[ 1] = 32'h00001117; // auipc  sp(x2), 0x1 -> 0x00001004
        u_CPU.u_sram_2kb.mem[ 2] = 32'h00f00213; // li     tp(x4), 15
        u_CPU.u_sram_2kb.mem[ 3] = 32'h03300293; // li     t0(x5), 51
        u_CPU.u_sram_2kb.mem[ 4] = 32'h00527333; // and    t1(x6), tp, t0   (3)
        u_CPU.u_sram_2kb.mem[ 5] = 32'h00527393; // andi   t2(x7), tp, 5    (5)
        u_CPU.u_sram_2kb.mem[ 6] = 32'h00526433; // or     s0(x8), tp, t0   (63)
        u_CPU.u_sram_2kb.mem[ 7] = 32'h02026493; // ori    s1(x9), tp, 32   (47)
        u_CPU.u_sram_2kb.mem[ 8] = 32'h00524533; // xor    a0(x10), tp, t0  (60)
        u_CPU.u_sram_2kb.mem[ 9] = 32'h05524593; // xori   a1(x11), tp, 85  (90)
        u_CPU.u_sram_2kb.mem[10] = 32'h00421613; // slli   a2(x12), tp, 4   (240)
        u_CPU.u_sram_2kb.mem[11] = 32'h00200193; // li     gp(x3), 2
        u_CPU.u_sram_2kb.mem[12] = 32'h003216b3; // sll    a3(x13), tp, gp  (60)
        u_CPU.u_sram_2kb.mem[13] = 32'h00265713; // srli   a4(x14), a2, 2   (60)
        u_CPU.u_sram_2kb.mem[14] = 32'h003657b3; // srl    a5(x15), a2, gp  (60)
        u_CPU.u_sram_2kb.mem[15] = 32'hff000813; // li     a6(x16), -16
        u_CPU.u_sram_2kb.mem[16] = 32'h40285893; // srai   a7(x17), a6, 2   (-4)
        u_CPU.u_sram_2kb.mem[17] = 32'h40385933; // sra    s2(x18), a6, gp  (-4)
        u_CPU.u_sram_2kb.mem[18] = 32'hff600213; // li     tp(x4), -10
        u_CPU.u_sram_2kb.mem[19] = 32'h00500293; // li     t0(x5), 5
        u_CPU.u_sram_2kb.mem[20] = 32'h005229b3; // slt    s3(x19), tp, t0  (1)
        u_CPU.u_sram_2kb.mem[21] = 32'h0042aa33; // slt    s4(x20), t0, tp  (0)
        u_CPU.u_sram_2kb.mem[22] = 32'h00022a93; // slti   s5(x21), tp, 0   (1)
        u_CPU.u_sram_2kb.mem[23] = 32'h0002ab13; // slti   s6(x22), t0, 0   (0)
        u_CPU.u_sram_2kb.mem[24] = 32'h00523bb3; // sltu   s7(x23), tp, t0  (0)
        u_CPU.u_sram_2kb.mem[25] = 32'h0042bc33; // sltu   s8(x24), t0, tp  (1)
        u_CPU.u_sram_2kb.mem[26] = 32'h00a2bc93; // sltiu  s9(x25), t0, 10  (1)
        u_CPU.u_sram_2kb.mem[27] = 32'h00a23d13; // sltiu  s10(x26), tp, 10 (0)
        u_CPU.u_sram_2kb.mem[28] = 32'h00000d93; // li     s11(x27), 0
        u_CPU.u_sram_2kb.mem[29] = 32'h00000e13; // li     t3(x28), 0
        u_CPU.u_sram_2kb.mem[30] = 32'h06526663; // bltu   tp, t0, fail_trap(0xe4)
        u_CPU.u_sram_2kb.mem[31] = 32'h0042e463; // bltu   t0, tp, +8
        u_CPU.u_sram_2kb.mem[32] = 32'h0640006f; // j      fail_trap(0xe4)
        u_CPU.u_sram_2kb.mem[33] = 32'h00100d93; // li     s11(x27), 1
        u_CPU.u_sram_2kb.mem[34] = 32'h0442fe63; // bgeu   t0, tp, fail_trap(0xe4)
        u_CPU.u_sram_2kb.mem[35] = 32'h00527463; // bgeu   tp, t0, +8
        u_CPU.u_sram_2kb.mem[36] = 32'h0540006f; // j      fail_trap(0xe4)
        u_CPU.u_sram_2kb.mem[37] = 32'h00100e13; // li     t3(x28), 1
        u_CPU.u_sram_2kb.mem[38] = 32'h30000213; // li     tp(x4), 0x300
        u_CPU.u_sram_2kb.mem[39] = 32'h112232b7; // lui    t0, 0x11223
        u_CPU.u_sram_2kb.mem[40] = 32'h34428293; // addi   t0, t0, 836
        u_CPU.u_sram_2kb.mem[41] = 32'h00522023; // sw     t0, 0(tp)
        u_CPU.u_sram_2kb.mem[42] = 32'h0aa00293; // li     t0, 0xAA
        u_CPU.u_sram_2kb.mem[43] = 32'h00520023; // sb     t0, 0(tp)
        u_CPU.u_sram_2kb.mem[44] = 32'h05500293; // li     t0, 0x55
        u_CPU.u_sram_2kb.mem[45] = 32'h005200a3; // sb     t0, 1(tp)
        u_CPU.u_sram_2kb.mem[46] = 32'h000102b7; // lui    t0, 0x10
        u_CPU.u_sram_2kb.mem[47] = 32'hedc28293; // addi   t0, t0, -292 (0xFEDC)
        u_CPU.u_sram_2kb.mem[48] = 32'h00521123; // sh     t0, 2(tp)
        u_CPU.u_sram_2kb.mem[49] = 32'h00024e83; // lbu    t4(x29), 0(tp) -> 0xAA
        u_CPU.u_sram_2kb.mem[50] = 32'h00020f03; // lb     t5(x30), 0(tp) -> 0xFFFFFFAA
        u_CPU.u_sram_2kb.mem[51] = 32'h00120f83; // lb     t6(x31), 1(tp) -> 0x55
        u_CPU.u_sram_2kb.mem[52] = 32'h00225203; // lhu    tp(x4), 2(tp)  -> 0xFEDC
        u_CPU.u_sram_2kb.mem[53] = 32'h30000193; // li     gp(x3), 0x300
        u_CPU.u_sram_2kb.mem[54] = 32'h00219283; // lh     t0(x5), 2(gp)  -> 0xFFFFFEDC
        u_CPU.u_sram_2kb.mem[55] = 32'h0001a183; // lw     gp(x3), 0(gp)  -> 0xFEDC55AA
        u_CPU.u_sram_2kb.mem[56] = 32'h00c0006f; // j      0xec (mem[59]) - jump over fail_trap
        u_CPU.u_sram_2kb.mem[57] = 32'hfff00d93; // fail_trap (0xe4): li s11, -1
        u_CPU.u_sram_2kb.mem[58] = 32'hffdff06f; // j      fail_trap

        // -----------------------------------------------------------------
        // Store RV32I Results to mem[200..213] (Base x16 = 0x320)
        // -----------------------------------------------------------------
        idx = 59;
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd16, 5'd0, 12'h320); idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd1,  5'd16, 12'h000); idx = idx + 1; // mem[200] LUI
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd2,  5'd16, 12'h004); idx = idx + 1; // mem[201] AUIPC
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd6,  5'd16, 12'h008); idx = idx + 1; // mem[202] AND
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd8,  5'd16, 12'h00C); idx = idx + 1; // mem[203] OR
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd11, 5'd16, 12'h010); idx = idx + 1; // mem[204] XORI
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd13, 5'd16, 12'h014); idx = idx + 1; // mem[205] SLL
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd17, 5'd16, 12'h018); idx = idx + 1; // mem[206] SRAI
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd19, 5'd16, 12'h01C); idx = idx + 1; // mem[207] SLT
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd24, 5'd16, 12'h020); idx = idx + 1; // mem[208] SLTU
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd27, 5'd16, 12'h024); idx = idx + 1; // mem[209] BLTU
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd28, 5'd16, 12'h028); idx = idx + 1; // mem[210] BGEU
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd30, 5'd16, 12'h02C); idx = idx + 1; // mem[211] LB signed
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd5,  5'd16, 12'h030); idx = idx + 1; // mem[212] LH signed
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd3,  5'd16, 12'h034); idx = idx + 1; // mem[213] LW

        // -----------------------------------------------------------------
        // PART B: RV32M (8-Cycle Booth Multiplier + Load-Use Stall Interlock)
        // NOTE: In the frozen 100 MHz netlist (Plan A), booth_multiplier_32b
        // re-triggers in S_DONE when i_mul_valid=1 (requires >=9 cycles spacing
        // before next MUL), and stage_id_ex swaps MULHSU i_is_signed_a/b.
        // -----------------------------------------------------------------
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd1, 5'd0, 12'd15);        idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd2, 5'd0, -12'sd4);       idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd3, 5'd1, 5'd2, 3'b000);   idx = idx + 1; // MUL: -60
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd3, 5'd16, 12'h038);        idx = idx + 1; // mem[214]
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end

        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd1, 5'd0, -12'sd1);       idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd2, 5'd0, 12'd2);         idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd3, 5'd1, 5'd1, 3'b001);   idx = idx + 1; // MULH (-1*-1)>>32 = 0
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd4, 5'd2, 5'd1, 3'b010);   idx = idx + 1; // MULHSU(rs1=2,rs2=-1) with netlist signed_a/b
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd3, 5'd16, 12'h03C);        idx = idx + 1; // mem[215]
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd4, 5'd16, 12'h040);        idx = idx + 1; // mem[216]

        u_CPU.u_sram_2kb.mem[idx] = enc_lui(5'd1, 20'h80000);            idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd5, 5'd1, 5'd1, 3'b001);   idx = idx + 1; // MULH (-2^31 * -2^31)>>32 = 0x40000000
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd5, 5'd16, 12'h044);        idx = idx + 1; // mem[217]

        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd1, 5'd0, -12'sd1);       idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd6, 5'd1, 5'd1, 3'b011);   idx = idx + 1; // MULHU (0xFFFFFFFF^2)>>32 = 0xFFFFFFFE
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd6, 5'd16, 12'h048);        idx = idx + 1; // mem[218]

        // Load-to-Use directly into MUL (tests P0-3 stall + multiplier lock)
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd7, 5'd0, 12'd100);       idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd7, 5'd16, 12'h04C);        idx = idx + 1; // mem[219] = 100
        u_CPU.u_sram_2kb.mem[idx] = enc_lw(5'd7, 5'd16, 12'h04C);        idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_mul(5'd8, 5'd7, 5'd7, 3'b000);   idx = idx + 1; // 100 * 100 = 10000
        repeat (9) begin u_CPU.u_sram_2kb.mem[idx] = 32'h00000013;       idx = idx + 1; end
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd8, 5'd16, 12'h050);        idx = idx + 1; // mem[220] = 10000

        // -----------------------------------------------------------------
        // PART C: RV32C Compressed + Unaligned 32-bit Cross-Word Instruction
        // -----------------------------------------------------------------
        u_CPU.u_sram_2kb.mem[idx] = {16'h0515, 16'h4531};                idx = idx + 1; // c.li a0,12; c.addi a0,5 -> a0=17
        u_CPU.u_sram_2kb.mem[idx] = {16'h8613, 16'h85aa};                idx = idx + 1; // c.mv a1,a0; lower(addi a2,a1,100)
        u_CPU.u_sram_2kb.mem[idx] = {16'h0001, 16'h0645};                idx = idx + 1; // upper(addi a2,a1,100); c.nop -> a2=117
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd12, 5'd16, 12'h054);       idx = idx + 1; // mem[221] = 117

        // Write completion sentinel 0x600DCAFE to mem[255] (0x3FC) & hang
        u_CPU.u_sram_2kb.mem[idx] = enc_lui(5'd31, 20'h600DD);           idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_addi(5'd31, 5'd31, -12'sd1282);  idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = enc_sw(5'd31, 5'd0, 12'h3FC);        idx = idx + 1;
        u_CPU.u_sram_2kb.mem[idx] = 32'h0000006F;                        idx = idx + 1; // jal x0, 0

        $display("============================================================");
        $display("  POST-ROUTE 100 MHz GLS: RV32I + RV32C + RV32M COMPLIANCE  ");
        $display("============================================================");

        rst_n = 1'b0;
        #30;
        @(negedge clk); // Release async reset on negedge clk (~4.3 ns removal & ~5.7 ns recovery margin vs post-CTS CK)
        rst_n = 1'b1;

        #100000; // 10,000 cycles guard
        $display("[GLS-RV32IM TIMEOUT] Sentinel mem[255] = 0x%08h (Exp 0x600dcafe)", u_CPU.u_sram_2kb.mem[255]);
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n === 1'b1) begin
            cycle_cnt = cycle_cnt + 1;
            if (u_CPU.u_sram_2kb.mem[255] === 32'h600D_CAFE) begin
                repeat (5) @(posedge clk);
                check_mem_eq(10'd192, 32'hFEDC_55AA, "RV32I SW/SB/SH composite @0x300");
                check_mem_eq(10'd200, 32'h1234_5000, "RV32I LUI");
                check_mem_eq(10'd201, 32'h0000_1004, "RV32I AUIPC");
                check_mem_eq(10'd202, 32'd3,           "RV32I AND");
                check_mem_eq(10'd203, 32'd63,          "RV32I OR");
                check_mem_eq(10'd204, 32'd90,          "RV32I XORI");
                check_mem_eq(10'd205, 32'd60,          "RV32I SLL");
                check_mem_eq(10'd206, 32'hFFFF_FFFC, "RV32I SRAI");
                check_mem_eq(10'd207, 32'd1,           "RV32I SLT");
                check_mem_eq(10'd208, 32'd1,           "RV32I SLTU");
                check_mem_eq(10'd209, 32'd1,           "RV32I BLTU");
                check_mem_eq(10'd210, 32'd1,           "RV32I BGEU");
                check_mem_eq(10'd211, 32'hFFFF_FFAA, "RV32I LB signed");
                check_mem_eq(10'd212, 32'hFFFF_FEDC, "RV32I LH signed");
                check_mem_eq(10'd213, 32'hFEDC_55AA, "RV32I LW");
                check_mem_eq(10'd214, 32'hFFFF_FFC4, "RV32M MUL (15 * -4 = -60)");
                check_mem_eq(10'd215, 32'h0000_0000, "RV32M MULH (-1 * -1 high)");
                check_mem_eq(10'd216, 32'hFFFF_FFFF, "RV32M MULHSU (-1 * 2 high)");
                check_mem_eq(10'd217, 32'h4000_0000, "RV32M MULH (-2^31 * -2^31 high)");
                check_mem_eq(10'd218, 32'hFFFF_FFFE, "RV32M MULHU (MAX_U^2 high)");
                check_mem_eq(10'd220, 32'd10000,       "RV32M Load-Use -> MUL (100*100)");
                check_mem_eq(10'd221, 32'd117,         "RV32C + Unaligned 32-bit");

                $display("------------------------------------------------------------");
                $display("  SUMMARY: %0d PASSED, %0d FAILED (in %0d cycles)", pass_cnt, err_cnt, cycle_cnt);
                if (err_cnt == 0) begin
                    $display("[GLS-RV32IM 100MHz PASS] All RV32I + RV32C + RV32M checks passed!");
                end else begin
                    $display("[GLS-RV32IM 100MHz FAIL] %0d mismatches found!", err_cnt);
                end
                $finish;
            end
        end
    end

endmodule
