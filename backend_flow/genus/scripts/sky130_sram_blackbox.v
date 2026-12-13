// ==============================================================================
// Blackbox Module Interface Stub for Genus Logic Synthesis
// Module: sky130_sram_2kbyte_1rw1r_32x512_8
// ==============================================================================
// Note: This stub declares the module interface without behavioral internals.
// Genus will link this instance directly to the macro timing Liberty model
// (sky130_sram_2kbyte_1rw1r_32x512_8_TT_1p8V_25C.lib) and prevent gate explosion.
// ==============================================================================

`timescale 1ns / 1ps

(* blackbox *)
module sky130_sram_2kbyte_1rw1r_32x512_8 (
`ifdef USE_POWER_PINS
    inout  wire        vccd1,
    inout  wire        vssd1,
`endif
    // Port 0: Read/Write
    input  wire        clk0,
    input  wire        csb0,
    input  wire        web0,
    input  wire [3:0]  wmask0,
    input  wire [8:0]  addr0,
    input  wire [31:0] din0,
    output wire [31:0] dout0,

    // Port 1: Read-Only
    input  wire        clk1,
    input  wire        csb1,
    input  wire [8:0]  addr1,
    output wire [31:0] dout1
);
endmodule
