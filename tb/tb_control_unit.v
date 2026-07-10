`timescale 1ns/1ps

module tb_control_unit;

reg [6:0] opcode;

wire RegWrite;
wire ALUSrc;
wire MemRead;
wire MemWrite;
wire MemToReg;
wire Branch;
wire Jump;
wire [1:0] ALUOp;

control_unit dut(
    .opcode(opcode),
    .RegWrite(RegWrite),
    .ALUSrc(ALUSrc),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .MemToReg(MemToReg),
    .Branch(Branch),
    .Jump(Jump),
    .ALUOp(ALUOp)
);

initial begin
    $dumpfile("control_unit.vcd");
    $dumpvars(0, tb_control_unit);

    // R-type: add, sub
    opcode = 7'b0110011;
    #10;
    $display("R-type opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    // I-type arithmetic: addi
    opcode = 7'b0010011;
    #10;
    $display("I-type opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    // Load: lw
    opcode = 7'b0000011;
    #10;
    $display("Load opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    // Store: sw
    opcode = 7'b0100011;
    #10;
    $display("Store opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    // Branch: beq
    opcode = 7'b1100011;
    #10;
    $display("Branch opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    // Jump: jal
    opcode = 7'b1101111;
    #10;
    $display("JAL opcode=%b RegWrite=%b ALUSrc=%b MemRead=%b MemWrite=%b MemToReg=%b Branch=%b Jump=%b ALUOp=%b",
             opcode, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, Jump, ALUOp);

    $finish;
end

endmodule