`timescale 1ns/1ps

module tb_dot_product_4;

    reg clk;
    reg reset;
    reg start;

    reg signed [7:0] input_0;
    reg signed [7:0] input_1;
    reg signed [7:0] input_2;
    reg signed [7:0] input_3;

    reg signed [7:0] weight_0;
    reg signed [7:0] weight_1;
    reg signed [7:0] weight_2;
    reg signed [7:0] weight_3;

    reg signed [31:0] bias;

    wire signed [31:0] result;
    wire busy;
    wire done;

    dot_product_4 dut (
        .clk(clk),
        .reset(reset),
        .start(start),

        .input_0(input_0),
        .input_1(input_1),
        .input_2(input_2),
        .input_3(input_3),

        .weight_0(weight_0),
        .weight_1(weight_1),
        .weight_2(weight_2),
        .weight_3(weight_3),

        .bias(bias),

        .result(result),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dot_product_4.vcd");
        $dumpvars(0, tb_dot_product_4);

        clk   = 1'b0;
        reset = 1'b1;
        start = 1'b0;

        input_0 = 2;
        input_1 = 3;
        input_2 = 1;
        input_3 = 4;

        weight_0 = 4;
        weight_1 = -2;
        weight_2 = 5;
        weight_3 = 3;

        bias = 1;

        repeat (2) @(negedge clk);
        reset = 1'b0;

        @(negedge clk);
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        wait(done == 1'b1);

        #1;

        $display("Dot-product result = %0d", result);

        if (result == 20)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: expected 20");

        #20;
        $finish;
    end

endmodule