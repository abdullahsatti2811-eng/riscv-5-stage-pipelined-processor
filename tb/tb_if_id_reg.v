`timescale 1ns/1ps
//=====================================================
// tb_if_id_reg.v : Testbench for IF/ID pipeline register
// Tests: reset (NOP), normal latch, stall, flush,
//        flush priority over write enable
//=====================================================
module tb_if_id_reg;
    reg clk = 0;
    reg rst, write_en, flush;
    reg [31:0] pc_in, pc_plus4_in, instr_in;
    wire [31:0] pc_out, pc_plus4_out, instr_out;
    integer errors = 0;

    if_id_reg dut (.clk(clk), .rst(rst), .write_en(write_en), .flush(flush),
                   .pc_in(pc_in), .pc_plus4_in(pc_plus4_in), .instr_in(instr_in),
                   .pc_out(pc_out), .pc_plus4_out(pc_plus4_out), .instr_out(instr_out));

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
        rst = 1; write_en = 1; flush = 0;
        pc_in = 0; pc_plus4_in = 0; instr_in = 0;
        #12; rst = 0;
        check(instr_out, 32'h00000013, "reset -> instruction is NOP");

        pc_in = 32'd40; pc_plus4_in = 32'd44; instr_in = 32'h00108463;
        @(posedge clk); #1;
        check(pc_out,       32'd40,       "normal: pc latched");
        check(pc_plus4_out, 32'd44,       "normal: pc+4 latched");
        check(instr_out,    32'h00108463, "normal: instruction latched");

        write_en = 0; instr_in = 32'hDEADBEEF; pc_in = 32'd99;
        @(posedge clk); #1;
        check(instr_out, 32'h00108463, "stall: instruction held");
        check(pc_out,    32'd40,       "stall: pc held");

        write_en = 1; flush = 1;
        @(posedge clk); #1;
        check(instr_out, 32'h00000013, "flush: instruction becomes NOP");
        check(pc_out,    32'd0,        "flush: pc cleared");

        flush = 0; write_en = 1; instr_in = 32'h00500093;
        @(posedge clk); #1;
        check(instr_out, 32'h00500093, "after flush: normal latch again");

        write_en = 0; flush = 1;
        @(posedge clk); #1;
        check(instr_out, 32'h00000013, "flush wins over stall");

        if (errors == 0) $display("*** tb_if_id_reg: ALL TESTS PASSED ***");
        else $display("*** tb_if_id_reg: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
