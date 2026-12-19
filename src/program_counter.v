// Program counter. Priority: reset > load (jump) > enable (count up).
module program_counter(
    input clk,
    input reset,
    input enable,
    input load,
    input [7:0] load_value,
    output reg [7:0] count
);

always @(posedge clk or posedge reset) begin
    if (reset)
        count <= 8'd0;
    else if (load)
        count <= load_value;
    else if (enable)
        count <= count + 1;
end

endmodule
