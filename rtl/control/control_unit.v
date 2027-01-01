// This module will control the different types of operations 

module control_unit (
    input wire clk,
    input wire reset,
    input wire start,
    input wire mode_select,
    input wire pause,
    input wire resume,
    input wire stop,
    input wire countdown_done,
    input wire acknowledge,
    output reg stopwatch_enable,
    output reg countdown_enable,
    output reg lap_enable,
    output reg system_complete
);


    // State encoding
    localparam IDLE = 3'b000;
    localparam STOPWATCH_RUN = 3'b001;
    localparam STOPWATCH_PAUSE = 3'b010;
    localparam COUNTDOWN_RUN = 3'b011;
    localparam COUNTDOWN_PAUSE = 3'b100;
    localparam COMPLETE = 3'b101;


    // State registers
    reg [2:0] current_state;
    reg [2:0] next_state;


    always @(posedge clk) begin
        if (reset) 
           current_state <= IDLE;

        else 
           current_state <= next_state;
    end


    // Combinational logic for next state calculation
    always @(*) begin
        next_state = current_state;

        case (current_state)
            IDLE: begin
                if (start) begin
                    if (mode_select == 1'b0)
                       next_state = STOPWATCH_RUN;

                    else
                       next_state = COUNTDOWN_RUN;

                    end

                end

                STOPWATCH_RUN: begin
                    if (stop)
                       next_state = IDLE;
                    else if (pause)
                       next_state = STOPWATCH_PAUSE;
                end 

                STOPWATCH_PAUSE: begin
                    if (stop)
                        next_state = IDLE;
                    else if (resume)
                        next_state = STOPWATCH_RUN;
                end

                COUNTDOWN_RUN: begin
                    if (stop) 
                       next_state = IDLE;
                    else if (countdown_done)
                        next_state = COMPLETE;
                    else if (pause)
                        next_state = COUNTDOWN_PAUSE;
                end

                COUNTDOWN_PAUSE: begin
                    if (stop)
                       next_state = IDLE;
                    else if (resume)
                       next_state = COUNTDOWN_RUN;
                end

                COMPLETE: begin
                    if (acknowledge)
                       next_state = IDLE;
                end

                default: begin
                    next_state = IDLE;
                end

        endcase

    end


    // Combinational logic for output generation
    always @(*) begin

        // Default output values
        stopwatch_enable = 1'b0;
        countdown_enable = 1'b0;
        lap_enable = 1'b0;
        system_complete = 1'b0;

        case (current_state)

          STOPWATCH_RUN: begin
            stopwatch_enable = 1'b1;
            lap_enable = 1'b1;
          end

          COUNTDOWN_RUN: begin
            countdown_enable = 1'b1;
          end

          COMPLETE: begin
            system_complete = 1'b1;
          end

    endcase

    end

endmodule

