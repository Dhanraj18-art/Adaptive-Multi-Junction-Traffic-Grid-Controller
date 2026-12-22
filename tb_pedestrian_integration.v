`timescale 1ns/1ps

module tb_pedestrian_integration;

    reg clk;
    reg rst_n;
    reg emergency_override;
    reg ped_req_a;
    reg ped_req_b;

    wire grant_a, grant_b;
    wire ped_walk_a, ped_walk_b;
    wire emergency_active;

    wire ns_red_a, ns_yellow_a, ns_green_a;
    wire ew_red_a, ew_yellow_a, ew_green_a;

    wire ns_red_b, ns_yellow_b, ns_green_b;
    wire ew_red_b, ew_yellow_b, ew_green_b;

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
        $display("PEDESTRIAN INTEGRATION TEST STARTED");
        $display("--------------------------------");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // Both junctions request crossing.
        ped_req_a = 1;
        ped_req_b = 1;

        // Wait for Junction A grant.
  // Junction A receives first grant.
wait (grant_a == 1);
$display("PASS: Junction A receives first grant");

// Verify Junction A pedestrian crossing.
wait (ped_walk_a == 1);
$display("PASS: Junction A pedestrian crossing started");

wait (ped_walk_a == 0);
$display("PASS: Junction A pedestrian crossing completed");

wait (grant_a == 0);
$display("PASS: Junction A grant released");

// Junction B receives the next grant.
wait (grant_b == 1);
$display("PASS: Junction B receives next grant");

// Verify Junction B pedestrian crossing.
wait (ped_walk_b == 1);
$display("PASS: Junction B pedestrian crossing started");

wait (ped_walk_b == 0);
$display("PASS: Junction B pedestrian crossing completed");

wait (grant_b == 0);
$display("PASS: Junction B grant released");

        if (grant_a == 1) begin
            $display("FAIL: Both grants active simultaneously");
            errors = errors + 1;
        end

        // Release requests after observing both grants.
        @(negedge clk);
        ped_req_a = 0;
        ped_req_b = 0;

        repeat (3) @(posedge clk);

        if (errors == 0)
            $display("ALL PEDESTRIAN INTEGRATION TESTS PASSED");
        else
            $display("PEDESTRIAN TESTS FAILED: %0d errors", errors);

        $finish;
    end

    initial begin
        #5000;
        $display("FAIL: Testbench timeout");
        $finish;
    end

endmodule