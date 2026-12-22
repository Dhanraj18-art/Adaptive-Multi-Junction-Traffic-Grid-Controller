
`timescale 1ns/1ps

module tb_green_wave_coordinator;

    reg clk;
    reg rst_n;
    reg a_ns_green;
    reg b_ready;
    reg emergency_override;

    wire b_ns_enable;
    wire delay_active;

    integer cycle_count;

    green_wave_coordinator #(
        .GREEN_WAVE_DELAY(4),
        .COUNTER_WIDTH(8)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .a_ns_green(a_ns_green),
        .b_ready(b_ready),
        .emergency_override(emergency_override),
        .b_ns_enable(b_ns_enable),
        .delay_active(delay_active)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        a_ns_green = 0;
        b_ready = 0;
        emergency_override = 0;
        cycle_count = 0;

        $display("--------------------------------");
        $display("GREEN WAVE TEST STARTED");
        $display("--------------------------------");

        // Reset
        repeat (2) @(posedge clk);
        #1 rst_n = 1;

        // Test 1: Start A NS GREEN
        @(negedge clk);
        a_ns_green = 1;

        @(posedge clk);
        #1;

        if (delay_active)
            $display("PASS: A NS GREEN starts delay");
        else
            $display("FAIL: Delay did not start");

        // Keep B not ready.
        // Permission must remain LOW.
        b_ready = 0;

        repeat (5) begin
            @(posedge clk);
            #1;
            cycle_count = cycle_count + 1;

            if (b_ns_enable) begin
                $display("FAIL: B enabled before ready");
                $finish;
            end
        end

        $display("PASS: B permission blocked while not ready");

        // Make B ready.
        @(negedge clk);
        b_ready = 1;

        // Wait for permission.
        wait (b_ns_enable == 1);
        #1;

        if (delay_active == 1'b0)
            $display("PASS: Delay completed and B enabled");
        else
            $display("FAIL: Delay did not complete");

        // Test 2: Emergency suppresses permission.
        @(negedge clk);
        emergency_override = 1;

        #1;

        if (!b_ns_enable)
            $display("PASS: Emergency suppresses B permission");
        else
            $display("FAIL: Emergency did not suppress permission");

        // Release emergency
        @(negedge clk);
        emergency_override = 0;

        // Test 3: Reset
        @(negedge clk);
        rst_n = 0;

        @(posedge clk);
        #1;

        if (!delay_active && !b_ns_enable)
            $display("PASS: Reset clears coordinator");
        else
            $display("FAIL: Reset failed");

        $display("--------------------------------");
        $display("GREEN WAVE TEST COMPLETED");
        $display("--------------------------------");

        $finish;

    end

endmodule
