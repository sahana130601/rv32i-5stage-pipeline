module data_memory(
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,

    input  wire [31:0] address,
    input  wire [31:0] write_data,

    output wire [31:0] read_data
);

reg [31:0] memory [0:255];

integer i;

initial begin
    for (i = 0; i < 256; i = i + 1) begin
        memory[i] = 32'b0;
    end

    // Test value for lw
    memory[0] = 32'd25;
end

// Read operation
assign read_data = (MemRead) ? memory[address[31:2]] : 32'b0;

// Write operation
always @(posedge clk) begin
    if (MemWrite) begin
        memory[address[31:2]] <= write_data;
    end
end

endmodule