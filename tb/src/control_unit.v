`timescale 1ns/1ps
//=============================================================
// control_unit.v : Main Control Unit (ID stage)
// Decodes opcode into datapath control signals for exactly the
// supported subset: ADD, SUB, AND, OR, XOR, ADDI, ANDI, ORI,
// LW, SW, BEQ, BNE.
//
// alu_op encoding (passed to alu_control.v):
//   00 = load/store address calc (ADD)
//   01 = branch compare (SUB)
//   10 = R-type (decode via funct3/funct7)
//   11 = I-type ALU immediate (decode via funct3)
//=============================================================
module control_unit (
    input  wire [6:0] opcode,
    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg         mem_to_reg,
    output reg         alu_src,
    output reg         branch,
    output reg  [1:0]  alu_op
);
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    always @(*) begin
        // Safe defaults -> also doubles as the NOP control word
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        alu_src    = 1'b0;
        branch     = 1'b0;
        alu_op     = 2'b00;

        case (opcode)
            OP_RTYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;
                alu_op    = 2'b10;
            end
            OP_ITYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
            end
            OP_LOAD: begin
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                alu_src    = 1'b1;
                alu_op     = 2'b00;
            end
            OP_STORE: begin
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;
            end
            OP_BRANCH: begin
                branch  = 1'b1;
                alu_src = 1'b0;
                alu_op  = 2'b01;
            end
            default: ; // unsupported / NOP -> everything stays 0
        endcase
    end
endmodule
