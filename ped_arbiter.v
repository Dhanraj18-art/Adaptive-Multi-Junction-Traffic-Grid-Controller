
module ped_arbiter (
    input  wire clk,
    input  wire rst_n,

    input  wire req_a,
    input  wire req_b,

    input  wire done_a,
    input  wire done_b,

    output reg  grant_a,
    output reg  grant_b,
    output reg  busy
);

    // 0 = Junction A has priority
    // 1 = Junction B has priority
    reg priority;

    always @(posedge clk) begin

        if (!rst_n) begin
            priority <= 1'b0;
            grant_a  <= 1'b0;
            grant_b  <= 1'b0;
            busy     <= 1'b0;
        end

        else begin

            // Release grant when crossing is complete
            if (busy && done_a) begin
                grant_a <= 1'b0;
                grant_b <= 1'b0;
                busy    <= 1'b0;
                priority <= 1'b1;
            end

            else if (busy && done_b) begin
                grant_a <= 1'b0;
                grant_b <= 1'b0;
                busy    <= 1'b0;
                priority <= 1'b0;
            end

            // Select next request when arbiter is idle
            else if (!busy) begin

                if (req_a && req_b) begin

                    if (priority == 1'b0) begin
                        grant_a <= 1'b1;
                        grant_b <= 1'b0;
                    end
                    else begin
                        grant_a <= 1'b0;
                        grant_b <= 1'b1;
                    end

                    busy <= 1'b1;

                end

                else if (req_a) begin
                    grant_a <= 1'b1;
                    grant_b <= 1'b0;
                    busy    <= 1'b1;
                end

                else if (req_b) begin
                    grant_a <= 1'b0;
                    grant_b <= 1'b1;
                    busy    <= 1'b1;
                end

            end

        end
    end

endmodule
