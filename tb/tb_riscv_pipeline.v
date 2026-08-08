`timescale 1ns/1ps

module tb_riscv_pipeline;

reg clk;
reg reset;

wire [31:0] debug_pc;
wire [31:0] debug_instruction;
wire [31:0] debug_write_data;
wire [4:0]  debug_wb_rd;
wire        debug_wb_RegWrite;
wire        debug_stall;

riscv_pipeline dut(
    .clk(clk),
    .reset(reset),

    .debug_pc(debug_pc),
    .debug_instruction(debug_instruction),
    .debug_write_data(debug_write_data),
    .debug_wb_rd(debug_wb_rd),
    .debug_wb_RegWrite(debug_wb_RegWrite),
    .debug_stall(debug_stall)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Test sequence
initial begin
    $dumpfile("riscv_pipeline.vcd");
    $dumpvars(0, tb_riscv_pipeline);

    reset = 1;
    #10;

    reset = 0;

    // Run processor for some cycles
    #100000;

    $finish;
end

// Print useful debug values
initial begin
    $monitor("time=%0t reset=%b pc=%h instruction=%h wb_rd=%d wb_write_data=%d wb_RegWrite=%b stall=%b",
             $time,
             reset,
             debug_pc,
             debug_instruction,
             debug_wb_rd,
             debug_write_data,
             debug_wb_RegWrite,
             debug_stall);
end

endmodule