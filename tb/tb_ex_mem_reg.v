`timescale 1ns/1ps

module tb_ex_mem_reg;

reg clk;
reg reset;
reg flush;

// EX stage inputs
reg [31:0] ex_branch_target;
reg        ex_zero;
reg [31:0] ex_alu_result;
reg [31:0] ex_read_data2;
reg [4:0]  ex_rd;

reg ex_RegWrite;
reg ex_MemRead;
reg ex_MemWrite;
reg ex_MemToReg;
reg ex_Branch;
reg ex_Jump;

// MEM stage outputs
wire [31:0] mem_branch_target;
wire        mem_zero;
wire [31:0] mem_alu_result;
wire [31:0] mem_read_data2;
wire [4:0]  mem_rd;

wire mem_RegWrite;
wire mem_MemRead;
wire mem_MemWrite;
wire mem_MemToReg;
wire mem_Branch;
wire mem_Jump;

ex_mem_reg dut(
    .clk(clk),
    .reset(reset),
    .flush(flush),

    .ex_branch_target(ex_branch_target),
    .ex_zero(ex_zero),
    .ex_alu_result(ex_alu_result),
    .ex_read_data2(ex_read_data2),
    .ex_rd(ex_rd),

    .ex_RegWrite(ex_RegWrite),
    .ex_MemRead(ex_MemRead),
    .ex_MemWrite(ex_MemWrite),
    .ex_MemToReg(ex_MemToReg),
    .ex_Branch(ex_Branch),
    .ex_Jump(ex_Jump),

    .mem_branch_target(mem_branch_target),
    .mem_zero(mem_zero),
    .mem_alu_result(mem_alu_result),
    .mem_read_data2(mem_read_data2),
    .mem_rd(mem_rd),

    .mem_RegWrite(mem_RegWrite),
    .mem_MemRead(mem_MemRead),
    .mem_MemWrite(mem_MemWrite),
    .mem_MemToReg(mem_MemToReg),
    .mem_Branch(mem_Branch),
    .mem_Jump(mem_Jump)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("ex_mem_reg.vcd");
    $dumpvars(0, tb_ex_mem_reg);

    // Initial reset
    reset = 1;
    flush = 0;

    ex_branch_target = 32'd0;
    ex_zero = 0;
    ex_alu_result = 32'd0;
    ex_read_data2 = 32'd0;
    ex_rd = 5'd0;

    ex_RegWrite = 0;
    ex_MemRead  = 0;
    ex_MemWrite = 0;
    ex_MemToReg = 0;
    ex_Branch   = 0;
    ex_Jump     = 0;

    #10;

    // Normal R-type result: add x3, x1, x2
    reset = 0;

    ex_branch_target = 32'd0;
    ex_zero = 0;
    ex_alu_result = 32'd15;
    ex_read_data2 = 32'd10;
    ex_rd = 5'd3;

    ex_RegWrite = 1;
    ex_MemRead  = 0;
    ex_MemWrite = 0;
    ex_MemToReg = 0;
    ex_Branch   = 0;
    ex_Jump     = 0;

    #10;

    // Store instruction: sw x2, 0(x1)
    ex_branch_target = 32'd0;
    ex_zero = 0;
    ex_alu_result = 32'd100;       // memory address
    ex_read_data2 = 32'd55;        // data to store
    ex_rd = 5'd0;

    ex_RegWrite = 0;
    ex_MemRead  = 0;
    ex_MemWrite = 1;
    ex_MemToReg = 0;
    ex_Branch   = 0;
    ex_Jump     = 0;

    #10;

    // Branch instruction: beq x1, x2, label
    ex_branch_target = 32'd40;
    ex_zero = 1;
    ex_alu_result = 32'd0;
    ex_read_data2 = 32'd10;
    ex_rd = 5'd0;

    ex_RegWrite = 0;
    ex_MemRead  = 0;
    ex_MemWrite = 0;
    ex_MemToReg = 0;
    ex_Branch   = 1;
    ex_Jump     = 0;

    #10;

    // Flush test
    flush = 1;
    #10;

    // Back to normal load instruction
    flush = 0;

    ex_branch_target = 32'd0;
    ex_zero = 0;
    ex_alu_result = 32'd200;       // memory address
    ex_read_data2 = 32'd0;
    ex_rd = 5'd4;

    ex_RegWrite = 1;
    ex_MemRead  = 1;
    ex_MemWrite = 0;
    ex_MemToReg = 1;
    ex_Branch   = 0;
    ex_Jump     = 0;

    #10;

    $finish;
end

initial begin
    $monitor("time=%0t reset=%b flush=%b ex_alu=%d mem_alu=%d ex_rd=%d mem_rd=%d ex_RegWrite=%b mem_RegWrite=%b ex_MemWrite=%b mem_MemWrite=%b",
             $time, reset, flush, ex_alu_result, mem_alu_result, ex_rd, mem_rd,
             ex_RegWrite, mem_RegWrite, ex_MemWrite, mem_MemWrite);
end

endmodule