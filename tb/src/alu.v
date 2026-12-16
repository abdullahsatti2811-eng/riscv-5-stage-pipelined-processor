`timescale 1ns/1ps
//=============================================================
// alu.v : 32-bit ALU (EX stage)
// Supports exactly what the supported instructions need:
// ADD, SUB, AND, OR, XOR.
//=============================================================
module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_ctrl,
    output reg  [31:0] result,
    output wire        zero
);
    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a & b;   // AND
            4'b0001: result = a | b;   // OR
            4'b0010: result = a + b;   // ADD
            4'b0100: result = a ^ b;   // XOR
            4'b0110: result = a - b;   // SUB
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule
