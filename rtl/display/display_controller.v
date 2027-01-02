module display_controller (
    input wire clk,
    input wire reset,
    input wire [6:0] minutes,
    input wire [5:0] seconds,
    output reg [1:0] digit_select,
    output reg [3:0] digit_value,
    output reg [3:0] digit_enable
);

 
    // Sequential logic for displaying the scanning counter
    always @(posedge clk) begin

        if (reset)
           digit_select <= 2'b00;
        else
           digit_select <= digit_select + 1'b1;

    end


    // Conbinational logic for digit selection
    always @(*) begin

        case (digit_select)

           2'b00: begin
             digit_value = (minutes/10) %10;
             digit_enable = 4'b1110;
           end

           2'b01: begin
             digit_value = minutes % 10;
             digit_enable = 4'b1101;
           end

           2'b10: begin
             digit_value = (seconds/10) %10;
             digit_enable = 4'b1011;
           end

           2'b11: begin
             digit_value = seconds % 10;
             digit_enable = 4'b0111;
           end

           default: begin
             digit_value = 4'b0000;
             digit_enable = 4'b1111;
           end

        endcase

    end

endmodule

