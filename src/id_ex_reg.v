module id_ex_reg(
    input  wire        clk,
    input  wire        reset,
    input  wire        flush,

    // Data from ID stage
    input  wire [31:0] id_pc,
    input  wire [31:0] id_pc_plus_4,
    input  wire [31:0] id_read_data1,
    input  wire [31:0] id_read_data2,
    input  wire [31:0] id_imm,

    input  wire [4:0]  id_rs1,
    input  wire [4:0]  id_rs2,
    input  wire [4:0]  id_rd,

    input  wire [2:0]  id_funct3,
    input  wire [6:0]  id_funct7,
    input  wire [6:0] id_opcode,

    // Control signals from ID stage
    input  wire        id_RegWrite,
    input  wire        id_ALUSrc,
    input  wire        id_MemRead,
    input  wire        id_MemWrite,
    input  wire        id_MemToReg,
    input  wire        id_Branch,
    input  wire        id_Jump,
    input  wire [1:0]  id_ALUOp,

    // Data to EX stage
    output reg  [31:0] ex_pc,
    output reg  [31:0] ex_pc_plus_4,
    output reg  [31:0] ex_read_data1,
    output reg  [31:0] ex_read_data2,
    output reg  [31:0] ex_imm,

    output reg  [4:0]  ex_rs1,
    output reg  [4:0]  ex_rs2,
    output reg  [4:0]  ex_rd,

    output reg  [2:0]  ex_funct3,
    output reg  [6:0]  ex_funct7,
    output reg  [6:0]  ex_opcode,


    // Control signals to EX stage
    output reg         ex_RegWrite,
    output reg         ex_ALUSrc,
    output reg         ex_MemRead,
    output reg         ex_MemWrite,
    output reg         ex_MemToReg,
    output reg         ex_Branch,
    output reg         ex_Jump,
    output reg  [1:0]  ex_ALUOp
);

always @(posedge clk) begin
    if (reset || flush) begin
        ex_pc         <= 32'b0;
        ex_pc_plus_4  <= 32'b0;
        ex_read_data1 <= 32'b0;
        ex_read_data2 <= 32'b0;
        ex_imm        <= 32'b0;

        ex_rs1        <= 5'b0;
        ex_rs2        <= 5'b0;
        ex_rd         <= 5'b0;

        ex_funct3     <= 3'b0;
        ex_funct7     <= 7'b0;

        ex_RegWrite   <= 1'b0;
        ex_ALUSrc     <= 1'b0;
        ex_MemRead    <= 1'b0;
        ex_MemWrite   <= 1'b0;
        ex_MemToReg   <= 1'b0;
        ex_Branch     <= 1'b0;
        ex_Jump       <= 1'b0;
        ex_ALUOp      <= 2'b0;
        ex_opcode     <= 7'b0;
    end
    else begin
        ex_pc         <= id_pc;
        ex_pc_plus_4 <= id_pc_plus_4;
        ex_read_data1 <= id_read_data1;
        ex_read_data2 <= id_read_data2;
        ex_imm        <= id_imm;

        ex_rs1        <= id_rs1;
        ex_rs2        <= id_rs2;
        ex_rd         <= id_rd;

        ex_funct3     <= id_funct3;
        ex_funct7     <= id_funct7;
        ex_opcode     <= id_opcode;
        ex_RegWrite   <= id_RegWrite;
        ex_ALUSrc     <= id_ALUSrc;
        ex_MemRead    <= id_MemRead;
        ex_MemWrite   <= id_MemWrite;
        ex_MemToReg   <= id_MemToReg;
        ex_Branch     <= id_Branch;
        ex_Jump       <= id_Jump;
        ex_ALUOp      <= id_ALUOp;
    end
end

endmodule