
module adaptive_timing_controller #(
    parameter COUNTER_WIDTH = 16,
    parameter MIN_GREEN_TIME = 6,
    parameter BASE_GREEN_TIME = 8,
    parameter MAX_GREEN_TIME = 12
)(
    input wire [1:0] density_a,
    input wire [1:0] density_b,

    output reg [COUNTER_WIDTH-1:0] green_time_a,
    output reg [COUNTER_WIDTH-1:0] green_time_b
);

    always @(*) begin
        case (density_a)
            2'b00: green_time_a = MIN_GREEN_TIME;
            2'b01: green_time_a = BASE_GREEN_TIME;
            2'b10: green_time_a = MAX_GREEN_TIME;
            default: green_time_a = BASE_GREEN_TIME;
        endcase

        case (density_b)
            2'b00: green_time_b = MIN_GREEN_TIME;
            2'b01: green_time_b = BASE_GREEN_TIME;
            2'b10: green_time_b = MAX_GREEN_TIME;
            default: green_time_b = BASE_GREEN_TIME;
        endcase
    end

endmodule

