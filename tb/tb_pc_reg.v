`timescale 1ns/1ps
//=====================================================
// tb_pc_reg.v : Testbench for pc_reg (Program Counter)
// Tests: reset, normal load, stall (pc_write=0), resume,
//        asynchronous reset
//=====================================================
module tb_pc_reg;
    reg clk = 0;
    reg rst, pc_write;
    reg [31:0] pc_next;
    wire [31:0] pc_out;
    integer errors = 0;

    pc_reg dut (.clk(clk), .rst(rst), .pc_write(pc_write),
                .pc_next(pc_next), .pc_out(pc_out));

    always #5 clk = ~clk;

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
        rst = 1; pc_write = 1; pc_next = 32'd4;
        #12;
        check(pc_out, 32'd0, "reset sets PC = 0");
        rst = 0;

        @(posedge clk); #1;
        check(pc_out, 32'd4, "pc_write=1 loads pc_next (4)");

        pc_next = 32'd8;
        @(posedge clk); #1;
        check(pc_out, 32'd8, "PC advances to 8");

        pc_write = 0; pc_next = 32'd100;
        @(posedge clk); #1;
        check(pc_out, 32'd8, "stall: PC holds at 8");
        @(posedge clk); #1;
        check(pc_out, 32'd8, "stall: PC still holds at 8");

        pc_write = 1;
        @(posedge clk); #1;
        check(pc_out, 32'd100, "resume: PC loads 100");

        rst = 1; #1;
        check(pc_out, 32'd0, "asynchronous reset -> PC = 0");
        rst = 0;

        if (errors == 0) $display("*** tb_pc_reg: ALL TESTS PASSED ***");
        else $display("*** tb_pc_reg: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
