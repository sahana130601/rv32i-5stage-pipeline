`timescale 1ns/1ps

module tb_data_memory;

reg clk;
reg MemRead;
reg MemWrite;

reg [31:0] address;
reg [31:0] write_data;

wire [31:0] read_data;

data_memory dut(
    .clk(clk),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .address(address),
    .write_data(write_data),
    .read_data(read_data)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("data_memory.vcd");
    $dumpvars(0, tb_data_memory);

    // Initial values
    MemRead = 0;
    MemWrite = 0;
    address = 32'd0;
    write_data = 32'd0;

    #10;

    // Write 55 to address 0
    address = 32'd0;
    write_data = 32'd55;
    MemWrite = 1;
    MemRead = 0;
    #10;

    // Stop writing
    MemWrite = 0;
    #10;

    // Read from address 0
    address = 32'd0;
    MemRead = 1;
    #10;
    $display("Read address 0: read_data=%d", read_data);

    // Write 100 to address 4
    MemRead = 0;
    address = 32'd4;
    write_data = 32'd100;
    MemWrite = 1;
    #10;

    // Stop writing
    MemWrite = 0;
    #10;

    // Read from address 4
    address = 32'd4;
    MemRead = 1;
    #10;
    $display("Read address 4: read_data=%d", read_data);

    // Read disabled test
    MemRead = 0;
    #10;
    $display("MemRead disabled: read_data=%d", read_data);

    $finish;
end

initial begin
    $monitor("time=%0t MemRead=%b MemWrite=%b address=%d write_data=%d read_data=%d",
             $time, MemRead, MemWrite, address, write_data, read_data);
end

endmodule