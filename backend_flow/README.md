# RISC-V 32-bit Core Backend ASIC Implementation Flow

Implementation of **`riscv_core_top`** with integrated **2KB Dual-Port (1RW1R) SRAM Macro** on **SkyWater 130nm** using **Cadence Genus** (Logic Synthesis) and **Cadence Innovus** (Physical Design).

---

## Directory Overview
```text
backend_flow/
├── README.md                      # Flow summary and quickstart
├── project_analysis.md            # Complete project & architecture audit
├── missing_requirements.md        # Risk classification (BLOCKING/WARNING/OPTIONAL)
├── flow_consistency_check.md      # Cross-tool Genus-Innovus consistency matrix
├── run_guide.md                   # Comprehensive step-by-step execution guide
│
├── common/
│   ├── project_config.tcl         # Central design variables, paths, and cell lists
│   └── environment_config.tcl     # Multi-CPU usage, process node, effort controls
│
├── constraints/
│   ├── functional.sdc             # 100 MHz clock & I/O timing constraints
│   └── synth_overconstrain.sdc    # +1.20 ns synthesis setup margin (restored before signoff)
│
├── genus/                         # Cadence Genus Synthesis Workspace
│   ├── run_genus.tcl              # Master synthesis Tcl script
│   ├── run_synthesis.sh           # Batch shell wrapper
│   └── scripts/
│       ├── sky130_sram_blackbox.v # Blackbox stub for macro elaboration
│       ├── 01_read_libs.tcl       # Read target and link libraries
│       ├── 02_read_hdl.tcl        # Read RTL in dependency order
│       ├── 03_elaborate.tcl       # Elaborate top module and check unresolved
│       ├── 04_constraints.tcl     # Read and validate SDC
│       ├── 05_synthesis.tcl       # 3-Stage logic synthesis (generic/map/opt)
│       └── 06_write_outputs.tcl   # Generate reports and export netlist/SDC
│
├── innovus/                       # Cadence Innovus Physical Design Workspace
│   ├── mmmc.tcl                   # Multi-Mode Multi-Corner setup/hold configuration
│   ├── run_innovus.tcl            # Master P&R Tcl script
│   ├── run_physical_design.sh     # Batch shell wrapper
│   └── scripts/
│       ├── 00_init_design.tcl     # Load ordered LEFs, netlist, PG nets, MMMC
│       ├── 01_floorplan.tcl       # Die/core sizing, macro placement, pin assignment
│       ├── 02_power_plan.tcl      # Global net connect, rings, stripes, special route
│       ├── 03_placement.tcl       # Standard cell placement and placeOpt checkpoint
│       ├── 04_cts.tcl             # CCOpt clock tree synthesis and postCTS checkpoint
│       ├── 05_routing.tcl         # NanoRoute detail routing (Timing/SI driven)
│       ├── 06_extraction_timing.tcl # QRC extraction, SPEF export, OCV signoff timing
│       ├── 07_fillers_drc.tcl     # Decap/filler insertion, DRC, connectivity, antenna
│       └── 08_final_reports.tcl   # Signoff reports, DEF, netlist, postRoute checkpoint
│
├── outputs/                       # Exported deliverables
│   ├── genus/                     # riscv_core_top_netlist.v, riscv_core_top_sdc.sdc
│   └── innovus/                   # DEF, SPEF, post-route netlist, database checkpoints
│
├── reports/                       # Synthesis and P&R QoR reports
│   ├── genus/                     # timing, area, power, qor
│   └── innovus/                   # postroute timing, area, power, qor, DRC
│
└── logs/                          # Timestamped tool execution logs
    ├── genus/
    └── innovus/
```

---

## Quickstart
1. **Synthesis (Genus):**
   ```bash
   cd backend_flow/genus
   bash run_synthesis.sh
   ```
2. **Physical Design (Innovus):**
   ```bash
   cd backend_flow/innovus
   bash run_physical_design.sh
   ```

3. **Full End-to-End Flow (từ root dự án):**
   ```bash
   bash run_full_flow.sh
   ```

For detailed stage-by-stage instructions and pass/fail conditions, refer to [run_guide.md](run_guide.md).
