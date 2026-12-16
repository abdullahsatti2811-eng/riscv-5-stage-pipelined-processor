`timescale 1ns/1ps
//=============================================================
// imm_gen.v : Immediate Generator
// Produces the sign-extended 32-bit immediate for:
//   I-type (ADDI, ANDI, ORI, LW), S-type (SW), B-type (BEQ, BNE)
//=============================================================
module imm_gen (
    input  wire [31:0] instr,
    output reg  [31:0] imm_out
);
    wire [6:0] opcode = instr[6:0];

    always @(*) begin
        case (opcode)
            7'b0010011, // I-type ALU immediate: ADDI, ANDI, ORI
            7'b0000011: // Load: LW
                imm_out = {{20{instr[31]}}, instr[31:20]};

            7'b0100011: // Store: SW
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            7'b1100011: // Branch: BEQ, BNE
                imm_out = {{19{instr[31]}}, instr[31], instr[7],
                           instr[30:25], instr[11:8], 1'b0};

            default:
                imm_out = 32'b0;
        endcase
    end
endmodule
