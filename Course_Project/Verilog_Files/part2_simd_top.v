`timescale 1ns / 1ps

// Part-II Top: 8-bit SIMD-Reconfigurable Adder using two Black-Box 4-bit CLAs
module part2_simd_adder_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin0,
    input  wire       simd_mode, // 0: 8-bit mode, 1: Dual 4-bit mode
    output wire [7:0] sum,
    output wire       c4_0,      // Lower 4-bit carry-out (valid in Dual 4-bit mode)
    output wire       c8         // Upper 4-bit / 8-bit final carry-out
);
    wire cin1;

    // Lower 4-bit CLA (Bits [3:0])
    cla_4bit u_cla0 (
        .a   (a[3:0]),
        .b   (b[3:0]),
        .c0  (cin0),
        .sum (sum[3:0]),
        .c4  (c4_0)
    );

    // Inter-Block Carry-Gating Cell
    carry_gate u_carry_gate (
        .c4_0      (c4_0),
        .simd_mode (simd_mode),
        .cin1      (cin1)
    );

    // Upper 4-bit CLA (Bits [7:4])
    cla_4bit u_cla1 (
        .a   (a[7:4]),
        .b   (b[7:4]),
        .c0  (cin1),
        .sum (sum[7:4]),
        .c4  (c8)
    );
endmodule