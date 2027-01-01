module lap_capture(
    input wire clk,
    input wire reset,
    input wire clear,
    input wire lap_capture,
    input wire [6:0] stopwatch_minutes,
    input wire [5:0] stopwatch_seconds,
    output reg [6:0] lap_minutes,
    output reg [5:0] lap_seconds
);


    always @(posedge clk) begin
        
        if (reset) begin
            lap_minutes <= 0;
            lap_seconds <= 0;
        end

        else if (clear) begin
            lap_minutes <= 0;
            lap_seconds <= 0;
        end

        else if (lap_capture) begin 
            lap_minutes <= stopwatch_minutes;
            lap_seconds <= stopwatch_seconds;
        end

    end

endmodule

