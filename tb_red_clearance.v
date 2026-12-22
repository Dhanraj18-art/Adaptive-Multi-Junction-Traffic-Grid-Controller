`timescale 1ns/1ps

module tb_red_clearance;

    reg clk;
    reg rst_n;
    reg emergency_override;
    reg ped_req;
    reg ped_grant;

    wire ped_req_out;
    wire ped_done;
    wire ped_walk;

    wire ns_red, ns_yellow, ns_green;
    wire ew_red, ew_yellow, ew_green;

    integer red_count;

    junction_controller #(
        .GREEN_TIME(8),
        .YELLOW_TIME(3),
        .RED_TIME(2),
        .PED_TIME(6),
        .COUNTER_WIDTH(16)
    ) dut (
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
        .ew_red(ew_red),
        .ew_yellow(ew_yellow),
        .ew_green(ew_green)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        emergency_override = 0;
        ped_req = 0;
        ped_grant = 0;
        red_count = 0;

        $display("----------------------------------");
        $display("RED CLEARANCE TEST STARTED");
        $display("----------------------------------");

        // Reset
        repeat (3) @(posedge clk);
        #1 rst_n = 1;

        // Wait for NS GREEN
        wait (ns_green == 1);
        $display("PASS: NS GREEN reached");

        // Wait for NS YELLOW
        wait (ns_yellow == 1);
        $display("PASS: NS YELLOW reached");

        // Request pedestrian crossing
        @(negedge clk);
        ped_req = 1;
        ped_grant = 1;

        // Wait for first ALL-RED state
        wait (dut.state == 3'd2);
        #1;

        if (ns_red && ew_red && !ped_walk)
            $display("PASS: Both directions RED before crossing");
        else begin
            $display("FAIL: Incorrect ALL-RED outputs");
            $finish;
        end

        // Wait until timer becomes active
        wait (dut.phase_timer.active == 1);

        // Count actual active timer cycles
        while (dut.phase_timer.active == 1) begin
            @(posedge clk);
            #1;

            red_count = red_count + 1;

            if (ped_walk) begin
                $display("FAIL: Pedestrian WALK started too early");
                $finish;
            end
        end

        $display("Timer active counting cycles = %0d", red_count);

        if (red_count == 2)
            $display("PASS: Exact RED_TIME of 2 cycles verified");
        else begin
            $display("FAIL: Expected 2 cycles, observed %0d",
                     red_count);
            $finish;
        end

        // FSM should now accept the pedestrian grant
        wait (ped_walk == 1);
        #1;

        if (ns_red && ew_red)
            $display("PASS: Pedestrian WALK starts with both directions RED");
        else begin
            $display("FAIL: Vehicle direction not RED during WALK");
            $finish;
        end

        $display("----------------------------------");
        $display("ALL RED CLEARANCE TESTS PASSED");
        $display("----------------------------------");

        $finish;

    end

endmodule