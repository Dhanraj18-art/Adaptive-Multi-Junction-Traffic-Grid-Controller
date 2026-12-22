
`timescale 1ns/1ps

module tb_amtgc_random;

    reg clk;
    reg rst_n;
    reg emergency_override;
    reg ped_req_a;
    reg ped_req_b;

    wire ns_red_a, ns_yellow_a, ns_green_a;
    wire ew_red_a, ew_yellow_a, ew_green_a;

    wire ns_red_b, ns_yellow_b, ns_green_b;
    wire ew_red_b, ew_yellow_b, ew_green_b;

    wire ped_walk_a, ped_walk_b;
    wire emergency_active;
    wire grant_a, grant_b;

    integer errors;
    integer cycle;
    integer seed;

    amtgc_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .emergency_override(emergency_override),
        .ped_req_a(ped_req_a),
        .ped_req_b(ped_req_b),

        .ns_red_a(ns_red_a),
        .ns_yellow_a(ns_yellow_a),
        .ns_green_a(ns_green_a),
        .ew_red_a(ew_red_a),
        .ew_yellow_a(ew_yellow_a),
        .ew_green_a(ew_green_a),

        .ns_red_b(ns_red_b),
        .ns_yellow_b(ns_yellow_b),
        .ns_green_b(ns_green_b),
        .ew_red_b(ew_red_b),
        .ew_yellow_b(ew_yellow_b),
        .ew_green_b(ew_green_b),

        .ped_walk_a(ped_walk_a),
        .ped_walk_b(ped_walk_b),
        .emergency_active(emergency_active),
        .grant_a(grant_a),
        .grant_b(grant_b)
    );

    always #5 clk = ~clk;

    // Safety monitor
    always @(posedge clk) begin
        #1;
        if (rst_n) begin

            // Junction A conflicting green check
            if (ns_green_a && ew_green_a) begin
                $display("FAIL: Junction A conflicting GREEN at cycle %0d", cycle);
                errors = errors + 1;
            end

            // Junction B conflicting green check
            if (ns_green_b && ew_green_b) begin
                $display("FAIL: Junction B conflicting GREEN at cycle %0d", cycle);
                errors = errors + 1;
            end

            // Pedestrian walk mutual exclusion
            if (ped_walk_a && ped_walk_b) begin
                $display("FAIL: Both pedestrian crossings active");
                errors = errors + 1;
            end

            // Arbiter grant mutual exclusion
            if (grant_a && grant_b) begin
                $display("FAIL: Both pedestrian grants active");
                errors = errors + 1;
            end

            // Emergency safety check
            if (emergency_override) begin
                if (!(ns_red_a && ew_red_a &&
                      ns_red_b && ew_red_b &&
                      !ns_green_a && !ew_green_a &&
                      !ns_green_b && !ew_green_b &&
                      !ns_yellow_a && !ew_yellow_a &&
                      !ns_yellow_b && !ew_yellow_b &&
                      !ped_walk_a && !ped_walk_b)) begin

                    $display("FAIL: Emergency safety violation at cycle %0d", cycle);
                    errors = errors + 1;
                end
            end
        end
    end

    initial begin
        clk = 0;
        rst_n = 0;
        emergency_override = 0;
        ped_req_a = 0;
        ped_req_b = 0;
        errors = 0;
        cycle = 0;
        seed = 32'h12345678;

        $display("--------------------------------");
        $display("RANDOMIZED AMTGC TEST STARTED");
        $display("--------------------------------");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Run 100 randomized test cycles.
        for (cycle = 0; cycle < 100; cycle = cycle + 1) begin
            @(negedge clk);

            // Deterministic pseudo-random requests.
            seed = (seed << 1) ^ ((seed & 32'h80000000) ? 32'h04C11DB7 : 0);

            ped_req_a = seed[0];
            ped_req_b = seed[3];

            // Emergency activation in selected cycles.
            if ((cycle == 20) || (cycle == 21) ||
                (cycle == 55) || (cycle == 56) ||
                (cycle == 80))
                emergency_override = 1;
            else
                emergency_override = 0;
        end

        @(negedge clk);
        ped_req_a = 0;
        ped_req_b = 0;
        emergency_override = 0;

        repeat (10) @(posedge clk);
        #2;

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL RANDOMIZED SAFETY TESTS PASSED");
        else
            $display("RANDOMIZED TEST FAILED: %0d errors", errors);

        $display("Total randomized cycles: 100");
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #5000;
        $display("FAIL: RANDOMIZED TEST TIMEOUT");
        $finish;
    end

endmodule

