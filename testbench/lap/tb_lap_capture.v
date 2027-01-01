`timescale 1ns/1ps

module tb_lap_capture;

    reg clk;
    reg reset;
    reg clear;
    reg lap_capture;

    reg [6:0] stopwatch_minutes;
    reg [5:0] stopwatch_seconds;

    wire [6:0] lap_minutes;
    wire [5:0] lap_seconds;

    integer errors;

    // Instantiate Lap Capture Module
    lap_capture DUT (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .lap_capture(lap_capture),
        .stopwatch_minutes(stopwatch_minutes),
        .stopwatch_seconds(stopwatch_seconds),
        .lap_minutes(lap_minutes),
        .lap_seconds(lap_seconds)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Check stored lap time
    task check_lap;
        input [6:0] expected_minutes;
        input [5:0] expected_seconds;

        begin
            if (lap_minutes !== expected_minutes ||
                lap_seconds !== expected_seconds) begin

                $display("FAIL: Expected %0d:%0d, Actual %0d:%0d",
                    expected_minutes, expected_seconds,
                    lap_minutes, lap_seconds);

                errors = errors + 1;
            end
            else begin
                $display("PASS: Lap time = %0d:%0d",
                    lap_minutes, lap_seconds);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        clear = 0;
        lap_capture = 0;

        stopwatch_minutes = 0;
        stopwatch_seconds = 0;

        errors = 0;

        $dumpfile("waveforms/lap_capture.vcd");
        $dumpvars(0, tb_lap_capture);

        $display("------------------------------");
        $display("LAP CAPTURE TEST");
        $display("------------------------------");

        // TEST 1: Reset
        repeat (2) @(posedge clk);
        #1;
        reset = 0;

        check_lap(0, 0);

        // TEST 2: Capture first lap
        @(negedge clk);
        stopwatch_minutes = 0;
        stopwatch_seconds = 17;
        lap_capture = 1;

        @(posedge clk);
        #1;
        lap_capture = 0;

        check_lap(0, 17);

        // TEST 3: Retain captured lap time
        @(negedge clk);
        stopwatch_seconds = 25;

        @(posedge clk);
        #1;

        check_lap(0, 17);

        // TEST 4: Capture another lap
        @(negedge clk);
        stopwatch_minutes = 1;
        stopwatch_seconds = 10;
        lap_capture = 1;

        @(posedge clk);
        #1;
        lap_capture = 0;

        check_lap(1, 10);

        // TEST 5: Clear stored lap
        @(negedge clk);
        clear = 1;

        @(posedge clk);
        #1;
        clear = 0;

        check_lap(0, 0);

        // Final result
        $display("------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d", errors);

        $display("------------------------------");

        $finish;

    end

endmodule