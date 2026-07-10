`timescale 1ns/1ps

module tb_execute_stage;

reg [31:0] ex_pc;
reg [31:0] ex_read_data1;
reg [31:0] ex_read_data2;
reg [31:0] ex_imm;

reg [2:0] ex_funct3;
reg [6:0] ex_funct7;

reg       ex_ALUSrc;
reg [1:0] ex_ALUOp;

wire [31:0] alu_result;
wire        zero;
wire [31:0] branch_target;

execute_stage dut(
    .ex_pc(ex_pc),
    .ex_read_data1(ex_read_data1),
    .ex_read_data2(ex_read_data2),
    .ex_imm(ex_imm),

    .ex_funct3(ex_funct3),
    .ex_funct7(ex_funct7),

    .ex_ALUSrc(ex_ALUSrc),
    .ex_ALUOp(ex_ALUOp),

    .alu_result(alu_result),
    .zero(zero),
    .branch_target(branch_target)
);

initial begin
    $dumpfile("execute_stage.vcd");
    $dumpvars(0, tb_execute_stage);

    // Test 1: ADDI x1, x0, 5
    // ALUSrc = 1, so ALU uses immediate
    ex_pc = 32'd0;
    ex_read_data1 = 32'd0;
    ex_read_data2 = 32'd0;
    ex_imm = 32'd5;
    ex_funct3 = 3'b000;
    ex_funct7 = 7'b0000000;
    ex_ALUSrc = 1'b1;
    ex_ALUOp = 2'b11;
    #10;

    $display("ADDI: result=%d zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    // Test 2: ADD x3, x1, x2
    // ALUSrc = 0, so ALU uses read_data2
    ex_pc = 32'd4;
    ex_read_data1 = 32'd5;
    ex_read_data2 = 32'd10;
    ex_imm = 32'd0;
    ex_funct3 = 3'b000;
    ex_funct7 = 7'b0000000;
    ex_ALUSrc = 1'b0;
    ex_ALUOp = 2'b10;
    #10;

    $display("ADD: result=%d zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    // Test 3: SUB x3, x1, x2
    ex_pc = 32'd8;
    ex_read_data1 = 32'd15;
    ex_read_data2 = 32'd5;
    ex_imm = 32'd0;
    ex_funct3 = 3'b000;
    ex_funct7 = 7'b0100000;
    ex_ALUSrc = 1'b0;
    ex_ALUOp = 2'b10;
    #10;

    $display("SUB: result=%d zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    // Test 4: BEQ comparison, 10 - 10 = 0
    // zero should become 1
    ex_pc = 32'd12;
    ex_read_data1 = 32'd10;
    ex_read_data2 = 32'd10;
    ex_imm = 32'd16;
    ex_funct3 = 3'b000;
    ex_funct7 = 7'b0000000;
    ex_ALUSrc = 1'b0;
    ex_ALUOp = 2'b01;
    #10;

    $display("BEQ equal: result=%d zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    // Test 5: BEQ comparison, 10 - 20 not zero
    // zero should become 0
    ex_pc = 32'd16;
    ex_read_data1 = 32'd10;
    ex_read_data2 = 32'd20;
    ex_imm = 32'd8;
    ex_funct3 = 3'b000;
    ex_funct7 = 7'b0000000;
    ex_ALUSrc = 1'b0;
    ex_ALUOp = 2'b01;
    #10;

    $display("BEQ not equal: result=%d zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    // Test 6: AND
    ex_pc = 32'd20;
    ex_read_data1 = 32'h0000000F;
    ex_read_data2 = 32'h00000003;
    ex_imm = 32'd0;
    ex_funct3 = 3'b111;
    ex_funct7 = 7'b0000000;
    ex_ALUSrc = 1'b0;
    ex_ALUOp = 2'b10;
    #10;

    $display("AND: result=%h zero=%b branch_target=%d",
             alu_result, zero, branch_target);

    $finish;
end

endmodule