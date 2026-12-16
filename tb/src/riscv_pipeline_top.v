`timescale 1ns/1ps
//=====================================================================
// riscv_pipeline_top.v
// 5-Stage Pipelined RISC-V Processor (RV32I subset)
// Supported instructions: ADD, SUB, AND, OR, XOR, ADDI, ANDI, ORI,
//                          LW, SW, BEQ, BNE
//
// Stages : IF -> ID -> EX -> MEM -> WB
// Hazards handled:
//   - RAW data hazards -> Forwarding Unit (EX/MEM, MEM/WB -> EX)
//   - Load-use hazard   -> Hazard Detection Unit (1-cycle stall)
//   - Control hazard    -> Branch resolved in EX, flush IF/ID + ID/EX
//                           on taken branch (2-cycle penalty)
//=====================================================================
module riscv_pipeline_top (
    input wire clk,
    input wire rst
);

    //================= IF STAGE =================
    wire [31:0] pc_current, pc_plus4_f, instr_f, pc_next;
    wire        pc_write;
    wire        branch_taken;
    wire [31:0] branch_target_ex;

    assign pc_plus4_f = pc_current + 32'd4;
    assign pc_next    = branch_taken ? branch_target_ex : pc_plus4_f;

    pc_reg u_pc (
        .clk(clk), .rst(rst),
        .pc_write(pc_write),
        .pc_next(pc_next),
        .pc_out(pc_current)
    );

    instr_mem u_imem (
        .addr(pc_current),
        .instr(instr_f)
    );

    //================= IF/ID REGISTER =================
    wire if_id_write;
    wire [31:0] if_id_pc, if_id_pc_plus4, if_id_instr;

    if_id_reg u_ifid (
        .clk(clk), .rst(rst),
        .write_en(if_id_write),
        .flush(branch_taken),
        .pc_in(pc_current), .pc_plus4_in(pc_plus4_f), .instr_in(instr_f),
        .pc_out(if_id_pc), .pc_plus4_out(if_id_pc_plus4), .instr_out(if_id_instr)
    );

    //================= ID STAGE =================
    wire [6:0] opcode_d   = if_id_instr[6:0];
    wire [4:0] rs1_d      = if_id_instr[19:15];
    wire [4:0] rs2_d      = if_id_instr[24:20];
    wire [4:0] rd_d       = if_id_instr[11:7];
    wire [2:0] funct3_d   = if_id_instr[14:12];
    wire       funct7b5_d = if_id_instr[30];

    wire        reg_write_w;
    wire [4:0]  rd_w;
    wire [31:0] write_data_w;
    wire [31:0] rd1_d, rd2_d;

    reg_file u_regfile (
        .clk(clk), .rst(rst), .reg_write(reg_write_w),
        .rs1(rs1_d), .rs2(rs2_d), .rd(rd_w), .write_data(write_data_w),
        .rd1(rd1_d), .rd2(rd2_d)
    );

    wire [31:0] imm_d;
    imm_gen u_immgen (.instr(if_id_instr), .imm_out(imm_d));

    wire reg_write_d, mem_read_d, mem_write_d, mem_to_reg_d, alu_src_d, branch_d;
    wire [1:0] alu_op_d;
    control_unit u_ctrl (
        .opcode(opcode_d), .reg_write(reg_write_d), .mem_read(mem_read_d),
        .mem_write(mem_write_d), .mem_to_reg(mem_to_reg_d), .alu_src(alu_src_d),
        .branch(branch_d), .alu_op(alu_op_d)
    );

    // forward-referenced wires (driven by ID/EX register below;
    // legal in Verilog since module-level nets are not order-dependent)
    wire mem_read_e;
    wire [4:0] rd_e;

    wire stall_bubble;
    hazard_detection_unit u_hazard (
        .id_ex_mem_read(mem_read_e), .id_ex_rd(rd_e),
        .if_id_rs1(rs1_d), .if_id_rs2(rs2_d),
        .pc_write(pc_write), .if_id_write(if_id_write), .stall_bubble(stall_bubble)
    );

    //================= ID/EX REGISTER =================
    wire reg_write_e, mem_write_e, mem_to_reg_e, alu_src_e, branch_e;
    wire [1:0] alu_op_e;
    wire [31:0] pc_e, rd1_e, rd2_e, imm_e;
    wire [4:0]  rs1_e, rs2_e;
    wire [2:0]  funct3_e;
    wire        funct7b5_e;

    id_ex_reg u_idex (
        .clk(clk), .rst(rst), .flush(stall_bubble || branch_taken),
        .reg_write_in(reg_write_d), .mem_read_in(mem_read_d), .mem_write_in(mem_write_d),
        .mem_to_reg_in(mem_to_reg_d), .alu_src_in(alu_src_d), .branch_in(branch_d),
        .alu_op_in(alu_op_d),
        .pc_in(if_id_pc), .rd1_in(rd1_d), .rd2_in(rd2_d), .imm_in(imm_d),
        .rs1_in(rs1_d), .rs2_in(rs2_d), .rd_in(rd_d),
        .funct3_in(funct3_d), .funct7b5_in(funct7b5_d),

        .reg_write_out(reg_write_e), .mem_read_out(mem_read_e), .mem_write_out(mem_write_e),
        .mem_to_reg_out(mem_to_reg_e), .alu_src_out(alu_src_e), .branch_out(branch_e),
        .alu_op_out(alu_op_e),
        .pc_out(pc_e), .rd1_out(rd1_e), .rd2_out(rd2_e), .imm_out(imm_e),
        .rs1_out(rs1_e), .rs2_out(rs2_e), .rd_out(rd_e),
        .funct3_out(funct3_e), .funct7b5_out(funct7b5_e)
    );

    //================= EX STAGE =================
    // forward-referenced wires (driven by EX/MEM and MEM/WB registers below)
    wire reg_write_m;
    wire [4:0] rd_m;
    wire [31:0] alu_result_m;
    wire reg_write_wb;
    wire [4:0] rd_wb;

    wire [1:0] forward_a, forward_b;
    forwarding_unit u_fwd (
        .id_ex_rs1(rs1_e), .id_ex_rs2(rs2_e),
        .ex_mem_rd(rd_m), .ex_mem_reg_write(reg_write_m),
        .mem_wb_rd(rd_wb), .mem_wb_reg_write(reg_write_wb),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    wire [31:0] alu_in_a, alu_in_b_fwd, alu_in_b;
    assign alu_in_a     = (forward_a == 2'b10) ? alu_result_m :
                          (forward_a == 2'b01) ? write_data_w : rd1_e;
    assign alu_in_b_fwd = (forward_b == 2'b10) ? alu_result_m :
                          (forward_b == 2'b01) ? write_data_w : rd2_e;
    assign alu_in_b     = alu_src_e ? imm_e : alu_in_b_fwd;

    wire [3:0] alu_ctrl_e;
    alu_control u_aluctrl (
        .alu_op(alu_op_e), .funct3(funct3_e), .funct7b5(funct7b5_e),
        .alu_ctrl(alu_ctrl_e)
    );

    wire [31:0] alu_result_e;
    wire zero_e;
    alu u_alu (
        .a(alu_in_a), .b(alu_in_b), .alu_ctrl(alu_ctrl_e),
        .result(alu_result_e), .zero(zero_e)
    );

    assign branch_target_ex = pc_e + imm_e;
    assign branch_taken = branch_e &&
                          ((funct3_e == 3'b000 && zero_e)  ||   // BEQ: branch if equal
                           (funct3_e == 3'b001 && !zero_e));    // BNE: branch if not equal

    //================= EX/MEM REGISTER =================
    wire mem_read_m, mem_write_m, mem_to_reg_m;
    wire [31:0] write_data_m;

    ex_mem_reg u_exmem (
        .clk(clk), .rst(rst),
        .reg_write_in(reg_write_e), .mem_read_in(mem_read_e), .mem_write_in(mem_write_e),
        .mem_to_reg_in(mem_to_reg_e),
        .alu_result_in(alu_result_e), .write_data_in(alu_in_b_fwd), .rd_in(rd_e),

        .reg_write_out(reg_write_m), .mem_read_out(mem_read_m), .mem_write_out(mem_write_m),
        .mem_to_reg_out(mem_to_reg_m),
        .alu_result_out(alu_result_m), .write_data_out(write_data_m), .rd_out(rd_m)
    );

    //================= MEM STAGE =================
    wire [31:0] mem_read_data_m;
    data_mem u_dmem (
        .clk(clk), .mem_read(mem_read_m), .mem_write(mem_write_m),
        .addr(alu_result_m), .write_data(write_data_m), .read_data(mem_read_data_m)
    );

    //================= MEM/WB REGISTER =================
    wire mem_to_reg_wb;
    wire [31:0] alu_result_wb, mem_data_wb;

    mem_wb_reg u_memwb (
        .clk(clk), .rst(rst),
        .reg_write_in(reg_write_m), .mem_to_reg_in(mem_to_reg_m),
        .alu_result_in(alu_result_m), .mem_data_in(mem_read_data_m), .rd_in(rd_m),

        .reg_write_out(reg_write_wb), .mem_to_reg_out(mem_to_reg_wb),
        .alu_result_out(alu_result_wb), .mem_data_out(mem_data_wb), .rd_out(rd_wb)
    );

    //================= WB STAGE =================
    assign write_data_w = mem_to_reg_wb ? mem_data_wb : alu_result_wb;
    assign reg_write_w  = reg_write_wb;
    assign rd_w         = rd_wb;

endmodule
