module mem_wb_reg(
    input  wire        clk,
    input  wire        reset,
    input  wire        flush,

    // Data from MEM stage
    input  wire [31:0] mem_read_data,
    input  wire [31:0] mem_alu_result,
    input wire  [31:0] mem_pc_plus_4,
    input  wire [4:0]  mem_rd,

    // Control signals from MEM stage
    input  wire        mem_RegWrite,
    input  wire        mem_MemToReg,
    input  wire        mem_Jump,

    // Data to WB stage
    output reg  [31:0] wb_read_data,
    output reg  [31:0] wb_alu_result,
    output reg  [31:0] wb_pc_plus_4,
    output reg  [4:0]  wb_rd,

    // Control signals to WB stage
    output reg         wb_RegWrite,
    output reg         wb_MemToReg,
    output reg         wb_Jump
);

always @(posedge clk) begin
    if (reset || flush) begin
        wb_read_data  <= 32'b0;
        wb_alu_result <= 32'b0;
        wb_pc_plus_4  <= 32'b0;
        wb_rd         <= 5'b0;

        wb_RegWrite   <= 1'b0;
        wb_MemToReg   <= 1'b0;
        wb_Jump       <= 1'b0;
    end
    else begin
        wb_read_data  <= mem_read_data;
        wb_alu_result <= mem_alu_result;
        wb_pc_plus_4  <= mem_pc_plus_4;
        wb_rd         <= mem_rd;

        wb_RegWrite   <= mem_RegWrite;
        wb_MemToReg   <= mem_MemToReg;
        wb_Jump       <= mem_Jump;
    end
end

endmodule