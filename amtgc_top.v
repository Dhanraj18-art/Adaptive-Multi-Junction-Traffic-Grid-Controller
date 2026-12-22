
module amtgc_top #(
    parameter GREEN_TIME       = 8,
    parameter YELLOW_TIME      = 3,
    parameter RED_TIME         = 2,
    parameter PED_TIME         = 6,
    parameter GREEN_WAVE_DELAY = 4,
    parameter COUNTER_WIDTH    = 16
)(
    input wire clk,
    input wire rst_n,

    input wire emergency_override,

    input wire ped_req_a,
    input wire ped_req_b,
    input wire [1:0] density_a,
input wire [1:0] density_b,

    output wire ns_red_a,
    output wire ns_yellow_a,
    output wire ns_green_a,
    output wire ew_red_a,
    output wire ew_yellow_a,
    output wire ew_green_a,

    output wire ns_red_b,
    output wire ns_yellow_b,
    output wire ns_green_b,
    output wire ew_red_b,
    output wire ew_yellow_b,
    output wire ew_green_b,

    output wire ped_walk_a,
    output wire ped_walk_b,

    output wire emergency_active,
    output wire grant_a,
    output wire grant_b
);

    // Internal signals
    wire ped_request_a;
    wire ped_request_b;

    wire ped_done_a;
    wire ped_done_b;
    wire [COUNTER_WIDTH-1:0] green_time_a;
wire [COUNTER_WIDTH-1:0] green_time_b;

    wire arbiter_busy;

    wire force_all_red;

    wire ns_green_ready_a;
    wire ns_green_ready_b;
    wire b_ns_enable;

    wire delay_active;

    // ---------------------------------
    // Emergency Controller
    // ---------------------------------

    emergency_controller emergency_unit (
        .clk(clk),
        .rst_n(rst_n),
        .emergency_override(emergency_override),
        .emergency_active(emergency_active),
        .force_all_red(force_all_red)
    );

    // ---------------------------------
    // Pedestrian Arbiter
    // ---------------------------------

    ped_arbiter pedestrian_arbiter (
        .clk(clk),
        .rst_n(rst_n),

        .req_a(ped_request_a),
        .req_b(ped_request_b),

        .done_a(ped_done_a),
        .done_b(ped_done_b),

        .grant_a(grant_a),
        .grant_b(grant_b),
        .busy(arbiter_busy)
    );

    // ---------------------------------
    // Junction A
    // ---------------------------------
    adaptive_timing_controller #(
    .COUNTER_WIDTH(COUNTER_WIDTH),
    .MIN_GREEN_TIME(6),
    .BASE_GREEN_TIME(8),
    .MAX_GREEN_TIME(12)
) adaptive_timing_unit (
    .density_a(density_a),
    .density_b(density_b),
    .green_time_a(green_time_a),
    .green_time_b(green_time_b)
);
    junction_controller #(
        .GREEN_TIME(GREEN_TIME),
        .YELLOW_TIME(YELLOW_TIME),
        .RED_TIME(RED_TIME),
        .PED_TIME(PED_TIME),
        .COUNTER_WIDTH(COUNTER_WIDTH)
    ) junction_A (

        .clk(clk),
        .rst_n(rst_n),

        .emergency_override(force_all_red),

        .ped_req(ped_req_a),
        .ped_grant(grant_a),
        .adaptive_green_time(green_time_a),

        .ns_green_enable(1'b1),

        .ped_req_out(ped_request_a),
        .ped_done(ped_done_a),
        .ped_walk(ped_walk_a),

        .ns_red(ns_red_a),
        .ns_yellow(ns_yellow_a),
        .ns_green(ns_green_a),

        .ew_red(ew_red_a),
        .ew_yellow(ew_yellow_a),
        .ew_green(ew_green_a),
        .ns_green_ready(ns_green_ready_a)
    );

    // ---------------------------------
    // Junction B
    // ---------------------------------

    junction_controller #(
        .GREEN_TIME(GREEN_TIME),
        .YELLOW_TIME(YELLOW_TIME),
        .RED_TIME(RED_TIME),
        .PED_TIME(PED_TIME),
        .COUNTER_WIDTH(COUNTER_WIDTH)
    ) junction_B (

        .clk(clk),
        .rst_n(rst_n),

        .emergency_override(force_all_red),

        .ped_req(ped_req_b),
        .ped_grant(grant_b),
        .adaptive_green_time(green_time_b),

        .ns_green_enable(b_ns_enable),

        .ped_req_out(ped_request_b),
        .ped_done(ped_done_b),
        .ped_walk(ped_walk_b),

        .ns_red(ns_red_b),
        .ns_yellow(ns_yellow_b),
        .ns_green(ns_green_b),

        .ew_red(ew_red_b),
        .ew_yellow(ew_yellow_b),
        .ew_green(ew_green_b),

        .ns_green_ready(ns_green_ready_b)
    );

    // ---------------------------------
    // Green-Wave Coordinator
    // ---------------------------------

    green_wave_coordinator #(
        .GREEN_WAVE_DELAY(GREEN_WAVE_DELAY),
        .COUNTER_WIDTH(8)
    ) green_wave_unit (

        .clk(clk),
        .rst_n(rst_n),

        .a_ns_green(ns_green_a),
        .b_ready(ns_green_ready_b),

        .emergency_override(force_all_red),

        .b_ns_enable(b_ns_enable),
        .delay_active(delay_active)
    );

endmodule
