`timescale 1ns/1ps

module traffic_light_fsm_tb;
    reg        clk;
    reg        reset;
    wire [2:0] main;
    wire [2:0] side;

    integer errors;

    // Instantiate the Device Under Test
    traffic_light_fsm uut (
        .clk  (clk),
        .reset(reset),
        .main (main),
        .side (side)
    );

    // 10 ns clock period (100 MHz scaled simulation clock)
    always #5 clk = ~clk;

    // Sample outputs safely at negedge clk (half-cycle after state updates)
    always @(negedge clk) begin
        // Safety assertion: both roads must never be green simultaneously
        if (main[0] && side[0]) begin
            errors = errors + 1;
            $display("t=%0t | ERROR: BOTH ROADS GREEN! main=%b side=%b", $time, main, side);
        end

        // Check valid one-hot light encodings
        if (!((main == 3'b001) || (main == 3'b010) || (main == 3'b100)) ||
            !((side == 3'b001) || (side == 3'b010) || (side == 3'b100))) begin
            errors = errors + 1;
            $display("t=%0t | ERROR: INVALID LIGHT CODE! main=%b side=%b", $time, main, side);
        end

        // Print readable status log for every clock cycle
        $display("t=%3t ns | rst=%b | state=%0d | timer=%0d | main=%b | side=%b",
                 $time, reset, uut.state, uut.timer, main, side);
    end

    initial begin
        $dumpfile("traffic_wave.vcd");
        $dumpvars(0, traffic_light_fsm_tb);

        clk    = 1'b0;
        reset  = 1'b1;
        errors = 0;

        $display("Starting Traffic Light FSM Simulation...");

        // Hold active-high reset for 2 clock edges, release on negedge
        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        // Run 2 full cycles (2 x 14 = 28 cycles) + 10 cycles into cycle 3
        // (lands inside S_SIDE_GREEN to test mid-cycle reset recovery)
        repeat (38) @(posedge clk);

        // Mid-cycle reset check
        @(negedge clk);
        $display("--- Applying mid-cycle reset ---");
        reset = 1'b1;

        repeat (2) @(posedge clk);
        @(negedge clk);
        if (uut.state !== 2'b00 || uut.timer !== 4'd0 || main !== 3'b001 || side !== 3'b100) begin
            errors = errors + 1;
            $display("ERROR: Reset did not restore S_MAIN_GREEN with timer=0!");
        end else begin
            $display("PASS: Mid-cycle reset restored S_MAIN_GREEN (main=001, side=100, timer=0)");
        end

        // Release reset and let it run a few more cycles
        reset = 1'b0;
        repeat (4) @(posedge clk);
        @(negedge clk);

        $display("Simulation finished with %0d error(s).", errors);
        $finish;
    end

endmodule