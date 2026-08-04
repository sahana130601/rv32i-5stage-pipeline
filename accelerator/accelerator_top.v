module accelerator_top (
    input  wire        clk,
    input  wire        reset,

    input  wire        write_enable,
    input  wire        read_enable,
    input  wire [31:0] address,
    input  wire [31:0] write_data,

    output wire [31:0] read_data
);

    wire signed [7:0]  input_data;
    wire signed [7:0]  weight;
    wire signed [31:0] bias;
    wire               start;

    reg                mac_reset;
    reg                mac_enable;
    reg                done;

    wire signed [31:0] accumulator;

    accelerator_registers registers (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .read_enable(read_enable),
        .address(address),
        .write_data(write_data),
        .accelerator_result(accumulator),
        .accelerator_done(done),
        .read_data(read_data),
        .input_data(input_data),
        .weight(weight),
        .bias(bias),
        .start(start)
    );

    mac_unit mac (
        .clk(clk),
        .reset(mac_reset),
        .enable(mac_enable),
        .input_data(input_data),
        .weight(weight),
        .bias(bias),
        .accumulator(accumulator)
    );

    always @(posedge clk) begin
        if (reset) begin
            mac_reset  <= 1'b1;
            mac_enable <= 1'b0;
            done       <= 1'b0;
        end
        else begin
            mac_reset  <= 1'b0;
            mac_enable <= 1'b0;

            if (start) begin
                mac_reset <= 1'b1;
                done      <= 1'b0;
            end
            else if (mac_reset) begin
                mac_enable <= 1'b1;
            end
            else if (mac_enable) begin
                done <= 1'b1;
            end
        end
    end

endmodule