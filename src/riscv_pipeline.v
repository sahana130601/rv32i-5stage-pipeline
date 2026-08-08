module riscv_pipeline(
    input  wire clk,
    input  wire reset,

    // Debug outputs for testbench
    output wire [31:0] debug_pc,
    output wire [31:0] debug_instruction,
    output wire [31:0] debug_write_data,
    output wire [4:0]  debug_wb_rd,
    output wire        debug_wb_RegWrite,
    output wire        debug_stall
);

// Simple control 
wire stall;
wire if_id_flush;
wire id_ex_flush;
wire hazard_id_ex_flush;
wire ex_mem_flush;
wire mem_wb_flush;

wire [31:0] mem_branch_target;
wire        mem_zero;
wire [31:0] mem_alu_result;
wire [31:0] mem_read_data2;
wire [4:0]  mem_rd;
wire [2:0] mem_funct3;

wire mem_RegWrite;
wire mem_MemRead;
wire mem_MemWrite;
wire mem_MemToReg;
wire mem_Branch;
wire mem_Jump;

wire branch_taken;
wire jump_taken;
wire pc_redirect;
wire accelerator_selected;
wire memory_selected;

wire [31:0] normal_mem_read_data;
wire [31:0] accelerator_read_data;

assign accelerator_selected =
    (mem_alu_result >= 32'h4000_0000) &&
    (mem_alu_result <  32'h4000_0100);

assign memory_selected = ~accelerator_selected;

assign branch_taken =
    mem_Branch &&
    (
        (mem_funct3 == 3'b000 && mem_zero) ||      // beq
        (mem_funct3 == 3'b001 && !mem_zero)        // bne
    );
assign jump_taken   = mem_Jump;

assign pc_redirect  = branch_taken | jump_taken;

assign if_id_flush  = pc_redirect;
assign id_ex_flush  = hazard_id_ex_flush | pc_redirect;
assign ex_mem_flush = pc_redirect;
assign mem_wb_flush = 1'b0;


// ======================================================
// IF STAGE
// ======================================================

wire [31:0] if_pc;
wire [31:0] if_pc_plus_4;
wire [31:0] if_instruction;

fetch_unit fetch_unit_inst(
    .clk(clk),
    .reset(reset),
    .stall(stall),

    .branch_taken(pc_redirect),
    .branch_target(mem_branch_target),

    .pc_current(if_pc),
    .pc_plus_4(if_pc_plus_4),
    .instruction(if_instruction)
);


// ======================================================
// IF/ID PIPELINE REGISTER
// ======================================================
wire [31:0] id_pc;
wire [31:0] id_pc_plus_4;
wire [31:0] id_instruction;

if_id_reg if_id_reg_inst(
    .clk(clk),
    .reset(reset),
    .stall(stall),
    .flush(if_id_flush),

    .if_pc(if_pc),
    .if_pc_plus_4(if_pc_plus_4),
    .if_instruction(if_instruction),

    .id_pc(id_pc),
    .id_pc_plus_4(id_pc_plus_4),
    .id_instruction(id_instruction)
);

// ======================================================
// ID STAGE
// ======================================================

wire [6:0] opcode;
wire [4:0] id_rd;
wire [2:0] id_funct3;
wire [4:0] id_rs1;
wire [4:0] id_rs2;
wire [6:0] id_funct7;
wire [4:0] ex_rd;
wire ex_MemRead;

instruction_decoder decoder_inst(
    .instruction(id_instruction),

    .opcode(opcode),
    .rd(id_rd),
    .funct3(id_funct3),
    .rs1(id_rs1),
    .rs2(id_rs2),
    .funct7(id_funct7)
);

hazard_detection_unit hazard_detection_unit_inst(
    .id_rs1(id_rs1),
    .id_rs2(id_rs2),

    .ex_rd(ex_rd),
    .ex_MemRead(ex_MemRead),

    .stall(stall),
    .id_ex_flush(hazard_id_ex_flush)
);

wire id_RegWrite;
wire id_ALUSrc;
wire id_MemRead;
wire id_MemWrite;
wire id_MemToReg;
wire id_Branch;
wire id_Jump;
wire [1:0] id_ALUOp;

control_unit control_unit_inst(
    .opcode(opcode),

    .RegWrite(id_RegWrite),
    .ALUSrc(id_ALUSrc),
    .MemRead(id_MemRead),
    .MemWrite(id_MemWrite),
    .MemToReg(id_MemToReg),
    .Branch(id_Branch),
    .Jump(id_Jump),
    .ALUOp(id_ALUOp)
);

wire [31:0] id_imm;

immediate_generator imm_gen_inst(
    .instruction(id_instruction),
    .imm_out(id_imm)
);

wire [31:0] id_read_data1;
wire [31:0] id_read_data2;

wire [31:0] wb_write_data;
wire [4:0]  wb_rd;
wire        wb_RegWrite;

register_file register_file_inst(
    .clk(clk),
    .reg_write(wb_RegWrite),

    .rs1(id_rs1),
    .rs2(id_rs2),
    .rd(wb_rd),

    .write_data(wb_write_data),

    .read_data1(id_read_data1),
    .read_data2(id_read_data2)
);


// ======================================================
// ID/EX PIPELINE REGISTER
// ======================================================

wire [31:0] ex_pc;
wire [31:0] ex_pc_plus_4;
wire [31:0] ex_read_data1;
wire [31:0] ex_read_data2;
wire [31:0] ex_imm;

wire [4:0] ex_rs1;
wire [4:0] ex_rs2;

wire [2:0] ex_funct3;
wire [6:0] ex_funct7;

wire ex_RegWrite;
wire ex_ALUSrc;
wire ex_MemWrite;
wire ex_MemToReg;
wire ex_Branch;
wire ex_Jump;
wire [1:0] ex_ALUOp;
wire [6:0] ex_opcode;

id_ex_reg id_ex_reg_inst(
    .clk(clk),
    .reset(reset),
    .flush(id_ex_flush),

    .id_pc(id_pc),
    .id_read_data1(id_read_data1),
    .id_read_data2(id_read_data2),
    .id_imm(id_imm),

    .id_rs1(id_rs1),
    .id_rs2(id_rs2),
    .id_rd(id_rd),

    .id_funct3(id_funct3),
    .id_funct7(id_funct7),

    .id_RegWrite(id_RegWrite),
    .id_ALUSrc(id_ALUSrc),
    .id_MemRead(id_MemRead),
    .id_MemWrite(id_MemWrite),
    .id_MemToReg(id_MemToReg),
    .id_Branch(id_Branch),
    .id_Jump(id_Jump),
    .id_ALUOp(id_ALUOp),
    .id_opcode(opcode),
    .id_pc_plus_4(id_pc_plus_4),


    .ex_pc(ex_pc),
    .ex_read_data1(ex_read_data1),
    .ex_read_data2(ex_read_data2),
    .ex_imm(ex_imm),

    .ex_rs1(ex_rs1),
    .ex_rs2(ex_rs2),
    .ex_rd(ex_rd),

    .ex_funct3(ex_funct3),
    .ex_funct7(ex_funct7),

    .ex_RegWrite(ex_RegWrite),
    .ex_ALUSrc(ex_ALUSrc),
    .ex_MemRead(ex_MemRead),
    .ex_MemWrite(ex_MemWrite),
    .ex_MemToReg(ex_MemToReg),
    .ex_Branch(ex_Branch),
    .ex_Jump(ex_Jump),
    .ex_ALUOp(ex_ALUOp),
    .ex_opcode(ex_opcode),
    .ex_pc_plus_4(ex_pc_plus_4)
);


// ======================================================
// EX STAGE
// ======================================================

wire [31:0] ex_alu_result;
wire        ex_zero;
wire [31:0] ex_branch_target;
wire [31:0] mem_pc_plus_4;
wire [31:0] ex_forwarded_read_data2;

wire [1:0] ForwardA;
wire [1:0] ForwardB;


forwarding_unit forwarding_unit_inst(
    .ex_rs1(ex_rs1),
    .ex_rs2(ex_rs2),

    .mem_rd(mem_rd),
    .mem_RegWrite(mem_RegWrite),

    .wb_rd(wb_rd),
    .wb_RegWrite(wb_RegWrite),

    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);

execute_stage execute_stage_inst(
    .ex_pc(ex_pc),
    .ex_read_data1(ex_read_data1),
    .ex_read_data2(ex_read_data2),
    .ex_imm(ex_imm),

    .ex_funct3(ex_funct3),
    .ex_funct7(ex_funct7),

    .ex_ALUSrc(ex_ALUSrc),
    .ex_ALUOp(ex_ALUOp),
    .ex_opcode(ex_opcode),

    .ForwardA(ForwardA),
    .ForwardB(ForwardB),
    .mem_alu_result(mem_alu_result),
    .wb_write_data(wb_write_data),

    .alu_result(ex_alu_result),
    .zero(ex_zero),
    .branch_target(ex_branch_target),
    .forwarded_read_data2(ex_forwarded_read_data2)

);


// ======================================================
// EX/MEM PIPELINE REGISTER
// ======================================================

ex_mem_reg ex_mem_reg_inst(
    .clk(clk),
    .reset(reset),
    .flush(ex_mem_flush),

    .ex_branch_target(ex_branch_target),
    .ex_pc_plus_4(ex_pc_plus_4),
    .ex_zero(ex_zero),
    .ex_alu_result(ex_alu_result),
    .ex_read_data2(ex_forwarded_read_data2),
    .ex_rd(ex_rd),

    .ex_RegWrite(ex_RegWrite),
    .ex_MemRead(ex_MemRead),
    .ex_MemWrite(ex_MemWrite),
    .ex_MemToReg(ex_MemToReg),
    .ex_Branch(ex_Branch),
    .ex_Jump(ex_Jump),
    .ex_funct3(ex_funct3),


    .mem_branch_target(mem_branch_target),
    .mem_pc_plus_4(mem_pc_plus_4),
    .mem_zero(mem_zero),
    .mem_alu_result(mem_alu_result),
    .mem_read_data2(mem_read_data2),
    .mem_rd(mem_rd),

    .mem_RegWrite(mem_RegWrite),
    .mem_MemRead(mem_MemRead),
    .mem_MemWrite(mem_MemWrite),
    .mem_MemToReg(mem_MemToReg),
    .mem_Branch(mem_Branch),
    .mem_Jump(mem_Jump),
    .mem_funct3(mem_funct3)
);


// ======================================================
// MEM STAGE
// ======================================================

wire [31:0] mem_read_data;


data_memory data_memory_inst(
    .clk(clk),

    .MemRead(
        mem_MemRead && memory_selected
    ),

    .MemWrite(
        mem_MemWrite && memory_selected
    ),

    .address(mem_alu_result),
    .write_data(mem_read_data2),

    .read_data(normal_mem_read_data)
);

mnist_accelerator mnist_accelerator_inst(
    .clk(clk),
    .reset(reset),

    .write_enable(
        mem_MemWrite && accelerator_selected
    ),

    .read_enable(
        mem_MemRead && accelerator_selected
    ),

    .address(mem_alu_result),
    .write_data(mem_read_data2),

    .read_data(accelerator_read_data)
);

assign mem_read_data =
    accelerator_selected
        ? accelerator_read_data
        : normal_mem_read_data;

// ======================================================
// MEM/WB PIPELINE REGISTER
// ======================================================

wire [31:0] wb_read_data;
wire [31:0] wb_alu_result;
wire [31:0] wb_pc_plus_4;
wire        wb_MemToReg;
wire        wb_Jump;

mem_wb_reg mem_wb_reg_inst(
    .clk(clk),
    .reset(reset),
    .flush(mem_wb_flush),

    .mem_read_data(mem_read_data),
    .mem_alu_result(mem_alu_result),
    .mem_pc_plus_4(mem_pc_plus_4),
    .mem_rd(mem_rd),

    .mem_RegWrite(mem_RegWrite),
    .mem_MemToReg(mem_MemToReg),
    .mem_Jump(mem_Jump),

    .wb_read_data(wb_read_data),
    .wb_alu_result(wb_alu_result),
    .wb_pc_plus_4(wb_pc_plus_4),
    .wb_rd(wb_rd),

    .wb_RegWrite(wb_RegWrite),
    .wb_MemToReg(wb_MemToReg),
    .wb_Jump(wb_Jump)
);


// ======================================================
// WB STAGE
// ======================================================

writeback_mux writeback_mux_inst(
    .wb_read_data(wb_read_data),
    .wb_alu_result(wb_alu_result),
    .wb_pc_plus_4(wb_pc_plus_4),

    .wb_MemToReg(wb_MemToReg),
    .wb_Jump(wb_Jump),

    .write_data(wb_write_data)
);


// ======================================================
// DEBUG OUTPUTS
// ======================================================

assign debug_pc           = if_pc;
assign debug_instruction  = if_instruction;
assign debug_write_data   = wb_write_data;
assign debug_wb_rd        = wb_rd;
assign debug_wb_RegWrite  = wb_RegWrite;
assign debug_stall = stall;

endmodule