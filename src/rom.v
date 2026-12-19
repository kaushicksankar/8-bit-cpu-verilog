// Program memory (read-only). Countdown loop with a conditional exit.
module rom(
    input [7:0] addr,
    output [7:0] data
);

reg [7:0] mem [0:7];

initial begin
    mem[0] = 8'h13;   // LDA 3
    mem[1] = 8'h31;   // SUB 1
    mem[2] = 8'h54;   // JZ 4
    mem[3] = 8'h41;   // JMP 1
    mem[4] = 8'hF0;   // HALT
end

assign data = mem[addr];

endmodule
