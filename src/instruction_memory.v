module instruction_memory(
    input  wire [31:0] address,
    output wire [31:0] instruction
);

reg [31:0] memory [0:255];

integer i;

initial begin
    for (i = 0; i < 256; i = i + 1) begin
        memory[i] = 32'h00000013;   // NOP
    end

    $readmemh("programs/mnist_accelerator.hex", memory);
end

assign instruction = memory[address[31:2]];

endmodule