module baud_generator #(
    parameter integer BAUD_RATE = 9600,
    parameter integer CLK_FREQ = 50000000,
    parameter integer OVERSAMPLE=16
) (
    clk,reset,tx_tick,rx_tick
);
    localparam integer tx_divisor = CLK_FREQ/BAUD_RATE ;
    localparam integer rx_divisor = CLK_FREQ/(BAUD_RATE*OVERSAMPLE);
    localparam TX_WIDTH = (tx_divisor > 1) ? $clog2(tx_divisor) : 1;
    localparam RX_WIDTH = (rx_divisor > 1) ? $clog2(rx_divisor) : 1;

    reg [TX_WIDTH-1:0] tx_count;
    reg [RX_WIDTH-1:0] rx_count;

    input wire clk,reset;
    output reg tx_tick,rx_tick;
    
    always @(posedge clk) begin
        tx_tick <= 0;
        rx_tick <= 0;
        if (reset) begin 
            tx_count <= 0;
            rx_count <= 0;
            tx_tick <= 0;
            rx_tick <= 0;
        end
        else begin
            if (tx_count == tx_divisor-1) begin
                tx_tick <= 1;
                tx_count <= 0;
            end
            else begin 
                tx_count <= tx_count +1;
            end
            if (rx_count == rx_divisor-1) begin
                rx_count <= 0;
                rx_tick <= 1;
            end
            else begin 
                rx_count <= rx_count +1;
            end
        end
        
    end

endmodule

