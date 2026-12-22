
`timescale 1ns/1ps

module tb_amtgc_top;

    reg clk;
    reg rst_n;

    reg emergency_override;
    reg ped_req_a;
    reg ped_req_b;

    reg [1:0] density_a;
    reg [1:0] density_b;

    wire ns_red_a, ns_yellow_a, ns_green_a;
    wire ew_red_a, ew_yellow_a, ew_green_a;
    wire ped_walk_a;

    wire ns_red_b, ns_yellow_b, ns_green_b;
    wire ew_red_b, ew_yellow_b, ew_green_b;
    wire ped_walk_b;

    wire emergency_active;
    wire grant_a, grant_b;

    integer cycle_count;
    integer a_green_cycle;
    integer b_green_cycle;
    integer errors;
    integer timeout_count;

    // DUT
    amtgc_top DUT (
        .clk(clk),
        .rst_n(rst_n),
        .emergency_override(emergency_override),
        .ped_req_a(ped_req_a),
        .ped_req_b(ped_req_b),
        .density_a(density_a),
        .density_b(density_b),

        .ns_red_a(ns_red_a),
        .ns_yellow_a(ns_yellow_a),
        .ns_green_a(ns_green_a),
        .ew_red_a(ew_red_a),
        .ew_yellow_a(ew_yellow_a),
        .ew_green_a(ew_green_a),
        .ped_walk_a(ped_walk_a),

        .ns_red_b(ns_red_b),
        .ns_yellow_b(ns_yellow_b),
        .ns_green_b(ns_green_b),
        .ew_red_b(ew_red_b),
        .ew_yellow_b(ew_yellow_b),
        .ew_green_b(ew_green_b),
        .ped_walk_b(ped_walk_b),

        .emergency_active(emergency_active),
        .grant_a(grant_a),
        .grant_b(grant_b)
    );

    // Clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Cycle counter
    always @(posedge clk) begin
        cycle_count = cycle_count + 1;
    end

    // Safety monitor
    always @(negedge clk) begin
        if (rst_n) begin

            if (ns_green_a && ew_green_a) begin
                $display("FAIL: Junction A conflicting greens");
                errors = errors + 1;
            end

            if (ns_green_b && ew_green_b) begin
                $display("FAIL: Junction B conflicting greens");
                errors = errors + 1;
            end

            if (ped_walk_a && ped_walk_b) begin
                $display("FAIL: Both pedestrian walks active");
                errors = errors + 1;
            end

            if (grant_a && grant_b) begin
                $display("FAIL: Both pedestrian grants active");
                errors = errors + 1;
            end

            if (emergency_override) begin
                if (!(ns_red_a && ew_red_a &&
                      ns_red_b && ew_red_b)) begin
                    $display("FAIL: Emergency ALL-RED violation");
                    errors = errors + 1;
                end

                if (ped_walk_a || ped_walk_b) begin
                    $display("FAIL: Pedestrian walk during emergency");
                    errors = errors + 1;
                end
            end
        end
    end

    // Main test
    initial begin

        cycle_count = 0;
        a_green_cycle = -1;
        b_green_cycle = -1;
        errors = 0;
        timeout_count = 0;

        rst_n = 0;
        emergency_override = 0;
        ped_req_a = 0;
        ped_req_b = 0;

        density_a = 2'b01;
        density_b = 2'b01;

        $display("----------------------------------");
        $display("AMTGC INTEGRATION TEST STARTED");
        $display("----------------------------------");

        // Reset test
        repeat (3) @(posedge clk);
        #1;

        if (ns_red_a && ew_red_a &&
            ns_red_b && ew_red_b) begin
            $display("PASS: Both junctions reset to ALL RED");
        end else begin
            $display("FAIL: Reset ALL-RED condition");
            errors = errors + 1;
        end

        @(negedge clk);
        rst_n = 1;

        // Wait for Junction A NS GREEN
        timeout_count = 0;

        while (!ns_green_a && timeout_count < 100) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (ns_green_a) begin
            a_green_cycle = cycle_count;
            $display("PASS: Junction A NS GREEN reached at cycle %0d",
                     a_green_cycle);
        end else begin
            $display("FAIL: Junction A NS GREEN timeout");
            errors = errors + 1;
        end

        // Wait for Junction B NS GREEN
        timeout_count = 0;

        while (!ns_green_b && timeout_count < 100) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (ns_green_b) begin
            b_green_cycle = cycle_count;
            $display("PASS: Junction B NS GREEN reached at cycle %0d",
                     b_green_cycle);
        end else begin
            $display("FAIL: Junction B NS GREEN timeout");
            errors = errors + 1;
        end

        // Green-wave verification
        if (a_green_cycle >= 0 && b_green_cycle >= 0) begin
            if ((b_green_cycle - a_green_cycle) == 4) begin
                $display("PASS: Exact 4-cycle green-wave verified");
            end else begin
                $display("FAIL: Expected 4 cycles, observed %0d",
                         b_green_cycle - a_green_cycle);
                errors = errors + 1;
            end
        end

        // Emergency test
        $display("----------------------------------");
        $display("TEST: EMERGENCY OVERRIDE");
        $display("----------------------------------");

        @(negedge clk);
        emergency_override = 1;
        #1;

        if (ns_red_a && ew_red_a &&
            ns_red_b && ew_red_b &&
            !ns_green_a && !ew_green_a &&
            !ns_green_b && !ew_green_b &&
            !ped_walk_a && !ped_walk_b) begin
            $display("PASS: Emergency forces both junctions ALL RED");
        end else begin
            $display("FAIL: Emergency ALL-RED condition");
            errors = errors + 1;
        end

        repeat (3) begin
            @(posedge clk);
            #1;

            if (ns_red_a && ew_red_a &&
                ns_red_b && ew_red_b &&
                !ped_walk_a && !ped_walk_b) begin
                $display("PASS: Emergency ALL-RED maintained");
            end else begin
                $display("FAIL: Emergency safety violation");
                errors = errors + 1;
            end
        end

        // Release emergency
        @(negedge clk);
        emergency_override = 0;

        // Junction A recovery
        timeout_count = 0;

        while (!ns_green_a && timeout_count < 100) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (ns_green_a) begin
            $display("PASS: Junction A safely recovers");
        end else begin
            $display("FAIL: Junction A recovery timeout");
            errors = errors + 1;
        end

        // Junction B recovery
        timeout_count = 0;

        while (!ns_green_b && timeout_count < 100) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (ns_green_b) begin
            $display("PASS: Junction B safely recovers");
        end else begin
            $display("FAIL: Junction B recovery timeout");
            errors = errors + 1;
        end

        // Adaptive density inputs
        $display("----------------------------------");
        $display("TEST: ADAPTIVE TRAFFIC DENSITY");
        $display("----------------------------------");

        @(negedge clk);
        density_a = 2'b00;
        density_b = 2'b10;

        $display("Junction A density = LOW");
        $display("Junction B density = HIGH");

        repeat (30) @(posedge clk);

        // Final result
        $display("----------------------------------");

        if (errors == 0) begin
            $display("ALL AMTGC INTEGRATION TESTS PASSED");
        end else begin
            $display("AMTGC INTEGRATION TEST FAILED");
            $display("Total errors = %0d", errors);
        end

        $display("Total cycles = %0d", cycle_count);
        $display("----------------------------------");

        $finish;
    end

    // Overall timeout
    initial begin
        #100000;
        $display("FAIL: Overall simulation timeout");
        $finish;
    end

endmodule
