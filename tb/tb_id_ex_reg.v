`timescale 1ns/1ps

module tb_id_ex_reg;

reg clk;
reg reset;
reg flush;

// ID stage inputs
reg [31:0] id_pc;
reg [31:0] id_read_data1;
reg [31:0] id_read_data2;
reg [31:0] id_imm;

reg [4:0] id_rs1;
reg [4:0] id_rs2;
reg [4:0] id_rd;

reg [2:0] id_funct3;
reg [6:0] id_funct7;

reg id_RegWrite;
reg id_ALUSrc;
reg id_MemRead;
reg id_MemWrite;
reg id_MemToReg;
reg id_Branch;
reg id_Jump;
reg [1:0] id_ALUOp;

// EX stage outputs
wire [31:0] ex_pc;
wire [31:0] ex_read_data1;
wire [31:0] ex_read_data2;
wire [31:0] ex_imm;

wire [4:0] ex_rs1;
wire [4:0] ex_rs2;
wire [4:0] ex_rd;

wire [2:0] ex_funct3;
wire [6:0] ex_funct7;

wire ex_RegWrite;
wire ex_ALUSrc;
wire ex_MemRead;
wire ex_MemWrite;
wire ex_MemToReg;
wire ex_Branch;
wire ex_Jump;
wire [1:0] ex_ALUOp;

id_ex_reg dut(
    .clk(clk),
    .reset(reset),
    .flush(flush),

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
    .ex_ALUOp(ex_ALUOp)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Test sequence
initial begin
    $dumpfile("id_ex_reg.vcd");
    $dumpvars(0, tb_id_ex_reg);

    // Initial reset
    reset = 1;
    flush = 0;

    id_pc = 32'd0;
    id_read_data1 = 32'd0;
    id_read_data2 = 32'd0;
    id_imm = 32'd0;

    id_rs1 = 5'd0;
    id_rs2 = 5'd0;
    id_rd  = 5'd0;

    id_funct3 = 3'b000;
    id_funct7 = 7'b0000000;

    id_RegWrite = 0;
    id_ALUSrc   = 0;
    id_MemRead  = 0;
    id_MemWrite = 0;
    id_MemToReg = 0;
    id_Branch   = 0;
    id_Jump     = 0;
    id_ALUOp    = 2'b00;

    #10;

    // Normal instruction: addi x1, x0, 5
    reset = 0;

    id_pc = 32'd0;
    id_read_data1 = 32'd0;
    id_read_data2 = 32'd0;
    id_imm = 32'd5;

    id_rs1 = 5'd0;
    id_rs2 = 5'd0;
    id_rd  = 5'd1;

    id_funct3 = 3'b000;
    id_funct7 = 7'b0000000;

    id_RegWrite = 1;
    id_ALUSrc   = 1;
    id_MemRead  = 0;
    id_MemWrite = 0;
    id_MemToReg = 0;
    id_Branch   = 0;
    id_Jump     = 0;
    id_ALUOp    = 2'b11;

    #10;

    // Another instruction: add x3, x1, x2
    id_pc = 32'd4;
    id_read_data1 = 32'd5;
    id_read_data2 = 32'd10;
    id_imm = 32'd0;

    id_rs1 = 5'd1;
    id_rs2 = 5'd2;
    id_rd  = 5'd3;

    id_funct3 = 3'b000;
    id_funct7 = 7'b0000000;

    id_RegWrite = 1;
    id_ALUSrc   = 0;
    id_MemRead  = 0;
    id_MemWrite = 0;
    id_MemToReg = 0;
    id_Branch   = 0;
    id_Jump     = 0;
    id_ALUOp    = 2'b10;

    #10;

    // Flush test
    flush = 1;
    #10;

    // Back to normal
    flush = 0;

    id_pc = 32'd8;
    id_read_data1 = 32'd20;
    id_read_data2 = 32'd30;
    id_imm = 32'd0;

    id_rs1 = 5'd4;
    id_rs2 = 5'd5;
    id_rd  = 5'd6;

    id_funct3 = 3'b000;
    id_funct7 = 7'b0000000;

    id_RegWrite = 1;
    id_ALUSrc   = 0;
    id_MemRead  = 0;
    id_MemWrite = 0;
    id_MemToReg = 0;
    id_Branch   = 0;
    id_Jump     = 0;
    id_ALUOp    = 2'b10;

    #10;

    $finish;
end

initial begin
    $monitor("time=%0t reset=%b flush=%b id_pc=%h ex_pc=%h id_rd=%d ex_rd=%d id_ALUOp=%b ex_ALUOp=%b",
             $time, reset, flush, id_pc, ex_pc, id_rd, ex_rd, id_ALUOp, ex_ALUOp);
end

endmodule