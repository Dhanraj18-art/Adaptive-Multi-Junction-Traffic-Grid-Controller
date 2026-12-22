
`timescale 1ns/1ps

module tb_generic_timer;

    reg clk;
    reg rst_n;

    reg start4, start8, start12;

    reg [3:0]  target4;
    reg [7:0]  target8;
    reg [11:0] target12;

    wire done4, active4;
    wire done8, active8;
    wire done12, active12;

    // 4-bit timer
    generic_timer #(
        .COUNTER_WIDTH(4)
    ) TIMER_4BIT (
        .clk(clk),
        .rst_n(rst_n),
        .start(start4),
        .count_target(target4),
        .done(done4),
        .active(active4)
    );

    // 8-bit timer
    generic_timer #(
        .COUNTER_WIDTH(8)
    ) TIMER_8BIT (
        .clk(clk),
        .rst_n(rst_n),
        .start(start8),
        .count_target(target8),
        .done(done8),
        .active(active8)
    );

    // 12-bit timer
    generic_timer #(
        .COUNTER_WIDTH(12)
    ) TIMER_12BIT (
        .clk(clk),
        .rst_n(rst_n),
        .start(start12),
        .count_target(target12),
        .done(done12),
        .active(active12)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Wait for a specified number of clock cycles
    task wait_cycles;
        input integer cycles;
        integer i;
        begin
            for (i = 0; i < cycles; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin

        $display("--------------------------------");
        $display(" GENERIC TIMER TESTBENCH STARTED");
        $display("--------------------------------");

        rst_n = 0;

        start4 = 0;
        start8 = 0;
        start12 = 0;

        target4 = 0;
        target8 = 0;
        target12 = 0;

        wait_cycles(2);

        // Release reset
        @(negedge clk);
        rst_n = 1;

        // TEST 1: Three different counter widths
        $display("TEST 1: Testing 4, 8 and 12-bit timers");

        target4  = 3;
        target8  = 5;
        target12 = 9;

        @(negedge clk);
        start4  = 1;
        start8  = 1;
        start12 = 1;

        @(posedge clk);
        #1;
        start4  = 0;
        start8  = 0;
        start12 = 0;

        if (!active4 || !active8 || !active12) begin
            $display("FAIL: Timers did not start correctly");
            $finish;
        end

        wait_cycles(3);

        if (!done4 || !active8 || !active12) begin
            $display("FAIL: 4-bit timer timing incorrect");
            $finish;
        end

        $display("PASS: 4-bit timer completed after 3 cycles");

        wait_cycles(2);

        if (!done8 || !active12) begin
            $display("FAIL: 8-bit timer timing incorrect");
            $finish;
        end

        $display("PASS: 8-bit timer completed after 5 cycles");

        wait_cycles(4);

        if (!done12 || active12) begin
            $display("FAIL: 12-bit timer timing incorrect");
            $finish;
        end

        $display("PASS: 12-bit timer completed after 9 cycles");

        // TEST 2: Zero target
        $display("TEST 2: Testing zero target");

        target4 = 0;

        @(negedge clk);
        start4 = 1;

        @(posedge clk);
        #1;
        start4 = 0;

        if (!done4 || active4) begin
            $display("FAIL: Zero target test");
            $finish;
        end

        $display("PASS: Zero target completed immediately");

        // TEST 3: Reset while timer is active
        $display("TEST 3: Reset during counting");

        target8 = 6;

        @(negedge clk);
        start8 = 1;

        @(posedge clk);
        #1;
        start8 = 0;

        wait_cycles(2);

        @(negedge clk);
        rst_n = 0;

        @(posedge clk);
        #1;

        if (active8 || done8) begin
            $display("FAIL: Reset did not clear timer");
            $finish;
        end

        $display("PASS: Reset cleared active timer");

        @(negedge clk);
        rst_n = 1;

        // TEST 4: Restart timer
        $display("TEST 4: Timer restart");

        target8 = 2;

        @(negedge clk);
        start8 = 1;

        @(posedge clk);
        #1;
        start8 = 0;

        wait_cycles(2);

        if (!done8 || active8) begin
            $display("FAIL: Timer restart test");
            $finish;
        end

        $display("PASS: Timer restarted and completed correctly");

        $display("--------------------------------");
        $display(" ALL GENERIC TIMER TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
