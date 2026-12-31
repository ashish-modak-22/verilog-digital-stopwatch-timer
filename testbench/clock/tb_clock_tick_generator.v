`timescale 1ns/1ps

module tb_clock_tick_generator;

   parameter CLK_FREQ_HZ = 10;

   reg clk, reset;
   wire tick_1s;
   integer tick_count;

   // Instantiating the DUT
   clock_tick_generator #(
    .CLK_FREQ_HZ(CLK_FREQ_HZ)
   ) DUT (
      .clk(clk),
      .reset(reset),
      .tick_1s(tick_1s)
   );

   // Generating the clock: 10 ns period
   always #5 clk = ~clk;

   // Monitor the tick pulses
   always @(posedge clk) begin
       if (tick_1s) begin
         tick_count = tick_count + 1;
         $display("Tick detected at time %0t ns", $time);
       end
   end

   initial begin

      // Generate waveform dump file
      $dumpfile("waveforms/clock_tick_generator.vcd");
      $dumpvars(0, tb_clock_tick_generator);
      clk = 0;
      reset = 1;
      tick_count = 0;

      $display("Starting clock tick generator test-------");

      // Applying the reset
      repeat (2) @(posedge clk);
      @(negedge clk);
      reset = 0;

      // Waiting for first tick
      wait (tick_1s == 1);
      @(posedge clk);
      #1;

      // Checking first tick
      if (tick_count != 1)
         $display("ERROR: First tick generation failed");
       
      else
          $display("PASS: First tick generated");

      // Checking that tick returns LOW
      if (tick_1s != 0)
        $display("ERROR: Tick pulse width is incorrect");
      else 
        $display("PASS: Tick pulse is one clock cycle");

      // Wait for second tick
        wait (tick_1s == 1);
        @(posedge clk);
        #1;

        if (tick_count != 2)
            $display("ERROR: Second tick generation failed");
        else
            $display("PASS: Second tick generated");

        $display("--------------------------------");
        $display("Total ticks detected: %0d", tick_count);
        $display("Clock Tick Generator Test Completed");
        $display("--------------------------------");

        $finish;

    end

endmodule
