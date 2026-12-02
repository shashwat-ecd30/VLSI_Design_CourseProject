`timescale 1ns / 1ps

// Part-I Top: 13x Positive-Edge D-FFs + 4-bit CLA (Matches Fig. 1(i))
module part1_cla_dff_top (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       c0,
    output wire [3:0] sum_out,
    output wire       cout_out
);
    wire [3:0] a_q, b_q;     // Input D-FF outputs -> CLA inputs
    wire [3:0] sum_d;        // CLA sum outputs    -> Output D-FF inputs
    wire       c4_d;         // CLA carry output   -> Output D-FF input

    // Input Register Banks (8 D-FFs)
    dff_4bit u_dff_a (.clk(clk), .rst(rst), .d(a), .q(a_q));
    dff_4bit u_dff_b (.clk(clk), .rst(rst), .d(b), .q(b_q));

    // Combinational 4-bit CLA Core
    cla_4bit u_cla (
        .a   (a_q),
        .b   (b_q),
        .c0  (c0),
        .sum (sum_d),
        .c4  (c4_d)
    );

    // Output Register Banks (5 D-FFs)
    dff_4bit u_dff_s (.clk(clk), .rst(rst), .d(sum_d), .q(sum_out));
    dff_1bit u_dff_c (.clk(clk), .rst(rst), .d(c4_d),  .q(cout_out));
endmodule