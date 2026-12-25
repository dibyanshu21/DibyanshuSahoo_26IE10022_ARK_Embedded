`timescale 1ns/1ps

// Two-road Traffic Light Controller modeled as a Moore FSM
// Output bit order: [2] = Red, [1] = Yellow, [0] = Green
module traffic_light_fsm (
    input  wire       clk,
    input  wire       reset,    // Active-high synchronous reset
    output reg  [2:0] main,     // Main road lights {R, Y, G}
    output reg  [2:0] side      // Side road lights {R, Y, G}
);

    // State encoding (2-bit binary)
    localparam [1:0] S_MAIN_GREEN  = 2'b00,
                     S_MAIN_YELLOW = 2'b01,
                     S_SIDE_GREEN  = 2'b10,
                     S_SIDE_YELLOW = 2'b11;

    // Light encoding: {Red, Yellow, Green}
    localparam [2:0] RED    = 3'b100,
                     YELLOW = 3'b010,
                     GREEN  = 3'b001;

    // Scaled-down durations (in clock cycles) for readable waveforms
    localparam [3:0] MAIN_GREEN_CYCLES  = 4'd6,
                     MAIN_YELLOW_CYCLES = 4'd2,
                     SIDE_GREEN_CYCLES  = 4'd4,
                     SIDE_YELLOW_CYCLES = 4'd2;

    reg [1:0] state, next_state;
    reg [3:0] timer; // Counts 0 .. (DURATION - 1) inside the current state

    // 1. Sequential block: updates state and counter-based timer on rising edge
    always @(posedge clk) begin
        if (reset) begin
            state <= S_MAIN_GREEN;
            timer <= 4'd0;
        end else if (next_state != state) begin
            state <= next_state;
            timer <= 4'd0;          // Reset counter when changing state
        end else begin
            timer <= timer + 4'd1;  // Stay in current state and increment
        end
    end

    // 2. Combinational next-state logic
    always @(*) begin
        next_state = state; // Default: hold current state

        case (state)
            S_MAIN_GREEN: begin
                if (timer == MAIN_GREEN_CYCLES - 4'd1)
                    next_state = S_MAIN_YELLOW;
            end

            S_MAIN_YELLOW: begin
                if (timer == MAIN_YELLOW_CYCLES - 4'd1)
                    next_state = S_SIDE_GREEN;
            end

            S_SIDE_GREEN: begin
                if (timer == SIDE_GREEN_CYCLES - 4'd1)
                    next_state = S_SIDE_YELLOW;
            end

            S_SIDE_YELLOW: begin
                if (timer == SIDE_YELLOW_CYCLES - 4'd1)
                    next_state = S_MAIN_GREEN;
            end

            default: begin
                next_state = S_MAIN_GREEN;
            end
        endcase
    end

    // 3. Combinational Moore output logic (depends only on current state)
    always @(*) begin
        case (state)
            S_MAIN_GREEN: begin
                main = GREEN;
                side = RED;
            end

            S_MAIN_YELLOW: begin
                main = YELLOW;
                side = RED;
            end

            S_SIDE_GREEN: begin
                main = RED;
                side = GREEN;
            end

            S_SIDE_YELLOW: begin
                main = RED;
                side = YELLOW;
            end

            default: begin
                // Safe fallback: Main Green / Side Red (never both green)
                main = GREEN;
                side = RED;
            end
        endcase
    end

endmodule