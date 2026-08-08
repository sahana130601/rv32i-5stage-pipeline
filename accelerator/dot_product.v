module dot_product #(
    parameter INPUT_SIZE = 784
)(
    input  wire clk,
    input  wire reset,
    input  wire start,

    input  wire signed [7:0] pixels  [0:INPUT_SIZE-1],
    input  wire signed [7:0] weights [0:INPUT_SIZE-1],

    input  wire signed [31:0] bias,

    output reg  signed [31:0] result,
    output reg                busy,
    output reg                done
);

    reg signed [31:0] accumulator;
    integer index;

    always @(posedge clk) begin
        if (reset) begin
            accumulator <= 32'sd0;
            result      <= 32'sd0;
            index       <= 0;
            busy        <= 1'b0;
            done        <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start && !busy) begin
                accumulator <= bias;
                index       <= 0;
                busy        <= 1'b1;
            end
            else if (busy) begin
                if (index == INPUT_SIZE - 1) begin
                    result <= accumulator +
                              (pixels[index] * weights[index]);

                    busy <= 1'b0;
                    done <= 1'b1;
                end
                else begin
                    accumulator <= accumulator +
                                   (pixels[index] * weights[index]);

                    index <= index + 1;
                end
            end
        end
    end

endmodule