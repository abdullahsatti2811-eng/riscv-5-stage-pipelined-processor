`timescale 1ns/1ps
//=============================================================
// forwarding_unit.v : Forwarding Unit (resolves RAW data hazards)
// Forwards EX/MEM or MEM/WB results into the EX-stage ALU inputs.
// EX/MEM has priority (most recent result) over MEM/WB.
//
// forward_a / forward_b encoding:
//   00 = use register file value (ID/EX.RD1 or RD2)
//   10 = forward from EX/MEM.ALUResult
//   01 = forward from MEM/WB.WriteData
//=============================================================
module forwarding_unit (
    input  wire [4:0] id_ex_rs1,
    input  wire [4:0] id_ex_rs2,
    input  wire [4:0] ex_mem_rd,
    input  wire       ex_mem_reg_write,
    input  wire [4:0] mem_wb_rd,
    input  wire       mem_wb_reg_write,
    output reg  [1:0] forward_a,
    output reg  [1:0] forward_b
);
    always @(*) begin
        // Forward to ALU input A (rs1)
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs1))
            forward_a = 2'b10;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs1))
            forward_a = 2'b01;
        else
            forward_a = 2'b00;

        // Forward to ALU input B (rs2) / store data
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) && (ex_mem_rd == id_ex_rs2))
            forward_b = 2'b10;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) && (mem_wb_rd == id_ex_rs2))
            forward_b = 2'b01;
        else
            forward_b = 2'b00;
    end
endmodule
