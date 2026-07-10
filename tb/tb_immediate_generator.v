`timescale 1ns/1ps

module tb_immediate_generator;

reg  [31:0] instruction;
wire [31:0] imm_out;

immediate_generator dut(
    .instruction(instruction),
    .imm_out(imm_out)
);

initial begin
    $dumpfile("immediate_generator.vcd");
    $dumpvars(0, tb_immediate_generator);

    // I-type: addi x1, x0, 5
    instruction = 32'h00500093;
    #10;
    $display("ADDI instruction=%h imm_out=%d", instruction, imm_out);

    // I-type: addi x2, x0, 10
    instruction = 32'h00a00113;
    #10;
    $display("ADDI instruction=%h imm_out=%d", instruction, imm_out);

    // R-type: add x3, x1, x2
    // R-type has no immediate, so output should be 0
    instruction = 32'h002081b3;
    #10;
    $display("ADD instruction=%h imm_out=%d", instruction, imm_out);

    // NOP: addi x0, x0, 0
    instruction = 32'h00000013;
    #10;
    $display("NOP instruction=%h imm_out=%d", instruction, imm_out);

    $finish;
end

endmodule