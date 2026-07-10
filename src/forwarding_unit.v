module forwarding_unit(
    // Source registers of instruction currently in EX stage
    input  wire [4:0] ex_rs1,
    input  wire [4:0] ex_rs2,

    // Destination register of instruction in MEM stage
    input  wire [4:0] mem_rd,
    input  wire       mem_RegWrite,

    // Destination register of instruction in WB stage
    input  wire [4:0] wb_rd,
    input  wire       wb_RegWrite,

    // Forwarding control outputs
    output reg  [1:0] ForwardA,
    output reg  [1:0] ForwardB
);

always @(*) begin
    // Default: no forwarding
    ForwardA = 2'b00;
    ForwardB = 2'b00;

    // Forward to ALU input A from MEM stage
    if (mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs1)) begin
        ForwardA = 2'b10;
    end

    // Forward to ALU input B from MEM stage
    if (mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs2)) begin
        ForwardB = 2'b10;
    end

    // Forward to ALU input A from WB stage
    // Only if MEM stage is not already forwarding
    if (wb_RegWrite && (wb_rd != 5'd0) &&
        !(mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs1)) &&
        (wb_rd == ex_rs1)) begin
        ForwardA = 2'b01;
    end

    // Forward to ALU input B from WB stage
    // Only if MEM stage is not already forwarding
    if (wb_RegWrite && (wb_rd != 5'd0) &&
        !(mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs2)) &&
        (wb_rd == ex_rs2)) begin
        ForwardB = 2'b01;
    end
end

endmodule