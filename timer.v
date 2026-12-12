//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,
    input load,
    input [5:0] load_value,
    output [5:0] state
);
    wire dec;          // 1 when we should count down this cycle
    wire [5:0] nxt;    // next count if counting down
    wire [5:0] d;      // value stored in the flip-flops

    // Count only if enabled and not already at 0
    assign dec = en & (state != 6'd0);

    // Down counter: a bit flips when every bit below it is 0.
    // dec is part of every term, so dec = 0 means nothing flips (pause / hold at 0).
    assign nxt[0] = state[0] ^ dec;
    assign nxt[1] = state[1] ^ (dec & ~state[0]);
    assign nxt[2] = state[2] ^ (dec & ~state[0] & ~state[1]);
    assign nxt[3] = state[3] ^ (dec & ~state[0] & ~state[1] & ~state[2]);
    assign nxt[4] = state[4] ^ (dec & ~state[0] & ~state[1] & ~state[2] & ~state[3]);
    assign nxt[5] = state[5] ^ (dec & ~state[0] & ~state[1] & ~state[2] & ~state[3] & ~state[4]);

    // Mux: load has priority over counting
    assign d = load ? load_value : nxt;

    // One D flip-flop per bit
    dff ff0 (.d(d[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1 (.d(d[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2 (.d(d[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3 (.d(d[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4 (.d(d[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5 (.d(d[5]), .clk(clk), .rst(rst), .q(state[5]));
endmodule