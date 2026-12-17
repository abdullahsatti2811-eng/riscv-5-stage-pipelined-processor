# 5-Stage Pipelined RISC-V Processor (RV32I subset) — Verilog / Vivado

A 5-stage pipelined RISC-V processor (IF → ID → EX → MEM → WB) implemented in
Verilog HDL, built for the **Computer Architecture and Organization (CAO)
Lab Project / CEP**. The design supports a core RV32I subset, handles data
and control hazards, and includes a self-checking testbench for every
module plus a full-processor testbench with a CPI / performance report.

## Supported instructions

| Type | Instructions |
|---|---|
| Arithmetic / Logical (R-type) | `ADD`, `SUB`, `AND`, `OR`, `XOR` |
| Immediate (I-type) | `ADDI`, `ANDI`, `ORI` |
| Memory | `LW`, `SW` |
| Branch | `BEQ`, `BNE` |

## Architecture

![Datapath and control signals for all 5 pipeline stages](<output images/Screenshot 2026-12-16 232032.png>)

*IF → ID → EX → MEM → WB datapath. Black = normal datapath, red dashed = forwarding
paths into the ALU, orange = stall control from the Hazard Detection Unit, blue =
branch resolution and the PC/IF-ID flush path.*

## Hazard handling

- **RAW data hazards** → resolved by a Forwarding Unit (EX/MEM → EX and MEM/WB → EX)
- **Load-use hazard** → detected by the Hazard Detection Unit, resolved with a 1-cycle stall + bubble
- **Control hazards** (taken branches) → branch is resolved in EX; a taken branch flushes IF/ID and ID/EX (2-cycle penalty)

![Pipeline timing diagram showing every instruction's stage per clock cycle, including the load-use stall and the two branch flushes](<output images/Screenshot 2026-12-16 232129.png>)

*Pipeline timing diagram for `program.asm`: 19 instructions fetched, 1 load-use
stall (`ID*`), 2 taken-branch flushes (`X`), 17 instructions actually retired.*

## Repository structure

```
.
├── tb/                         # Design + per-module testbenches (the canonical source)
│   ├── src/                    # 15 Verilog design files (one module per file)
│   │   ├── pc_reg.v, instr_mem.v, if_id_reg.v, reg_file.v, imm_gen.v,
│   │   │   control_unit.v, id_ex_reg.v, alu_control.v, alu.v,
│   │   │   forwarding_unit.v, hazard_detection_unit.v, ex_mem_reg.v,
│   │   │   data_mem.v, mem_wb_reg.v, riscv_pipeline_top.v
│   ├── tb_<module>.v           # one self-checking testbench per module (14 files)
│   ├── tb_riscv_pipeline.v     # testbench for the complete processor (CPI report)
│   ├── instr_mem.mem           # machine code for program.asm, loaded via $readmemh
│   └── run_all.sh              # optional: run every testbench with Icarus Verilog
│
├── assembly/                   # Reference copies of the test programs + expected results
│   ├── program.asm / program.s # the main test program (same one Vivado + Ripes/RARS run)
│   ├── program2_ripes.asm      # extended coverage for Ripes/RARS: ANDI, ORI, not-taken
│   │                           # BEQ/BNE (uses lui for a data address since Ripes/RARS
│   │                           # reserve address 0 for code — not needed in the Verilog sim)
│   └── expected_results.md     # expected register/memory values + CPI/performance notes
│
├── CAO_CEP_VIVADO/              # The actual Vivado project (Vivado 2018.2, part xc7k70tfbv676-1)
│   ├── cep.xpr                 # open this in Vivado to load the project directly
│   ├── sim/                    # simulation set: tb_riscv_pipeline.v + instr_mem.mem
│   ├── cep.ip_user_files/mem_init_files/instr_mem.mem
│   ├── docs/                   # per-module .s reference programs used while testing in
│   │   │                       # Vivado/RARS (alu_test.s, branch_test.s, control_unit_test.s,
│   │   │                       # data_mem_test.s, forwarding_test.s, hazard_detection_test.s,
│   │   │                       # imm_gen_test.s, reg_file_test.s), plus program.asm/.s,
│   │   │                       # program2_ripes.asm and expected_results.md
│   └── *.wcfg                  # saved waveform view configurations for the simulator
│
├── output images/               # Waveform / console screenshots from Vivado simulation runs
│
└── docs/                       # Project assignment PDF + the submitted CEP report PDF
    ├── Computer-Architecture-and-Organization-Lab-Project-Assignment-*.pdf
    └── RISCV_Pipeline_CEP_Report.pdf
```

## Running it in Vivado

1. Open **`CAO_CEP_VIVADO/cep.xpr`** directly in Vivado 2018.2 (or newer) — the
   project, design sources, simulation sources and `instr_mem.mem` are already set up.
2. In the Sources panel, under Simulation Sources, right-click the testbench you want
   (e.g. `tb_riscv_pipeline`, or any `tb_<module>`) → **Set as Top**.
3. **Run Simulation → Run Behavioral Simulation**. Results print as `PASS`/`FAIL` lines
   in the Tcl Console, ending with `*** tb_<module>: ALL TESTS PASSED ***`.
4. For `tb_instr_mem` or `tb_riscv_pipeline`, make sure `instr_mem.mem` sits in the
   active simulation's working folder (Vivado already does this for `sim_1`, since it's
   listed as a simulation source — if you add a new simulation set, copy it there too).
