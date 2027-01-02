module seven_segment_decoder (
    input wire [3:0] digit_value,
    output reg [6:0] segment
);

   
    /*
      --> Combinational logic for seven segment decoder
      --> Segment order: {a,b,c,d,e,f,g}
      --> Using the active low state: 0: High ; 1: Low
    */


    always @(*) begin

        case (digit_value)

           4'd0: segment = 7'b0000001;
           4'd1: segment = 7'b1001111;
           4'd2: segment = 7'b0010010;
           4'd3: segment = 7'b0000110;
           4'd4: segment = 7'b1001100;
           4'd5: segment = 7'b0100100;
           4'd6: segment = 7'b0100000;
           4'd7: segment = 7'b0001111;
           4'd8: segment = 7'b0000000;
           4'd9: segment = 7'b0000100;
           default: segment = 7'b1111111;     

        endcase

    end

endmodule

