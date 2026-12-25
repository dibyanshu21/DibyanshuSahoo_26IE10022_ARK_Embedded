module ripple_carry_adder (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    output wire [7:0] sum,
    output wire       cout
);
    wire c1, c2, c3, c4, c5, c6, c7;

    full_adder fa0 (.a(a[0]), .b(b[0]), .cin(cin), .sum(sum[0]), .carry(c1));
    full_adder fa1 (.a(a[1]), .b(b[1]), .cin(c1),  .sum(sum[1]), .carry(c2));
    full_adder fa2 (.a(a[2]), .b(b[2]), .cin(c2),  .sum(sum[2]), .carry(c3));
    full_adder fa3 (.a(a[3]), .b(b[3]), .cin(c3),  .sum(sum[3]), .carry(c4));
    full_adder fa4 (.a(a[4]), .b(b[4]), .cin(c4),  .sum(sum[4]), .carry(c5));
    full_adder fa5 (.a(a[5]), .b(b[5]), .cin(c5),  .sum(sum[5]), .carry(c6));
    full_adder fa6 (.a(a[6]), .b(b[6]), .cin(c6),  .sum(sum[6]), .carry(c7));
    full_adder fa7 (.a(a[7]), .b(b[7]), .cin(c7),  .sum(sum[7]), .carry(cout));
endmodule