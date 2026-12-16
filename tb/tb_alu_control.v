`timescale 1ns/1ps
//=====================================================
// tb_alu_control.v : Testbench for the ALU Control decoder
// alu_ctrl codes: AND=0000 OR=0001 ADD=0010 XOR=0100 SUB=0110
//=====================================================
module tb_alu_control;
    reg [1:0] alu_op;
    reg [2:0] funct3;
    reg funct7b5;
    wire [3:0] alu_ctrl;
    integer errors = 0;

    alu_control dut (.alu_op(alu_op), .funct3(funct3), .funct7b5(funct7b5), .alu_ctrl(alu_ctrl));

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*44:1] name;
        begin
            if (actual === expected) $display("PASS: %0s", name);
            else begin
                $display("FAIL: %0s  (expected=%b actual=%b)", name, expected[3:0], actual[3:0]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        funct3 = 0; funct7b5 = 0;
        alu_op = 2'b00; #1; check(alu_ctrl, 4'b0010, "LW/SW address calc -> ADD");
        alu_op = 2'b01; #1; check(alu_ctrl, 4'b0110, "Branch compare     -> SUB");

        alu_op = 2'b10;
        funct3 = 3'b000; funct7b5 = 0; #1; check(alu_ctrl, 4'b0010, "R-type ADD");
        funct3 = 3'b000; funct7b5 = 1; #1; check(alu_ctrl, 4'b0110, "R-type SUB");
        funct3 = 3'b111; funct7b5 = 0; #1; check(alu_ctrl, 4'b0000, "R-type AND");
        funct3 = 3'b110; funct7b5 = 0; #1; check(alu_ctrl, 4'b0001, "R-type OR");
        funct3 = 3'b100; funct7b5 = 0; #1; check(alu_ctrl, 4'b0100, "R-type XOR");

        alu_op = 2'b11; funct7b5 = 0;
        funct3 = 3'b000; #1; check(alu_ctrl, 4'b0010, "I-type ADDI");
        funct3 = 3'b111; #1; check(alu_ctrl, 4'b0000, "I-type ANDI");
        funct3 = 3'b110; #1; check(alu_ctrl, 4'b0001, "I-type ORI");

        if (errors == 0) $display("*** tb_alu_control: ALL TESTS PASSED ***");
        else $display("*** tb_alu_control: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
