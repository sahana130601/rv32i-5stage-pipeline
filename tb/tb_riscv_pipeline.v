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
reg [31:0] cycle_count;
reg inference_started;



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
// -------------------------------------------------
// Cycle counter
// -------------------------------------------------

always @(posedge clk) begin

    if (reset) begin
        cycle_count <= 0;
        inference_started <= 0;
    end

    else begin

        // Count once the START instruction reaches
        // the memory-mapped accelerator address
        if (!inference_started &&
            debug_pc == 32'h00000020) begin

            inference_started <= 1;
            cycle_count <= 0;
        end

        else if (inference_started) begin
            cycle_count <= cycle_count + 1;
        end

    end

end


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

always @(posedge clk) begin

    if (!reset &&
        inference_started &&
        debug_wb_RegWrite &&
        debug_wb_rd == 5'd3) begin

        $display("");
        $display("----------------------------------------");
        $display("RV32I + Accelerator end-to-end cycles = %0d",
                 cycle_count);
        $display("Predicted digit = %0d",
                 debug_write_data);
        $display("----------------------------------------");

    end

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