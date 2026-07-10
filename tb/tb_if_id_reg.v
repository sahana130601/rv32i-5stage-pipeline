`timescale 1ns/1ps

module tb_if_id_reg;

reg clk;
reg reset;
reg stall;
reg flush;

reg  [31:0] if_pc;
reg  [31:0] if_instruction;

wire [31:0] id_pc;
wire [31:0] id_instruction;

if_id_reg dut(
    .clk(clk),
    .reset(reset),
    .stall(stall),
    .flush(flush),
    .if_pc(if_pc),
    .if_instruction(if_instruction),
    .id_pc(id_pc),
    .id_instruction(id_instruction)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Test sequence
initial begin
    $dumpfile("if_id_reg.vcd");
    $dumpvars(0, tb_if_id_reg);

    // Initial values
    reset = 1;
    stall = 0;
    flush = 0;
    if_pc = 32'd0;
    if_instruction = 32'h00000013;

    #10;

    // Normal operation: first instruction
    reset = 0;
    if_pc = 32'd0;
    if_instruction = 32'h00500093;   // addi x1, x0, 5

    #10;

    // Normal operation: second instruction
    if_pc = 32'd4;
    if_instruction = 32'h00a00113;   // addi x2, x0, 10

    #10;

    // Stall: ID output should hold old value
    stall = 1;
    if_pc = 32'd8;
    if_instruction = 32'h002081b3;   // add x3, x1, x2

    #10;

    // Remove stall: now new value can pass
    stall = 0;

    #10;

    // Flush: ID output should become NOP
    flush = 1;

    #10;

    // Back to normal
    flush = 0;
    if_pc = 32'd12;
    if_instruction = 32'h00000013;   // NOP

    #10;

    $finish;
end

// Print values
initial begin
    $monitor("time=%0t reset=%b stall=%b flush=%b if_pc=%h if_inst=%h id_pc=%h id_inst=%h",
             $time, reset, stall, flush, if_pc, if_instruction, id_pc, id_instruction);
end

endmodule