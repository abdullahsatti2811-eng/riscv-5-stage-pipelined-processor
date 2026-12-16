`timescale 1ns/1ps
//=====================================================
// tb_instr_mem.v : Testbench for instr_mem
// Needs instr_mem.mem in the simulation directory.
// Tests: word-aligned reads of the loaded test program
//=====================================================
module tb_instr_mem;
    reg  [31:0] addr;
    wire [31:0] instr;
    integer errors = 0;

    instr_mem dut (.addr(addr), .instr(instr));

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
        addr = 32'd0;  #1; check(instr, 32'h00500093, "addr 0  : addi x1,x0,5");
        addr = 32'd4;  #1; check(instr, 32'h00A00113, "addr 4  : addi x2,x0,10");
        addr = 32'd8;  #1; check(instr, 32'h002081B3, "addr 8  : add x3,x1,x2");
        addr = 32'd12; #1; check(instr, 32'h40110233, "addr 12 : sub x4,x2,x1");
        addr = 32'd28; #1; check(instr, 32'h00302023, "addr 28 : sw x3,0(x0)");
        addr = 32'd32; #1; check(instr, 32'h00002403, "addr 32 : lw x8,0(x0)");
        addr = 32'd40; #1; check(instr, 32'h00108463, "addr 40 : beq x1,x1,8");
        addr = 32'd52; #1; check(instr, 32'h00209463, "addr 52 : bne x1,x2,8");
        addr = 32'd72; #1; check(instr, 32'h00100613, "addr 72 : addi x12,x0,1");
        addr = 32'd9;  #1; check(instr, 32'h002081B3, "addr 9 reads same word as addr 8");

        if (errors == 0) $display("*** tb_instr_mem: ALL TESTS PASSED ***");
        else $display("*** tb_instr_mem: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
