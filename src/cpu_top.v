// Top level: wires PC, ROM, IR, control unit and datapath together.
module cpu_top(
    input clk,
    input reset,
    output [7:0] acc_out,
    output [7:0] pc_out
);

wire [7:0] instr;
wire [3:0] opcode, operand;
wire sel, acc_enable, pc_load, pc_enable;
wire [2:0] alu_op;
wire carry_out, zero_flag;
wire acc_zero = (acc_out == 8'd0);

program_counter pc (
    .clk(clk), .reset(reset),
    .enable(pc_enable),
    .load(pc_load),
    .load_value({4'b0000, operand}),
    .count(pc_out)
);

rom r (
    .addr(pc_out),
    .data(instr)
);

// The IR loads 00 (a no-op) when a jump is taken, which flushes the
// instruction fetched from the wrong address. Its enable is tied to
// pc_enable so HALT stays in the IR and the CPU stays halted.
instruction_register ir (
    .clk(clk), .reset(reset),
    .instruction(pc_load ? 8'h00 : instr),
    .enable(pc_enable),
    .opcode(opcode), .operand(operand)
);

control_unit cu (
    .opcode(opcode),
    .acc_zero(acc_zero),
    .sel(sel), .alu_op(alu_op), .acc_enable(acc_enable),
    .pc_load(pc_load), .pc_enable(pc_enable)
);

datapath dp (
    .clk(clk), .reset(reset),
    .sel(sel), .alu_op(alu_op), .acc_enable(acc_enable),
    .operand(operand),
    .acc_out(acc_out), .carry_out(carry_out), .zero_flag(zero_flag)
);

endmodule
