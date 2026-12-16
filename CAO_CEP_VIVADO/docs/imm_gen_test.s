
# I-type, S-type and B-type immediate tests

addi x1, x0, 20
addi x2, x1, -5       # Negative immediate: 15

andi x3, x1, 7        # 4
ori  x4, x1, 3        # 23

sw x2, 12(x0)         # S-type immediate = 12
lw x5, 12(x0)         # I-type immediate = 12

beq x1, x1, TARGET    # B-type immediate
addi x6, x0, 99       # Must be flushed

TARGET:
addi x6, x0, 50
