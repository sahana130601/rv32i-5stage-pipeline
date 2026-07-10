module alu(
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  ALUControl,

    output reg  [31:0] result,
    output wire        zero
);

always @(*) begin
    case (ALUControl)

        4'b0000: begin
            result = a + b;          // ADD
        end

        4'b0001: begin
            result = a - b;          // SUB
        end

        4'b0010: begin
            result = a & b;          // AND
        end

        4'b0011: begin
            result = a | b;          // OR
        end

        4'b0100: begin
            result = a ^ b;          // XOR
        end

        4'b0101: begin
            result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;  // SLT
        end

        default: begin
            result = 32'b0;
        end

    endcase
end

assign zero = (result == 32'b0);

endmodule