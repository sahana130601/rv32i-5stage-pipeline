`timescale 1ns/1ps

module tb_inst_decoder;

reg  [31:0] instruction;
wire [6:0]  opcode;
wire [4:0]  rd;
wire [2:0]  funct3;
wire [4:0]  rs1;
wire [4:0]  rs2;
wire [6:0]  funct7; 


instruction_decoder dut(
    .instruction(instruction),
    .opcode(opcode),
    .rd(rd),
    .funct3(funct3),
    .rs1(rs1),
    .rs2(rs2),
    .funct7(funct7)
);  


initial begin
    $dumpfile("inst_decoder.vcd");
    $dumpvars(0, tb_inst_decoder);

    // addi x1, x0, 5
    instruction = 32'h00500093;
    #10;
    $display("instruction=%h opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
             instruction, opcode, rd, funct3, rs1, rs2, funct7);

    // addi x2, x0, 10
    instruction = 32'h00a00113;
    #10;
    $display("instruction=%h opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
             instruction, opcode, rd, funct3, rs1, rs2, funct7);

    // add x3, x1, x2
    instruction = 32'h002081b3;
    #10;
    $display("instruction=%h opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
             instruction, opcode, rd, funct3, rs1, rs2, funct7);

    // nop = addi x0, x0, 0
    instruction = 32'h00000013;
    #10;
    $display("instruction=%h opcode=%b rd=%d funct3=%b rs1=%d rs2=%d funct7=%b",
             instruction, opcode, rd, funct3, rs1, rs2, funct7);

    $finish;
end

endmodule
