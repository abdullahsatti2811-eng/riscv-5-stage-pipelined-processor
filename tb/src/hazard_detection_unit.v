`timescale 1ns/1ps
//=============================================================
// hazard_detection_unit.v : Load-Use Hazard Detection (ID stage)
// If the instruction currently in EX is a load (mem_read=1) and
// its destination matches a source register of the instruction
// currently in ID, stall the pipeline for one cycle.
//=============================================================
module hazard_detection_unit (
    input  wire       id_ex_mem_read,
    input  wire [4:0] id_ex_rd,
    input  wire [4:0] if_id_rs1,
    input  wire [4:0] if_id_rs2,
    output reg        pc_write,
    output reg        if_id_write,
    output reg        stall_bubble   // 1 -> insert bubble into ID/EX
);
    always @(*) begin
        if (id_ex_mem_read && (id_ex_rd != 5'b0) &&
            ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            stall_bubble = 1'b1;
        end else begin
            pc_write     = 1'b1;
            if_id_write  = 1'b1;
            stall_bubble = 1'b0;
        end
    end
endmodule
