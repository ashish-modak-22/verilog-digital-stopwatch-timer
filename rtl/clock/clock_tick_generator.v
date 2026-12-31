module clock_tick_generator #(
    parameter CLK_FREQ_HZ = 50000000
)(
    input wire clk,
    input wire reset,
    output reg tick_1s
);

    reg [31:0] counter;

    always @(posedge clk) begin
        
        if (reset) begin
            counter <= 0;
            tick_1s <= 0;
        end

        else begin
            if (counter == CLK_FREQ_HZ - 1) begin
                counter <= 0;
                tick_1s <= 1;
            end

            else begin
                counter <= counter+1;
                tick_1s <= 0;
            end
        end
    end

endmodule

