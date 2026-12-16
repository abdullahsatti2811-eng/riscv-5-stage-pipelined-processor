
# BEQ and BNE: taken and not-taken tests

addi x1, x0, 10
addi x2, x0, 20

# BEQ not taken
beq x1, x2, FAIL1
addi x3, x0, 1

# BNE not taken
bne x1, x1, FAIL2
addi x4, x0, 2

# BEQ taken
beq x1, x1, PASS1
addi x5, x0, 99

PASS1:
addi x5, x0, 3

# BNE taken
bne x1, x2, PASS2
addi x6, x0, 99

PASS2:
addi x6, x0, 4

beq x0, x0, END

FAIL1:
addi x10, x0, 11
beq x0, x0, END

FAIL2:
addi x10, x0, 22

END:
addi x11, x0, 1
