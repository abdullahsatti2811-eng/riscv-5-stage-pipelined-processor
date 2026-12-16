`timescale 1ns/1ps
//=====================================================
// tb_imm_gen.v : Testbench for the Immediate Generator
// Tests I-type, S-type, B-type (positive and negative)
//=====================================================
module tb_imm_gen;
    reg  [31:0] instr;
    wire [31:0] imm_out;
    integer errors = 0;

    imm_gen dut (.instr(instr), .imm_out(imm_out));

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
        instr = 32'h00500093; #1; check(imm_out, 32'd5,         "I: addi x1,x0,5   -> 5");
        instr = 32'hFFF00093; #1; check(imm_out, 32'hFFFFFFFF,  "I: addi x1,x0,-1  -> -1");
        instr = 32'h00402403; #1; check(imm_out, 32'd4,         "I: lw x8,4(x0)    -> 4");
        instr = 32'h00302023; #1; check(imm_out, 32'd0,         "S: sw x3,0(x0)    -> 0");
        instr = 32'h00302423; #1; check(imm_out, 32'd8,         "S: sw x3,8(x0)    -> 8");
        instr = 32'hFE302E23; #1; check(imm_out, 32'hFFFFFFFC,  "S: sw x3,-4(x0)   -> -4");
        instr = 32'h00108463; #1; check(imm_out, 32'd8,         "B: beq x1,x1,+8   -> 8");
        instr = 32'h00209463; #1; check(imm_out, 32'd8,         "B: bne x1,x2,+8   -> 8");
        instr = 32'hFE000CE3; #1; check(imm_out, 32'hFFFFFFF8,  "B: beq x0,x0,-8   -> -8");
        instr = 32'h002081B3; #1; check(imm_out, 32'd0,         "R: add (no immediate) -> 0");

        if (errors == 0) $display("*** tb_imm_gen: ALL TESTS PASSED ***");
        else $display("*** tb_imm_gen: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
