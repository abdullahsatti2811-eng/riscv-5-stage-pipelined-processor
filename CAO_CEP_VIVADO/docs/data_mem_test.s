
# Forwarding: EX/MEM and MEM/WB dependencies

addi x1, x0, 10
addi x2, x0, 20

# Consecutive dependencies
add x3, x1, x2       # 30
add x4, x3, x1       # 40
add x5, x4, x3       # 70

# Multiple dependencies on same register
addi x6, x0, 5
addi x6, x6, 10
addi x6, x6, 15      # 30

add x7, x6, x5       # 100

# Forwarding to second ALU input
add x8, x1, x2       # 30
sub x9, x7, x8       # 70
