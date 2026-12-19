// Instruction register: stores the fetched byte and splits it into
// a 4-bit opcode and a 4-bit operand.
module instruction_register(
    input clk,
    input reset,
    input [7:0] instruction,
    input enable,
    output reg [3:0] opcode,
    output reg [3:0] operand
);

always @(posedge clk or posedge reset) begin
    if (reset) begin
        opcode  <= 4'd0;
        operand <= 4'd0;
    end
    else if (enable) begin
        opcode  <= instruction[7:4];
        operand <= instruction[3:0];
    end
end

endmodule
