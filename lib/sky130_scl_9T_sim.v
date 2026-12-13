`timescale 1ns / 1ps
// =============================================================================
// SkyWater 130nm 9T Standard Cell Verilog Simulation Library (SDF-Enabled)
// Auto-generated from lib/sky130_ss_1.62_125_nldm.lib & lef/sky130_scl_9T_phyCells.lef
// =============================================================================

module ADDFX1 (CO, S, A, B, CI);
    output CO;
    output S;
    input A;
    input B;
    input CI;
    assign CO = (A & B) | (A & CI) | (B & CI);
    assign S = (A & B & CI) | (A & ~B & ~CI) | (~A & B & ~CI) | (~A & ~B & CI);
    specify
        (A => CO) = (0, 0);
        (A => S) = (0, 0);
        (B => CO) = (0, 0);
        (B => S) = (0, 0);
        (CI => CO) = (0, 0);
        (CI => S) = (0, 0);
    endspecify
endmodule

module ADDHX1 (CO, S, A, B);
    output CO;
    output S;
    input A;
    input B;
    assign CO = (A & B);
    assign S = (A & ~B) | (~A & B);
    specify
        (A => CO) = (0, 0);
        (A => S) = (0, 0);
        (B => CO) = (0, 0);
        (B => S) = (0, 0);
    endspecify
endmodule

module AND2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module AND2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module AND3X1 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (A & B & C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module AND3X2 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (A & B & C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module AND4X1 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (A & B & C & D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module AND4X2 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (A & B & C & D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module AOI211X1 (Y, A0, A1, B0, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input C0;
    assign Y = (~A0 & ~B0 & ~C0) | (~A1 & ~B0 & ~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module AOI211X2 (Y, A0, A1, B0, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input C0;
    assign Y = (~A0 & ~B0 & ~C0) | (~A1 & ~B0 & ~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module AOI21X1 (Y, A0, A1, B0);
    output Y;
    input A0;
    input A1;
    input B0;
    assign Y = (~A0 & ~B0) | (~A1 & ~B0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
    endspecify
endmodule

module AOI21X2 (Y, A0, A1, B0);
    output Y;
    input A0;
    input A1;
    input B0;
    assign Y = (~A0 & ~B0) | (~A1 & ~B0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
    endspecify
endmodule

module AOI221X1 (Y, A0, A1, B0, B1, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    assign Y = (~A0 & ~B0 & ~C0) | (~A0 & ~B1 & ~C0) | (~A1 & ~B0 & ~C0) | (~A1 & ~B1 & ~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module AOI221X2 (Y, A0, A1, B0, B1, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    assign Y = (~A0 & ~B0 & ~C0) | (~A0 & ~B1 & ~C0) | (~A1 & ~B0 & ~C0) | (~A1 & ~B1 & ~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module AOI222X1 (Y, A0, A1, B0, B1, C0, C1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    input C1;
    assign Y = (~A0 & ~B0 & ~C0) | (~A0 & ~B0 & ~C1) | (~A0 & ~B1 & ~C0) | (~A0 & ~B1 & ~C1) | (~A1 & ~B0 & ~C0) | (~A1 & ~B0 & ~C1) | (~A1 & ~B1 & ~C0) | (~A1 & ~B1 & ~C1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
        (C1 => Y) = (0, 0);
    endspecify
endmodule

module AOI222X2 (Y, A0, A1, B0, B1, C0, C1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    input C1;
    assign Y = (~A0 & ~B0 & ~C0) | (~A0 & ~B0 & ~C1) | (~A0 & ~B1 & ~C0) | (~A0 & ~B1 & ~C1) | (~A1 & ~B0 & ~C0) | (~A1 & ~B0 & ~C1) | (~A1 & ~B1 & ~C0) | (~A1 & ~B1 & ~C1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
        (C1 => Y) = (0, 0);
    endspecify
endmodule

module AOI22X1 (Y, A0, A1, B0, B1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    assign Y = (~A0 & ~B0) | (~A0 & ~B1) | (~A1 & ~B0) | (~A1 & ~B1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
    endspecify
endmodule

module AOI22X2 (Y, A0, A1, B0, B1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    assign Y = (~A0 & ~B0) | (~A0 & ~B1) | (~A1 & ~B0) | (~A1 & ~B1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
    endspecify
endmodule

module BUFX16 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module BUFX2 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module BUFX4 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module BUFX8 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKAND2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module CLKBUFX2 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKBUFX4 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKBUFX8 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKINVX1 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKINVX2 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKINVX4 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKINVX8 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module CLKMX2X2 (Y, A, B, S0);
    output Y;
    input A;
    input B;
    input S0;
    assign Y = (A & ~S0) | (B & S0);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (S0 => Y) = (0, 0);
    endspecify
endmodule

module CLKXOR2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & ~B) | (~A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module DFFRX1 (Q, QN, CK, D, RN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    always @(posedge CK or negedge RN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        $setuphold(posedge CK &&& adacond_RN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_RN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFRX4 (Q, QN, CK, D, RN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    always @(posedge CK or negedge RN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        $setuphold(posedge CK &&& adacond_RN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_RN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFSRX1 (Q, QN, CK, D, RN, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SN;
    always @(posedge CK or negedge RN or negedge SN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFSRX4 (Q, QN, CK, D, RN, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SN;
    always @(posedge CK or negedge RN or negedge SN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFSX1 (Q, QN, CK, D, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SN;
    always @(posedge CK or negedge SN) begin
        if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK &&& adacond_SN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_SN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFSX4 (Q, QN, CK, D, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SN;
    always @(posedge CK or negedge SN) begin
        if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= D;
            QN <= ~D;
        end
    end
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK &&& adacond_SN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_SN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFX1 (Q, QN, CK, D);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    always @(posedge CK) begin
        Q <= D;
        QN <= ~D;
    end
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DFFX4 (Q, QN, CK, D);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    always @(posedge CK) begin
        Q <= D;
        QN <= ~D;
    end
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module DLY1X1 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module DLY1X4 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module DLY2X4 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module DLY4X4 (Y, A);
    output Y;
    input A;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module INVX1 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module INVX16 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module INVX2 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module INVX4 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module INVX8 (Y, A);
    output Y;
    input A;
    assign Y = ~A;
    specify
        (A => Y) = (0, 0);
    endspecify
endmodule

module MX2X1 (Y, A, B, S0);
    output Y;
    input A;
    input B;
    input S0;
    assign Y = (A & ~S0) | (B & S0);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (S0 => Y) = (0, 0);
    endspecify
endmodule

module MX2X4 (Y, A, B, S0);
    output Y;
    input A;
    input B;
    input S0;
    assign Y = (A & ~S0) | (B & S0);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (S0 => Y) = (0, 0);
    endspecify
endmodule

module MX4X1 (Y, A, B, C, D, S0, S1);
    output Y;
    input A;
    input B;
    input C;
    input D;
    input S0;
    input S1;
    assign Y = (A & ~S0 & ~S1) | (B & S0 & ~S1) | (C & ~S0 & S1) | (D & S0 & S1);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
        (S0 => Y) = (0, 0);
        (S1 => Y) = (0, 0);
    endspecify
endmodule

module MX4X4 (Y, A, B, C, D, S0, S1);
    output Y;
    input A;
    input B;
    input C;
    input D;
    input S0;
    input S1;
    assign Y = (A & ~S0 & ~S1) | (B & S0 & ~S1) | (C & ~S0 & S1) | (D & S0 & S1);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
        (S0 => Y) = (0, 0);
        (S1 => Y) = (0, 0);
    endspecify
endmodule

module NAND2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A) | (~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NAND2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A) | (~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NAND2X4 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A) | (~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NAND3X1 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A) | (~B) | (~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NAND3X2 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A) | (~B) | (~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NAND3X4 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A) | (~B) | (~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NAND4X1 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A) | (~B) | (~C) | (~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module NAND4X2 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A) | (~B) | (~C) | (~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module NAND4X4 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A) | (~B) | (~C) | (~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module NOR2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NOR2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NOR2X4 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module NOR3X1 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A & ~B & ~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NOR3X2 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A & ~B & ~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NOR3X4 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (~A & ~B & ~C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module NOR4X1 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A & ~B & ~C & ~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module NOR4X2 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A & ~B & ~C & ~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module NOR4X4 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (~A & ~B & ~C & ~D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module OAI211X1 (Y, A0, A1, B0, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input C0;
    assign Y = (~A0 & ~A1) | (~B0) | (~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module OAI211X2 (Y, A0, A1, B0, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input C0;
    assign Y = (~A0 & ~A1) | (~B0) | (~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module OAI21X1 (Y, A0, A1, B0);
    output Y;
    input A0;
    input A1;
    input B0;
    assign Y = (~A0 & ~A1) | (~B0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
    endspecify
endmodule

module OAI21X2 (Y, A0, A1, B0);
    output Y;
    input A0;
    input A1;
    input B0;
    assign Y = (~A0 & ~A1) | (~B0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
    endspecify
endmodule

module OAI221X1 (Y, A0, A1, B0, B1, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1) | (~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module OAI221X2 (Y, A0, A1, B0, B1, C0);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1) | (~C0);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
    endspecify
endmodule

module OAI222X1 (Y, A0, A1, B0, B1, C0, C1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    input C1;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1) | (~C0 & ~C1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
        (C1 => Y) = (0, 0);
    endspecify
endmodule

module OAI222X2 (Y, A0, A1, B0, B1, C0, C1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    input C0;
    input C1;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1) | (~C0 & ~C1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
        (C0 => Y) = (0, 0);
        (C1 => Y) = (0, 0);
    endspecify
endmodule

module OAI22X1 (Y, A0, A1, B0, B1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
    endspecify
endmodule

module OAI22X2 (Y, A0, A1, B0, B1);
    output Y;
    input A0;
    input A1;
    input B0;
    input B1;
    assign Y = (~A0 & ~A1) | (~B0 & ~B1);
    specify
        (A0 => Y) = (0, 0);
        (A1 => Y) = (0, 0);
        (B0 => Y) = (0, 0);
        (B1 => Y) = (0, 0);
    endspecify
endmodule

module OR2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A) | (B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module OR2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A) | (B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module OR3X1 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (A) | (B) | (C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module OR3X2 (Y, A, B, C);
    output Y;
    input A;
    input B;
    input C;
    assign Y = (A) | (B) | (C);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
    endspecify
endmodule

module OR4X1 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (A) | (B) | (C) | (D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module OR4X2 (Y, A, B, C, D);
    output Y;
    input A;
    input B;
    input C;
    input D;
    assign Y = (A) | (B) | (C) | (D);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
        (C => Y) = (0, 0);
        (D => Y) = (0, 0);
    endspecify
endmodule

module SDFFRX1 (Q, QN, CK, D, RN, SE, SI);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SE;
    input SI;
    always @(posedge CK or negedge RN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        $setuphold(posedge CK &&& adacond_RN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_RN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFRX4 (Q, QN, CK, D, RN, SE, SI);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SE;
    input SI;
    always @(posedge CK or negedge RN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        $setuphold(posedge CK &&& adacond_RN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_RN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFSRX1 (Q, QN, CK, D, RN, SE, SI, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SE;
    input SI;
    input SN;
    always @(posedge CK or negedge RN or negedge SN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFSRX4 (Q, QN, CK, D, RN, SE, SI, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input RN;
    input SE;
    input SI;
    input SN;
    always @(posedge CK or negedge RN or negedge SN) begin
        if (!RN) begin
            Q <= 1'b0;
            QN <= 1'b1;
        end else if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_RN;
    wire adacond_D;
    assign adacond_RN = RN;
    assign adacond_D  = D;
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge RN => (Q +: 1'b0)) = (0, 0);
        (negedge RN => (QN +: 1'b1)) = (0, 0);
        $recrem(posedge RN, posedge CK &&& adacond_D, 0, 0);
        $width(negedge RN, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFSX1 (Q, QN, CK, D, SE, SI, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SE;
    input SI;
    input SN;
    always @(posedge CK or negedge SN) begin
        if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK &&& adacond_SN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_SN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFSX4 (Q, QN, CK, D, SE, SI, SN);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SE;
    input SI;
    input SN;
    always @(posedge CK or negedge SN) begin
        if (!SN) begin
            Q <= 1'b1;
            QN <= 1'b0;
        end else begin
            Q <= (SE ? SI : D);
            QN <= ~(SE ? SI : D);
        end
    end
    wire adacond_SN;
    wire adacond_NOT_D;
    assign adacond_SN    = SN;
    assign adacond_NOT_D = ~D;
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        (negedge SN => (Q +: 1'b1)) = (0, 0);
        (negedge SN => (QN +: 1'b0)) = (0, 0);
        $recrem(posedge SN, posedge CK &&& adacond_NOT_D, 0, 0);
        $width(negedge SN, 0);
        $setuphold(posedge CK &&& adacond_SN, posedge D, 0, 0);
        $setuphold(posedge CK &&& adacond_SN, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFX1 (Q, QN, CK, D, SE, SI);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SE;
    input SI;
    always @(posedge CK) begin
        Q <= (SE ? SI : D);
        QN <= ~(SE ? SI : D);
    end
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module SDFFX4 (Q, QN, CK, D, SE, SI);
    output reg Q;
    output reg QN;
    input CK;
    input D;
    input SE;
    input SI;
    always @(posedge CK) begin
        Q <= (SE ? SI : D);
        QN <= ~(SE ? SI : D);
    end
    specify
        (posedge CK => (Q +: D)) = (0, 0);
        (posedge CK => (QN -: D)) = (0, 0);
        $setuphold(posedge CK, posedge D, 0, 0);
        $setuphold(posedge CK, negedge D, 0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
    endspecify
endmodule

module TBUFX1 (Y, A, OE);
    output Y;
    input A;
    input OE;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
        (OE => Y) = (0, 0);
    endspecify
endmodule

module TBUFX4 (Y, A, OE);
    output Y;
    input A;
    input OE;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
        (OE => Y) = (0, 0);
    endspecify
endmodule

module TBUFX8 (Y, A, OE);
    output Y;
    input A;
    input OE;
    assign Y = A;
    specify
        (A => Y) = (0, 0);
        (OE => Y) = (0, 0);
    endspecify
endmodule

module XNOR2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B) | (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module XNOR2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B) | (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module XNOR2X4 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & B) | (~A & ~B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module XOR2X1 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & ~B) | (~A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module XOR2X2 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & ~B) | (~A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module XOR2X4 (Y, A, B);
    output Y;
    input A;
    input B;
    assign Y = (A & ~B) | (~A & B);
    specify
        (A => Y) = (0, 0);
        (B => Y) = (0, 0);
    endspecify
endmodule

module ANTENNA (A); input A; endmodule
module TIEHI (Y); output Y; assign Y = 1'b1; endmodule
module TIELO (Y); output Y; assign Y = 1'b0; endmodule
module FILL1 (); endmodule
module FILL2 (); endmodule
module FILL4 (); endmodule
module FILL8 (); endmodule
module FILL16 (); endmodule
module FILL32 (); endmodule
module FILL64 (); endmodule
module FILL_DECAP8 (); endmodule
module FILL_DECAP16 (); endmodule

module ICGX1 (ECK, CK, E);
    output ECK;
    input CK;
    input E;
    reg Eint;
    initial Eint = 1'b0;
    always @(CK or E) begin
        if (!CK) Eint = E;
    end
    assign ECK = CK & Eint;
    specify
        (CK => ECK) = (0, 0);
        (E => ECK) = (0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
        $setuphold(negedge CK, posedge E, 0, 0);
        $setuphold(negedge CK, negedge E, 0, 0);
    endspecify
endmodule

module ICGX2 (ECK, CK, E);
    output ECK;
    input CK;
    input E;
    reg Eint;
    initial Eint = 1'b0;
    always @(CK or E) begin
        if (!CK) Eint = E;
    end
    assign ECK = CK & Eint;
    specify
        (CK => ECK) = (0, 0);
        (E => ECK) = (0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
        $setuphold(negedge CK, posedge E, 0, 0);
        $setuphold(negedge CK, negedge E, 0, 0);
    endspecify
endmodule

module ICGX4 (ECK, CK, E);
    output ECK;
    input CK;
    input E;
    reg Eint;
    initial Eint = 1'b0;
    always @(CK or E) begin
        if (!CK) Eint = E;
    end
    assign ECK = CK & Eint;
    specify
        (CK => ECK) = (0, 0);
        (E => ECK) = (0, 0);
        $width(posedge CK, 0);
        $width(negedge CK, 0);
        $setuphold(negedge CK, posedge E, 0, 0);
        $setuphold(negedge CK, negedge E, 0, 0);
    endspecify
endmodule
