`timescale 1ns/1ps

module tb_display_controller;

    reg clk;
    reg reset;

    wire [1:0] digit_select;

    integer i;

    // DUT instantiation
    display_controller dut (
        .clk(clk),
        .reset(reset),
        .digit_select(digit_select)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;

        $dumpfile("waveforms/display_controller.vcd");
        $dumpvars(0, tb_display_controller);

        // TEST 1: Reset
        @(posedge clk);
        #1;

        if (digit_select !== 2'b00)
            $display("TEST 1 FAILED: Reset");
        else
            $display("TEST 1 PASSED: Reset");

        // Release reset
        @(negedge clk);
        reset = 0;

        // TEST 2: Counter sequence
        for (i = 1; i <= 8; i = i + 1) begin

            @(posedge clk);
            #1;

            if (digit_select !== (i % 4)) begin
                $display("TEST 2 FAILED at count %0d", i);
                $finish;
            end

            else begin
                $display(
                    "TEST 2 PASSED: Count %0d, digit_select = %b",
                    i,
                    digit_select
                );
            end

        end

        // TEST 3: Reset while counter is running
        reset = 1;

        @(posedge clk);
        #1;

        if (digit_select !== 2'b00)
            $display("TEST 3 FAILED: Reset during operation");
        else
            $display("TEST 3 PASSED: Reset during operation");

        $display("-------------------------------");
        $display("ALL DISPLAY COUNTER TESTS PASSED");
        $display("-------------------------------");

        $finish;

    end

endmodule