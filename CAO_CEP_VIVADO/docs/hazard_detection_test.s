
# Load-use hazard and stall test

addi x1, x0, 50
addi x2, x0, 25

sw x1, 0(x0)
sw x2, 4(x0)

# Immediate load-use dependencies
lw x3, 0(x0)
add x4, x3, x2       # 75

lw x5, 4(x0)
sub x6, x5, x1       # -25

# Another load-use dependency
lw x7, 0(x0)
add x8, x7, x3       # 100
