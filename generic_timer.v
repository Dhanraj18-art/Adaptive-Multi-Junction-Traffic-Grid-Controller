
module generic_timer #(
    parameter COUNTER_WIDTH = 16
)(
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [COUNTER_WIDTH-1:0] count_target,

    output reg done,
    output reg active
);

    reg [COUNTER_WIDTH-1:0] count;
    reg [COUNTER_WIDTH-1:0] target_reg;

    always @(posedge clk) begin

        if (!rst_n) begin
            count      <= 0;
            target_reg <= 0;
            done       <= 0;
            active     <= 0;
        end

        else if (start) begin
            count      <= 0;
            target_reg <= count_target;

            if (count_target == 0) begin
                done   <= 1;
                active <= 0;
            end
            else begin
                done   <= 0;
                active <= 1;
            end
        end

        else if (active) begin

            if (count == target_reg - 1'b1) begin
                done   <= 1;
                active <= 0;
            end
            else begin
                count <= count + 1'b1;
            end

        end

    end

endmodule
