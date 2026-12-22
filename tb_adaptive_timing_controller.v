
`timescale 1ns/1ps

module tb_adaptive_timing_controller;

    reg [1:0] density_a;
    reg [1:0] density_b;

    wire [15:0] green_time_a;
    wire [15:0] green_time_b;

    integer errors;

    adaptive_timing_controller dut (
        .density_a(density_a),
        .density_b(density_b),
        .green_time_a(green_time_a),
        .green_time_b(green_time_b)
    );

    initial begin
        errors = 0;

        $display("--------------------------------");
        $display("ADAPTIVE TIMING TEST STARTED");
        $display("--------------------------------");

        // Test 1: LOW density
        density_a = 2'b00;
        density_b = 2'b00;
        #10;

        if (green_time_a == 6 && green_time_b == 6)
            $display("PASS: LOW density = 6 cycles");
        else begin
            $display("FAIL: LOW density");
            errors = errors + 1;
        end

        // Test 2: MEDIUM density
        density_a = 2'b01;
        density_b = 2'b01;
        #10;

        if (green_time_a == 8 && green_time_b == 8)
            $display("PASS: MEDIUM density = 8 cycles");
        else begin
            $display("FAIL: MEDIUM density");
            errors = errors + 1;
        end

        // Test 3: HIGH density
        density_a = 2'b10;
        density_b = 2'b10;
        #10;

        if (green_time_a == 12 && green_time_b == 12)
            $display("PASS: HIGH density = 12 cycles");
        else begin
            $display("FAIL: HIGH density");
            errors = errors + 1;
        end

        // Test 4: Different density at each junction
        density_a = 2'b10;
        density_b = 2'b00;
        #10;

        if (green_time_a == 12 && green_time_b == 6)
            $display("PASS: Independent junction timing");
        else begin
            $display("FAIL: Independent timing");
            errors = errors + 1;
        end

        // Test 5: Reserved density
        density_a = 2'b11;
        density_b = 2'b11;
        #10;

        if (green_time_a == 8 && green_time_b == 8)
            $display("PASS: Reserved input defaults to 8 cycles");
        else begin
            $display("FAIL: Reserved input");
            errors = errors + 1;
        end

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL ADAPTIVE TIMING TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        $finish;
    end

endmodule
