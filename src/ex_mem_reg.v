module ex_mem_reg(
    input  wire        clk,
    input  wire        reset,
    input  wire        flush,

    // Data from EX stage
    input  wire [31:0] ex_branch_target,
    input  wire [31:0] ex_pc_plus_4,
    input  wire        ex_zero,
    input  wire [31:0] ex_alu_result,
    input  wire [31:0] ex_read_data2,
    input  wire [4:0]  ex_rd,

    // Control signals from EX stage
    input  wire        ex_RegWrite,
    input  wire        ex_MemRead,
    input  wire        ex_MemWrite,
    input  wire        ex_MemToReg,
    input  wire        ex_Branch,
    input  wire        ex_Jump,
    input wire   [2:0] ex_funct3,

    // Data to MEM stage
    output reg  [31:0] mem_branch_target,
    output reg  [31:0] mem_pc_plus_4,
    output reg         mem_zero,
    output reg  [31:0] mem_alu_result,
    output reg  [31:0] mem_read_data2,
    output reg  [4:0]  mem_rd,

    // Control signals to MEM stage
    output reg         mem_RegWrite,
    output reg         mem_MemRead,
    output reg         mem_MemWrite,
    output reg         mem_MemToReg,
    output reg         mem_Branch,
    output reg         mem_Jump,
    output reg  [2:0]  mem_funct3
);

always @(posedge clk) begin
    if (reset || flush) begin
        mem_branch_target <= 32'b0;
        mem_pc_plus_4     <= 32'b0;
        mem_zero          <= 1'b0;
        mem_alu_result    <= 32'b0;
        mem_read_data2    <= 32'b0;
        mem_rd            <= 5'b0;

        mem_RegWrite      <= 1'b0;
        mem_MemRead       <= 1'b0;
        mem_MemWrite      <= 1'b0;
        mem_MemToReg      <= 1'b0;
        mem_Branch        <= 1'b0;
        mem_Jump          <= 1'b0;
        mem_funct3        <= 3'b0;
    end
    else begin
        mem_branch_target <= ex_branch_target;
        mem_pc_plus_4     <= ex_pc_plus_4;
        mem_zero          <= ex_zero;
        mem_alu_result    <= ex_alu_result;
        mem_read_data2    <= ex_read_data2;
        mem_rd            <= ex_rd;

        mem_RegWrite      <= ex_RegWrite;
        mem_MemRead       <= ex_MemRead;
        mem_MemWrite      <= ex_MemWrite;
        mem_MemToReg      <= ex_MemToReg;
        mem_Branch        <= ex_Branch;
        mem_Jump          <= ex_Jump;
        mem_funct3        <= ex_funct3;
    end
end

endmodule