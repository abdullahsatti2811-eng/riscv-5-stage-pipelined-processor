`timescale 1ns/1ps
//=============================================================
// ex_mem_reg.v : EX/MEM Pipeline Register
//=============================================================
module ex_mem_reg (
    input wire clk,
    input wire rst,

    input wire reg_write_in, mem_read_in, mem_write_in, mem_to_reg_in,
    input wire [31:0] alu_result_in,
    input wire [31:0] write_data_in,  // store data (forwarded rs2 value)
    input wire [4:0]  rd_in,

    output reg reg_write_out, mem_read_out, mem_write_out, mem_to_reg_out,
    output reg [31:0] alu_result_out,
    output reg [31:0] write_data_out,
    output reg [4:0]  rd_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
            alu_result_out <= 32'b0;
            write_data_out <= 32'b0;
            rd_out         <= 5'b0;
        end else begin
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            alu_result_out <= alu_result_in;
            write_data_out <= write_data_in;
            rd_out         <= rd_in;
        end
    end
endmodule