5. To test a different module, right-click its testbench → **Set as Top** again and re-run.

If you'd rather build the project from scratch instead of opening `cep.xpr`: create a
new project in a simple local folder (not OneDrive), add every file in `tb/src/` as
Design Sources, and every `tb_*.v` + `instr_mem.mem` in `tb/` as Simulation Sources.

## Quick sanity check without Vivado (optional)

With [Icarus Verilog](http://iverilog.icarus.com/) installed:

```bash
cd tb
bash run_all.sh
```

This compiles and runs every module testbench plus the full-processor testbench and
prints only the `PASS`/`FAIL`/summary lines.

## Cross-checking against a simulator (Ripes / RARS)

- Run **`assembly/program.asm`** in Ripes or RARS and compare the final register values
  and `mem[0]` against `assembly/expected_results.md` and the Verilog testbench output.
- Run **`assembly/program2_ripes.asm`** the same way to additionally cover `ANDI`,
  `ORI`, and a **not-taken** `BEQ`/`BNE` (the main program only exercises taken branches).

## Simulation results

`tb_riscv_pipeline.v` drives the processor with `program.asm`, waits for the pipeline
to drain, then checks every register and `mem[0]` against the expected values, and
finally prints a performance summary measured directly from the simulation (not
estimated):

![Vivado waveform of the full processor: cycles, stalls, flushes counters, PC, forwarding signals](<output images/Screenshot 2026-12-12 103427.png>)

![Tcl console: every register and mem[0] reported PASS](<output images/Screenshot 2026-12-12 105026.png>)

![Tcl console: measured performance - 17 instructions retired, 1 load-use stall, 2 taken-branch flushes, 26 cycles, CPI = 26/17](<output images/Screenshot 2026-12-12 105115.png>)

More screenshots (per-module testbench runs, etc.) are in `output images/`. The full
write-up, including the single-cycle comparison and performance discussion, is in
`docs/RISCV_Pipeline_CEP_Report.pdf`.

## Course context

Built for the CAO Lab Project assignment ("Design and Implementation of a 5-Stage
RISC-V Pipelined Microprocessor using Verilog HDL"), mapped to CLO1 (RISC-V
architecture / assembly) and CLO2 (datapath, control unit, pipeline hazard handling,
and performance evaluation in Verilog). The full assignment brief and the submitted
report are in `docs/`.
