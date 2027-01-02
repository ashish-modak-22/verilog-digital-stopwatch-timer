module display_controller (
    input wire clk,
    input wire reset,
    output reg [1:0] digit_select
);


    always @(posedge clk) begin
        
        if (reset) 
           digit_select <= 2'b00;
        else
           digit_select <= digit_select + 1'b1;
    end

endmodule

