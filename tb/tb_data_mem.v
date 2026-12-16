`timescale 1ns/1ps
//=====================================================
// tb_data_mem.v : Testbench for the Data Memory (LW/SW)
// Tests: initial zero, SW write, LW read, mem_read gating,
//        mem_write gating, word addressing
//=====================================================
module tb_data_mem;
    reg clk = 0;
    reg mem_read, mem_write;
    reg [31:0] addr, write_data;
    wire [31:0] read_data;
    integer errors = 0;

    data_mem dut (.clk(clk), .mem_read(mem_read), .mem_write(mem_write),
                  .addr(addr), .write_data(write_data), .read_data(read_data));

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
        mem_read = 1; mem_write = 0; addr = 32'd0; write_data = 0; #1;
        check(read_data, 32'd0, "initial memory content is 0");

        // SW: write 0xDEADBEEF at byte address 8
        mem_read = 0; mem_write = 1; addr = 32'd8; write_data = 32'hDEADBEEF;
        @(posedge clk); #1;
        mem_write = 0;

        mem_read = 1; #1;
        check(read_data, 32'hDEADBEEF, "LW after SW returns stored data");

        mem_read = 0; #1;
        check(read_data, 32'd0, "mem_read=0 -> output 0");

        // mem_write = 0 must not overwrite
        mem_write = 0; write_data = 32'h12345678;
        @(posedge clk); #1;
        mem_read = 1; #1;
        check(read_data, 32'hDEADBEEF, "mem_write=0 does not overwrite");

        // different address
        mem_read = 0; mem_write = 1; addr = 32'd12; write_data = 32'hCAFE0001;
        @(posedge clk); #1;
        mem_write = 0; mem_read = 1; #1;
        check(read_data, 32'hCAFE0001, "second word at address 12");
        addr = 32'd8; #1;
        check(read_data, 32'hDEADBEEF, "address 8 still intact");

        if (errors == 0) $display("*** tb_data_mem: ALL TESTS PASSED ***");
        else $display("*** tb_data_mem: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
