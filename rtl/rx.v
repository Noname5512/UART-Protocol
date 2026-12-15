module receiver (
    clk,tx,rx_tick,data_out,reset
);
    input tx,rx_tick,clk,reset;
    output reg [7:0] data_out ;
    reg [3:0] samplingcount;
    reg [2:0] bitcount;
    reg [1:0] state,nextstate;

    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;

    always @(posedge clk) begin
        state <= nextstate;
    end

    always @(posedge clk ) begin

        if (reset) begin 
            state <= IDLE;
            data_out <= 8'd0;
            bitcount <= 3'd0;
            samplingcount <= 4'd0;
        end
        
        case (state)
            IDLE : begin 
                if (samplingcount == 4'd8) begin
                if (tx == 1'b0) begin 
                    nextstate = START;
                end
                end
                samplingcount = samplingcount + 4'd1;
            end
            START : begin 
                samplingcount = 4'd0;
                nextstate = DATA;
            end
            DATA : begin 
                if (bitcount == 3'b111) begin
                    nextstate = STOP;
                    bitcount = 3'd0;
                end
                else begin 
                    bitcount = bitcount + 3'd1;
                end  
            end
            default: nextstate = IDLE; 
        endcase
    end

endmodule