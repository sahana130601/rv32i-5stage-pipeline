module if_id_reg(
    input  wire        clk,
    input  wire        reset,
    input  wire        stall,
    input  wire        flush,

    input  wire [31:0] if_pc,
    input  wire [31:0] if_pc_plus_4,
    input  wire [31:0] if_instruction,

    output reg  [31:0] id_pc,
    output reg  [31:0] id_pc_plus_4,
    output reg  [31:0] id_instruction
);

always @(posedge clk) begin
    if (reset) begin
        id_pc          <= 32'b0;
        id_pc_plus_4   <= 32'b0;
        id_instruction <= 32'h00000013;   // NOP
    end
    else if (flush) begin
        id_pc          <= 32'b0;
        id_pc_plus_4   <= 32'b0;
        id_instruction <= 32'h00000013;   // NOP
    end
    else if (!stall) begin
        id_pc          <= if_pc;
        id_pc_plus_4   <= if_pc_plus_4;
        id_instruction <= if_instruction;
    end
end

endmodule