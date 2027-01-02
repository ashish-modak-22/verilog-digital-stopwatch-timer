`timescale 1ns/1ps

module tb_stopwatch_timer_system;

    // Inputs
    reg clk;
    reg reset;
    reg clear;

    reg start;
    reg mode_select;
    reg pause;
    reg resume;
    reg stop;
    reg acknowledge;

    reg countdown_load;
    reg [6:0] preset_minutes;
    reg [5:0] preset_seconds;

    reg lap_request;
    reg show_lap;


    // Outputs
    wire [6:0] segment;
    wire [1:0] digit_select;
    wire [3:0] digit_value;
    wire [3:0] digit_enable;

    wire alarm;
    wire system_complete;


    // Device Under Test
    stopwatch_timer_system #(
        .CLK_FREQ_HZ(4)
    ) dut (

        .clk(clk),
        .reset(reset),
        .clear(clear),

        .start(start),
        .mode_select(mode_select),
        .pause(pause),
        .resume(resume),
        .stop(stop),
        .acknowledge(acknowledge),

        .countdown_load(countdown_load),
        .preset_minutes(preset_minutes),
        .preset_seconds(preset_seconds),

        .lap_request(lap_request),
        .show_lap(show_lap),

        .segment(segment),
        .digit_select(digit_select),
        .digit_value(digit_value),
        .digit_enable(digit_enable),

        .alarm(alarm),
        .system_complete(system_complete)

    );


    // Clock Generation
    always #5 clk = ~clk;


    // Task: Wait for one-second tick
    task wait_tick;
        begin
            @(posedge dut.tick_1s);
            @(posedge clk);
            #1;
        end
    endtask


    // Task: Check Seven-Segment Decoder
    function [6:0] expected_segment;
        input [3:0] value;

        begin
            case (value)
                0: expected_segment = 7'b0000001;
                1: expected_segment = 7'b1001111;
                2: expected_segment = 7'b0010010;
                3: expected_segment = 7'b0000110;
                4: expected_segment = 7'b1001100;
                5: expected_segment = 7'b0100100;
                6: expected_segment = 7'b0100000;
                7: expected_segment = 7'b0001111;
                8: expected_segment = 7'b0000000;
                9: expected_segment = 7'b0000100;

                default: expected_segment = 7'b1111111;
            endcase
        end

    endfunction


    // Main Test Sequence
    initial begin

        $dumpfile("waveforms/stopwatch_timer_system.vcd");
        $dumpvars(0, tb_stopwatch_timer_system);

        clk = 0;
        reset = 1;
        clear = 0;

        start = 0;
        mode_select = 0;
        pause = 0;
        resume = 0;
        stop = 0;
        acknowledge = 0;

        countdown_load = 0;
        preset_minutes = 0;
        preset_seconds = 0;

        lap_request = 0;
        show_lap = 0;


        // TEST 1: System Reset
        repeat (3) @(posedge clk);
        #1;

        reset = 0;

        if (dut.stopwatch_minutes == 0 &&
            dut.stopwatch_seconds == 0)
            $display("TEST 1 PASSED: System reset");

        else
            $display("TEST 1 FAILED: System reset");


        // TEST 2: Start Stopwatch
        @(negedge clk);
        start = 1;
        mode_select = 0;

        @(negedge clk);
        start = 0;

        wait_tick;

        if (dut.stopwatch_seconds == 1)
            $display("TEST 2 PASSED: Stopwatch started");

        else
            $display("TEST 2 FAILED: Stopwatch started");


        // TEST 3: Pause Stopwatch
        @(negedge clk);
        pause = 1;

        @(negedge clk);
        pause = 0;

        wait_tick;

        if (dut.stopwatch_seconds == 1)
            $display("TEST 3 PASSED: Stopwatch paused");

        else
            $display("TEST 3 FAILED: Stopwatch paused");


        // TEST 4: Resume Stopwatch
        @(negedge clk);
        resume = 1;

        @(negedge clk);
        resume = 0;

        wait_tick;

        if (dut.stopwatch_seconds == 2)
            $display("TEST 4 PASSED: Stopwatch resumed");

        else
            $display("TEST 4 FAILED: Stopwatch resumed");


        // TEST 5: Lap Capture
        @(negedge clk);
        lap_request = 1;

        @(negedge clk);
        lap_request = 0;

        if (dut.lap_seconds == 2)
            $display("TEST 5 PASSED: Lap captured");

        else
            $display("TEST 5 FAILED: Lap captured");


        // Check that lap remains unchanged
        wait_tick;

        if (dut.stopwatch_seconds == 3 &&
            dut.lap_seconds == 2)
            $display("TEST 6 PASSED: Lap value retained");

        else
            $display("TEST 6 FAILED: Lap value retained");


        // TEST 7: Stop Stopwatch
        @(negedge clk);
        stop = 1;

        @(negedge clk);
        stop = 0;

        if (dut.stopwatch_enable == 0)
            $display("TEST 7 PASSED: Stopwatch stopped");

        else
            $display("TEST 7 FAILED: Stopwatch stopped");


        // TEST 8: Load Countdown Preset
        @(negedge clk);

        preset_minutes = 0;
        preset_seconds = 2;
        countdown_load = 1;

        @(negedge clk);
        countdown_load = 0;

        if (dut.countdown_seconds == 2)
            $display("TEST 8 PASSED: Countdown preset loaded");

        else
            $display("TEST 8 FAILED: Countdown preset loaded");


        // TEST 9: Start Countdown
        @(negedge clk);
        mode_select = 1;
        start = 1;

        @(negedge clk);
        start = 0;

        wait_tick;

        if (dut.countdown_seconds == 1)
            $display("TEST 9 PASSED: Countdown started");

        else
            $display("TEST 9 FAILED: Countdown started");


        // TEST 10: Countdown Completion
        wait_tick;

        if (dut.countdown_seconds == 0 &&
            alarm == 1)
            $display("TEST 10 PASSED: Countdown completed");

        else
            $display("TEST 10 FAILED: Countdown completed");


        // TEST 11: FSM Completion State
        wait (system_complete == 1);
        #1;

        if (system_complete == 1)
            $display("TEST 11 PASSED: FSM entered COMPLETE");

        else
            $display("TEST 11 FAILED: FSM entered COMPLETE");


        // TEST 12: Display Decoder Connection
        #1;

        if (segment === expected_segment(digit_value))
            $display("TEST 12 PASSED: Display decoder connected");

        else
            $display("TEST 12 FAILED: Display decoder connected");


        // Simulation Finished
        $display("--------------------------------");
        $display("SYSTEM INTEGRATION TEST FINISHED");
        $display("--------------------------------");

        $finish;

    end

endmodule

