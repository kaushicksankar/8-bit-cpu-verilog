// 8-bit ALU. A 9-bit internal result keeps the carry out of the add/sub.
module alu_8bit(
    input [7:0] a,
    input [7:0] b,
    input [2:0] opcode,
    output [7:0] result,
    output carry_out,
    output zero_flag
);

reg [8:0] temp;

always @(*) begin
    case (opcode)
        3'b000: temp = a + b;          // ADD
        3'b001: temp = a - b;          // SUB
        3'b010: temp = a & b;          // AND
        3'b011: temp = a | b;          // OR
        3'b100: temp = a ^ b;          // XOR
        3'b101: temp = {1'b0, ~a};     // NOT
        default: temp = 9'd0;
    endcase
end

assign result    = temp[7:0];
assign carry_out = temp[8];
assign zero_flag = (temp[7:0] == 8'd0);

endmodule
