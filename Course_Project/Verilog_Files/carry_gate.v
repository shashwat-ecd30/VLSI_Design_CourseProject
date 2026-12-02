`timescale 1ns / 1ps

// Part-II Black-Box Inter-Block Carry-Gating Cell
//   simd_mode = 0 -> 8-bit Mode     (cin1 = c4_0)
//   simd_mode = 1 -> Dual 4-bit Mode (cin1 = 0)
module carry_gate (
    input  wire c4_0,
    input  wire simd_mode,
    output wire cin1
);
    assign cin1 = c4_0 & (~simd_mode);
endmodule