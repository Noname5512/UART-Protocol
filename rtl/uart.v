module uart #(
    parameter integer CLK_FREQ = 50000000,
    parameter integer BAUD_RATE = 9600,
    parameter integer OVERSAMPLE = 16
) (
    clk,reset,data_in,tx_start,data_out,rx_done
);
    input clk,reset,tx_start;
    input [7:0] data_in;
    output wire rx_done;
    output wire [7:0] data_out;

    wire tx_tick,rx_tick,tx;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(OVERSAMPLE)
    ) baudgenmodule (
        .clk(clk),
        .reset(reset),
        .tx_tick(tx_tick),
        .rx_tick(rx_tick)
    );

    transmitter txmodule (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_tick(tx_tick),
        .data(data_in),
        .tx(tx)
    );

    receiver #(
        .OVERSAMPLE(OVERSAMPLE)
    ) rxmodule (
        .clk(clk),
        .reset(reset),
        .rx_tick(rx_tick),
        .rx(tx),
        .data_out(data_out),
        .rx_done(rx_done)
    );
    
endmodule

/*
    Possible Future feature additions
    1. Separate TX and RX ports for future external commination projects with microcontroller or something.
    2. TX busy and TX done flags.
    3. RX busy flag.
    4. Configurable data width.
    5. add a parity bit .
    7. Parity error detection.
    8. Framing error detection.
   9. Majority voting for improved noise immunity(possible idea of check 3 middle bits and majority vote for correct bit).
   13. Fractional baud rate generation for improved accuracy.
   14. Break condition detection.
   15. Configurable internal loopback mode.
   16. Consistent reset mechanism across all modules.
*/