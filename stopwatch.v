//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state
);
    wire [5:0] nxt;   // next count (before the wrap check)
    wire [5:0] d;     // value stored in the flip-flops
    wire wrap;        // 1 when running at 59: go back to 0

    // Up counter: a bit flips when every bit below it is 1.
    // en is part of every term, so en = 0 means nothing flips (pause).
    assign nxt[0] = state[0] ^ en;
    assign nxt[1] = state[1] ^ (en & state[0]);
    assign nxt[2] = state[2] ^ (en & state[0] & state[1]);
    assign nxt[3] = state[3] ^ (en & state[0] & state[1] & state[2]);
    assign nxt[4] = state[4] ^ (en & state[0] & state[1] & state[2] & state[3]);
    assign nxt[5] = state[5] ^ (en & state[0] & state[1] & state[2] & state[3] & state[4]);

    // 59 = 111011. Wrap only while running.
    assign wrap = en & state[5] & state[4] & state[3] & ~state[2] & state[1] & state[0];

    // At 59, store 0 instead of the next count
    assign d = wrap ? 6'd0 : nxt;

    // One D flip-flop per bit
    dff ff0 (.d(d[0]), .clk(clk), .rst(rst), .q(state[0]));
    dff ff1 (.d(d[1]), .clk(clk), .rst(rst), .q(state[1]));
    dff ff2 (.d(d[2]), .clk(clk), .rst(rst), .q(state[2]));
    dff ff3 (.d(d[3]), .clk(clk), .rst(rst), .q(state[3]));
    dff ff4 (.d(d[4]), .clk(clk), .rst(rst), .q(state[4]));
    dff ff5 (.d(d[5]), .clk(clk), .rst(rst), .q(state[5]));
endmodule


