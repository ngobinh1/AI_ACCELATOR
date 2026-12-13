#!/usr/bin/env python3
"""Generate monochrome engineering Draw.io and WaveDrom figures for riscv_core_top."""

import json
import os
import subprocess
import cairosvg
import wavedrom

FIG_DIR = os.path.dirname(os.path.abspath(__file__))


def write_drawio_top_arch(path):
    xml = """<mxfile host="app.diagrams.net" modified="2026-12-04T11:30:00.000Z" agent="drawio" version="24.0.0">
  <diagram id="top_arch" name="riscv_core_top Architecture">
    <mxGraphModel dx="1450" dy="900" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1330" pageHeight="760" math="0" shadow="0">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>

        <!-- Outer Core Container -->
        <mxCell id="core_box" value="riscv_core_top (3-Stage Decoupled Pipeline, RV32IMC_Zicsr + smdot.i8)" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fontStyle=1;fontSize=14;fillColor=#ffffff;strokeColor=#000000;strokeWidth=2;spacingTop=6;" vertex="1" parent="1">
          <mxGeometry x="150" y="30" width="960" height="690" as="geometry"/>
        </mxCell>

        <!-- External Inputs Left -->
        <mxCell id="ext_clk" value="i_clk" style="rounded=0;whiteSpace=wrap;html=1;fontStyle=1;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="20" y="70" width="90" height="36" as="geometry"/>
        </mxCell>
        <mxCell id="ext_rst" value="i_rst_n" style="rounded=0;whiteSpace=wrap;html=1;fontStyle=1;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="20" y="130" width="90" height="36" as="geometry"/>
        </mxCell>
        <mxCell id="ext_irq" value="i_ext_irq&#xa;i_timer_irq" style="rounded=0;whiteSpace=wrap;html=1;fontStyle=1;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="20" y="570" width="90" height="50" as="geometry"/>
        </mxCell>

        <!-- External APB Right -->
        <mxCell id="ext_apb" value="AMBA 4 APB Master&#xa;o_apb_paddr[31:0]&#xa;o_apb_pwrite/psel&#xa;o_apb_penable&#xa;o_apb_pstrb[3:0]&#xa;o_apb_pwdata[31:0]&#xa;i_apb_prdata/ready/err" style="rounded=0;whiteSpace=wrap;html=1;fontStyle=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="1135" y="465" width="165" height="130" as="geometry"/>
        </mxCell>

        <!-- Reset Sync -->
        <mxCell id="sync_rst" value="u_sync_rst_n&#xa;(sync_2ff)&#xa;w_rst_n_sync" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="180" y="115" width="110" height="66" as="geometry"/>
        </mxCell>

        <!-- Stage 1 IF -->
        <mxCell id="stage_if" value="Stage 1: stage_if&#xa;- PC &amp; r_fetch_addr&#xa;- 2-Word Prefetch FIFO&#xa;- rvc_decompressor (16b)&#xa;- Early JAL &amp; BTFN&#xa;- r_redirect_target (2-cyc)" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;align=left;spacingLeft=8;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="180" y="230" width="175" height="140" as="geometry"/>
        </mxCell>

        <!-- IF/ID Pipe Reg -->
        <mxCell id="reg_if_id" value="pipe_reg_if_id&#xa;o_pc, o_pc+4&#xa;o_instr, o_valid&#xa;o_fwd_rs1/2" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="385" y="245" width="105" height="110" as="geometry"/>
        </mxCell>

        <!-- Stage 2 ID/EX -->
        <mxCell id="stage_idex" value="Stage 2: stage_id_ex&#xa;- instruction_decoder &amp; imm_gen&#xa;- register_file (32x32, x0=0)&#xa;- Forwarding MUX (A, B, Store)&#xa;- alu (33-bit shared adder)&#xa;- booth_multiplier_32b (8-cyc)&#xa;- simd_mac_unit (smdot.i8, 1-cyc)&#xa;- branch_comparator&#xa;- o_mem_addr = w_alu_result" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;align=left;spacingLeft=8;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="520" y="210" width="215" height="180" as="geometry"/>
        </mxCell>

        <!-- EX/MEM Pipe Reg -->
        <mxCell id="reg_ex_mem" value="pipe_reg_ex_mem&#xa;o_ex_result&#xa;o_store_data&#xa;o_rs1_data/addr&#xa;o_csr_*, o_valid" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="765" y="240" width="115" height="120" as="geometry"/>
        </mxCell>

        <!-- Stage 3 MEM/WB -->
        <mxCell id="stage_memwb" value="Stage 3: stage_mem_wb&#xa;- be_gen &amp; st_align&#xa;- load_align (LB/LH/LW)&#xa;- MMIO check (0x40xx)&#xa;- 4:1 WB MUX (w_wb_data)" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;align=left;spacingLeft=8;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="910" y="220" width="175" height="150" as="geometry"/>
        </mxCell>

        <!-- SRAM 2KB -->
        <mxCell id="sram" value="u_sram_2kb (sky130_sram_2kbyte_1rw1r_32x512_8)&#xa;Port 1 (R): clk1, csb1, addr1[10:2] -> dout1&#xa;Port 0 (RW): clk0, csb0, web0, wmask0, addr0[10:2], din0 -> dout0" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fontStyle=1;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="340" y="80" width="460" height="75" as="geometry"/>
        </mxCell>

        <!-- Forwarding Unit -->
        <mxCell id="fwd_unit" value="forwarding_unit&#xa;o_forward_a/b/store&#xa;o_stall_load_use" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="545" y="425" width="165" height="70" as="geometry"/>
        </mxCell>

        <!-- Hazard Unit -->
        <mxCell id="hz_unit" value="hazard_unit&#xa;- o_stall_pc/if_id/ex_mem&#xa;- o_flush_if_id/id_ex/ex_mem&#xa;- o_trap_taken&#xa;- o_mem_en = ~i_exc_req&#xa;- o_wb_en = ~w_mem_busy &amp; ~i_exc_req" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;align=left;spacingLeft=8;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="250" y="435" width="235" height="120" as="geometry"/>
        </mxCell>

        <!-- IRQ Sync -->
        <mxCell id="sync_irq" value="u_sync_ext_irq&#xa;u_sync_timer_irq&#xa;(sync_2ff)" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="180" y="585" width="130" height="70" as="geometry"/>
        </mxCell>

        <!-- CSR Unit -->
        <mxCell id="csr_unit" value="CSR_Unit (u_csr)&#xa;- mstatus, mie, mtvec, mscratch&#xa;- mepc, mcause, mtval, mip&#xa;- OOB (2KB) &amp; Bus Fault&#xa;- Safe Commit IRQ / Sync Exc" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;align=left;spacingLeft=8;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="545" y="555" width="210" height="115" as="geometry"/>
        </mxCell>

        <!-- APB Bridge -->
        <mxCell id="apb_bridge" value="apb_bridge (u_apb_bridge)&#xa;FSM: S_IDLE -> S_SETUP -> S_ACCESS&#xa;Wait-state (PREADY) &amp; PSLVERR" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;" vertex="1" parent="1">
          <mxGeometry x="850" y="495" width="235" height="85" as="geometry"/>
        </mxCell>

        <!-- Connections -->
        <mxCell id="e1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="ext_rst" target="sync_rst"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e2" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="ext_irq" target="sync_irq"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e3" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="stage_if" target="reg_if_id"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e4" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="reg_if_id" target="stage_idex"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e5" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="stage_idex" target="reg_ex_mem"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e6" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="reg_ex_mem" target="stage_memwb"><mxGeometry relative="1" as="geometry"/></mxCell>

        <!-- Stage 1 <-> SRAM Port 1 -->
        <mxCell id="e7" value="Port 1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;startArrow=classic;fontSize=10;" edge="1" parent="1" source="stage_if" target="sram"><mxGeometry relative="1" as="geometry"><Array as="points"><mxPoint x="267" y="195"/><mxPoint x="420" y="195"/></Array></mxGeometry></mxCell>
        <!-- Stage 2 -> SRAM Port 0 -->
        <mxCell id="e8" value="Port 0 Req (Stage 2)" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;fontSize=10;" edge="1" parent="1" source="stage_idex" target="sram"><mxGeometry relative="1" as="geometry"/></mxCell>
        <!-- SRAM Port 0 -> Stage 3 -->
        <mxCell id="e9" value="dout0" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;fontSize=10;" edge="1" parent="1" source="sram" target="stage_memwb"><mxGeometry relative="1" as="geometry"><Array as="points"><mxPoint x="997" y="118"/></Array></mxGeometry></mxCell>

        <!-- Forwarding & Writeback loop -->
        <mxCell id="e10" value="w_wb_data" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;fontSize=10;" edge="1" parent="1" source="stage_memwb" target="stage_idex"><mxGeometry relative="1" as="geometry"><Array as="points"><mxPoint x="997" y="405"/><mxPoint x="627" y="405"/></Array></mxGeometry></mxCell>
        <mxCell id="e11" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="fwd_unit" target="stage_idex"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="fwd_unit" target="hz_unit"><mxGeometry relative="1" as="geometry"/></mxCell>

        <!-- IRQ -> CSR <-> Hazard -->
        <mxCell id="e13" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="sync_irq" target="csr_unit"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e14" value="exc/int/trap" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;startArrow=classic;fontSize=10;" edge="1" parent="1" source="hz_unit" target="csr_unit"><mxGeometry relative="1" as="geometry"/></mxCell>

        <!-- Stage 3 <-> APB Bridge <-> External APB -->
        <mxCell id="e15" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;startArrow=classic;" edge="1" parent="1" source="stage_memwb" target="apb_bridge"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e16" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;startArrow=classic;" edge="1" parent="1" source="apb_bridge" target="ext_apb"><mxGeometry relative="1" as="geometry"/></mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>"""
    with open(path, "w", encoding="utf-8") as f:
        f.write(xml)


