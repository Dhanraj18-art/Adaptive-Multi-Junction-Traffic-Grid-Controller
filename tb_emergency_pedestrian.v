
`timescale 1ns/1ps

module tb_emergency_pedestrian;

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

    initial begin
        clk = 0;
        rst_n = 0;
        emergency_override = 0;
        ped_req_a = 0;
        ped_req_b = 0;
        errors = 0;

        $display("--------------------------------");
        $display("EMERGENCY PEDESTRIAN TEST STARTED");
        $display("--------------------------------");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Request pedestrian crossing at Junction A.
        ped_req_a = 1;

        // Wait until crossing becomes active.
        wait (ped_walk_a == 1);
        $display("PASS: Junction A pedestrian crossing started");

        // Assert emergency during pedestrian crossing.
        @(negedge clk);
        emergency_override = 1;

        #1;

        if (ns_red_a && ew_red_a &&
            ns_red_b && ew_red_b &&
            !ns_green_a && !ew_green_a &&
            !ns_green_b && !ew_green_b &&
            !ped_walk_a && !ped_walk_b) begin
            $display("PASS: Emergency forces both junctions ALL RED");
            $display("PASS: Pedestrian WALK disabled");
        end
        else begin
            $display("FAIL: Emergency safety check");
            errors = errors + 1;
        end

        // Hold emergency for three clock cycles.
        repeat (3) @(posedge clk);
        #1;

        if (ns_red_a && ew_red_a &&
            ns_red_b && ew_red_b)
            $display("PASS: ALL RED maintained");
        else begin
            $display("FAIL: ALL RED not maintained");
            errors = errors + 1;
        end

        // Release emergency.
        @(negedge clk);
        emergency_override = 0;
        ped_req_a = 0;

        // Wait for safe recovery.
        wait (ns_green_a == 1);
        $display("PASS: Junction A safely recovered");

        wait (ns_green_b == 1);
        $display("PASS: Junction B safely recovered");

        if (errors == 0)
            $display("ALL EMERGENCY PEDESTRIAN TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end

    initial begin
        #5000;
        $display("FAIL: TEST TIMEOUT");
        $finish;
    end

endmodule
