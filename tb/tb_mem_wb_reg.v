`timescale 1ns/1ps
//=====================================================
// tb_mem_wb_reg.v : Testbench for the MEM/WB pipeline register
//=====================================================
module tb_mem_wb_reg;
    reg clk = 0;
    reg rst, reg_write_in, mem_to_reg_in;
    reg [31:0] alu_result_in, mem_data_in;
    reg [4:0] rd_in;
    wire reg_write_out, mem_to_reg_out;
    wire [31:0] alu_result_out, mem_data_out;
    wire [4:0] rd_out;
    integer errors = 0;

    mem_wb_reg dut (.clk(clk), .rst(rst),
        .reg_write_in(reg_write_in), .mem_to_reg_in(mem_to_reg_in),
        .alu_result_in(alu_result_in), .mem_data_in(mem_data_in), .rd_in(rd_in),
        .reg_write_out(reg_write_out), .mem_to_reg_out(mem_to_reg_out),
        .alu_result_out(alu_result_out), .mem_data_out(mem_data_out), .rd_out(rd_out));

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
        rst = 1; reg_write_in = 1; mem_to_reg_in = 1;
        alu_result_in = 32'h50; mem_data_in = 32'h0F; rd_in = 5'd8;
        #12; rst = 0;
        check(reg_write_out, 0, "reset: reg_write cleared");

        @(posedge clk); #1;
        check(reg_write_out,  1,       "pass: reg_write");
        check(mem_to_reg_out, 1,       "pass: mem_to_reg");
        check(alu_result_out, 32'h50,  "pass: ALU result");
        check(mem_data_out,   32'h0F,  "pass: memory data");
        check(rd_out,         5'd8,    "pass: rd number");

        reg_write_in = 0; mem_to_reg_in = 0; rd_in = 5'd2;
        @(posedge clk); #1;
        check(reg_write_out, 0,    "next cycle: reg_write updates");
        check(rd_out,        5'd2, "next cycle: rd updates");

        if (errors == 0) $display("*** tb_mem_wb_reg: ALL TESTS PASSED ***");
        else $display("*** tb_mem_wb_reg: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
