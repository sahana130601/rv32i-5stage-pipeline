`timescale 1ns/1ps

module tb_mem_wb_reg;

reg clk;
reg reset;
reg flush;

// MEM stage inputs
reg [31:0] mem_read_data;
reg [31:0] mem_alu_result;
reg [4:0]  mem_rd;

reg mem_RegWrite;
reg mem_MemToReg;

// WB stage outputs
wire [31:0] wb_read_data;
wire [31:0] wb_alu_result;
wire [4:0]  wb_rd;

wire wb_RegWrite;
wire wb_MemToReg;

mem_wb_reg dut(
    .clk(clk),
    .reset(reset),
    .flush(flush),

    .mem_read_data(mem_read_data),
    .mem_alu_result(mem_alu_result),
    .mem_rd(mem_rd),

    .mem_RegWrite(mem_RegWrite),
    .mem_MemToReg(mem_MemToReg),

    .wb_read_data(wb_read_data),
    .wb_alu_result(wb_alu_result),
    .wb_rd(wb_rd),

    .wb_RegWrite(wb_RegWrite),
    .wb_MemToReg(wb_MemToReg)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("mem_wb_reg.vcd");
    $dumpvars(0, tb_mem_wb_reg);

    // Initial reset
    reset = 1;
    flush = 0;

    mem_read_data  = 32'd0;
    mem_alu_result = 32'd0;
    mem_rd         = 5'd0;

    mem_RegWrite = 0;
    mem_MemToReg = 0;

    #10;

    // R-type instruction: add x3, x1, x2
    // Write ALU result 15 to x3
    reset = 0;

    mem_read_data  = 32'd0;
    mem_alu_result = 32'd15;
    mem_rd         = 5'd3;

    mem_RegWrite = 1;
    mem_MemToReg = 0;

    #10;

    // Load instruction: lw x4, 0(x1)
    // Write memory read data 100 to x4
    mem_read_data  = 32'd100;
    mem_alu_result = 32'd200;
    mem_rd         = 5'd4;

    mem_RegWrite = 1;
    mem_MemToReg = 1;

    #10;

    // Store instruction: sw x2, 0(x1)
    // No register write
    mem_read_data  = 32'd0;
    mem_alu_result = 32'd300;
    mem_rd         = 5'd0;

    mem_RegWrite = 0;
    mem_MemToReg = 0;

    #10;

    // Flush test
    flush = 1;
    #10;

    // Back to normal ALU instruction
    flush = 0;

    mem_read_data  = 32'd0;
    mem_alu_result = 32'd25;
    mem_rd         = 5'd5;

    mem_RegWrite = 1;
    mem_MemToReg = 0;

    #10;

    $finish;
end

initial begin
    $monitor("time=%0t reset=%b flush=%b mem_read=%d wb_read=%d mem_alu=%d wb_alu=%d mem_rd=%d wb_rd=%d mem_RegWrite=%b wb_RegWrite=%b mem_MemToReg=%b wb_MemToReg=%b",
             $time, reset, flush,
             mem_read_data, wb_read_data,
             mem_alu_result, wb_alu_result,
             mem_rd, wb_rd,
             mem_RegWrite, wb_RegWrite,
             mem_MemToReg, wb_MemToReg);
end

endmodule