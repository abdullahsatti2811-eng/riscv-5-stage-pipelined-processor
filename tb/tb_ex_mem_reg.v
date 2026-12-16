`timescale 1ns/1ps
//=====================================================
// tb_ex_mem_reg.v : Testbench for the EX/MEM pipeline register
// Tests: reset, pass-through of control + data
//=====================================================
module tb_ex_mem_reg;
    reg clk = 0;
    reg rst;
    reg reg_write_in, mem_read_in, mem_write_in, mem_to_reg_in;
    reg [31:0] alu_result_in, write_data_in;
    reg [4:0] rd_in;
    wire reg_write_out, mem_read_out, mem_write_out, mem_to_reg_out;
    wire [31:0] alu_result_out, write_data_out;
    wire [4:0] rd_out;
    integer errors = 0;

    ex_mem_reg dut (.clk(clk), .rst(rst),
        .reg_write_in(reg_write_in), .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in), .mem_to_reg_in(mem_to_reg_in),
        .alu_result_in(alu_result_in), .write_data_in(write_data_in), .rd_in(rd_in),
        .reg_write_out(reg_write_out), .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out), .mem_to_reg_out(mem_to_reg_out),
        .alu_result_out(alu_result_out), .write_data_out(write_data_out), .rd_out(rd_out));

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
        rst = 1;
        reg_write_in = 1; mem_read_in = 1; mem_write_in = 0; mem_to_reg_in = 1;
        alu_result_in = 32'hABCD; write_data_in = 32'h1234; rd_in = 5'd9;
        #12; rst = 0;
        check(reg_write_out, 0, "reset: control cleared");
        check(alu_result_out, 0, "reset: ALU result cleared");

        @(posedge clk); #1;
        check(reg_write_out,  1,       "pass: reg_write");
        check(mem_read_out,   1,       "pass: mem_read");
        check(mem_write_out,  0,       "pass: mem_write");
        check(mem_to_reg_out, 1,       "pass: mem_to_reg");
        check(alu_result_out, 32'hABCD,"pass: ALU result");
        check(write_data_out, 32'h1234,"pass: store data");
        check(rd_out,         5'd9,    "pass: rd number");

        mem_read_in = 0; mem_write_in = 1; alu_result_in = 32'h20;
        @(posedge clk); #1;
        check(mem_write_out,  1,       "next cycle: mem_write updates");
        check(alu_result_out, 32'h20,  "next cycle: ALU result updates");

        if (errors == 0) $display("*** tb_ex_mem_reg: ALL TESTS PASSED ***");
        else $display("*** tb_ex_mem_reg: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
