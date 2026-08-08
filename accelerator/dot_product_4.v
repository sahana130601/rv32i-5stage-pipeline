module dot_product_4 (
    input  wire               clk,
    input  wire               reset,
    input  wire               start,

    input  wire signed [7:0]  input_0,
    input  wire signed [7:0]  input_1,
    input  wire signed [7:0]  input_2,
    input  wire signed [7:0]  input_3,

    input  wire signed [7:0]  weight_0,
    input  wire signed [7:0]  weight_1,
    input  wire signed [7:0]  weight_2,
    input  wire signed [7:0]  weight_3,

    input  wire signed [31:0] bias,

    output reg  signed [31:0] result,
    output reg                busy,
    output reg                done
);

    reg signed [31:0] accumulator;
    reg [2:0] index;

    always @(posedge clk) begin
        if (reset) begin
            accumulator <= 32'sd0;
            result      <= 32'sd0;
            index       <= 3'd0;
            busy        <= 1'b0;
            done        <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start && !busy) begin
                accumulator <= bias;
                index       <= 3'd0;
                busy        <= 1'b1;
            end
            else if (busy) begin
                case (index)
                    3'd0: begin
                        accumulator <= accumulator +
                                       (input_0 * weight_0);
                        index <= 3'd1;
                    end

                    3'd1: begin
                        accumulator <= accumulator +
                                       (input_1 * weight_1);
                        index <= 3'd2;
                    end

                    3'd2: begin
                        accumulator <= accumulator +
                                       (input_2 * weight_2);
                        index <= 3'd3;
                    end

                    3'd3: begin
                        result <= accumulator +
                                  (input_3 * weight_3);

                        accumulator <= accumulator +
                                       (input_3 * weight_3);

                        busy <= 1'b0;
                        done <= 1'b1;
                    end

                    default: begin
                        busy <= 1'b0;
                    end
                endcase
            end
        end
    end

endmodule