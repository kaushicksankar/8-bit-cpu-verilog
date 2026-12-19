// 8-bit register with async reset and enable. Used as the accumulator.
module register_8bit(
    input clk,
    input reset,
    input enable,
    input [7:0] d,
    output reg [7:0] q
);

always @(posedge clk or posedge reset) begin
    if (reset)
        q <= 8'd0;
    else if (enable)
        q <= d;
end

endmodule
