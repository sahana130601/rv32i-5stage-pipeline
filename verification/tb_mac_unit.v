`timescale 1ns/1ps

module tb_mac_unit;

    reg clk;
    reg reset;
    reg enable;

    reg signed [7:0] input_data;
    reg signed [7:0] weight;
    reg signed [31:0] bias;

    wire signed [31:0] accumulator;

    mac_unit dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .input_data(input_data),
        .weight(weight),
        .bias(bias),
        .accumulator(accumulator)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("mac_unit.vcd");
        $dumpvars(0, tb_mac_unit);

        clk = 0;
        reset = 1;
        enable = 0;

        input_data = 0;
        weight = 0;
        bias = 1;

        #10;
        reset = 0;

        // accumulator = 1 + (2 × 4) = 9
        input_data = 2;
        weight = 4;
        enable = 1;

        #10;

        // accumulator = 9 + (3 × -2) = 3
        input_data = 3;
        weight = -2;

        #10;

        // accumulator = 3 + (1 × 5) = 8
        input_data = 1;
        weight = 5;

        #10;
        enable = 0;

        $display("Final accumulator = %0d", accumulator);

        if (accumulator == 8)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        #10;
        $finish;
    end

endmodule