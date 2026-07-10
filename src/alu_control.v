module alu_control(
    input  wire [1:0] ALUOp,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,

    output reg  [3:0] ALUControl
);

always @(*) begin
    case (ALUOp)

        2'b00: begin
            // Used for lw/sw address calculation
            ALUControl = 4'b0000;   // ADD
        end

        2'b01: begin
            // Used for branch comparison
            ALUControl = 4'b0001;   // SUB
        end

        2'b10: begin
            // R-type instructions
            case (funct3)

                3'b000: begin
                    if (funct7 == 7'b0100000)
                        ALUControl = 4'b0001;   // SUB
                    else
                        ALUControl = 4'b0000;   // ADD
                end

                3'b111: begin
                    ALUControl = 4'b0010;       // AND
                end

                3'b110: begin
                    ALUControl = 4'b0011;       // OR
                end

                3'b100: begin
                    ALUControl = 4'b0100;       // XOR
                end

                3'b010: begin
                    ALUControl = 4'b0101;       // SLT
                end

                default: begin
                    ALUControl = 4'b0000;       // Default ADD
                end

            endcase
        end

        2'b11: begin
            // I-type arithmetic instructions
            case (funct3)

                3'b000: begin
                    ALUControl = 4'b0000;       // ADDI
                end

                3'b111: begin
                    ALUControl = 4'b0010;       // ANDI
                end

                3'b110: begin
                    ALUControl = 4'b0011;       // ORI
                end

                3'b100: begin
                    ALUControl = 4'b0100;       // XORI
                end

                3'b010: begin
                    ALUControl = 4'b0101;       // SLTI
                end

                default: begin
                    ALUControl = 4'b0000;       // Default ADD
                end

            endcase
        end

        default: begin
            ALUControl = 4'b0000;               // Default ADD
        end

    endcase
end

endmodule