module stopwatch_timer_system # (
    parameter CLK_FREQ_HZ = 50000000
)(

    // System input variables
    input wire clk,
    input wire reset,
    input wire clear,

    // User control variables
    input wire start,
    input wire mode_select,
    input wire pause,
    input wire resume,
    input wire stop,
    input wire acknowledge,

    // Countdown control variables
    input wire countdown_load,
    input wire [6:0] preset_minutes,
    input wire [5:0] preset_seconds,

    // Lap control variables
    input wire lap_request,
    input wire show_lap,

    // Display output variables
    output wire [6:0] segment,
    output wire [1:0] digit_select,
    output wire [3:0] digit_value,
    output wire [3:0] digit_enable,

    // Status output variables
    output wire alarm,
    output wire system_complete
);


/* ------------ Constructing different types of internal signals -----------*/
    
    // Clock tick generator 
    wire tick_1s;

    // Control unit
    wire stopwatch_enable;
    wire countdown_enable;
    wire lap_enable;

    // Stopwatch
    wire [6:0] stopwatch_minutes;
    wire [5:0] stopwatch_seconds;

    // Countdown time
    wire [6:0] countdown_minutes;
    wire [5:0] countdown_seconds;
    wire countdown_done;

    // Lap capture
    wire [6:0] lap_minutes;
    wire [5:0] lap_seconds;

    // Displaying the data selection
    reg [6:0] display_minutes;
    reg [5:0] display_seconds;

/* ------------------------------------------------------------------------ */


    /* --------- Clock tick generator ------------ */
    clock_tick_generator #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ)
    ) clock_unit (
        .clk(clk),
        .reset(reset),
        .tick_1s(tick_1s)
    );


    /* ------------ Control unit FSM --------------- */
    control_unit control_unit_inst (
        .clk(clk),
        .reset(reset),
        .start(start),
        .mode_select(mode_select),
        .pause(pause),
        .resume(resume),
        .stop(stop),
        .countdown_done(countdown_done),
        .acknowledge(acknowledge),
        .stopwatch_enable(stopwatch_enable),
        .countdown_enable(countdown_enable),
        .lap_enable(lap_enable),
        .system_complete(system_complete)
    );


    /* -------------- Stopwatch -------------------- */
    stopwatch stopwatch_inst (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .enable(stopwatch_enable),
        .tick_1s(tick_1s),
        .minutes(stopwatch_minutes),
        .seconds(stopwatch_seconds)
    );


    /* ----------------- Countdown timer ------------- */
    countdown_timer countdown_inst (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .load(countdown_load),
        .enable(countdown_enable),
        .tick_1s(tick_1s),
        .preset_minutes(preset_minutes),
        .preset_seconds(preset_seconds),
        .minutes(countdown_minutes),
        .seconds(countdown_seconds),
        .alarm(alarm),
        .done(countdown_done)
    );


    /* ----------------- Lap capture ------------------ */
    lap_capture lap_inst (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .lap_capture(lap_request && lap_enable),
        .stopwatch_minutes(stopwatch_minutes),
        .stopwatch_seconds(stopwatch_seconds),
        .lap_minutes(lap_minutes),
        .lap_seconds(lap_seconds)
    );


    /* ------------ Display data selection -------------- */
    always @(*) begin

        if (show_lap) begin

            display_minutes = lap_minutes;
            display_seconds = lap_seconds;

        end

        else if (mode_select) begin

            display_minutes = countdown_minutes;
            display_seconds = countdown_seconds;

        end

        else begin

            display_minutes = stopwatch_minutes;
            display_seconds = stopwatch_seconds;
        
        end

    end


    /* --------------- Display controller --------------- */
    display_controller display_inst (
        .clk(clk),
        .reset(reset),
        .minutes(display_minutes),
        .seconds(display_seconds),
        .digit_select(digit_select),
        .digit_value(digit_value),
        .digit_enable(digit_enable)
    );


    /* ------------ Seven segment decoder --------------- */
    seven_segment_decoder decoder_inst (

        .digit_value(digit_value),
        .segment(segment)

    );


endmodule

