
# Main Control Unit: all supported instruction classes

addi x1, x0, 10
addi x2, x0, 5

# R-type
add x3, x1, x2

# I-type
addi x4, x1, 5
andi x5, x1, 7
ori x6, x2, 8

# Store and Load
sw x3, 0(x0)
lw x7, 0(x0)

# Branch
beq x1, x1, EQUAL
addi x8, x0, 99

EQUAL:
bne x1, x2, DIFFERENT
addi x9, x0, 99

DIFFERENT:
addi x10, x0, 1
