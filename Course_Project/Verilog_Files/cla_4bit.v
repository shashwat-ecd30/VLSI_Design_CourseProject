`timescale 1ns / 1ps

// 4-bit Carry Lookahead Adder using Flattened Carry Equations
module cla_4bit (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       c0,
    output wire [3:0] sum,
    output wire       c4
);
    wire [3:0] p, g;
    wire c1, c2, c3;

    // Bitwise Propagate and Generate
    assign p = a ^ b;
    assign g = a & b;

    // Flattened Carry Lookahead Expressions
    assign c1 = g[0] | (p[0] & c0);
    assign c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c0);
    assign c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c0);
    assign c4 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0])
                     | (p[3] & p[2] & p[1] & p[0] & c0);

    // Sum Generation
    assign sum[0] = p[0] ^ c0;
    assign sum[1] = p[1] ^ c1;
    assign sum[2] = p[2] ^ c2;
    assign sum[3] = p[3] ^ c3;
endmodule