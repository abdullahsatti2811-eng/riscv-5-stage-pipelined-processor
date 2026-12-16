# Expected Results — program.asm / instr_mem.mem

Run the same program in **RARS** or **Ripes** and confirm these match,
then compare against your Verilog testbench output.

## Final register values

| Register | Value | Notes |
|---|---|---|
| x1  | 5   | addi |
| x2  | 10  | addi |
| x3  | 15  | add, forwarded from EX/MEM |
| x4  | 5   | sub, forwarded from MEM/WB |
| x5  | 0   | and |
| x6  | 15  | or |
| x7  | 15  | xor |
| x8  | 15  | lw, from mem[0] |
| x9  | 20  | add, load-use hazard (1 stall + forward) |
| x10 | 50  | after taken BEQ (addi x10,x0,99 is flushed) |
| x11 | 123 | after taken BNE (addi x11,x0,77 is flushed) |
| x12 | 1   | padding instructions |

## Data memory

| Address | Value |
|---|---|
| mem[0] | 15 |

## Test cases this program covers (for your "test cases" deliverable)

| # | Instructions | What it verifies | Expected |
|---|---|---|---|
| 1 | ADDI x1,x0,5 / ADDI x2,x0,10 | basic immediate arithmetic | x1=5, x2=10 |
| 2 | ADD x3,x1,x2 | RAW hazard, forward from EX/MEM | x3=15, no stall |
| 3 | SUB x4,x2,x1 | RAW hazard, forward from MEM/WB | x4=5, no stall |
| 4 | AND/OR/XOR x5,x6,x7 | logical ops correctness | 0, 15, 15 |
| 5 | SW x3,0(x0) then LW x8,0(x0) | data memory write/read | mem[0]=15, x8=15 |
| 6 | ADD x9,x8,x1 right after LW | load-use hazard | 1-cycle stall, x9=20 |
| 7 | BEQ x1,x1,LABEL1 | taken branch | addr 44 flushed, x10=50 (not 99) |
| 8 | BNE x1,x2,LABEL2 | taken branch | addr 56 flushed, x11=123 (not 77) |

## Approximate total cycle count (for CPI / performance report)

- Instructions: **N = 19**
- Ideal pipelined cycles (no hazards): N + 4 = 23 (5-stage fill overhead)
- Load-use stall penalty: +1 cycle
- Branch penalty (2 taken branches × 2-cycle flush each, since branches
  resolve in the EX stage): +4 cycles
- **Total ≈ 23 + 1 + 4 = 28 clock cycles**
- **CPI (pipelined) ≈ 28 / 19 ≈ 1.47**
- **CPI (single-cycle) = 1** (by definition — but its clock period is
  much longer, since it must cover all 5 stages' delay in one cycle)

Read the exact cycle count off your own waveform (count clock edges from
reset release to the cycle x12's final WB happens) and use that number —
it should be at or very near 28. Use it to fill in the performance
report's CPI / stall / branch-penalty analysis, and discuss why the
pipelined CPI is above 1 but total execution time is still normally
lower than single-cycle because of the much shorter clock period.
