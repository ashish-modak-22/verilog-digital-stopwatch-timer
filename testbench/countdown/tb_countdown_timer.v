`timescale 1ns/1ps

module tb_countdown_timer;

    reg clk;
    reg reset;
    reg clear;
    reg load;
    reg enable;
    reg tick_1s;

    reg [6:0] preset_minutes;
    reg [5:0] preset_seconds;

    wire [6:0] minutes;
    wire [5:0] seconds;
    wire alarm;
    wire done;

    integer errors;

    // Instantiate the Countdown Timer
    countdown_timer DUT (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .load(load),
        .enable(enable),
        .tick_1s(tick_1s),
        .preset_minutes(preset_minutes),
        .preset_seconds(preset_seconds),
        .minutes(minutes),
        .seconds(seconds),
        .alarm(alarm),
        .done(done)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Generate one-second tick
    task generate_tick;
        begin
            @(negedge clk);
            tick_1s = 1;

            @(posedge clk);
            #1;
            tick_1s = 0;
        end
    endtask

    // Load a preset time
    task load_preset;
        input [6:0] m;
        input [5:0] s;

        begin
            @(negedge clk);
            preset_minutes = m;
            preset_seconds = s;
            load = 1;

            @(posedge clk);
            #1;
            load = 0;
        end
    endtask

    // Check expected outputs
    task check_state;
        input [6:0] expected_minutes;
        input [5:0] expected_seconds;
        input expected_alarm;
        input expected_done;

        begin
            if (minutes !== expected_minutes ||
                seconds !== expected_seconds ||
                alarm !== expected_alarm ||
                done !== expected_done) begin

                $display("FAIL: Expected %0d:%0d, Alarm=%b, Done=%b",
                    expected_minutes, expected_seconds,
                    expected_alarm, expected_done);

                $display("      Actual: %0d:%0d, Alarm=%b, Done=%b",
                    minutes, seconds, alarm, done);

                errors = errors + 1;
            end
            else begin
                $display("PASS: Timer=%0d:%0d, Alarm=%b, Done=%b",
                    minutes, seconds, alarm, done);
            end
        end
    endtask

    initial begin

        // Initialize signals
        clk = 0;
        reset = 1;
        clear = 0;
        load = 0;
        enable = 0;
        tick_1s = 0;

        preset_minutes = 0;
        preset_seconds = 0;

        errors = 0;

        // Waveform generation
        $dumpfile("waveforms/countdown_timer.vcd");
        $dumpvars(0, tb_countdown_timer);

        $display("--------------------------------");
        $display("COUNTDOWN TIMER TEST");
        $display("--------------------------------");

        // TEST 1: Reset
        repeat (2) @(posedge clk);
        #1;
        reset = 0;

        check_state(0, 0, 0, 0);

        // TEST 2: Load preset 00:05
        load_preset(0, 5);

        check_state(0, 5, 0, 0);

        // TEST 3: Reset while timer contains a value
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;
        reset = 0;

        check_state(0, 0, 0, 0);

        // Load 00:05 again
        load_preset(0, 5);

        // TEST 4: Normal countdown
        enable = 1;

        generate_tick();
        generate_tick();

        check_state(0, 3, 0, 0);

        // TEST 5: Pause
        enable = 0;

        generate_tick();
        generate_tick();

        check_state(0, 3, 0, 0);

        // TEST 6: Resume
        enable = 1;

        generate_tick();

        check_state(0, 2, 0, 0);

        // TEST 7: Minutes-to-seconds rollover
        load_preset(1, 0);

        generate_tick();

        check_state(0, 59, 0, 0);

        // TEST 8: Countdown completion and alarm
        load_preset(0, 1);

        generate_tick();

        check_state(0, 0, 1, 1);

        // TEST 9: Timer must remain stopped at zero
        generate_tick();
        generate_tick();

        check_state(0, 0, 1, 1);

        // TEST 10: Load a new preset after completion
        load_preset(0, 3);

        check_state(0, 3, 0, 0);

        generate_tick();

        check_state(0, 2, 0, 0);

        // TEST 11: Load zero preset
        load_preset(0, 0);

        check_state(0, 0, 1, 1);

        // TEST 12: Clear
        @(negedge clk);
        clear = 1;

        @(posedge clk);
        #1;
        clear = 0;

        check_state(0, 0, 0, 0);

        // Final summary
        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule