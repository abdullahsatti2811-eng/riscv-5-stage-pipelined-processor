
# ALU: ADD, SUB, AND, OR, XOR

addi x1, x0, 12
addi x2, x0, 5

add  x3, x1, x2       # 17
sub  x4, x1, x2       # 7
and  x5, x1, x2       # 4
or   x6, x1, x2       # 13
xor  x7, x1, x2       # 9

# Zero flag test
sub  x8, x1, x1       # 0

addi x9, x0, 1
