
module junction_controller #(
    parameter GREEN_TIME    = 8,
    parameter YELLOW_TIME   = 3,
    parameter RED_TIME      = 2,
    parameter PED_TIME      = 6,
    parameter COUNTER_WIDTH = 16
)(
    input wire clk,
    input wire rst_n,
    input wire ns_green_enable,
    input wire [COUNTER_WIDTH-1:0] adaptive_green_time,

    input wire emergency_override,

    input wire ped_req,
    input wire ped_grant,

    output wire ped_req_out,
    output reg ped_done,
    output reg ped_walk,

    output reg ns_red,
    output reg ns_yellow,
    output reg ns_green,
    output wire ns_green_ready,

    output reg ew_red,
    output reg ew_yellow,
    output reg ew_green
);

    // -----------------------------------------
    // FSM STATE DEFINITIONS
    // -----------------------------------------

    localparam S_NS_GREEN  = 3'd0;
    localparam S_NS_YELLOW = 3'd1;
    localparam S_ALL_RED_1 = 3'd2;
    localparam S_EW_GREEN  = 3'd3;
    localparam S_EW_YELLOW = 3'd4;
    localparam S_ALL_RED_2 = 3'd5;
    localparam S_PED_WALK  = 3'd6;

    reg [2:0] state;
    reg [2:0] ped_return_state;

    // -----------------------------------------
    // INTERNAL REGISTERS
    // -----------------------------------------

    reg ped_pending;

    reg timer_start;
    reg timer_started;

    reg [COUNTER_WIDTH-1:0] timer_target;

    wire timer_done;
    wire timer_active;

    // -----------------------------------------
    // GENERIC TIMER INSTANCE
    // -----------------------------------------

    generic_timer #(
        .COUNTER_WIDTH(COUNTER_WIDTH)
    ) phase_timer (
        .clk(clk),
        .rst_n(rst_n),
        .start(timer_start),
        .count_target(timer_target),
        .done(timer_done),
        .active(timer_active)
    );

    // -----------------------------------------
    // PEDESTRIAN REQUEST OUTPUT
    // -----------------------------------------

    assign ped_req_out = ped_pending | ped_req;

    // -----------------------------------------
    // TIMER TARGET SELECTION
    // -----------------------------------------

    always @(*) begin

        case (state)

            S_NS_GREEN:
                timer_target = adaptive_green_time;

            S_NS_YELLOW:
                timer_target = YELLOW_TIME;

            S_ALL_RED_1:
                timer_target = RED_TIME;

            S_EW_GREEN:
                timer_target = adaptive_green_time;

            S_EW_YELLOW:
                timer_target = YELLOW_TIME;

            S_ALL_RED_2:
                timer_target = RED_TIME;

            S_PED_WALK:
                timer_target = PED_TIME;

            default:
                timer_target = RED_TIME;

        endcase

    end
assign ns_green_ready =
    (state == S_ALL_RED_2) &&
    timer_done &&
    timer_started &&
    !emergency_override;
    // -----------------------------------------
    // MAIN FSM SEQUENTIAL LOGIC
    // -----------------------------------------

    always @(posedge clk) begin

        if (!rst_n) begin

            state            <= S_ALL_RED_1;
            ped_return_state <= S_ALL_RED_1;

            ped_pending      <= 1'b0;
            ped_done         <= 1'b0;

            timer_start      <= 1'b1;
            timer_started    <= 1'b0;

        end else begin

            // Default values
            timer_start <= 1'b0;
            ped_done    <= 1'b0;

            // Store pedestrian requests
            if (ped_req)
                ped_pending <= 1'b1;

            // ---------------------------------
            // EMERGENCY OVERRIDE
            // ---------------------------------

            if (emergency_override) begin

                state         <= S_ALL_RED_1;
                timer_start   <= 1'b1;
                timer_started <= 1'b0;

            end else begin

                // Detect timer start
                if (timer_start)
                    timer_started <= 1'b1;

                case (state)

                    // -------------------------
                    // NORTH-SOUTH GREEN
                    // -------------------------

                    S_NS_GREEN: begin

                        if (timer_done && timer_started) begin

                            state         <= S_NS_YELLOW;
                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // NORTH-SOUTH YELLOW
                    // -------------------------

                    S_NS_YELLOW: begin

                        if (timer_done && timer_started) begin

                            state         <= S_ALL_RED_1;
                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // FIRST ALL-RED PERIOD
                    // -------------------------

                    S_ALL_RED_1: begin

                        // Wait for complete RED_TIME
                        if (timer_done && timer_started) begin

                            if ((ped_pending || ped_req) &&
                                ped_grant) begin

                                ped_return_state <= S_ALL_RED_1;

                                ped_pending <= 1'b0;

                                state <= S_PED_WALK;

                            end else begin

                                state <= S_EW_GREEN;

                            end

                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // EAST-WEST GREEN
                    // -------------------------

                    S_EW_GREEN: begin

                        if (timer_done && timer_started) begin

                            state         <= S_EW_YELLOW;
                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // EAST-WEST YELLOW
                    // -------------------------

                    S_EW_YELLOW: begin

                        if (timer_done && timer_started) begin

                            state         <= S_ALL_RED_2;
                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // SECOND ALL-RED PERIOD
                    // -------------------------

                    
