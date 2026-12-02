`timescale 1ns / 1ps

module tb_part1;
    reg        clk;
    reg        rst;
    reg  [3:0] a, b;
    reg        c0;
    wire [3:0] sum_out;
    wire       cout_out;

    integer ia, ib, ic;
    integer pass_cnt, fail_cnt;

    part1_cla_dff_top dut (
        .clk      (clk),
        .rst      (rst),
        .a        (a),
        .b        (b),
        .c0       (c0),
        .sum_out  (sum_out),
        .cout_out (cout_out)
    );

    // 100 MHz clock (T = 10 ns)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Apply vector -> Posedge 1 latches input D-FFs -> Posedge 2 latches output D-FFs
    task run_vec;
        input [3:0] ta;
        input [3:0] tb;
        input       tc;
        input       verbose;
        reg   [4:0] expected;
        begin
            @(negedge clk);
            a  = ta;
            b  = tb;
            c0 = tc;

            @(posedge clk); // Input D-FFs capture a, b
            @(posedge clk); // Output D-FFs capture CLA result
            #1;

            expected = ta + tb + tc;
            if ({cout_out, sum_out} === expected) begin
                pass_cnt = pass_cnt + 1;
                if (verbose)
                    $display("[PASS] A=%b (%2d) + B=%b (%2d) + C0=%b => Cout=%b Sum=%b (%2d)",
                             ta, ta, tb, tb, tc, cout_out, sum_out, {cout_out, sum_out});
            end else begin
                fail_cnt = fail_cnt + 1;
                $display("[FAIL] A=%b + B=%b + C0=%b | Got=%b, Exp=%b @ %0t ns",
                         ta, tb, tc, {cout_out, sum_out}, expected, $time);
            end
        end
    endtask

    initial begin
        $dumpfile("part1_wave.vcd");
        $dumpvars(0, tb_part1);

        pass_cnt = 0;
        fail_cnt = 0;
        rst = 1'b1;
        a   = 4'b0000;
        b   = 4'b0000;
        c0  = 1'b0;

        #12 rst = 1'b0;

        $display("================ PART-I: DIRECTED SPICE VECTORS ================");
        run_vec(4'b0000, 4'b0000, 1'b0, 1'b1); // 0 + 0 + 0 = 0
        run_vec(4'b0101, 4'b0011, 1'b0, 1'b1); // 5 + 3 + 0 = 8
        run_vec(4'b1111, 4'b0000, 1'b0, 1'b1); // 15 + 0 + 0 = 15
        run_vec(4'b1111, 4'b0001, 1'b0, 1'b1); // 15 + 1 + 0 = 16 (Full b0 path)
        run_vec(4'b1111, 4'b0000, 1'b0, 1'b1); // 15 + 0 + 0 = 15
        run_vec(4'b1111, 4'b0000, 1'b1, 1'b1); // 15 + 0 + 1 = 16 (Q9 c0 path)
        run_vec(4'b1111, 4'b0000, 1'b0, 1'b1); // 15 + 0 + 0 = 15
        run_vec(4'b1010, 4'b0111, 1'b1, 1'b1); // 10 + 7 + 1 = 18
        run_vec(4'b1111, 4'b1111, 1'b1, 1'b1); // 15 + 15 + 1 = 31

        $display("================ PART-I: EXHAUSTIVE 512-VECTOR SWEEP ================");
        for (ic = 0; ic < 2; ic = ic + 1) begin
            for (ia = 0; ia < 16; ia = ia + 1) begin
                for (ib = 0; ib < 16; ib = ib + 1) begin
                    run_vec(ia[3:0], ib[3:0], ic[0], 1'b0);
                end
            end
        end

        $display("=====================================================================");
        $display("PART-I SUMMARY: %0d PASSED, %0d FAILED (9 directed + 512 exhaustive)", pass_cnt, fail_cnt);
        $display("=====================================================================");
        $finish;
    end
endmodule