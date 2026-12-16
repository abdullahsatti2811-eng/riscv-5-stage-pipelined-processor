`timescale 1ns/1ps
//=============================================================
// data_mem.v : Data Memory (MEM stage) - for LW / SW
// 1024 x 32-bit words, synchronous write, combinational read.
//=============================================================
module data_mem (
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);
    reg [31:0] mem [0:1023];
    integer i;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (mem_write)
            mem[addr[31:2]] <= write_data;
    end

    assign read_data = mem_read ? mem[addr[31:2]] : 32'b0;
endmodule
