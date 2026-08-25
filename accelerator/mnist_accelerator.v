module mnist_accelerator #(
    parameter INPUT_SIZE = 784
)(
    input  wire        clk,
    input  wire        reset,

    // Memory-mapped interface
    input  wire        write_enable,
    input  wire        read_enable,
    input  wire [31:0] address,
    input  wire [31:0] write_data,

    output reg  [31:0] read_data
    
);

    // -------------------------------------------------
    // Memory-mapped addresses
    // -------------------------------------------------

    localparam CONTROL_ADDR   = 32'h4000_000C;
    localparam RESULT_ADDR    = 32'h4000_0010;
    localparam STATUS_ADDR    = 32'h4000_0014;
    localparam MAX_SCORE_ADDR = 32'h4000_0018;


    // -------------------------------------------------
    // MNIST memories
    // -------------------------------------------------

    reg signed [7:0] pixels [0:783];

    reg signed [7:0] all_weights [0:7839];

    reg signed [31:0] all_biases [0:9];

    reg signed [7:0] current_weights [0:783];

    reg signed [31:0] current_bias;


    // -------------------------------------------------
    // Dot-product engine
    // -------------------------------------------------

    reg dot_start;

    wire dot_busy;
    wire dot_done;

    wire signed [31:0] dot_result;


    dot_product #(
        .INPUT_SIZE(INPUT_SIZE)
    ) dot_engine (
        .clk(clk),
        .reset(reset),
        .start(dot_start),

        .pixels(pixels),
        .weights(current_weights),
        .bias(current_bias),

        .result(dot_result),
        .busy(dot_busy),
        .done(dot_done)
    );


    // -------------------------------------------------
    // Load PyTorch-exported data
    // -------------------------------------------------

    initial begin

        $readmemh(
            "verification/reference_data/test_image_int8.hex",
            pixels
        );

        $readmemh(
            "verification/reference_data/mnist_weights_int8.hex",
            all_weights
        );

        $readmemh(
            "verification/reference_data/mnist_bias_int32.hex",
            all_biases
        );

    end


    // -------------------------------------------------
    // Controller
    // -------------------------------------------------

    localparam IDLE         = 3'd0;
    localparam LOAD_WEIGHTS = 3'd1;
    localparam START_DOT    = 3'd2;
    localparam WAIT_DOT     = 3'd3;
    localparam FINISHED     = 3'd4;

    reg [2:0] state;

    integer digit;
    integer i;

    reg done;

    reg [31:0] predicted_digit;

    reg signed [31:0] max_score;
    // Counts accelerator clock cycles during one inference
    reg [31:0] cycle_count;


    wire start_command;

    assign start_command =
        write_enable &&
        (address == CONTROL_ADDR) &&
        write_data[0];


    always @(posedge clk) begin

        if (reset) begin

            state           <= IDLE;
            digit           <= 0;

            dot_start       <= 1'b0;
            done            <= 1'b0;

            predicted_digit <= 32'd0;

            max_score       <= -32'sd2147483647;

            current_bias    <= 32'sd0;
            cycle_count <= 32'd0;

        end

        else begin

            // Default: start is only a one-cycle pulse
            dot_start <= 1'b0;
            // Count cycles whenever the accelerator is processing
            if (state != IDLE && state != FINISHED)
                cycle_count <= cycle_count + 1;

            case (state)

                // -------------------------------------
                // Wait for CPU START command
                // -------------------------------------

                IDLE: begin

                    if (start_command) begin

                        digit           <= 0;
                        done            <= 1'b0;

                        predicted_digit <= 32'd0;

                        max_score <= -32'sd2147483647;
                        cycle_count <= 32'd0;

                        state <= LOAD_WEIGHTS;

                    end

                end


                // -------------------------------------
                // Select weights for current digit
                // -------------------------------------

                LOAD_WEIGHTS: begin

                    for (i = 0; i < INPUT_SIZE; i = i + 1) begin

                        current_weights[i]
                            <= all_weights[
                                digit * INPUT_SIZE + i
                            ];

                    end

                    current_bias <= all_biases[digit];

                    state <= START_DOT;

                end


                // -------------------------------------
                // Start 784-element dot product
                // -------------------------------------

                START_DOT: begin

                    dot_start <= 1'b1;

                    state <= WAIT_DOT;

                end


                // -------------------------------------
                // Wait until score is calculated
                // -------------------------------------

                WAIT_DOT: begin

                    if (dot_done) begin

                        if (dot_result > max_score) begin

                            max_score <= dot_result;

                            predicted_digit <= digit;

                        end


                        // Last digit?
                        if (digit == 9) begin

                            state <= FINISHED;

                            $display(
                                "MNIST accelerator cycles = %0d",
                                cycle_count
                            );

                        end

                        else begin

                            digit <= digit + 1;

                            state <= LOAD_WEIGHTS;

                        end

                    end

                end


                // -------------------------------------
                // Inference complete
                // -------------------------------------

                FINISHED: begin

                    done <= 1'b1;

                    // A new START command can run
                    // another inference
                    if (start_command) begin

                        cycle_count <= 32'd0;

                        digit           <= 0;
                        done            <= 1'b0;

                        predicted_digit <= 32'd0;

                        max_score <= -32'sd2147483647;

                        state <= LOAD_WEIGHTS;

                    end

                end


                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end


    // -------------------------------------------------
    // Memory-mapped reads
    // -------------------------------------------------

    always @(*) begin

        read_data = 32'd0;

        if (read_enable) begin

            case (address)

                RESULT_ADDR:
                    read_data = predicted_digit;

                STATUS_ADDR:
                    read_data = {31'd0, done};

                MAX_SCORE_ADDR:
                    read_data = max_score;

                default:
                    read_data = 32'd0;

            endcase

        end

    end

endmodule