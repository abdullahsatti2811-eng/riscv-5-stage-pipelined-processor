`timescale 1ns/1ps
//=============================================================
// alu_control.v : ALU Control (EX stage)
// Combines alu_op (from main control) with funct3/funct7[5]
// to pick the exact ALU operation.
//=============================================================
module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7b5,
    output reg  [3:0] alu_ctrl
);
    localparam ALU_AND = 4'b0000;
    localparam ALU_OR  = 4'b0001;
    localparam ALU_ADD = 4'b0010;
    localparam ALU_XOR = 4'b0100;
    localparam ALU_SUB = 4'b0110;

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = ALU_ADD;                           // LW/SW address
            2'b01: alu_ctrl = ALU_SUB;                           // BEQ/BNE compare
            2'b10: begin                                         // R-type
                case (funct3)
                    3'b000:  alu_ctrl = funct7b5 ? ALU_SUB : ALU_ADD; // SUB : ADD
                    3'b111:  alu_ctrl = ALU_AND;
                    3'b110:  alu_ctrl = ALU_OR;
                    3'b100:  alu_ctrl = ALU_XOR;
                    default: alu_ctrl = ALU_ADD;
                endcase
            end
            2'b11: begin                                         // I-type ALU imm
                case (funct3)
                    3'b000:  alu_ctrl = ALU_ADD; // ADDI
                    3'b111:  alu_ctrl = ALU_AND; // ANDI
                    3'b110:  alu_ctrl = ALU_OR;  // ORI
                    default: alu_ctrl = ALU_ADD;
                endcase
            end
            default: alu_ctrl = ALU_ADD;
        endcase
    end
endmodule
