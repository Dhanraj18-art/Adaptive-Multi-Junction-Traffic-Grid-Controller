
module emergency_controller (
    input  wire clk,
    input  wire rst_n,
    input  wire emergency_override,

    output reg  emergency_active,
    output wire force_all_red
);

    // Registered emergency status
    always @(posedge clk) begin
        if (!rst_n)
            emergency_active <= 1'b0;
        else
            emergency_active <= emergency_override;
    end

    // Immediate all-red command
    assign force_all_red = emergency_override;

endmodule
