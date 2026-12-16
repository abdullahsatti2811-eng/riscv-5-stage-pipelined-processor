`timescale 1ns/1ps
//=============================================================
// pc_reg.v : Program Counter register
// Holds the current instruction address. Updated every cycle
// unless pc_write = 0 (stall, driven by Hazard Detection Unit).
//=============================================================
module pc_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_write,   // 0 = stall (hold current PC)
    input  wire [31:0] pc_next,
    output reg  [31:0] pc_out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= 32'h00000000;
        else if (pc_write)
            pc_out <= pc_next;
        // else: hold (stall)
    end
endmodule
