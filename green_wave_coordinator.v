
module green_wave_coordinator #(
    parameter GREEN_WAVE_DELAY = 4,
    parameter COUNTER_WIDTH = 8
)(
    input wire clk,
    input wire rst_n,

    input wire a_ns_green,
    input wire b_ready,
    input wire emergency_override,

    output wire b_ns_enable,
    output reg delay_active
);

    reg a_green_prev;
    reg [COUNTER_WIDTH-1:0] delay_count;

    // Compensate for one-cycle rising-edge detection latency.
    localparam DELAY_TARGET =
        (GREEN_WAVE_DELAY > 1) ?
        GREEN_WAVE_DELAY - 2 : 0;

    // Delay completes when the compensated count is reached.
    wire delay_complete =
        delay_active &&
        (delay_count >= DELAY_TARGET);

    // Junction B starts only when it is ready and
    // the green-wave delay has completed.
    assign b_ns_enable =
        delay_complete &&
        b_ready &&
        !emergency_override;

    always @(posedge clk) begin

        if (!rst_n) begin
            a_green_prev <= 1'b0;
            delay_count <= 0;
            delay_active <= 1'b0;
        end

        else if (emergency_override) begin
            a_green_prev <= a_ns_green;
            delay_count <= 0;
            delay_active <= 1'b0;
        end

        else begin

            // Remember Junction A's previous green state.
            a_green_prev <= a_ns_green;

            // Detect Junction A NS GREEN rising edge.
            if (a_ns_green && !a_green_prev) begin
                delay_count <= 0;
                delay_active <= 1'b1;
            end

            else if (delay_active) begin

                // Increment until the compensated target.
                if (delay_count < DELAY_TARGET)
                    delay_count <= delay_count + 1'b1;

                // Stop after Junction B accepts permission.
                if (b_ns_enable) begin
                    delay_count <= 0;
                    delay_active <= 1'b0;
                end

            end

        end
    end

endmodule
