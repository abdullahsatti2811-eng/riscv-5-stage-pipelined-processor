`timescale 1ns/1ps
//=====================================================
// tb_control_unit.v : Testbench for the Main Control Unit
// Control bus order:
//  {reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch, alu_op[1:0]}
//=====================================================
module tb_control_unit;
    reg  [6:0] opcode;
    wire reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch;
    wire [1:0] alu_op;
    wire [7:0] ctrl_bus = {reg_write, mem_read, mem_write, mem_to_reg,
                           alu_src, branch, alu_op};
    integer errors = 0;

    control_unit dut (.opcode(opcode), .reg_write(reg_write), .mem_read(mem_read),
                      .mem_write(mem_write), .mem_to_reg(mem_to_reg),
                      .alu_src(alu_src), .branch(branch), .alu_op(alu_op));

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*44:1] name;
        begin
            if (actual === expected) $display("PASS: %0s", name);
            else begin
                $display("FAIL: %0s  (expected=%b actual=%b)", name, expected[7:0], actual[7:0]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        opcode = 7'b0110011; #1; check(ctrl_bus, 8'b1000_0010, "R-type  (ADD/SUB/AND/OR/XOR)");
        opcode = 7'b0010011; #1; check(ctrl_bus, 8'b1000_1011, "I-type  (ADDI/ANDI/ORI)");
        opcode = 7'b0000011; #1; check(ctrl_bus, 8'b1101_1000, "Load    (LW)");
        opcode = 7'b0100011; #1; check(ctrl_bus, 8'b0010_1000, "Store   (SW)");
        opcode = 7'b1100011; #1; check(ctrl_bus, 8'b0000_0101, "Branch  (BEQ/BNE)");
        opcode = 7'b0000000; #1; check(ctrl_bus, 8'b0000_0000, "Unknown opcode -> all zero");

        if (errors == 0) $display("*** tb_control_unit: ALL TESTS PASSED ***");
        else $display("*** tb_control_unit: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
