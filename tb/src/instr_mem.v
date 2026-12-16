`timescale 1ns/1ps
//=============================================================
// instr_mem.v : Instruction Memory (IF stage)
// 1024 x 32-bit word ROM, loaded from instr_mem.mem via $readmemh.
// Word-addressed (PC is byte address, so addr[31:2] selects word).
//=============================================================
module instr_mem (
    input  wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] mem [0:1023];

    initial begin
        $readmemh("instr_mem.mem", mem);
    end

    assign instr = mem[addr[31:2]];
endmodule
