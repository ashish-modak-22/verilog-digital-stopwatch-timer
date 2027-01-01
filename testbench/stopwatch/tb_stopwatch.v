`timescale 1ns/1ps

module tb_stopwatch;

    reg clk, reset, clear, enable, tick_1s;
    wire [6:0] minutes;
    wire [5:0] seconds;

    integer errors;
    integer i;

    // Instantiating the stopwatch module
    stopwatch DUT (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .enable(enable),
        .tick_1s(tick_1s),
        .minutes(minutes),
        .seconds(seconds)
    );


    // Generating the clock with a 10 ns testing period
    always #5 clk = ~clk;


    // Generating a one-clock-cycle tick pulse
    task generate_tick;
      begin 
        @(negedge clk);
        tick_1s = 1;

        @(negedge clk);
        tick_1s = 0;
      end

    endtask


    // Checking the stopwatch output
    task check_state;
       input [6:0] expected_minutes;
       input [5:0] expected_seconds;

       begin 
        if (minutes !== expected_minutes || seconds !== expected_seconds) begin
            $display( "FAIL: Expected %0d:%0d, Got %0d:%0d",expected_minutes,expected_seconds,minutes,seconds);

            errors = errors + 1;
        end

        else begin
             $display(
                    "PASS: Stopwatch = %0d:%0d",
                    minutes,
                    seconds
                );
        end

       end

       endtask

       initial begin
         
          // Initializing the signals
          clk = 0;
          reset = 1;
          clear = 0;
          enable = 1;
          tick_1s = 0;
          errors = 0;

          $dumpfile("waveforms/stopwatch.vcd");
          $dumpvars(0, tb_stopwatch);


          $display("--------------------------------");
          $display("Starting Stopwatch Test");
          $display("--------------------------------");

          
          // Testing the Reset operation
          repeat (2) @(posedge clk);
          @(negedge clk);
          reset = 0;
          check_state(0,0);


          // Testing the Normal counting of the stopwatch
          repeat (3)
            generate_tick();

            check_state(0,3);

        
          // Testing the pause operation
          enable = 0;
          repeat (3)
            generate_tick();

            check_state(0,3);


          // Testing the resume operation
          enable = 1;
          generate_tick();
          check_state(0,4);

          // Testing the clear operation
          @(negedge clk);
          clear = 1;

          @(negedge clk);
          clear = 0;

          check_state(0,0);

          // Test 6: Seconds rollover
        // Set the internal state to 00:59
        @(negedge clk);
        DUT.minutes = 0;
        DUT.seconds = 59;

        generate_tick();

        check_state(1, 0);

        // Test 7: Maximum rollover
        // Set the internal state to 99:59
        @(negedge clk);
        DUT.minutes = 99;
        DUT.seconds = 59;

        generate_tick();

        check_state(0, 0);

        // Final test summary
        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d error(s)", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule