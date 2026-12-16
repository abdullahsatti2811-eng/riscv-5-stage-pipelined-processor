`timescale 1ns/1ps
//=====================================================
// tb_alu.v : Testbench for the 32-bit ALU
// Tests: ADD, SUB, AND, OR, XOR, zero flag, wrap-around
//=====================================================
module tb_alu;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*44:1] name;
        begin
            if (actual === expected) $display("PASS: %0s", name);
            else begin
                $display("FAIL: %0s  (expected=%h actual=%h)", name, expected, actual);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        a = 32'd5; b = 32'd10;
        alu_ctrl = 4'b0010; #1; check(result, 32'd15, "ADD 5 + 10 = 15");  check(zero, 0, "zero=0 for 15");
        alu_ctrl = 4'b0110; #1; check(result, 32'hFFFFFFFB, "SUB 5 - 10 = -5");
        alu_ctrl = 4'b0000; #1; check(result, 32'd0,  "AND 5 & 10 = 0");   check(zero, 1, "zero=1 for 0");
        alu_ctrl = 4'b0001; #1; check(result, 32'd15, "OR  5 | 10 = 15");
        alu_ctrl = 4'b0100; #1; check(result, 32'd15, "XOR 5 ^ 10 = 15");

        a = 32'd10; b = 32'd5;
        alu_ctrl = 4'b0110; #1; check(result, 32'd5,  "SUB 10 - 5 = 5");

        a = 32'd7; b = 32'd7;
        alu_ctrl = 4'b0110; #1; check(result, 32'd0,  "SUB 7 - 7 = 0");    check(zero, 1, "zero=1 when equal (BEQ)");

        a = 32'hFFFFFFFF; b = 32'd1;
        alu_ctrl = 4'b0010; #1; check(result, 32'd0,  "ADD wrap-around -> 0");

        a = 32'hF0F0F0F0; b = 32'h0FF00FF0;
        alu_ctrl = 4'b0000; #1; check(result, 32'h00F000F0, "AND bit pattern");
        alu_ctrl = 4'b0001; #1; check(result, 32'hFFF0FFF0, "OR  bit pattern");
        alu_ctrl = 4'b0100; #1; check(result, 32'hFF00FF00, "XOR bit pattern");

        if (errors == 0) $display("*** tb_alu: ALL TESTS PASSED ***");
        else $display("*** tb_alu: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
