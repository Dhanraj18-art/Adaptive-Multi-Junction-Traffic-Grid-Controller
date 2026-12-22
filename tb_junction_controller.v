
`timescale 1ns/1ps

module tb_junction_controller;

    reg clk;
    reg rst_n;

    reg ped_req;
    reg ped_grant;
    reg emergency_override;

    wire ped_req_out;
    wire ped_done;
    wire ped_walk;

    wire ns_red;
    wire ns_yellow;
    wire ns_green;

    wire ew_red;
    wire ew_yellow;
    wire ew_green;

    integer errors;

    // -----------------------------------------
    // DUT: JUNCTION CONTROLLER
    // -----------------------------------------

    junction_controller #(
        .GREEN_TIME(8),
        .YELLOW_TIME(3),
        .RED_TIME(2),
        .PED_TIME(6),
        .COUNTER_WIDTH(16)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),

        .emergency_override(emergency_override),

        .ped_req(ped_req),
        .ped_grant(ped_grant),

        .ped_req_out(ped_req_out),
        .ped_done(ped_done),
        .ped_walk(ped_walk),

        .ns_red(ns_red),
        .ns_yellow(ns_yellow),
        .ns_green(ns_green),
        .ns_green_enable(1'b1),

        .ew_red(ew_red),
        .ew_yellow(ew_yellow),
        .ew_green(ew_green)
    
    );

    // -----------------------------------------
    // CLOCK GENERATION
    // 10 ns clock period
    // -----------------------------------------

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // -----------------------------------------
    // WAIT FOR NS GREEN
    // -----------------------------------------

    task wait_for_ns_green;
        integer i;
        begin
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk);
                #1;
                if (ns_green)
                    i = 30;
            end

            if (!ns_green) begin
                $display("FAIL: NS GREEN not reached");
                errors = errors + 1;
            end
            else
                $display("PASS: NS GREEN reached");
        end
    endtask

    // -----------------------------------------
    // WAIT FOR NS YELLOW
    // -----------------------------------------

    task wait_for_ns_yellow;
        integer i;
        begin
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk);
                #1;
                if (ns_yellow)
                    i = 30;
            end

            if (!ns_yellow) begin
                $display("FAIL: NS YELLOW not reached");
                errors = errors + 1;
            end
            else
                $display("PASS: NS YELLOW reached");
        end
    endtask

    // -----------------------------------------
    // WAIT FOR EW GREEN
    // -----------------------------------------

    task wait_for_ew_green;
        integer i;
        begin
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk);
                #1;
                if (ew_green)
                    i = 30;
            end

            if (!ew_green) begin
                $display("FAIL: EW GREEN not reached");
                errors = errors + 1;
            end
            else
                $display("PASS: EW GREEN reached");
        end
    endtask

    // -----------------------------------------
    // WAIT FOR EW YELLOW
    // -----------------------------------------

    task wait_for_ew_yellow;
        integer i;
        begin
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk);
                #1;
                if (ew_yellow)
                    i = 30;
            end

            if (!ew_yellow) begin
                $display("FAIL: EW YELLOW not reached");
                errors = errors + 1;
            end
            else
                $display("PASS: EW YELLOW reached");
        end
    endtask

    // -----------------------------------------
    // WAIT FOR PEDESTRIAN WALK
    // -----------------------------------------

    task wait_for_ped_walk;
        integer i;
        begin
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk);
                #1;
                if (ped_walk)
                    i = 30;
            end

            if (!ped_walk) begin
                $display("FAIL: PEDESTRIAN WALK not reached");
                errors = errors + 1;
            end
            else
                $display("PASS: PEDESTRIAN WALK reached");
        end
    endtask

    // -----------------------------------------
    // MAIN TEST SEQUENCE
    // -----------------------------------------

    initial begin

        errors = 0;

        rst_n = 0;
        ped_req = 0;
        ped_grant = 0;
        emergency_override = 0;

        $display("------------------------------------");
        $display(" JUNCTION CONTROLLER TEST STARTED");
        $display("------------------------------------");

        // =====================================
        // TEST 1: RESET SAFETY
        // =====================================

        repeat (2) @(posedge clk);
        #1;

        if (ns_red && ew_red &&
            !ns_green && !ew_green &&
            !ns_yellow && !ew_yellow) begin

            $display("PASS: Reset produces ALL RED");

        end
        else begin

            $display("FAIL: Reset safety");
            errors = errors + 1;

        end

        // Release reset
        @(negedge clk);
        rst_n = 1;

        // =====================================
        // TEST 2: NS GREEN
        // =====================================

        wait_for_ns_green;

        if (!ew_green && ew_red)
            $display("PASS: EW remains RED during NS GREEN");
        else begin
            $display("FAIL: Conflicting traffic indication");
            errors = errors + 1;
        end

        // =====================================
        // TEST 3: NS YELLOW
        // =====================================

        wait_for_ns_yellow;

        // Request pedestrian crossing during yellow
        @(negedge clk);
        ped_req = 1;

        @(negedge clk);
        ped_req = 0;

        // Check stored pedestrian request
        repeat (2) @(posedge clk);
        #1;

        if (ped_req_out)
            $display("PASS: Pedestrian request stored");
        else begin
            $display("FAIL: Pedestrian request not stored");
            errors = errors + 1;
        end

        // =====================================
        // TEST 4: PEDESTRIAN GRANT
        // =====================================

        @(negedge clk);
        ped_grant = 1;

        wait_for_ped_walk;

        if (ns_red && ew_red &&
            !ns_green && !ew_green &&
            !ns_yellow && !ew_yellow)
            $display("PASS: All vehicle directions RED during pedestrian crossing");
        else begin
            $display("FAIL: Pedestrian safety violation");
            errors = errors + 1;
        end

        // =====================================
        // TEST 5: RESUME VEHICLE SEQUENCE
        // =====================================

        wait_for_ew_green;

        if (ns_red && ew_green)
            $display("PASS: Vehicle sequence resumed safely");
        else begin
            $display("FAIL: Incorrect vehicle resume");
            errors = errors + 1;
        end

        @(negedge clk);
        ped_grant = 0;

        // =====================================
        // TEST 6: EW YELLOW
        // =====================================

        wait_for_ew_yellow;

        // =====================================
        // TEST 7: RETURN TO NS GREEN
        // =====================================

        wait_for_ns_green;

        // =====================================
        // TEST 8: EMERGENCY OVERRIDE
        // =====================================

        $display("TEST 8: Emergency Override");

        // Assert emergency during NS GREEN
        @(negedge clk);
        emergency_override = 1;

        // Check after next rising clock edge
        @(posedge clk);
        #1;

        if (ns_red && ew_red &&
            !ns_green && !ew_green &&
            !ns_yellow && !ew_yellow &&
            !ped_walk) begin

            $display("PASS: Emergency forces ALL RED");

        end
        else begin

            $display("FAIL: Emergency ALL RED condition");
            errors = errors + 1;

        end

        // Hold emergency for three clock cycles
        repeat (3) @(posedge clk);
        #1;

        if (ns_red && ew_red &&
            !ns_green && !ew_green &&
            !ns_yellow && !ew_yellow &&
            !ped_walk) begin

            $display("PASS: ALL RED maintained during emergency");

        end
        else begin

            $display("FAIL: Emergency safety not maintained");
            errors = errors + 1;

        end

        // Release emergency
        @(negedge clk);
        emergency_override = 0;

        // Controller should restart safely
        wait_for_ew_green;

        if (ns_red && ew_green)
            $display("PASS: Safe recovery after emergency");
        else begin
            $display("FAIL: Emergency recovery");
            errors = errors + 1;
        end

        // =====================================
        // FINAL TEST REPORT
        // =====================================

        $display("------------------------------------");

        if (errors == 0)
            $display("ALL JUNCTION CONTROLLER TESTS PASSED");
        else
            $display("TEST FAILED: %0d error(s)", errors);

        $display("------------------------------------");

        $finish;

    end

endmodule
