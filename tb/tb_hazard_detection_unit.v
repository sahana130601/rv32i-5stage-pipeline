`timescale 1ns/1ps

module tb_hazard_detection_unit;

reg [4:0] id_rs1;
reg [4:0] id_rs2;

reg [4:0] ex_rd;
reg       ex_MemRead;

wire stall;
wire id_ex_flush;

hazard_detection_unit dut(
    .id_rs1(id_rs1),
    .id_rs2(id_rs2),

    .ex_rd(ex_rd),
    .ex_MemRead(ex_MemRead),

    .stall(stall),
    .id_ex_flush(id_ex_flush)
);

initial begin
    $dumpfile("hazard_detection_unit.vcd");
    $dumpvars(0, tb_hazard_detection_unit);

    // Test 1: No load, no hazard
    id_rs1 = 5'd1;
    id_rs2 = 5'd2;
    ex_rd = 5'd1;
    ex_MemRead = 1'b0;
    #10;
    $display("No load: stall=%b id_ex_flush=%b", stall, id_ex_flush);

    // Test 2: Load-use hazard with rs1
    // lw writes x1, next instruction uses x1 as rs1
    id_rs1 = 5'd1;
    id_rs2 = 5'd3;
    ex_rd = 5'd1;
    ex_MemRead = 1'b1;
    #10;
    $display("Hazard rs1: stall=%b id_ex_flush=%b", stall, id_ex_flush);

    // Test 3: Load-use hazard with rs2
    // lw writes x2, next instruction uses x2 as rs2
    id_rs1 = 5'd4;
    id_rs2 = 5'd2;
    ex_rd = 5'd2;
    ex_MemRead = 1'b1;
    #10;
    $display("Hazard rs2: stall=%b id_ex_flush=%b", stall, id_ex_flush);

    // Test 4: Load but no matching register
    id_rs1 = 5'd4;
    id_rs2 = 5'd5;
    ex_rd = 5'd2;
    ex_MemRead = 1'b1;
    #10;
    $display("Load no match: stall=%b id_ex_flush=%b", stall, id_ex_flush);

    // Test 5: ex_rd is x0, should not stall
    id_rs1 = 5'd0;
    id_rs2 = 5'd2;
    ex_rd = 5'd0;
    ex_MemRead = 1'b1;
    #10;
    $display("Load to x0: stall=%b id_ex_flush=%b", stall, id_ex_flush);

    $finish;
end

endmodule