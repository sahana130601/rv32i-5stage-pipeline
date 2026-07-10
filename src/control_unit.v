module control_unit(
    input  wire [6:0] opcode,

    output reg        RegWrite,
    output reg        ALUSrc,
    output reg        MemRead,
    output reg        MemWrite,
    output reg        MemToReg,
    output reg        Branch,
    output reg        Jump,
    output reg [1:0]  ALUOp
);

always @(*) begin
    // Default values
    RegWrite = 1'b0;
    ALUSrc   = 1'b0;
    MemRead  = 1'b0;
    MemWrite = 1'b0;
    MemToReg = 1'b0;
    Branch   = 1'b0;
    Jump     = 1'b0;
    ALUOp    = 2'b00;

    case (opcode)

        7'b0110011: begin
            // R-type: add, sub, and, or, xor, slt
            RegWrite = 1'b1;
            ALUSrc   = 1'b0;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b10;
        end

        7'b0010011: begin
            // I-type arithmetic: addi, andi, ori, xori, slti
            RegWrite = 1'b1;
            ALUSrc   = 1'b1;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b11;
        end

        7'b0000011: begin
            // Load: lw
            RegWrite = 1'b1;
            ALUSrc   = 1'b1;
            MemRead  = 1'b1;
            MemWrite = 1'b0;
            MemToReg = 1'b1;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b00;
        end

        7'b0100011: begin
            // Store: sw
            RegWrite = 1'b0;
            ALUSrc   = 1'b1;
            MemRead  = 1'b0;
            MemWrite = 1'b1;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b00;
        end

        7'b1100011: begin
            // Branch: beq, bne
            RegWrite = 1'b0;
            ALUSrc   = 1'b0;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b1;
            Jump     = 1'b0;
            ALUOp    = 2'b01;
        end

        7'b1101111: begin
            // J-type: jal
            RegWrite = 1'b1;
            ALUSrc   = 1'b0;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b1;
            ALUOp    = 2'b00;
        end

        7'b1100111: begin
            // I-type jump: jalr
            RegWrite = 1'b1;
            ALUSrc   = 1'b1;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b1;
            ALUOp    = 2'b00;
        end

        7'b0110111: begin
            // U-type: lui
            RegWrite = 1'b1;
            ALUSrc   = 1'b1;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b00;
        end

        7'b0010111: begin
            // U-type: auipc
            RegWrite = 1'b1;
            ALUSrc   = 1'b1;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b00;
        end

        default: begin
            // Unknown instruction / NOP safety
            RegWrite = 1'b0;
            ALUSrc   = 1'b0;
            MemRead  = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            Branch   = 1'b0;
            Jump     = 1'b0;
            ALUOp    = 2'b00;
        end

    endcase
end

endmodule