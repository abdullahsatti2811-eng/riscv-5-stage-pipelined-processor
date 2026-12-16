# SAME program, for Ripes/RARS only. Address 0 is code there, so a valid
# data address is built in x18 with lui (lui/x18 are NOT used in the
# Verilog version - they are only needed because of the simulator's memory map).
        addi x1,  x0, 5
        addi x2,  x0, 10
        add  x3,  x1, x2
        sub  x4,  x2, x1
        and  x5,  x1, x2
        or   x6,  x1, x2
        xor  x7,  x1, x2
        andi x13, x2, 6
        ori  x14, x1, 8
        lui  x18, 0x10000
        sw   x3,  0(x18)
        lw   x8,  0(x18)
        add  x9,  x8, x1
        beq  x1,  x2, SKIP1
        addi x15, x0, 111
SKIP1:
        bne  x1,  x1, SKIP2
        addi x16, x0, 222
SKIP2:
        beq  x1,  x1, LABEL1
        addi x10, x0, 99
LABEL1:
        addi x10, x0, 50
        bne  x1,  x2, LABEL2
        addi x11, x0, 77
LABEL2:
        addi x11, x0, 123
        addi x12, x0, 1
        addi x12, x0, 1
        addi x12, x0, 1
