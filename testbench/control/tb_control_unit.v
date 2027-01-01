`timescale 1ns/1ps

module tb_control_unit;

    reg clk;
    reg reset;

    reg start;
    reg mode_select;

    reg pause;
    reg resume;
    reg stop;

    reg countdown_done;
    reg acknowledge;

    wire stopwatch_enable;
    wire countdown_enable;
    wire lap_enable;
    wire system_complete;


    // DUT instantiation
    control_unit dut (
        .clk(clk),
        .reset(reset),

        .start(start),
        .mode_select(mode_select),

        .pause(pause),
        .resume(resume),
        .stop(stop),

        .countdown_done(countdown_done),
        .acknowledge(acknowledge),

        .stopwatch_enable(stopwatch_enable),
        .countdown_enable(countdown_enable),
        .lap_enable(lap_enable),
        .system_complete(system_complete)
    );


    // Clock generation: 10 ns period
    always #5 clk = ~clk;


    // Task to check FSM outputs
    task check_outputs;
        input expected_stopwatch;
        input expected_countdown;
        input expected_lap;
        input expected_complete;

        begin

            if (
                stopwatch_enable !== expected_stopwatch ||
                countdown_enable !== expected_countdown ||
                lap_enable !== expected_lap ||
                system_complete !== expected_complete
            ) begin

                $display("TEST FAILED at time %0t", $time);

                $display(
                    "Expected: stopwatch=%b countdown=%b lap=%b complete=%b",
                    expected_stopwatch,
                    expected_countdown,
                    expected_lap,
                    expected_complete
                );

                $display(
                    "Actual:   stopwatch=%b countdown=%b lap=%b complete=%b",
                    stopwatch_enable,
                    countdown_enable,
                    lap_enable,
                    system_complete
                );

                $finish;

            end

            else begin

                $display("TEST PASSED at time %0t", $time);

            end

        end
    endtask


    initial begin

        // Initial values
        clk = 0;
        reset = 1;

        start = 0;
        mode_select = 0;

        pause = 0;
        resume = 0;
        stop = 0;

        countdown_done = 0;
        acknowledge = 0;


        // Generate VCD waveform
        $dumpfile("waveforms/control_unit.vcd");
        $dumpvars(0, tb_control_unit);


        // TEST 1: Reset -> IDLE
        @(negedge clk);
        reset = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 2: IDLE -> STOPWATCH_RUN
        start = 1;
        mode_select = 0;

        @(negedge clk);
        start = 0;

        #1;
        check_outputs(1, 0, 1, 0);


        // TEST 3: STOPWATCH_RUN -> STOPWATCH_PAUSE
        pause = 1;

        @(negedge clk);
        pause = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 4: STOPWATCH_PAUSE -> STOPWATCH_RUN
        resume = 1;

        @(negedge clk);
        resume = 0;

        #1;
        check_outputs(1, 0, 1, 0);


        // TEST 5: STOPWATCH_RUN -> IDLE
        stop = 1;

        @(negedge clk);
        stop = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 6: IDLE -> COUNTDOWN_RUN
        start = 1;
        mode_select = 1;

        @(negedge clk);
        start = 0;

        #1;
        check_outputs(0, 1, 0, 0);


        // TEST 7: COUNTDOWN_RUN -> COUNTDOWN_PAUSE
        pause = 1;

        @(negedge clk);
        pause = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 8: COUNTDOWN_PAUSE -> COUNTDOWN_RUN
        resume = 1;

        @(negedge clk);
        resume = 0;

        #1;
        check_outputs(0, 1, 0, 0);


        // TEST 9: COUNTDOWN_RUN -> COMPLETE
        countdown_done = 1;

        @(negedge clk);
        countdown_done = 0;

        #1;
        check_outputs(0, 0, 0, 1);


        // TEST 10: COMPLETE -> IDLE
        acknowledge = 1;

        @(negedge clk);
        acknowledge = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 11: Reset while stopwatch is running
        start = 1;
        mode_select = 0;

        @(negedge clk);
        start = 0;

        #1;
        check_outputs(1, 0, 1, 0);

        reset = 1;

        @(negedge clk);
        reset = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        // TEST 12: Stop countdown while running
        start = 1;
        mode_select = 1;

        @(negedge clk);
        start = 0;

        #1;
        check_outputs(0, 1, 0, 0);

        stop = 1;

        @(negedge clk);
        stop = 0;

        #1;
        check_outputs(0, 0, 0, 0);


        $display("--------------------------------");
        $display("ALL 12 FSM TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule