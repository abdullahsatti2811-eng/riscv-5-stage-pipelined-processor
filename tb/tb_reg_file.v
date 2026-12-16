`timescale 1ns/1ps
//=====================================================
// tb_reg_file.v : Testbench for the Register File
// Tests: x0 = 0, write/read, write to x0 ignored,
//        two read ports, same-cycle write-through, reset
//=====================================================
module tb_reg_file;
    reg clk = 0;
    reg rst, reg_write;
    reg [4:0] rs1, rs2, rd;
    reg [31:0] write_data;
    wire [31:0] rd1, rd2;
    integer errors = 0;

    reg_file dut (.clk(clk), .rst(rst), .reg_write(reg_write),
                  .rs1(rs1), .rs2(rs2), .rd(rd), .write_data(write_data),
                  .rd1(rd1), .rd2(rd2));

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
        rst = 1; reg_write = 0; rs1 = 0; rs2 = 0; rd = 0; write_data = 0;
        #12; rst = 0;

        rs1 = 5'd0; rs2 = 5'd0; #1;
        check(rd1, 32'd0, "x0 reads as 0 (port 1)");
        check(rd2, 32'd0, "x0 reads as 0 (port 2)");

        // write x5 = 0x55 ; read same register in same cycle (write-through)
        reg_write = 1; rd = 5'd5; write_data = 32'h55; rs1 = 5'd5; #1;
        check(rd1, 32'h55, "write-through: same-cycle read sees new data");
        @(posedge clk); #1;
        reg_write = 0; rs1 = 5'd5; #1;
        check(rd1, 32'h55, "x5 holds 0x55 after write");

        // write to x0 must be ignored
        reg_write = 1; rd = 5'd0; write_data = 32'hFF;
        @(posedge clk); #1;
        reg_write = 0; rs1 = 5'd0; #1;
        check(rd1, 32'd0, "write to x0 is ignored");

        // write x7 and read two registers at once
        reg_write = 1; rd = 5'd7; write_data = 32'h77;
        @(posedge clk); #1;
        reg_write = 0; rs1 = 5'd5; rs2 = 5'd7; #1;
        check(rd1, 32'h55, "two ports: rs1 = x5");
        check(rd2, 32'h77, "two ports: rs2 = x7");

        // reg_write = 0 must not write
        reg_write = 0; rd = 5'd9; write_data = 32'hAA;
        @(posedge clk); #1;
        rs1 = 5'd9; #1;
        check(rd1, 32'd0, "reg_write=0 does not write");

        // asynchronous reset clears everything
        rst = 1; #1; rst = 0;
        rs1 = 5'd5; rs2 = 5'd7; #1;
        check(rd1, 32'd0, "reset clears x5");
        check(rd2, 32'd0, "reset clears x7");

        if (errors == 0) $display("*** tb_reg_file: ALL TESTS PASSED ***");
        else $display("*** tb_reg_file: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
