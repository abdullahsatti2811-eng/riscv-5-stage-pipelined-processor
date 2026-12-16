`timescale 1ns/1ps
//=====================================================
// tb_id_ex_reg.v : Testbench for the ID/EX pipeline register
// Tests: reset, normal pass-through, flush (bubble)
//=====================================================
module tb_id_ex_reg;
    reg clk = 0;
    reg rst, flush;
    reg reg_write_in, mem_read_in, mem_write_in, mem_to_reg_in, alu_src_in, branch_in;
    reg [1:0] alu_op_in;
    reg [31:0] pc_in, rd1_in, rd2_in, imm_in;
    reg [4:0] rs1_in, rs2_in, rd_in;
    reg [2:0] funct3_in;
    reg funct7b5_in;

    wire reg_write_out, mem_read_out, mem_write_out, mem_to_reg_out, alu_src_out, branch_out;
    wire [1:0] alu_op_out;
    wire [31:0] pc_out, rd1_out, rd2_out, imm_out;
    wire [4:0] rs1_out, rs2_out, rd_out;
    wire [2:0] funct3_out;
    wire funct7b5_out;
    integer errors = 0;

    id_ex_reg dut (
        .clk(clk), .rst(rst), .flush(flush),
        .reg_write_in(reg_write_in), .mem_read_in(mem_read_in), .mem_write_in(mem_write_in),
        .mem_to_reg_in(mem_to_reg_in), .alu_src_in(alu_src_in), .branch_in(branch_in),
        .alu_op_in(alu_op_in),
        .pc_in(pc_in), .rd1_in(rd1_in), .rd2_in(rd2_in), .imm_in(imm_in),
        .rs1_in(rs1_in), .rs2_in(rs2_in), .rd_in(rd_in),
        .funct3_in(funct3_in), .funct7b5_in(funct7b5_in),
        .reg_write_out(reg_write_out), .mem_read_out(mem_read_out), .mem_write_out(mem_write_out),
        .mem_to_reg_out(mem_to_reg_out), .alu_src_out(alu_src_out), .branch_out(branch_out),
        .alu_op_out(alu_op_out),
        .pc_out(pc_out), .rd1_out(rd1_out), .rd2_out(rd2_out), .imm_out(imm_out),
        .rs1_out(rs1_out), .rs2_out(rs2_out), .rd_out(rd_out),
        .funct3_out(funct3_out), .funct7b5_out(funct7b5_out));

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
        rst = 1; flush = 0;
        reg_write_in = 1; mem_read_in = 1; mem_write_in = 0; mem_to_reg_in = 1;
        alu_src_in = 1; branch_in = 0; alu_op_in = 2'b11;
        pc_in = 32'd40; rd1_in = 32'h11; rd2_in = 32'h22; imm_in = 32'h33;
        rs1_in = 5'd1; rs2_in = 5'd2; rd_in = 5'd3; funct3_in = 3'b110; funct7b5_in = 1;
        #12; rst = 0;
        check(reg_write_out, 0, "reset: control signals cleared");

        @(posedge clk); #1;
        check(reg_write_out,  1,       "pass: reg_write");
        check(mem_read_out,   1,       "pass: mem_read");
        check(mem_to_reg_out, 1,       "pass: mem_to_reg");
        check(alu_src_out,    1,       "pass: alu_src");
        check(alu_op_out,     2'b11,   "pass: alu_op");
        check(pc_out,         32'd40,  "pass: pc");
        check(rd1_out,        32'h11,  "pass: rd1 data");
        check(rd2_out,        32'h22,  "pass: rd2 data");
        check(imm_out,        32'h33,  "pass: immediate");
        check(rs1_out,        5'd1,    "pass: rs1 number");
        check(rs2_out,        5'd2,    "pass: rs2 number");
        check(rd_out,         5'd3,    "pass: rd number");
        check(funct3_out,     3'b110,  "pass: funct3");
        check(funct7b5_out,   1,       "pass: funct7[5]");

        flush = 1;
        @(posedge clk); #1;
        check(reg_write_out, 0, "flush: reg_write = 0 (bubble)");
        check(mem_read_out,  0, "flush: mem_read  = 0 (bubble)");
        check(mem_write_out, 0, "flush: mem_write = 0 (bubble)");
        check(branch_out,    0, "flush: branch    = 0 (bubble)");
        check(rd_out,        0, "flush: rd        = 0");

        flush = 0;
        @(posedge clk); #1;
        check(reg_write_out, 1, "after flush: normal pass-through resumes");

        if (errors == 0) $display("*** tb_id_ex_reg: ALL TESTS PASSED ***");
        else $display("*** tb_id_ex_reg: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
