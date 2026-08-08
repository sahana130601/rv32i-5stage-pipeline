`timescale 1ns/1ps

module tb_mnist_accelerator;

    reg clk;
    reg reset;

    reg write_enable;
    reg read_enable;

    reg [31:0] address;
    reg [31:0] write_data;

    wire [31:0] read_data;


    localparam CONTROL_ADDR   = 32'h4000_000C;
    localparam RESULT_ADDR    = 32'h4000_0010;
    localparam STATUS_ADDR    = 32'h4000_0014;
    localparam MAX_SCORE_ADDR = 32'h4000_0018;


    mnist_accelerator dut (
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

            address    = 32'd0;
            write_data = 32'd0;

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

            $display(
                "Read %h = %0d",
                reg_address,
                $signed(read_data)
            );

            @(negedge clk);

            read_enable = 1'b0;
            address     = 32'd0;

        end

    endtask


    initial begin

        $dumpfile("mnist_accelerator.vcd");
        $dumpvars(0, tb_mnist_accelerator);

        clk          = 0;
        reset        = 1;

        write_enable = 0;
        read_enable  = 0;

        address      = 0;
        write_data   = 0;


        repeat (2) @(negedge clk);

        reset = 0;


        // CPU-like memory-mapped START command
        write_register(
            CONTROL_ADDR,
            32'd1
        );


        $display("");
        $display("MNIST accelerator started...");
        $display("");


        // Wait for accelerator completion
        wait(dut.done == 1'b1);


        // CPU reads status
        read_register(STATUS_ADDR);


        // CPU reads predicted digit
        read_register(RESULT_ADDR);


        // CPU reads highest score
        read_register(MAX_SCORE_ADDR);


        if (dut.predicted_digit == 7) begin

            $display("");
            $display("MNIST ACCELERATOR TEST PASSED");
            $display("");

        end

        else begin

            $display("");
            $display("MNIST ACCELERATOR TEST FAILED");
            $display("");

        end


        #20;

        $finish;

    end

endmodule