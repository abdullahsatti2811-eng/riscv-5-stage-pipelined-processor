# =====================================================================
# program.asm - RISC-V test program for the 5-stage pipeline project
# Run this same program in RARS or Ripes and compare final register /
# memory values against the Verilog simulation (see expected_results.md)
#
# Exercises:
#   - immediate loads                      (ADDI)
#   - back-to-back RAW hazards             (forwarding from EX/MEM & MEM/WB)
#   - all R-type ops                       (ADD, SUB, AND, OR, XOR)
#   - memory store/load                    (SW, LW)
#   - load-use hazard                      (1-cycle stall + forward)
#   - taken branches                       (BEQ, BNE -> flush)
# =====================================================================

        addi x1, x0, 5          # addr 0  : x1 = 5
        addi x2, x0, 10         # addr 4  : x2 = 10
        add  x3, x1, x2         # addr 8  : x3 = 15   (forward x2 from EX/MEM)
        sub  x4, x2, x1         # addr 12 : x4 = 5    (forward x1 from MEM/WB)
        and  x5, x1, x2         # addr 16 : x5 = 0
        or   x6, x1, x2         # addr 20 : x6 = 15
        xor  x7, x1, x2         # addr 24 : x7 = 15
        sw   x3, 0(x0)          # addr 28 : mem[0] = 15
        lw   x8, 0(x0)          # addr 32 : x8 = 15
        add  x9, x8, x1         # addr 36 : x9 = 20   (load-use hazard: 1 stall,
                                 #                      then forward from MEM/WB)
        beq  x1, x1, LABEL1     # addr 40 : taken -> flush addr 44
        addi x10, x0, 99        # addr 44 : FLUSHED (never executed)
LABEL1:
        addi x10, x0, 50        # addr 48 : x10 = 50
        bne  x1, x2, LABEL2     # addr 52 : taken (x1 != x2) -> flush addr 56
        addi x11, x0, 77        # addr 56 : FLUSHED (never executed)
LABEL2:
        addi x11, x0, 123       # addr 60 : x11 = 123
        addi x12, x0, 1         # addr 64 : padding / drain pipeline
        addi x12, x0, 1         # addr 68 : padding
        addi x12, x0, 1         # addr 72 : padding
