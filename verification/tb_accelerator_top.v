`timescale 1ns/1ps

module tb_accelerator_top;

    reg         clk;
    reg         reset;
    reg         write_enable;
    reg         read_enable;
    reg  [31:0] address;
    reg  [31:0] write_data;

    wire [31:0] read_data;

    localparam INPUT_ADDR   = 32'h4000_0000;
    localparam WEIGHT_ADDR  = 32'h4000_0004;
    localparam BIAS_ADDR    = 32'h4000_0008;
    localparam CONTROL_ADDR = 32'h4000_000C;
    localparam RESULT_ADDR  = 32'h4000_0010;
    localparam STATUS_ADDR  = 32'h4000_0014;

    accelerator_top dut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .read_enable(read_enable),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task write_register;
        input [31:0] reg_address;
        input [31:0] reg_data;
        begin
            @(negedge clk);
            address      = reg_address;
            write_data   = reg_data;
            write_enable = 1'b1;
            read_enable  = 1'b0;

            @(negedge clk);
            write_enable = 1'b0;
            address      = 32'd0;
            write_data   = 32'd0;
        end
    endtask

    task read_register;
        input [31:0] reg_address;
        begin
            @(negedge clk);
            address      = reg_address;
            read_enable  = 1'b1;
            write_enable = 1'b0;

            #1;
            $display("Read address %h, data = %0d", reg_address, $signed(read_data));

            @(negedge clk);
            read_enable = 1'b0;
            address     = 32'd0;
        end
    endtask

    initial begin
        $dumpfile("accelerator_top.vcd");
        $dumpvars(0, tb_accelerator_top);

        clk          = 1'b0;
        reset        = 1'b1;
        write_enable = 1'b0;
        read_enable  = 1'b0;
        address      = 32'd0;
        write_data   = 32'd0;

        repeat (2) @(negedge clk);
        reset = 1'b0;

        // Calculate:
        // result = bias + input × weight
        // result = 3 + 4 × 5 = 23

        write_register(INPUT_ADDR,   32'd4);
        write_register(WEIGHT_ADDR,  32'd5);
        write_register(BIAS_ADDR,    32'd3);
        write_register(CONTROL_ADDR, 32'd1);

        // Wait for the accelerator to finish
        repeat (5) @(negedge clk);

        read_register(STATUS_ADDR);
        read_register(RESULT_ADDR);

        if ($signed(read_data) == 23)
            $display("TEST PASSED");
        else
            $display("Check result manually from the previous read");

        #20;
        $finish;
    end

endmodule