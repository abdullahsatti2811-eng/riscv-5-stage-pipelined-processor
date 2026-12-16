
# Test all supported ALU control selections

addi x1, x0, 15
addi x2, x0, 3

add  x3, x1, x2       # ADD
sub  x4, x1, x2       # SUB
and  x5, x1, x2       # AND
or   x6, x1, x2       # OR
xor  x7, x1, x2       # XOR

addi x8, x1, 4        # ADDI
andi x9, x1, 7        # ANDI
ori  x10, x2, 8       # ORI
