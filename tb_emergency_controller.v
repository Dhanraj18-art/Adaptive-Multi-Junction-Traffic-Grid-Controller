
`timescale 1ns/1ps

module tb_emergency_controller;

    reg clk;
    reg rst_n;
    reg emergency_override;

    wire emergency_active;
    wire force_all_red;

    emergency_controller dut (
        .clk(clk),
        .rst_n(rst_n),
        .emergency_override(emergency_override),
        .emergency_active(emergency_active),
        .force_all_red(force_all_red)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        emergency_override = 0;

        $display("--------------------------------");
        $display("EMERGENCY CONTROLLER TEST STARTED");
        $display("--------------------------------");

        // Test 1: Reset
        repeat (2) @(posedge clk);
        #1 rst_n = 1;

        if (!emergency_active && !force_all_red)
            $display("PASS: Reset clears emergency status");
        else
            $display("FAIL: Reset");

        // Test 2: Assert emergency
        @(negedge clk);
        emergency_override = 1;
        #1;

        if (force_all_red)
            $display("PASS: Immediate ALL-RED command");
        else
            $display("FAIL: ALL-RED command");

        @(posedge clk);
        #1;

        if (emergency_active)
            $display("PASS: Emergency status registered");
        else
            $display("FAIL: Emergency status");

        // Test 3: Hold emergency
        repeat (3) begin
            @(posedge clk);
            #1;

            if (force_all_red && emergency_active)
                $display("PASS: Emergency maintained");
            else begin
                $display("FAIL: Emergency not maintained");
                $finish;
            end
        end

        // Test 4: Release emergency
        @(negedge clk);
        emergency_override = 0;
        #1;

        if (!force_all_red)
            $display("PASS: ALL-RED command released");

        @(posedge clk);
        #1;

        if (!emergency_active)
            $display("PASS: Emergency status cleared");
        else
            $display("FAIL: Emergency status not cleared");

        $display("--------------------------------");
        $display("ALL EMERGENCY TESTS COMPLETED");
        $display("--------------------------------");

        $finish;

    end

endmodule
