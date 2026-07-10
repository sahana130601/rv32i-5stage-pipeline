`timescale 1ns/1ps

module tb_register_file;

reg clk;
reg reg_write;

reg [4:0] rs1;
reg [4:0] rs2;
reg [4:0] rd;

reg [31:0] write_data;

wire [31:0] read_data1;
wire [31:0] read_data2;

register_file dut(
    .clk(clk),
    .reg_write(reg_write),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .write_data(write_data),
    .read_data1(read_data1),
    .read_data2(read_data2)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Test sequence
initial begin
    $dumpfile("register_file.vcd");
    $dumpvars(0, tb_register_file);

    // Initial values
    reg_write = 0;
    rs1 = 5'd0;
    rs2 = 5'd0;
    rd = 5'd0;
    write_data = 32'd0;

    #10;

    // Write 5 into x1
    reg_write = 1;
    rd = 5'd1;
    write_data = 32'd5;
    #10;

    // Write 10 into x2
    rd = 5'd2;
    write_data = 32'd10;
    #10;

    // Read x1 and x2
    reg_write = 0;
    rs1 = 5'd1;
    rs2 = 5'd2;
    #10;

    $display("x1=%d x2=%d", read_data1, read_data2);

    // Try to write 99 into x0
    reg_write = 1;
    rd = 5'd0;
    write_data = 32'd99;
    #10;

    // Read x0 and x1
    reg_write = 0;
    rs1 = 5'd0;
    rs2 = 5'd1;
    #10;

    $display("x0=%d x1=%d", read_data1, read_data2);

    // Write 25 into x3
    reg_write = 1;
    rd = 5'd3;
    write_data = 32'd25;
    #10;

    // Read x3 and x2
    reg_write = 0;
    rs1 = 5'd3;
    rs2 = 5'd2;
    #10;

    $display("x3=%d x2=%d", read_data1, read_data2);

    $finish;
end

// Monitor values
initial begin
    $monitor("time=%0t reg_write=%b rd=%d write_data=%d rs1=%d rs2=%d read1=%d read2=%d",
             $time, reg_write, rd, write_data, rs1, rs2, read_data1, read_data2);
end

endmodule