def write_drawio_dual_flow(path):
    xml = """<mxfile host="app.diagrams.net" modified="2026-12-04T11:30:00.000Z" agent="drawio" version="24.0.0">
  <diagram id="dual_flow" name="Verification and Parallel ASIC Flows">
    <mxGraphModel dx="1300" dy="760" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1220" pageHeight="660" math="0" shadow="0">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>

        <!-- Common RTL & FW Source -->
        <mxCell id="src" value="Nguồn Thiết Kế Chung (rtl/ + firmware/)&#xa;24 tệp RTL (riscv_core_top) + Start.S / bublesoft.c / link.ld" style="rounded=0;whiteSpace=wrap;html=1;fontStyle=1;fontSize=13;fillColor=#f5f5f5;strokeColor=#000000;strokeWidth=2;" vertex="1" parent="1">
          <mxGeometry x="310" y="20" width="600" height="60" as="geometry"/>
        </mxCell>

        <!-- Verification Column -->
        <mxCell id="verif_box" value="KIỂM CHỨNG RTL (Chạy lại 2026-12-04)" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fontStyle=1;fontSize=12;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;spacingTop=6;" vertex="1" parent="1">
          <mxGeometry x="30" y="130" width="320" height="470" as="geometry"/>
        </mxCell>
        <mxCell id="v1" value="1. Static Lint (Verilator 5.024)&#xa;make lint -> 24 modules&#xa;0 Errors, 0 Warnings" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="55" y="175" width="270" height="75" as="geometry"/>
        </mxCell>
        <mxCell id="v2" value="2. QuestaSim Regression (make sim-all)&#xa;9/9 Testbenches PASS (100%)&#xa;216 directed checks + 2 benchmarks&#xa;Bubble Sort: 472 cycles (CPI 1.372)&#xa;AI smdot.i8: 24 cycles (13.33x)" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="55" y="280" width="270" height="115" as="geometry"/>
        </mxCell>
        <mxCell id="v3" value="3. Firmware Toolchain&#xa;riscv64-unknown-elf-gcc&#xa;-march=rv32ic_zicsr -mabi=ilp32 -O2&#xa;memfile.hex -> 2KB SRAM" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="55" y="425" width="270" height="90" as="geometry"/>
        </mxCell>

        <!-- Track A: OpenLane2 -->
        <mxCell id="trA_box" value="LUỒNG A: OpenLane v2 (Mốc 8355b21, 10/2026)&#xa;PDK: sky130_fd_sc_hd | Target: 12.0 ns" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fontStyle=1;fontSize=12;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;spacingTop=6;" vertex="1" parent="1">
          <mxGeometry x="390" y="130" width="370" height="470" as="geometry"/>
        </mxCell>
        <mxCell id="a1" value="Yosys Synthesis&#xa;11,485 cells (pre-PnR)" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="430" y="190" width="290" height="60" as="geometry"/>
        </mxCell>
        <mxCell id="a2" value="OpenROAD PnR &amp; TritonRoute&#xa;Die: 1.457 mm^2 (29,508 insts sau route)&#xa;Stdcell Area: 167,010 um^2 | Macro: 284,538 um^2&#xa;0 Routing DRC violations" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="430" y="280" width="290" height="95" as="geometry"/>
        </mxCell>
        <mxCell id="a3" value="OpenROAD STA / IR Drop / Power (TT 1.8V)&#xa;Setup WNS = -8.3878 ns -> Fmax = 49.05 MHz&#xa;Hold WNS = +0.1032 ns (0 TT vio; 11 overall)&#xa;IR Drop: 0.577 mV (0.032%) | Power: 17.92 mW" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="430" y="405" width="290" height="95" as="geometry"/>
        </mxCell>
        <mxCell id="a4" value="Outputs: 38 MB GDS + 23 MB DEF" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fontStyle=1;fillColor=#f5f5f5;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="430" y="525" width="290" height="45" as="geometry"/>
        </mxCell>

        <!-- Track B: Cadence -->
        <mxCell id="trB_box" value="LUỒNG B: Cadence Flow (03/12/2026)&#xa;PDK: sky130_scl_9T | Target: 10.0 ns (100 MHz)" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fontStyle=1;fontSize=12;fillColor=#ffffff;strokeColor=#000000;strokeWidth=1.5;spacingTop=6;" vertex="1" parent="1">
          <mxGeometry x="800" y="130" width="390" height="470" as="geometry"/>
        </mxCell>
        <mxCell id="b1" value="Cadence Genus 23.17 Synthesis (SS 1.62V 125C)&#xa;12,185 leaf insts | Area: 465,510.8 um^2 | 0 Viol" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#f5f5f5;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="835" y="190" width="320" height="60" as="geometry"/>
        </mxCell>
        <mxCell id="b2" value="Cadence Innovus 23.37 Post-Route&#xa;Die: 1100 x 850 um (0.935 mm^2), Density: 60.35%&#xa;18,259 insts (564,102.2 um^2) | WNS +0.050 ns&#xa;0 DRC | 0 Connectivity | 0 Antenna" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="835" y="275" width="320" height="90" as="geometry"/>
        </mxCell>
        <mxCell id="b3" value="Tempus STA + Innovus VCD Power&#xa;Nominal: Setup +0.028 ns, Hold +0.128 ns, 0 SI&#xa;SRAM +10% Derate: -0.023 ns (5 FEP)&#xa;VCD Power (1.62V, 100% ann.): 26.16 mW" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fillColor=#ffffff;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="835" y="385" width="320" height="90" as="geometry"/>
        </mxCell>
        <mxCell id="b4" value="Xcelium Post-Route GLS (SDF max &amp; min)&#xa;8/8 Runs PASS (bubble, ai, rv32im, system) | SDFNET=0" style="rounded=0;whiteSpace=wrap;html=1;fontSize=11;fontStyle=1;fillColor=#f5f5f5;strokeColor=#000000;" vertex="1" parent="1">
          <mxGeometry x="835" y="495" width="320" height="55" as="geometry"/>
        </mxCell>

        <!-- Arrows -->
        <mxCell id="m1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="src" target="verif_box"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="m2" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="src" target="trA_box"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="m3" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="src" target="trB_box"><mxGeometry relative="1" as="geometry"/></mxCell>

        <mxCell id="a12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="a1" target="a2"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="a23" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="a2" target="a3"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="a34" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="a3" target="a4"><mxGeometry relative="1" as="geometry"/></mxCell>

        <mxCell id="b12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="b1" target="b2"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="b23" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="b2" target="b3"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="b34" style="edgeStyle=orthogonalEdgeStyle;rounded=0;strokeColor=#000000;endArrow=classic;" edge="1" parent="1" source="b3" target="b4"><mxGeometry relative="1" as="geometry"/></mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>"""
    with open(path, "w", encoding="utf-8") as f:
        f.write(xml)


