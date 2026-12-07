module transmitter (
    clk,
    tx_tick,
    reset,
    data,
    tx_start,
    tx
);
    input clk, tx_tick;
    input tx_start,reset;
    input [7:0] data;
    output reg tx;
    reg [7:0] shiftreg;

    reg [2:0] bitcount = 0;
    reg [1:0] state;

    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    
    always @(posedge clk ) begin

        if (reset) begin 
            state <= IDLE;
            tx <= 1'b1;
            bitcount <= 3'd0;
        end
        
        else begin
        case (state)
            IDLE : begin
                tx <= 1'b1;
                if (tx_start) begin
                    shiftreg <= data;
                    state <= START;
                end
                else begin 
                    state <= IDLE;
                end
            end 
            START : begin
                if (tx_tick == 1'b1) begin
                tx <= 1'b0;
                state <= DATA;
                end
                else state <= START;
            end
            DATA : begin 
                if (tx_tick) begin
                    shiftreg <= {1'b1,shiftreg[7:1]};
                    tx <= shiftreg[0];
                    state <= DATA;
                if (bitcount == 3'd7) begin
                    state <= STOP;
                    bitcount <= 3'd0;
                end
                else begin
                    bitcount <= bitcount + 1; 
                end
                end
            end
            STOP : begin 
                if(tx_tick) begin
                tx <= 1'b1;
                state <= IDLE;
                end
            end
            default: state <= IDLE;
        endcase
        end
    end
    
endmodule
