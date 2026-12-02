`timescale 1ns / 1ps

module tb_part2;
    reg  [7:0] a, b;
    reg        cin0;
    reg        simd_mode;
    wire [7:0] sum;
    wire       c4_0;
    wire       c8;

    integer i;
    integer pass_cnt, fail_cnt;

    part2_simd_adder_8bit dut (
        .a         (a),
        .b         (b),
        .cin0      (cin0),
        .simd_mode (simd_mode),
        .sum       (sum),
        .c4_0      (c4_0),
        .c8        (c8)
    );

    task check_simd;
        input [7:0] ta;
        input [7:0] tb;
        input       tcin;
        input       tmode;
        input       verbose;
        reg   [8:0] exp_8b;
        reg   [4:0] exp_lo, exp_hi;
        begin
            a         = ta;
            b         = tb;
            cin0      = tcin;
            simd_mode = tmode;
            #10;

            if (tmode == 1'b0) begin
                // Unified 8-bit Mode
                exp_8b = ta + tb + tcin;
                if ({c8, sum} === exp_8b) begin
                    pass_cnt = pass_cnt + 1;
                    if (verbose)
                        $display("[PASS][MODE 0 - 8-bit] A=0x%02h + B=0x%02h + Cin=%b => C8=%b Sum=0x%02h (c4_0=%b)",
                                 ta, tb, tcin, c8, sum, c4_0);
                end else begin
                    fail_cnt = fail_cnt + 1;
                    $display("[FAIL][MODE 0 - 8-bit] A=0x%02h + B=0x%02h + Cin=%b | Got=%b_%02h, Exp=%b_%02h",
                             ta, tb, tcin, c8, sum, exp_8b[8], exp_8b[7:0]);
                end
            end else begin
                // Dual Independent 4-bit Mode (upper nibble cin1 forced to 0)
                exp_lo = ta[3:0] + tb[3:0] + tcin;
                exp_hi = ta[7:4] + tb[7:4];
                if ({c4_0, sum[3:0]} === exp_lo && {c8, sum[7:4]} === exp_hi && dut.cin1 === 1'b0) begin
                    pass_cnt = pass_cnt + 1;
                    if (verbose)
                        $display("[PASS][MODE 1 - Dual4] Lo:%h+%h+%b=%b_%h | Hi:%h+%h+0=%b_%h (cin1=%b)",
                                 ta[3:0], tb[3:0], tcin, c4_0, sum[3:0],
                                 ta[7:4], tb[7:4], c8, sum[7:4], dut.cin1);
                end else begin
                    fail_cnt = fail_cnt + 1;
                    $display("[FAIL][MODE 1 - Dual4] A=0x%02h B=0x%02h Cin=%b | Got Lo=%b_%h Hi=%b_%h cin1=%b",
                             ta, tb, tcin, c4_0, sum[3:0], c8, sum[7:4], dut.cin1);
                end
            end
        end
    endtask

    initial begin
        $dumpfile("part2_wave.vcd");
        $dumpvars(0, tb_part2);

        pass_cnt = 0;
        fail_cnt = 0;

        $display("================ PART-II: DIRECTED MODE 0 (8-BIT) ================");
        check_simd(8'h00, 8'h00, 1'b0, 1'b0, 1'b1);
        check_simd(8'h0F, 8'h01, 1'b0, 1'b0, 1'b1); // Cross-nibble carry: 0x10
        check_simd(8'hFF, 8'h00, 1'b0, 1'b0, 1'b1); // Worst-case setup: 0xFF
        check_simd(8'hFF, 8'h00, 1'b1, 1'b0, 1'b1); // Worst-case carry ripple: 1_00
        check_simd(8'h55, 8'hAA, 1'b1, 1'b0, 1'b1); // Alternating propagate: 1_00
        check_simd(8'hFF, 8'hFF, 1'b1, 1'b0, 1'b1); // Max overflow: 1_FF

        $display("================ PART-II: DIRECTED MODE 1 (DUAL 4-BIT) ================");
        check_simd(8'hFF, 8'h00, 1'b0, 1'b1, 1'b1); // Lo=0_F, Hi=0_F
        check_simd(8'hFF, 8'h00, 1'b1, 1'b1, 1'b1); // Carry blocked! Lo=1_0, Hi=0_F (cin1=0)
        check_simd(8'hFF, 8'h10, 1'b1, 1'b1, 1'b1); // Independent upper overflow! Lo=1_0, Hi=1_0
        check_simd(8'hA9, 8'h38, 1'b1, 1'b1, 1'b1); // Lo:9+8+1=1_2, Hi:A+3+0=0_D
        check_simd(8'hFF, 8'hFF, 1'b1, 1'b1, 1'b1); // Lo:15+15+1=1_F, Hi:15+15+0=1_E

        $display("================ PART-II: 2000 RANDOMIZED TESTS ================");
        for (i = 0; i < 1000; i = i + 1) begin
            check_simd({$random} & 8'hFF, {$random} & 8'hFF, {$random} & 1'b1, 1'b0, 1'b0);
            check_simd({$random} & 8'hFF, {$random} & 8'hFF, {$random} & 1'b1, 1'b1, 1'b0);
        end

        $display("=================================================================");
        $display("PART-II SUMMARY: %0d PASSED, %0d FAILED (11 directed + 2000 random)", pass_cnt, fail_cnt);
        $display("=================================================================");
        $finish;
    end
endmodule