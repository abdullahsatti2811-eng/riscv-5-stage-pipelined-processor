`timescale 1ns/1ps
//=============================================================
// reg_file.v : 32 x 32-bit RISC-V Register File
// - 2 read ports (rs1, rs2), 1 write port (rd)
// - x0 is hardwired to zero (reads always 0, writes ignored)
// - Internal write-through: if WB is writing the same register
//   that ID is reading this cycle, forward the new value so ID
//   doesn't read stale data (resolves the WB-to-ID hazard without
//   needing an extra forwarding path).
//=============================================================
module reg_file (
    input  wire        clk,
    input  wire        rst,
    input  wire        reg_write,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] write_data,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] regs [0:31];
    integer i;

    assign rd1 = (rs1 == 5'b0) ? 32'b0 :
                 (reg_write && (rd == rs1)) ? write_data : regs[rs1];

    assign rd2 = (rs2 == 5'b0) ? 32'b0 :
                 (reg_write && (rd == rs2)) ? write_data : regs[rs2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end else if (reg_write && rd != 5'b0) begin
            regs[rd] <= write_data;
        end
    end
endmodule
