module accelerator_registers (
    input  wire        clk,
    input  wire        reset,

    input  wire        write_enable,
    input  wire        read_enable,
    input  wire [31:0] address,
    input  wire [31:0] write_data,

    input  wire [31:0] accelerator_result,
    input  wire        accelerator_done,

    output reg  [31:0] read_data,
    output reg  signed [7:0] input_data,
    output reg  signed [7:0] weight,
    output reg  signed [31:0] bias,
    output reg         start
);

    localparam INPUT_ADDR   = 32'h4000_0000;
    localparam WEIGHT_ADDR  = 32'h4000_0004;
    localparam BIAS_ADDR    = 32'h4000_0008;
    localparam CONTROL_ADDR = 32'h4000_000C;
    localparam RESULT_ADDR  = 32'h4000_0010;
    localparam STATUS_ADDR  = 32'h4000_0014;

    always @(posedge clk) begin
        if (reset) begin
            input_data <= 8'sd0;
            weight     <= 8'sd0;
            bias       <= 32'sd0;
            start      <= 1'b0;
        end
        else begin
            // Start is active for only one clock cycle
            start <= 1'b0;

            if (write_enable) begin
                case (address)
                    INPUT_ADDR:
                        input_data <= write_data[7:0];

                    WEIGHT_ADDR:
                        weight <= write_data[7:0];

                    BIAS_ADDR:
                        bias <= write_data;

                    CONTROL_ADDR:
                        start <= write_data[0];

                    default: begin
                        // Ignore invalid addresses
                    end
                endcase
            end
        end
    end

    always @(*) begin
        read_data = 32'd0;

        if (read_enable) begin
            case (address)
                INPUT_ADDR:
                    read_data = {{24{input_data[7]}}, input_data};

                WEIGHT_ADDR:
                    read_data = {{24{weight[7]}}, weight};

                BIAS_ADDR:
                    read_data = bias;

                RESULT_ADDR:
                    read_data = accelerator_result;

                STATUS_ADDR:
                    read_data = {31'd0, accelerator_done};

                default:
                    read_data = 32'd0;
            endcase
        end
    end

endmodule