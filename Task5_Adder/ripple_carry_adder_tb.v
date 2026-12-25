`timescale 1ns/1ps

module ripple_carry_adder_tb;
    reg  [7:0] a, b;
    reg        cin;
    wire [7:0] sum;
    wire       cout;

    integer i, pass_count, fail_count;
    reg [8:0] expected;
    reg [7:0] rand_a, rand_b;
    reg       rand_cin;

    ripple_carry_adder uut (
        .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout)
    );

    task check_case(input [7:0] ta, input [7:0] tb, input tcin);
        begin
            a   = ta;
            b   = tb;
            cin = tcin;
            #10;
            expected = {1'b0, ta} + {1'b0, tb} + {8'b0, tcin};

            if ({cout, sum} === expected) begin
                pass_count = pass_count + 1;
                $display("t=%0t | a=%3d (0x%02h) b=%3d (0x%02h) cin=%b | sum=%3d (0x%02h) cout=%b | PASS",
                         $time, a, a, b, b, cin, sum, sum, cout);
            end else begin
                fail_count = fail_count + 1;
                $display("t=%0t | a=%3d (0x%02h) b=%3d (0x%02h) cin=%b | sum=%3d (0x%02h) cout=%b | FAIL (exp %3d)",
                         $time, a, a, b, b, cin, sum, sum, cout, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("rca_wave.vcd");
        $dumpvars(0, ripple_carry_adder_tb);

        pass_count = 0;
        fail_count = 0;

        // Directed test cases
        check_case(8'd0,   8'd0,   1'b0); // 0 + 0
        check_case(8'd0,   8'd0,   1'b1); // Carry-in only
        check_case(8'd255, 8'd1,   1'b0); // 255 + 1 full ripple + carry-out
        check_case(8'd255, 8'd255, 1'b1); // Maximum sum (511)
        check_case(8'h0F,  8'h01,  1'b0); // Lower-nibble carry ripple
        check_case(8'hAA,  8'h55,  1'b0); // Alternating bits, cin=0
        check_case(8'hAA,  8'h55,  1'b1); // Full propagate chain (cin -> cout)
        check_case(8'h80,  8'h80,  1'b0); // MSB carry-out only
        check_case(8'h7F,  8'h01,  1'b0); // 127 + 1 signed boundary

        // Random test cases (10 vectors)
        for (i = 0; i < 10; i = i + 1) begin
            rand_a   = {$random} % 256;
            rand_b   = {$random} % 256;
            rand_cin = {$random} % 2;
            check_case(rand_a, rand_b, rand_cin);
        end

        $display("Summary: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end
endmodule
