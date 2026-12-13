`timescale 1ns / 1ps
// ==============================================================================
// TESTBENCH: tb_gls_power_ai
// DESCRIPTION: Post-Route 100 MHz GLS Vector Activity Generator for AI Workload
//              Dumps VCD switching activity of riscv_core_top (u_CPU) during active
//              16-element INT8 smdot.i8 execution for vector-based power signoff.
// ==============================================================================

module tb_gls_power_ai;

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

    initial begin
        clk = 1'b0;
        forever #5.0 clk = ~clk;
    end

`ifdef USE_SDF
    initial begin
        $sdf_annotate("backend_flow/outputs/innovus/riscv_core_top_postroute.sdf", u_CPU, , , "TOOL_CONTROL");
    end
`endif

    function [31:0] encode_smdot;
        input [4:0] rd, rs1, rs2;
        encode_smdot = {7'b0000100, rs2, rs1, 3'b100, rd, 7'b0110011};
    endfunction

    function [31:0] encode_add;
        input [4:0] rd, rs1, rs2;
        encode_add = {7'b0000000, rs2, rs1, 3'b000, rd, 7'b0110011};
    endfunction

    function [31:0] encode_lw;
        input [4:0]  rd, rs1;
        input [11:0] offset;
        encode_lw = {offset, rs1, 3'b010, rd, 7'b0000011};
    endfunction

    function [31:0] encode_sw;
        input [4:0]  rs2, rs1;
        input [11:0] offset;
        encode_sw = {offset[11:5], rs2, rs1, 3'b010, offset[4:0], 7'b0100011};
    endfunction

    reg signed [31:0] gold_total_acc;
    integer cycles_simd = 0;
    integer settle_cnt  = 0;

    initial begin
        $dumpfile("signoff_power/activity/ai_100MHz.vcd");
        $dumpvars(0, tb_gls_power_ai.u_CPU);
        $dumpoff;

        u_CPU.u_sram_2kb.mem[32] = {8'd4,  8'd3,   8'd2,  8'd1};
        u_CPU.u_sram_2kb.mem[33] = {8'd8,  8'd7,   8'd6,  8'd5};
        u_CPU.u_sram_2kb.mem[34] = {8'd12, 8'd11,  8'd10, 8'd9};
        u_CPU.u_sram_2kb.mem[35] = {8'd16, 8'd15,  8'd14, 8'd13};
        u_CPU.u_sram_2kb.mem[36] = {8'd1,  8'd3,  -8'd1,  8'd2};
        u_CPU.u_sram_2kb.mem[37] = {8'd0,  8'd1,  -8'd2,  8'd4};
        u_CPU.u_sram_2kb.mem[38] = {8'd1, -8'd3,   8'd2, -8'd1};
        u_CPU.u_sram_2kb.mem[39] = {8'd1,  8'd1,   8'd1,  8'd1};
        u_CPU.u_sram_2kb.mem[40] = 32'hDEAD_BEEF;

        gold_total_acc = 32'sd76;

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
        u_CPU.u_sram_2kb.mem[16] = 32'h0000_006F;

        rst_n = 1'b0;
        #30;
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        $dumpon; // Aligned to posedge clk so VCD window spans exact integer 10.0 ns cycles (100.0 MHz)

        #50000;
        $dumpoff;
        $display("[PWR-VCD FAIL/TIMEOUT] Memory[0xA0] = 0x%08x", u_CPU.u_sram_2kb.mem[40]);
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n === 1'b1) begin
            cycles_simd = cycles_simd + 1;
            if ($signed(u_CPU.u_sram_2kb.mem[40]) === gold_total_acc) begin
                settle_cnt = settle_cnt + 1;
                if (settle_cnt == 5) begin
                    $dumpoff;
                    $display("[PWR-VCD PASS] Captured active AI VCD over %0d cycles -> signoff_power/activity/ai_100MHz.vcd", cycles_simd);
                    $finish;
                end
            end else begin
                settle_cnt = 0;
            end
        end
    end

endmodule
