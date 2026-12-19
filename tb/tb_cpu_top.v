module tb_cpu_top;

reg clk, reset;
wire [7:0] acc_out, pc_out;

cpu_top cpu (.clk(clk), .reset(reset), .acc_out(acc_out), .pc_out(pc_out));

always #5 clk = ~clk;

initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_cpu_top);

    clk = 0; reset = 1;
    #12 reset = 0;

    repeat (14) begin
        @(posedge clk); #1;
        $display("t=%0t  pc=%0d  A=%0d", $time, pc_out, acc_out);
    end

    $finish;
end

endmodule
