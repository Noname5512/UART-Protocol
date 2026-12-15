module receiver (
    clk,tx,rx_tick,data_out,reset
);
    input tx,rx_tick,clk,reset;
    output reg [7:0] data_out ;
    reg [3:0] samplingcount;
    reg [2:0] bitcount;
    reg [1:0] state,nextstate;

    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    
endmodule