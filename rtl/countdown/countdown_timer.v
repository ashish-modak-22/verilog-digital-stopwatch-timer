module countdown_timer (
    input wire clk,
    input wire reset,
    input wire clear,
    input wire load,
    input wire enable,
    input wire tick_1s,
    input wire [6:0] preset_minutes,
    input wire [5:0] preset_seconds,
    output reg [6:0] minutes,
    output reg [5:0] seconds,
    output reg alarm,
    output reg done
);

    always @(posedge clk) begin
        
        if (reset) begin
            minutes <= 0;
            seconds <= 0;
            alarm <= 0;
            done <= 0;
        end

        else if (clear) begin
            minutes <= 0;
            seconds <= 0;
            alarm <= 0;
            done <= 0;
        end

        else if (load) begin
            minutes <= preset_minutes;
            seconds <= preset_seconds;

            if (preset_minutes == 0 && preset_seconds == 0) begin
                done <= 1;
                alarm <= 1;
            end

            else begin
                done <= 0;
                alarm <= 0;
            end
        end

        else if (enable && tick_1s && !done) begin
            if (minutes == 0 && seconds == 1) begin
                seconds <= 0;
                minutes <= 0;
                done <= 1;
                alarm <= 1;
            end

            else if (seconds == 0) begin
                seconds <= 59;
                minutes <= minutes - 1;
            end

            else begin
                seconds <= seconds - 1;
            end
        end

    end 

endmodule

