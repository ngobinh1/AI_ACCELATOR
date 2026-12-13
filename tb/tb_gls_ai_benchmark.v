`timescale 1ns / 1ps
// ==============================================================================
// TESTBENCH: tb_gls_ai_benchmark
// DESCRIPTION: Post-Route Gate-Level Simulation (GLS) at 100 MHz (10.0 ns)
//              for End-to-End 16-element INT8 SIMD Dot-Product (smdot.i8)
//              Compatible with flattened netlist (riscv_core_top_postroute.v):
//              - Exercises ALU, SIMD MAC, Forwarding, Load/Store, SRAM Port 0/1
//              - Optional worst-case SDF back-annotation via +define+USE_SDF
// ==============================================================================

module tb_gls_ai_benchmark;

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
        $display("[GLS-AI] Annotating SDF: backend_flow/outputs/innovus/riscv_core_top_postroute.sdf");
        $sdf_annotate("backend_flow/outputs/innovus/riscv_core_top_postroute.sdf", u_CPU, , , "MAXIMUM");
    end
`endif

    function [31:0] encode_smdot;
        input [4:0] rd, rs1, rs2;
        begin
            encode_smdot = {7'b0000100, rs2, rs1, 3'b100, rd, 7'b0110011};
        end
    endfunction

    function [31:0] encode_add;
        input [4:0] rd, rs1, rs2;
        begin
            encode_add = {7'b0000000, rs2, rs1, 3'b000, rd, 7'b0110011};
        end
    endfunction

    function [31:0] encode_lw;
        input [4:0]  rd, rs1;
        input [11:0] offset;
        begin
            encode_lw = {offset, rs1, 3'b010, rd, 7'b0000011};
        end
    endfunction

    function [31:0] encode_sw;
        input [4:0]  rs2, rs1;
        input [11:0] offset;
        begin
            encode_sw = {offset[11:5], rs2, rs1, 3'b010, offset[4:0], 7'b0100011};
        end
    endfunction

    function [31:0] encode_jal_inf;
        input dummy;
        begin
            encode_jal_inf = 32'h0000006F;
        end
    endfunction

    reg signed [31:0] gold_total_acc;
    integer cycles_simd = 0;
    integer settle_cnt  = 0;

    initial begin
        // Vector A: [1..16], Vector B: 16 INT8 weights
        u_CPU.u_sram_2kb.mem[32] = {8'd4,  8'd3,   8'd2,  8'd1};
        u_CPU.u_sram_2kb.mem[33] = {8'd8,  8'd7,   8'd6,  8'd5};
        u_CPU.u_sram_2kb.mem[34] = {8'd12, 8'd11,  8'd10, 8'd9};
        u_CPU.u_sram_2kb.mem[35] = {8'd16, 8'd15,  8'd14, 8'd13};

        u_CPU.u_sram_2kb.mem[36] = {8'd1,  8'd3,  -8'd1,  8'd2};
        u_CPU.u_sram_2kb.mem[37] = {8'd0,  8'd1,  -8'd2,  8'd4};
        u_CPU.u_sram_2kb.mem[38] = {8'd1, -8'd3,   8'd2, -8'd1};
        u_CPU.u_sram_2kb.mem[39] = {8'd1,  8'd1,   8'd1,  8'd1};

        // Sentinel value at output word 40 (0xA0)
        u_CPU.u_sram_2kb.mem[40] = 32'hDEAD_BEEF;

        gold_total_acc = (1*2 + 2*(-1) + 3*3 + 4*1) +
                         (5*4 + 6*(-2) + 7*1 + 8*0) +
                         (9*(-1) + 10*2 + 11*(-3) + 12*1) +
                         (13*1 + 14*1 + 15*1 + 16*1); // = 76

        // Program in IMEM starting at 0x00
        u_CPU.u_sram_2kb.mem[0]  = encode_lw(5'd1, 5'd0, 12'h080);
        u_CPU.u_sram_2kb.mem[1]  = encode_lw(5'd2, 5'd0, 12'h090);
        u_CPU.u_sram_2kb.mem[2]  = encode_smdot(5'd10, 5'd1, 5'd2);
        u_CPU.u_sram_2kb.mem[3]  = encode_lw(5'd1, 5'd0, 12'h084);
        u_CPU.u_sram_2kb.mem[4]  = encode_lw(5'd2, 5'd0, 12'h094);
        u_CPU.u_sram_2kb.mem[5]  = encode_smdot(5'd11, 5'd1, 5'd2);
        u_CPU.u_sram_2kb.mem[6]  = encode_add(5'd10, 5'd10, 5'd11);
        u_CPU.u_sram_2kb.mem[7]  = encode_lw(5'd1, 5'd0, 12'h088);
        u_CPU.u_sram_2kb.mem[8]  = encode_lw(5'd2, 5'd0, 12'h098);
        u_CPU.u_sram_2kb.mem[9]  = encode_smdot(5'd11, 5'd1, 5'd2);
        u_CPU.u_sram_2kb.mem[10] = encode_add(5'd10, 5'd10, 5'd11);
        u_CPU.u_sram_2kb.mem[11] = encode_lw(5'd1, 5'd0, 12'h08C);
        u_CPU.u_sram_2kb.mem[12] = encode_lw(5'd2, 5'd0, 12'h09C);
        u_CPU.u_sram_2kb.mem[13] = encode_smdot(5'd11, 5'd1, 5'd2);
        u_CPU.u_sram_2kb.mem[14] = encode_add(5'd10, 5'd10, 5'd11);
        u_CPU.u_sram_2kb.mem[15] = encode_sw(5'd10, 5'd0, 12'h0A0);
        u_CPU.u_sram_2kb.mem[16] = encode_jal_inf(1'b0);

        $display("============================================================");
        $display("  POST-ROUTE 100 MHz GLS: AI 16-ELEMENT INT8 DOT PRODUCT    ");
        $display("  Expected Memory[0xA0] = %0d                               ", gold_total_acc);
        $display("============================================================");

        rst_n = 1'b0;
        #30;
        @(posedge clk);
        #1; // Release async reset 1ns after posedge clk (9.0ns margin before next posedge clk > 6.36ns SS reset path)
        rst_n = 1'b1;

        #50000; // 5,000 cycles guard
        $display("[GLS-AI FAIL/TIMEOUT] Memory[0xA0] = 0x%08x (%0d), Expected %0d",
                 u_CPU.u_sram_2kb.mem[40], $signed(u_CPU.u_sram_2kb.mem[40]), gold_total_acc);
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n === 1'b1) begin
            cycles_simd = cycles_simd + 1;
            if ($signed(u_CPU.u_sram_2kb.mem[40]) === gold_total_acc) begin
                settle_cnt = settle_cnt + 1;
                if (settle_cnt == 20) begin
                    $display("[GLS-AI 100MHz PASS] Memory[0xA0] = %0d verified after %0d cycles!",
                             $signed(u_CPU.u_sram_2kb.mem[40]), cycles_simd - 20);
                    $finish;
                end
            end else begin
                settle_cnt = 0;
            end
        end
    end

endmodule