S_ALL_RED_2: begin

    // Wait until the complete RED_TIME has elapsed.
    if (timer_done && timer_started) begin

        if ((ped_pending || ped_req) && ped_grant) begin

            ped_return_state <= S_ALL_RED_2;
            ped_pending <= 1'b0;
            state <= S_PED_WALK;

            timer_start <= 1'b1;
            timer_started <= 1'b0;

        end

        // Wait for green-wave permission before NS GREEN.
        else if (ns_green_enable) begin

            state <= S_NS_GREEN;

            timer_start <= 1'b1;
            timer_started <= 1'b0;

        end

        // Otherwise remain in ALL RED.
    end

end


                    // -------------------------
                    // PEDESTRIAN WALK
                    // -------------------------

                    S_PED_WALK: begin

                        if (timer_done && timer_started) begin

                            state    <= ped_return_state;
                            ped_done <= 1'b1;

                            timer_start   <= 1'b1;
                            timer_started <= 1'b0;

                        end

                    end

                    // -------------------------
                    // DEFAULT SAFE STATE
                    // -------------------------

                    default: begin

                        state         <= S_ALL_RED_1;
                        timer_start   <= 1'b1;
                        timer_started <= 1'b0;

                    end

                endcase

            end

        end

    end

    // -----------------------------------------
    // MOORE OUTPUT LOGIC
    // -----------------------------------------

    always @(*) begin

        // Default: all vehicle directions RED
        ns_red    = 1'b1;
        ns_yellow = 1'b0;
        ns_green  = 1'b0;

        ew_red    = 1'b1;
        ew_yellow = 1'b0;
        ew_green  = 1'b0;

        ped_walk  = 1'b0;

        // Emergency forces all vehicle signals RED
        if (emergency_override) begin

            ns_red = 1'b1;
            ew_red = 1'b1;

        end else begin

            case (state)

                S_NS_GREEN: begin

                    ns_red   = 1'b0;
                    ns_green = 1'b1;

                end

                S_NS_YELLOW: begin

                    ns_red    = 1'b0;
                    ns_yellow = 1'b1;

                end

                S_ALL_RED_1: begin

                    ns_red = 1'b1;
                    ew_red = 1'b1;

                end

                S_EW_GREEN: begin

                    ew_red   = 1'b0;
                    ew_green = 1'b1;

                end

                S_EW_YELLOW: begin

                    ew_red    = 1'b0;
                    ew_yellow = 1'b1;

                end

                S_ALL_RED_2: begin

                    ns_red = 1'b1;
                    ew_red = 1'b1;

                end

                S_PED_WALK: begin

                    ns_red   = 1'b1;
                    ew_red   = 1'b1;
                    ped_walk = 1'b1;

                end

                default: begin

                    ns_red = 1'b1;
                    ew_red = 1'b1;

                end

            endcase

        end

    end

endmodule
