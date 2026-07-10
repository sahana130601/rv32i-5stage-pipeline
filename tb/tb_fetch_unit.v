`timescale 1ns/1ps

module tb_fetch_unit;

reg clk;
reg reset;
reg stall;

wire [31:0] pc_current;
wire [31:0] instruction;

fetch_unit dut(
    .clk(clk),
    .reset(reset),
    .stall(stall),
    .pc_current(pc_current),
    .instruction(instruction)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Test sequence
initial begin
    $dumpfile("fetch_unit.vcd");
    $dumpvars(0, tb_fetch_unit);

    reset = 1;
    stall = 0;

    #10;
    reset = 0;
 
    #50;

    stall = 1;
    #20;

    stall = 0;
    #30;

    $finish;
end

// Print values in terminal
initial begin
    $monitor("time=%0t reset=%b stall=%b pc=%h instruction=%h",
             $time, reset, stall, pc_current, instruction);
end

endmodule