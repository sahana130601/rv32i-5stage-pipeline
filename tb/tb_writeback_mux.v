`timescale 1ns/1ps

module tb_writeback_mux;

reg  [31:0] wb_read_data;
reg  [31:0] wb_alu_result;
reg         wb_MemToReg;

wire [31:0] write_data;

writeback_mux dut(
    .wb_read_data(wb_read_data),
    .wb_alu_result(wb_alu_result),
    .wb_MemToReg(wb_MemToReg),
    .write_data(write_data)
);

initial begin
    $dumpfile("writeback_mux.vcd");
    $dumpvars(0, tb_writeback_mux);

    // Test 1: R-type instruction
    // MemToReg = 0, so write_data should be ALU result
    wb_read_data  = 32'd100;
    wb_alu_result = 32'd15;
    wb_MemToReg   = 1'b0;
    #10;

    $display("R-type: wb_MemToReg=%b wb_read_data=%d wb_alu_result=%d write_data=%d",
             wb_MemToReg, wb_read_data, wb_alu_result, write_data);

    // Test 2: Load instruction
    // MemToReg = 1, so write_data should be memory read data
    wb_read_data  = 32'd100;
    wb_alu_result = 32'd200;
    wb_MemToReg   = 1'b1;
    #10;

    $display("Load: wb_MemToReg=%b wb_read_data=%d wb_alu_result=%d write_data=%d",
             wb_MemToReg, wb_read_data, wb_alu_result, write_data);

    // Test 3: Another ALU result
    wb_read_data  = 32'd55;
    wb_alu_result = 32'd25;
    wb_MemToReg   = 1'b0;
    #10;

    $display("ALU again: wb_MemToReg=%b wb_read_data=%d wb_alu_result=%d write_data=%d",
             wb_MemToReg, wb_read_data, wb_alu_result, write_data);

    $finish;
end

endmodule