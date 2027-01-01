module stopwatch (
    input wire clk,
    input wire reset,
    input wire clear,
    input wire enable,
    input wire tick_1s,
    output reg [6:0] minutes,
    output reg [5:0] seconds
);

   always @(posedge clk) begin
      
        if (reset) begin
           minutes <= 0;
           seconds <= 0;
        end

        else if (clear) begin
            minutes <= 0;
            seconds <= 0;
        end

        else if (enable && tick_1s) begin
            if (seconds == 59) begin
                seconds <= 0;

                if (minutes == 99)
                   minutes <= 0;
                else
                   minutes <= minutes + 1;
            end

        else begin 
            seconds <= seconds + 1;
        end
   end

   end

endmodule

