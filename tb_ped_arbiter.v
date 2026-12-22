
`timescale 1ns/1ps

module tb_ped_arbiter;

    reg clk;
    reg rst_n;
    reg req_a, req_b;
    reg done_a, done_b;

    wire grant_a, grant_b, busy;

    ped_arbiter dut (
        .clk(clk),
        .rst_n(rst_n),
        .req_a(req_a),
        .req_b(req_b),
        .done_a(done_a),
        .done_b(done_b),
        .grant_a(grant_a),
        .grant_b(grant_b),
        .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        req_a = 0;
        req_b = 0;
        done_a = 0;
        done_b = 0;

        $display("PEDESTRIAN ARBITER TEST STARTED");

        // Reset
        repeat (2) @(posedge clk);
        #1 rst_n = 1;

        // Test 1: Only A requests
        @(negedge clk);
        req_a = 1;

        @(posedge clk);
        #1;

        if (grant_a && !grant_b && busy)
            $display("PASS: Junction A granted");
        else
            $display("FAIL: Junction A grant");

        // Complete A crossing
        @(negedge clk);
        req_a = 0;
        done_a = 1;

        @(posedge clk);
        #1;

        if (!busy && !grant_a && !grant_b)
            $display("PASS: Junction A grant released");
        else
            $display("FAIL: Junction A release");

        // Test 2: Only B requests
        @(negedge clk);
        done_a = 0;
        req_b = 1;

        @(posedge clk);
        #1;

        if (grant_b && !grant_a && busy)
            $display("PASS: Junction B granted");
        else
            $display("FAIL: Junction B grant");

        // Complete B crossing
        @(negedge clk);
        req_b = 0;
        done_b = 1;

        @(posedge clk);
        #1;

        // Test 3: Simultaneous requests
        @(negedge clk);
        done_b = 0;
        req_a = 1;
        req_b = 1;

        @(posedge clk);
        #1;

        if (grant_a && !grant_b)
            $display("PASS: Round-robin priority selects A");
        else
            $display("FAIL: Expected A priority");

        // Complete A
        @(negedge clk);
        done_a = 1;
        req_a = 0;

        @(posedge clk);
        #1;

        // B remains waiting; it should receive the next grant.
        @(negedge clk);
        done_a = 0;

        @(posedge clk);
        #1;

        if (grant_b && !grant_a && busy)
            $display("PASS: Waiting Junction B granted");
        else
            $display("FAIL: Junction B fairness");

        // Complete B
        @(negedge clk);
        req_b = 0;
        done_b = 1;

        @(posedge clk);
        #1;

        if (!busy)
            $display("PASS: Arbiter released after B completion");
        else
            $display("FAIL: Arbiter release after B");

        $display("--------------------------------");
        $display("PEDESTRIAN ARBITER TEST COMPLETED");
        $display("--------------------------------");

        $finish;

    end

endmodule
