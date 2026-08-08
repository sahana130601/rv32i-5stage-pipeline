`timescale 1ns/1ps

module tb_dot_product_mnist;

    parameter INPUT_SIZE = 784;

    reg clk;
    reg reset;
    reg start;

    reg signed [7:0] pixels  [0:INPUT_SIZE-1];
    reg signed [7:0] weights [0:INPUT_SIZE-1];

    reg signed [31:0] bias;

    wire signed [31:0] result;
    wire busy;
    wire done;

    // All PyTorch-exported weights:
    // 10 digits × 784 weights = 7840 weights
    reg signed [7:0] all_weights [0:7839];

    // One bias for each digit
    reg signed [31:0] all_biases [0:9];

    // Store calculated scores
    reg signed [31:0] scores [0:9];
    reg signed [31:0] max_score;

    integer i;
    integer digit;
    integer predicted_digit;


    // -----------------------------------------
    // Dot-product hardware
    // -----------------------------------------

    dot_product #(
        .INPUT_SIZE(INPUT_SIZE)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),

        .pixels(pixels),
        .weights(weights),
        .bias(bias),

        .result(result),
        .busy(busy),
        .done(done)
    );


    // -----------------------------------------
    // Clock
    // 10 ns period
    // -----------------------------------------

    always #5 clk = ~clk;


    // -----------------------------------------
    // Test
    // -----------------------------------------

    initial begin

        $dumpfile("mnist_full.vcd");
        $dumpvars(0, tb_dot_product_mnist);

        clk   = 0;
        reset = 1;
        start = 0;
        bias  = 0;


        // Load real MNIST test image
        $readmemh(
            "verification/reference_data/test_image_int8.hex",
            pixels
        );


        // Load all trained INT8 weights
        $readmemh(
            "verification/reference_data/mnist_weights_int8.hex",
            all_weights
        );


        // Load all INT32 biases
        $readmemh(
            "verification/reference_data/mnist_bias_int32.hex",
            all_biases
        );


        // Reset hardware
        repeat (2) @(negedge clk);
        reset = 0;


        // -----------------------------------------
        // Calculate score for digits 0 to 9
        // -----------------------------------------

        for (digit = 0; digit < 10; digit = digit + 1) begin

            // Select the 784 weights belonging
            // to the current digit
            for (i = 0; i < INPUT_SIZE; i = i + 1) begin
                weights[i] =
                    all_weights[digit * INPUT_SIZE + i];
            end

            // Select bias for this digit
            bias = all_biases[digit];


            // Start calculation
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;


            // Wait for 784 MAC operations
            wait(done == 1'b1);

            #1;

            // Save score
            scores[digit] = result;

            $display(
                "Digit %0d score = %0d",
                digit,
                result
            );


            // Small delay before next calculation
            @(negedge clk);

        end


        // -----------------------------------------
        // Find largest score
        // -----------------------------------------

        max_score = scores[0];
        predicted_digit = 0;

        for (digit = 1; digit < 10; digit = digit + 1) begin

            if (scores[digit] > max_score) begin

                max_score = scores[digit];
                predicted_digit = digit;

            end

        end


        // -----------------------------------------
        // Final result
        // -----------------------------------------

        $display("");
        $display("-----------------------------");
        $display(
            "Predicted digit = %0d",
            predicted_digit
        );

        $display(
            "Highest score   = %0d",
            max_score
        );
        $display("-----------------------------");


        if (predicted_digit == 7)
            $display("MNIST TEST PASSED");
        else
            $display("MNIST TEST FAILED");


        #50;
        $finish;

    end

endmodule