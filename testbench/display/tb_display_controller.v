`timescale 1ns/1ps

module tb_display_controller;

    reg clk;
    reg reset;

    reg [6:0] minutes;
    reg [5:0] seconds;

    wire [1:0] digit_select;
    wire [3:0] digit_value;
    wire [3:0] digit_enable;

    integer i;


    // DUT instantiation
    display_controller dut (
        .clk(clk),
        .reset(reset),

        .minutes(minutes),
        .seconds(seconds),

        .digit_select(digit_select),
        .digit_value(digit_value),
        .digit_enable(digit_enable)
    );


    // Clock generation: 10 ns period
    always #5 clk = ~clk;


    // Task to check display outputs
    task check_display;

        input [1:0] expected_select;
        input [3:0] expected_value;
        input [3:0] expected_enable;

        begin

            if (
                digit_select !== expected_select ||
                digit_value !== expected_value ||
                digit_enable !== expected_enable
            ) begin

                $display("TEST FAILED at time %0t", $time);

                $display(
                    "Expected: select=%b value=%d enable=%b",
                    expected_select,
                    expected_value,
                    expected_enable
                );

                $display(
                    "Actual:   select=%b value=%d enable=%b",
                    digit_select,
                    digit_value,
                    digit_enable
                );

                $finish;

            end

            else begin

                $display(
                    "TEST PASSED: select=%b value=%d enable=%b",
                    digit_select,
                    digit_value,
                    digit_enable
                );

            end

        end

    endtask


    initial begin

        clk = 0;
        reset = 1;

        minutes = 12;
        seconds = 34;

        $dumpfile("waveforms/display_controller.vcd");
        $dumpvars(0, tb_display_controller);


        // TEST 1: Reset
        @(posedge clk);
        #1;

        check_display(2'b00, 4'd1, 4'b1110);


        // Release reset
        @(negedge clk);
        reset = 0;


        // TEST 2-5: Verify all four digits
        for (i = 0; i < 4; i = i + 1) begin

            @(posedge clk);
            #1;

            case (i)

                0: check_display(2'b01, 4'd2, 4'b1101);
                1: check_display(2'b10, 4'd3, 4'b1011);
                2: check_display(2'b11, 4'd4, 4'b0111);
                3: check_display(2'b00, 4'd1, 4'b1110);

            endcase

        end


        // TEST 6-9: Verify another time value
        @(negedge clk);

        minutes = 7'd59;
        seconds = 6'd08;

        // Current digit_select is 00
        #1;
        check_display(2'b00, 4'd5, 4'b1110);

        @(posedge clk);
        #1;
        check_display(2'b01, 4'd9, 4'b1101);

        @(posedge clk);
        #1;
        check_display(2'b10, 4'd0, 4'b1011);

        @(posedge clk);
        #1;
        check_display(2'b11, 4'd8, 4'b0111);


        // TEST 10: Reset during operation
        reset = 1;

        @(posedge clk);
        #1;

        check_display(2'b00, 4'd5, 4'b1110);


        $display("--------------------------------");
        $display("ALL DISPLAY CONTROLLER TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule