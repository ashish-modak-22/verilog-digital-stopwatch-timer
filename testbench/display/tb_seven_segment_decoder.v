`timescale 1ns/1ps

module tb_seven_segment_decoder;

    reg [3:0] digit_value;
    wire [6:0] segment;

    integer i;

    // DUT: Device Under Test
    seven_segment_decoder uut (
        .digit_value(digit_value),
        .segment(segment)
    );

    initial begin

        $dumpfile("waveforms/seven_segment_decoder.vcd");
        $dumpvars(0, tb_seven_segment_decoder);

        $display("Starting Seven-Segment Decoder Test");

        for (i = 0; i < 16; i = i + 1) begin

            digit_value = i;
            #10;

            $display(
                "Input = %0d | Segment = %b",
                digit_value,
                segment
            );

        end

        $display("All input patterns tested.");
        $finish;

    end

endmodule