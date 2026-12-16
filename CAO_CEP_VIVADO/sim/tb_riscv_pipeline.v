`timescale 1ns/1ps
//=====================================================================
// tb_riscv_pipeline.v
// Testbench for riscv_pipeline_top.
// Loads the test program (see instr_mem.mem / program.asm), runs the
// clock, then prints final register file and data memory contents
// so they can be checked against the expected values in
// docs/expected_results.md and against RARS/Ripes.
//=====================================================================
module tb_riscv_pipeline;

    reg clk;
    reg rst;

    riscv_pipeline_top dut (
        .clk(clk),
        .rst(rst)
    );

    // 10 ns clock period
    initial clk = 0;
    always #5 clk = ~clk;

    integer i;

    initial begin
        rst = 1;
        #12;
        rst = 0;

        // Enough cycles for 19 instructions + 1 stall + 2 branch flushes
        // (expected ~28 cycles, see docs/expected_results.md)
        #600;

        $display("\n=========================================");
        $display(" FINAL REGISTER FILE CONTENTS");
        $display("=========================================");
        for (i = 1; i <= 12; i = i + 1)
            $display("x%0d  = %0d (0x%0h)", i, dut.u_regfile.regs[i], dut.u_regfile.regs[i]);

        $display("\n=========================================");
        $display(" DATA MEMORY");
        $display("=========================================");
        $display("mem[0] = %0d (0x%0h)", dut.u_dmem.mem[0], dut.u_dmem.mem[0]);

        $display("\nExpected: x1=5 x2=10 x3=15 x4=5 x5=0 x6=15 x7=15");
        $display("          x8=15 x9=20 x10=50 x11=123 x12=1  mem[0]=15\n");

        $finish;
    end

    // Cycle-by-cycle trace: PC, fetched instruction, stall/flush flags
    always @(posedge clk) begin
        if (!rst)
            $display("t=%0t  PC=%0d  IF/ID_instr=%h  branch_taken=%b  stall=%b",
                      $time, dut.pc_current, dut.if_id_instr,
                      dut.branch_taken, dut.stall_bubble);
    end

endmodule
