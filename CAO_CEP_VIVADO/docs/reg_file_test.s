
# Register file: write/read and x0 verification

addi x1, x0, 100
addi x2, x0, 200
addi x3, x0, 300
addi x4, x0, 400

add x5, x1, x2       # 300
add x6, x3, x4       # 700
add x7, x5, x6       # 1000

add x8, x0, x7       # 1000
addi x0, x0, 99      # x0 must remain zero
add x9, x0, x1       # 100
