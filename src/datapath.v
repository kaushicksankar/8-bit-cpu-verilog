// Datapath: input mux + accumulator + ALU.
module datapath(
    input clk,
    input reset,
    input sel,                 // 1 = load operand, 0 = take ALU result
    input [2:0] alu_op,
    input acc_enable,
    input [3:0] operand,
    output [7:0] acc_out,
    output carry_out,
    output zero_flag
);

wire [7:0] operand_padded;
wire [7:0] alu_result;
wire [7:0] mux_out;

assign operand_padded = {4'b0000, operand};

assign mux_out = sel ? operand_padded : alu_result;

register_8bit acc (
    .clk(clk),
    .reset(reset),
    .enable(acc_enable),
    .d(mux_out),
    .q(acc_out)
);

alu_8bit alu (
    .a(acc_out),
    .b(operand_padded),
    .opcode(alu_op),
    .result(alu_result),
    .carry_out(carry_out),
    .zero_flag(zero_flag)
);

endmodule
