module pc(
    input wire clk,
    input wire reset,
    input wire stall,
    input wire [31:0] pc_next,
    output reg [31:0] pc_current
);

always @(posedge clk)begin
    if (reset) 
        pc_current <= 32'b0; // Reset PC to 0 on reset
    else if (!stall)
        pc_current <= pc_next; // Update PC to the next value on clock edge
end

endmodule