def write_wavedrom_timing(json_path, svg_path, png_path):
    wave = {
        "signal": [
            {"name": "i_clk",            "wave": "p............."},
            {"name": "i_rst_n",          "wave": "01............"},
            {"name": "w_rst_n_sync",     "wave": "0..1.........."},
            ["SRAM & Pipeline",
             {"name": "o_imem_cen",      "wave": "1..0.........."},
             {"name": "dout1 (negedge)", "wave": "x..====..x=...", "data": ["I0", "LW", "ADD", "I3", "ISR"], "phase": 0.5},
             {"name": "IF/ID instr",     "wave": "x...====.x=...", "data": ["I0", "LW", "ADD", "I3", "ISR"]},
             {"name": "ID/EX instr",     "wave": "x....===.=x.=.", "data": ["I0", "LW", "ADD", "I3", "ISR"]},
             {"name": "EX/MEM instr",    "wave": "x.....====x...", "data": ["I0", "LW", "NOP", "ADD"]},
             {"name": "o_stall_load_use","wave": "0......10....."},
            ],
            ["Safe Trap Commit",
             {"name": "i_ext_irq_sync",  "wave": "0........10..."},
             {"name": "o_trap_taken",    "wave": "0........10..."},
             {"name": "o_wb_en (IRQ)",   "wave": "1............."},
             {"name": "o_csr_pc_sel",    "wave": "0........10..."},
             {"name": "mepc (PC+4)",     "wave": "x.........=...", "data": ["PC_next"]},
            ],
        ],
        "head": {"text": "u_sync_rst_n, SRAM Half-Cycle Fetch, Load-Use Stall & Async IRQ Commit", "tick": 0},
        "config": {"hscale": 1}
    }
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(wave, f, indent=2)

    svg_obj = wavedrom.render(json.dumps(wave))
    svg_obj.saveas(svg_path)
    cairosvg.svg2png(url=svg_path, write_to=png_path, scale=2.0, background_color="white")


def main():
    d1 = os.path.join(FIG_DIR, "fig1_top_architecture.drawio")
    p1 = os.path.join(FIG_DIR, "fig1_top_architecture.png")
    d2 = os.path.join(FIG_DIR, "fig2_dual_backend_flow.drawio")
    p2 = os.path.join(FIG_DIR, "fig2_dual_backend_flow.png")
    wj = os.path.join(FIG_DIR, "fig3_pipeline_trap_waveform.json")
    ws = os.path.join(FIG_DIR, "fig3_pipeline_trap_waveform.svg")
    wp = os.path.join(FIG_DIR, "fig3_pipeline_trap_waveform.png")

    write_drawio_top_arch(d1)
    write_drawio_dual_flow(d2)
    write_wavedrom_timing(wj, ws, wp)

    for src, out in [(d1, p1), (d2, p2)]:
        subprocess.run(
            ["drawio", "-x", "-f", "png", "--scale", "2", "-o", out, src],
            check=True,
        )
    print("Generated all figures successfully.")


if __name__ == "__main__":
    main()
