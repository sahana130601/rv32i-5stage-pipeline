`timescale 1ns/1ps

module tb_alu_control;

reg [1:0] ALUOp;
reg [2:0] funct3;
reg [6:0] funct7;

wire [3:0] ALUControl;

alu_control dut(
    .ALUOp(ALUOp),
    .funct3(funct3),
    .funct7(funct7),
    .ALUControl(ALUControl)
);

initial begin
    $dumpfile("alu_control.vcd");
    $dumpvars(0, tb_alu_control);

    // lw/sw: ALUOp = 00 should give ADD
    ALUOp = 2'b00;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    #10;
    $display("lw/sw: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // branch: ALUOp = 01 should give SUB
    ALUOp = 2'b01;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    #10;
    $display("branch: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type ADD
    ALUOp = 2'b10;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    #10;
    $display("R ADD: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type SUB
    ALUOp = 2'b10;
    funct3 = 3'b000;
    funct7 = 7'b0100000;
    #10;
    $display("R SUB: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type AND
    ALUOp = 2'b10;
    funct3 = 3'b111;
    funct7 = 7'b0000000;
    #10;
    $display("R AND: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type OR
    ALUOp = 2'b10;
    funct3 = 3'b110;
    funct7 = 7'b0000000;
    #10;
    $display("R OR: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type XOR
    ALUOp = 2'b10;
    funct3 = 3'b100;
    funct7 = 7'b0000000;
    #10;
    $display("R XOR: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // R-type SLT
    ALUOp = 2'b10;
    funct3 = 3'b010;
    funct7 = 7'b0000000;
    #10;
    $display("R SLT: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // I-type ADDI
    ALUOp = 2'b11;
    funct3 = 3'b000;
    funct7 = 7'b0000000;
    #10;
    $display("I ADDI: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    // I-type ANDI
    ALUOp = 2'b11;
    funct3 = 3'b111;
    funct7 = 7'b0000000;
    #10;
    $display("I ANDI: ALUOp=%b funct3=%b funct7=%b ALUControl=%b", 
              ALUOp, funct3, funct7, ALUControl);

    $finish;
end

endmodule