module PedestrianTrafficLight(
    input clk,               // System clock
    input reset,             // System reset
    input walk_request,      // Button to request walk
    output reg red, green,   // Pedestrian signal outputs
    output [6:0] seg,        // 7-segment display output
    output an                // Display digit control (1: ones, 0: tens)
);

    // Clock divider for 1 Hz timing
    reg slow_clk;
    reg [24:0] clk_divider = 0;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            clk_divider <= 0;
            slow_clk <= 0;
        end else if (clk_divider == 25000000) begin // Assuming 50 MHz input clock
            slow_clk <= ~slow_clk;
            clk_divider <= 0;
        end else
            clk_divider <= clk_divider + 1;
    end

    // FSM state encoding
    parameter STOP = 1'b0, WALK = 1'b1;
    reg state, next_state;
    reg [3:0] ones_counter, tens_counter;

    // FSM state transition
    always @(posedge slow_clk or posedge reset) begin
        if (reset)
            state <= STOP;
        else
            state <= next_state;
    end

    // FSM next state logic and timer control
    always @(*) begin
        case (state)
            STOP: begin
                red = 1; green = 0;
                next_state = (walk_request) ? WALK : STOP;
            end
            WALK: begin
                red = 0; green = 1;
                if (tens_counter == 0 && ones_counter == 0)
                    next_state = STOP;
                else
                    next_state = WALK;
            end
        endcase
    end

    // Timer logic
    always @(posedge slow_clk or posedge reset) begin
        if (reset) begin
            ones_counter <= 4'd0; 
            tens_counter <= 4'd0;
        end else if (state == WALK) begin
            if (ones_counter == 9) begin
                if (tens_counter < 9) begin
                    ones_counter <= 0;
                    tens_counter <= tens_counter + 1;
                end
            end else
                ones_counter <= ones_counter + 1;
        end else if (state == STOP) begin
            ones_counter <= 4'd0;
            tens_counter <= 4'd0;
        end
    end

    // 7-Segment Display Multiplexer
    reg digit_select; // Controls which digit is displayed
    always @(posedge slow_clk or posedge reset) begin
        if (reset)
            digit_select <= 0;
        else
            digit_select <= ~digit_select;
    end

    assign an = digit_select;
    wire [3:0] digit = (digit_select) ? ones_counter : tens_counter;

    // 7-Segment Display Decoder
    SevenSegDecoder decoder (
        .digit(digit),
        .seg(seg)
    );

endmodule
