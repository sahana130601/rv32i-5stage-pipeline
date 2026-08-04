module mac_unit (
    input  wire               clk,
    input  wire               reset,
    input  wire               enable,
    input  wire signed [7:0]  input_data,
    input  wire signed [7:0]  weight,
    input  wire signed [31:0] bias,
    output reg  signed [31:0] accumulator
);

    always @(posedge clk) begin
        if (reset) begin
            accumulator <= bias;
        end
        else if (enable) begin
            accumulator <= accumulator + (input_data * weight);
        end
    end

endmodule