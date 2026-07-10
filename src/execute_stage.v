module execute_stage(
    // Inputs from ID/EX pipeline register
    input  wire [31:0] ex_pc,
    input  wire [31:0] ex_read_data1,
    input  wire [31:0] ex_read_data2,
    input  wire [31:0] ex_imm,

    input  wire [2:0]  ex_funct3,
    input  wire [6:0]  ex_funct7,

    input  wire        ex_ALUSrc,
    input  wire [1:0]  ex_ALUOp,
    input  wire [6:0]  ex_opcode,

    // Forwarding inputs
    input  wire [1:0]  ForwardA,
    input  wire [1:0]  ForwardB,
    input  wire [31:0] mem_alu_result,
    input  wire [31:0] wb_write_data,

    // Outputs to EX/MEM pipeline register
    output wire [31:0] alu_result,
    output wire        zero,
    output wire [31:0] branch_target,
    output wire [31:0] forwarded_read_data2

);

wire [31:0] alu_input_a;
wire [31:0] forwarded_b;
wire [31:0] alu_input_b;
wire [3:0]  ALUControl;


// Forwarding mux for ALU input A
assign alu_input_a =
    (ex_opcode == 7'b0110111) ? 32'b0 :          // LUI
    (ex_opcode == 7'b0010111) ? ex_pc  :         // AUIPC
    (ForwardA == 2'b10) ? mem_alu_result :
    (ForwardA == 2'b01) ? wb_write_data  :
                          ex_read_data1;


// Forwarding mux for register input B
assign forwarded_b =
    (ForwardB == 2'b10) ? mem_alu_result :
    (ForwardB == 2'b01) ? wb_write_data  :
                          ex_read_data2;


// Store forwarded B value for sw instruction
assign forwarded_read_data2 = forwarded_b;


// ALUSrc mux
assign alu_input_b = (ex_ALUSrc) ? ex_imm : forwarded_b;


// Branch target address
assign branch_target =
    (ex_opcode == 7'b1100111) ? ((alu_input_a + ex_imm) & 32'hfffffffe) :
                                (ex_pc + ex_imm);


// ALU control unit
alu_control alu_control_inst(
    .ALUOp(ex_ALUOp),
    .funct3(ex_funct3),
    .funct7(ex_funct7),
    .ALUControl(ALUControl)
);


// ALU
alu alu_inst(
    .a(alu_input_a),
    .b(alu_input_b),
    .ALUControl(ALUControl),
    .result(alu_result),
    .zero(zero)
);

endmodule