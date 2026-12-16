`timescale 1ns/1ps
//=====================================================
// tb_forwarding_unit.v : Testbench for the Forwarding Unit
// forward = 00 register file | 10 from EX/MEM | 01 from MEM/WB
//=====================================================
module tb_forwarding_unit;
    reg [4:0] id_ex_rs1, id_ex_rs2, ex_mem_rd, mem_wb_rd;
    reg ex_mem_reg_write, mem_wb_reg_write;
    wire [1:0] forward_a, forward_b;
    integer errors = 0;

    forwarding_unit dut (.id_ex_rs1(id_ex_rs1), .id_ex_rs2(id_ex_rs2),
                         .ex_mem_rd(ex_mem_rd), .ex_mem_reg_write(ex_mem_reg_write),
                         .mem_wb_rd(mem_wb_rd), .mem_wb_reg_write(mem_wb_reg_write),
                         .forward_a(forward_a), .forward_b(forward_b));

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*44:1] name;
        begin
            if (actual === expected) $display("PASS: %0s", name);
            else begin
                $display("FAIL: %0s  (expected=%b actual=%b)", name, expected[1:0], actual[1:0]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        id_ex_rs1 = 5'd1; id_ex_rs2 = 5'd2;

        ex_mem_rd = 5'd3; ex_mem_reg_write = 1; mem_wb_rd = 5'd4; mem_wb_reg_write = 1; #1;
        check(forward_a, 2'b00, "no hazard: forward_a = 00");
        check(forward_b, 2'b00, "no hazard: forward_b = 00");

        ex_mem_rd = 5'd1; mem_wb_rd = 5'd4; #1;
        check(forward_a, 2'b10, "EX/MEM matches rs1 -> forward_a = 10");
        check(forward_b, 2'b00, "rs2 not affected -> forward_b = 00");

        ex_mem_rd = 5'd3; mem_wb_rd = 5'd2; #1;
        check(forward_a, 2'b00, "MEM/WB matches rs2 only: forward_a = 00");
        check(forward_b, 2'b01, "MEM/WB matches rs2 -> forward_b = 01");

        ex_mem_rd = 5'd1; mem_wb_rd = 5'd1; #1;
        check(forward_a, 2'b10, "both match rs1: EX/MEM has priority (10)");

        ex_mem_rd = 5'd0; mem_wb_rd = 5'd0; id_ex_rs1 = 5'd0; id_ex_rs2 = 5'd0; #1;
        check(forward_a, 2'b00, "x0 is never forwarded (A)");
        check(forward_b, 2'b00, "x0 is never forwarded (B)");

        id_ex_rs1 = 5'd1; id_ex_rs2 = 5'd2;
        ex_mem_rd = 5'd1; mem_wb_rd = 5'd2; ex_mem_reg_write = 0; mem_wb_reg_write = 0; #1;
        check(forward_a, 2'b00, "reg_write=0 (EX/MEM): no forward");
        check(forward_b, 2'b00, "reg_write=0 (MEM/WB): no forward");

        ex_mem_rd = 5'd1; mem_wb_rd = 5'd2; ex_mem_reg_write = 1; mem_wb_reg_write = 1; #1;
        check(forward_a, 2'b10, "double: A from EX/MEM (10)");
        check(forward_b, 2'b01, "double: B from MEM/WB (01)");

        if (errors == 0) $display("*** tb_forwarding_unit: ALL TESTS PASSED ***");
        else $display("*** tb_forwarding_unit: %0d TEST(S) FAILED ***", errors);
        $finish;
    end
endmodule
