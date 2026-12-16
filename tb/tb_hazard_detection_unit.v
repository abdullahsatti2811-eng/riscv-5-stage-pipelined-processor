`timescale 1ns/1ps
//=====================================================
// tb_hazard_detection_unit.v : Testbench for load-use detection
// Stall outputs: pc_write=0, if_id_write=0, stall_bubble=1
//=====================================================
module tb_hazard_detection_unit;
    reg id_ex_mem_read;
    reg [4:0] id_ex_rd, if_id_rs1, if_id_rs2;
    wire pc_write, if_id_write, stall_bubble;
    wire [2:0] ctrl = {pc_write, if_id_write, stall_bubble};
    integer errors = 0;

    hazard_detection_unit dut (.id_ex_mem_read(id_ex_mem_read), .id_ex_rd(id_ex_rd),
                               .if_id_rs1(if_id_rs1), .if_id_rs2(if_id_rs2),
                               .pc_write(pc_write), .if_id_write(if_id_write),
                               .stall_bubble(stall_bubble));

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*44:1] name;
        begin
            if (actual === expected) $display("PASS: %0s", name);
            else begin
                $display("FAIL: %0s  (expected=%b actual=%b)", name, expected[2:0], actual[2:0]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // ctrl = {pc_write, if_id_write, stall_bubble}
        id_ex_mem_read = 1; id_ex_rd = 5'd8; if_id_rs1 = 5'd8; if_id_rs2 = 5'd1; #1;
        check(ctrl, 3'b001, "load rd=x8, next uses rs1=x8 -> STALL");

        if_id_rs1 = 5'd1; if_id_rs2 = 5'd8; #1;
        check(ctrl, 3'b001, "load rd=x8, next uses rs2=x8 -> STALL");

        if_id_rs1 = 5'd1; if_id_rs2 = 5'd2; #1;
        check(ctrl, 3'b110, "load rd=x8, no register match -> no stall");

        id_ex_mem_read = 0; if_id_rs1 = 5'd8; #1;
        check(ctrl, 3'b110, "not a load (mem_read=0) -> no stall");

        id_ex_mem_read = 1; id_ex_rd = 5'd0; if_id_rs1 = 5'd0; if_id_rs2 = 5'd0; #1;
        check(ctrl, 3'b110, "load into x0 -> no stall");

        if (errors == 0) $display("*** tb_hazard_detection_unit: ALL TESTS PASSED ***");
        else $display("*** tb_hazard_detection_unit: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
