`timescale 1ns / 1ps

// 1-bit Positive-Edge D Flip-Flop (with async active-high reset for clean startup)
module dff_1bit (
    input  wire clk,
    input  wire rst,
    input  wire d,
    output reg  q
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 1'b0;
        else
            q <= d;
    end
endmodule

// 4-bit Positive-Edge Register Bank (built from 4x dff_1bit)
module dff_4bit (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] d,
    output wire [3:0] q
);
    dff_1bit u_ff0 (.clk(clk), .rst(rst), .d(d[0]), .q(q[0]));
    dff_1bit u_ff1 (.clk(clk), .rst(rst), .d(d[1]), .q(q[1]));
    dff_1bit u_ff2 (.clk(clk), .rst(rst), .d(d[2]), .q(q[2]));
    dff_1bit u_ff3 (.clk(clk), .rst(rst), .d(d[3]), .q(q[3]));
endmodule