#!/bin/bash
# Optional helper (Linux/Mac with Icarus Verilog). In Vivado you do not need this.
# Run from inside the tb/ folder:  bash run_all.sh
SRC=../src
mods="pc_reg instr_mem if_id_reg reg_file imm_gen control_unit id_ex_reg alu_control alu forwarding_unit hazard_detection_unit ex_mem_reg data_mem mem_wb_reg"
for m in $mods; do
  iverilog -g2001 -o /tmp/$m.out $SRC/$m.v tb_$m.v && vvp /tmp/$m.out | grep -E "FAIL|\*\*\*"
done
iverilog -g2001 -o /tmp/top.out $SRC/*.v tb_riscv_pipeline.v && vvp /tmp/top.out | grep -E "FAIL|\*\*\*|CPI|Last|stalls|flushes|Instructions"
