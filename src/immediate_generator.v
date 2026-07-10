module immediate_generator(
    input  wire [31:0] instruction,
    output reg  [31:0] imm_out
);

wire [6:0] opcode;

assign opcode = instruction[6:0];

always @(*) begin
    case (opcode)

        7'b0010011: begin
            // I-type: addi, andi, ori, etc.
            imm_out = {{20{instruction[31]}}, instruction[31:20]};
        end

        7'b0000011: begin
            // I-type: load, e.g. lw
            imm_out = {{20{instruction[31]}}, instruction[31:20]};
        end

        7'b1100111: begin
            // I-type: jalr
            imm_out = {{20{instruction[31]}}, instruction[31:20]};
        end

        7'b0100011: begin
            // S-type: store, e.g. sw
            imm_out = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
        end

        7'b1100011: begin
            // B-type: branch, e.g. beq, bne
            imm_out = {{19{instruction[31]}}, instruction[31], instruction[7],
                       instruction[30:25], instruction[11:8], 1'b0};
        end

        7'b0110111: begin
            // U-type: lui
            imm_out = {instruction[31:12], 12'b0};
        end

        7'b0010111: begin
            // U-type: auipc
            imm_out = {instruction[31:12], 12'b0};
        end

        7'b1101111: begin
            // J-type: jal
            imm_out = {{11{instruction[31]}}, instruction[31], instruction[19:12],
                       instruction[20], instruction[30:21], 1'b0};
        end

        default: begin
            imm_out = 32'b0;
        end

    endcase
end

endmodule