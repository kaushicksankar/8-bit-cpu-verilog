// Control unit: decodes the opcode into control signals.
module control_unit(
    input [3:0] opcode,
    input acc_zero,              // 1 when the accumulator is zero (for JZ)
    output reg sel,
    output reg [2:0] alu_op,
    output reg acc_enable,
    output reg pc_load,
    output reg pc_enable
);

always @(*) begin
    // defaults: accumulator untouched, PC counts normally
    sel        = 1'b0;
    alu_op     = 3'b000;
    acc_enable = 1'b0;
    pc_load    = 1'b0;
    pc_enable  = 1'b1;

    case (opcode)
        4'b0001: begin              // LDA
            sel        = 1'b1;
            acc_enable = 1'b1;
        end
        4'b0010: begin              // ADD
            alu_op     = 3'b000;
            acc_enable = 1'b1;
        end
        4'b0011: begin              // SUB
            alu_op     = 3'b001;
            acc_enable = 1'b1;
        end
        4'b0100: begin              // JMP
            pc_load    = 1'b1;
        end
        4'b0101: begin              // JZ
            if (acc_zero)
                pc_load = 1'b1;
        end
        4'b1111: begin              // HALT
            pc_enable  = 1'b0;
        end
        default: ;                  // unknown opcode: do nothing
    endcase
end

endmodule
