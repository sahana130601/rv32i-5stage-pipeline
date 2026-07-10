`timescale 1ns/1ps

module tb_forwarding_unit;

reg [4:0] ex_rs1;
reg [4:0] ex_rs2;

reg [4:0] mem_rd;
reg       mem_RegWrite;

reg [4:0] wb_rd;
reg       wb_RegWrite;

wire [1:0] ForwardA;
wire [1:0] ForwardB;

forwarding_unit dut(
    .ex_rs1(ex_rs1),
    .ex_rs2(ex_rs2),

    .mem_rd(mem_rd),
    .mem_RegWrite(mem_RegWrite),

    .wb_rd(wb_rd),
    .wb_RegWrite(wb_RegWrite),

    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);

initial begin
    $dumpfile("forwarding_unit.vcd");
    $dumpvars(0, tb_forwarding_unit);

    // Test 1: No forwarding
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd3;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd4;
    wb_RegWrite = 1'b1;

    #10;
    $display("No forwarding: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 2: ForwardA from MEM stage
    // mem_rd matches ex_rs1
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd1;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd4;
    wb_RegWrite = 1'b1;

    #10;
    $display("ForwardA from MEM: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 3: ForwardB from MEM stage
    // mem_rd matches ex_rs2
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd2;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd4;
    wb_RegWrite = 1'b1;

    #10;
    $display("ForwardB from MEM: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 4: ForwardA from WB stage
    // wb_rd matches ex_rs1
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd3;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd1;
    wb_RegWrite = 1'b1;

    #10;
    $display("ForwardA from WB: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 5: ForwardB from WB stage
    // wb_rd matches ex_rs2
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd3;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd2;
    wb_RegWrite = 1'b1;

    #10;
    $display("ForwardB from WB: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 6: MEM has priority over WB
    // Both mem_rd and wb_rd match ex_rs1
    // ForwardA should be 10, not 01
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd1;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd1;
    wb_RegWrite = 1'b1;

    #10;
    $display("MEM priority: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 7: rd = x0 should not forward
    ex_rs1 = 5'd0;
    ex_rs2 = 5'd2;

    mem_rd = 5'd0;
    mem_RegWrite = 1'b1;

    wb_rd = 5'd0;
    wb_RegWrite = 1'b1;

    #10;
    $display("x0 no forwarding: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);


    // Test 8: RegWrite disabled should not forward
    ex_rs1 = 5'd1;
    ex_rs2 = 5'd2;

    mem_rd = 5'd1;
    mem_RegWrite = 1'b0;

    wb_rd = 5'd2;
    wb_RegWrite = 1'b0;

    #10;
    $display("RegWrite disabled: ForwardA=%b ForwardB=%b", ForwardA, ForwardB);

    $finish;
end

endmodule