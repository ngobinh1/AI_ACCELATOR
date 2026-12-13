`timescale 1ns / 1ps
// ==============================================================================
// TESTBENCH: tb_gls_100MHz
// DESCRIPTION: Post-Route Gate-Level Simulation (GLS) at 100 MHz (10.0 ns)
//              Compatible with flattened/ungrouped netlist (riscv_core_top_postroute.v)
//              - Does NOT probe internal RTL wires (only preserved u_sram_2kb.mem)
//              - Optional SDF timing back-annotation via +define+USE_SDF
//                and +SDF_FILE=<path> (default: postroute SDF)
// ==============================================================================

module tb_gls_100MHz;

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
        $display("[GLS] Annotating SDF: backend_flow/outputs/innovus/riscv_core_top_postroute.sdf");
        $sdf_annotate("backend_flow/outputs/innovus/riscv_core_top_postroute.sdf", u_CPU, , , "TOOL_CONTROL");
    end
`endif

    reg [1023:0] hex_file;
    integer arr_start_idx = 44;
    integer scan_i;
    integer cycle_cnt = 0;
    integer settle_cnt = 0;
    integer k;
    reg     is_sorted;

    initial begin
        rst_n = 1'b0;
        if (!$value$plusargs("HEX_FILE=%s", hex_file)) begin
            hex_file = "firmware/memfile.hex";
        end
        $readmemh(hex_file, u_CPU.u_sram_2kb.mem);

        #1;
        for (scan_i = 0; scan_i < 500; scan_i = scan_i + 1) begin
            if (u_CPU.u_sram_2kb.mem[scan_i] == 32'd42 && u_CPU.u_sram_2kb.mem[scan_i + 1] == 32'd15) begin
                arr_start_idx = scan_i;
            end
        end

        $display("============================================================");
        $display("  POST-ROUTE 100 MHz GATE-LEVEL SIMULATION (BUBBLE SORT)    ");
        $display("  Array start word: u_sram_2kb.mem[%0d]                     ", arr_start_idx);
        $display("============================================================");

        #30; // 3 cycles async reset (rst_n asserted since t=0 so SDF -maxdelays settles cleanly before 5 ns)
        @(negedge clk); // Release async reset on negedge clk (~4.3 ns removal & ~5.7 ns recovery margin vs post-CTS CK)
        rst_n = 1'b1;

        // Timeout guard (100,000 cycles @ 100 MHz = 1 ms)
        #1000000;
        $display("[GLS TIMEOUT] Bubble sort did not converge within 1 ms!");
        $display("  Current array: [%0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d]",
            $signed(u_CPU.u_sram_2kb.mem[arr_start_idx]),     $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 1]),
            $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 2]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 3]),
            $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 4]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 5]),
            $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 6]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 7]),
            $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 8]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 9]));
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n === 1'b1) begin
            cycle_cnt = cycle_cnt + 1;

            is_sorted = 1'b1;
            for (k = 0; k < 9; k = k + 1) begin
                if ($signed(u_CPU.u_sram_2kb.mem[arr_start_idx + k]) >
                    $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + k + 1])) begin
                    is_sorted = 1'b0;
                end
            end

            if (is_sorted &&
                $signed(u_CPU.u_sram_2kb.mem[arr_start_idx])     === 32'sd8 &&
                $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 9]) === 32'sd86) begin
                settle_cnt = settle_cnt + 1;
                if (settle_cnt == 50) begin
                    $display("[GLS 100MHz PASS] Sorted array verified after %0d cycles!", cycle_cnt);
                    $display("  Final array: [%0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d, %0d]",
                        $signed(u_CPU.u_sram_2kb.mem[arr_start_idx]),     $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 1]),
                        $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 2]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 3]),
                        $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 4]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 5]),
                        $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 6]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 7]),
                        $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 8]), $signed(u_CPU.u_sram_2kb.mem[arr_start_idx + 9]));
                    $finish;
                end
            end else begin
                settle_cnt = 0;
            end
        end
    end

endmodule
