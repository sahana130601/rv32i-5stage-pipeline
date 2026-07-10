`timescale 1ns/1ps

module tb_alu;

reg  [31:0] a;
reg  [31:0] b;
reg  [3:0]  ALUControl;

wire [31:0] result;
wire        zero;

alu dut(
    .a(a),
    .b(b),
    .ALUControl(ALUControl),
    .result(result),
    .zero(zero)
);

initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, tb_alu);

    // ADD: 10 + 5 = 15
    a = 32'd10;
    b = 32'd5;
    ALUControl = 4'b0000;
    #10;
    $display("ADD: a=%d b=%d result=%d zero=%b", a, b, result, zero);

    // SUB: 10 - 5 = 5
    a = 32'd10;
    b = 32'd5;
    ALUControl = 4'b0001;
    #10;
    $display("SUB: a=%d b=%d result=%d zero=%b", a, b, result, zero);

    // SUB: 10 - 10 = 0, zero should be 1
    a = 32'd10;
    b = 32'd10;
    ALUControl = 4'b0001;
    #10;
    $display("SUB ZERO: a=%d b=%d result=%d zero=%b", a, b, result, zero);

    // AND
    a = 32'h0000000F;
    b = 32'h00000003;
    ALUControl = 4'b0010;
    #10;
    $display("AND: a=%h b=%h result=%h zero=%b", a, b, result, zero);

    // OR
    a = 32'h0000000C;
    b = 32'h00000003;
    ALUControl = 4'b0011;
    #10;
    $display("OR: a=%h b=%h result=%h zero=%b", a, b, result, zero);

    // XOR
    a = 32'h0000000F;
    b = 32'h00000005;
    ALUControl = 4'b0100;
    #10;
    $display("XOR: a=%h b=%h result=%h zero=%b", a, b, result, zero);

    // SLT: 5 < 10, result should be 1
    a = 32'd5;
    b = 32'd10;
    ALUControl = 4'b0101;
    #10;
    $display("SLT TRUE: a=%d b=%d result=%d zero=%b", a, b, result, zero);

    // SLT: 20 < 10, result should be 0
    a = 32'd20;
    b = 32'd10;
    ALUControl = 4'b0101;
    #10;
    $display("SLT FALSE: a=%d b=%d result=%d zero=%b", a, b, result, zero);

    $finish;
end

endmodule