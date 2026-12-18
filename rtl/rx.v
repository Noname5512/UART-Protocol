module receiver #(
    parameter integer OVERSAMPLE = 16
) (
    clk,rx,rx_tick,data_out,reset,rx_done
);
    input rx,rx_tick,clk,reset;
    output reg [7:0] data_out;
    output reg rx_done;
    reg [7:0] shiftreg;
    reg [SAMPLE_WIDTH-1:0] samplingcount;
    reg [2:0] bitcount;
    reg [1:0] state,nextstate;

    localparam SAMPLE_WIDTH = $clog2(OVERSAMPLE);
    localparam MID_SAMPLE = (OVERSAMPLE/2) -1;
    localparam LAST_SAMPLE = OVERSAMPLE -1;

    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;

    always @(posedge clk or posedge reset) begin
        if (reset) begin 
            state <= IDLE;
        end
        else begin
            state <= nextstate;
        end
    end

    always @(*) begin
        nextstate = state;
        
        case (state)
            IDLE : begin
                if (rx == 1'b0) begin
                    nextstate = START;
                end
            end 

            START : begin
                if (rx_tick && samplingcount == MID_SAMPLE) begin 
                    if(rx == 1'b0) begin 
                        nextstate = DATA;
                    end
                    else nextstate = IDLE; 
                end
            end

            DATA : begin 
                if (rx_tick && samplingcount == LAST_SAMPLE && bitcount == 3'd7) begin
                    nextstate = STOP;
                end
            end

            STOP : begin 
                if (rx_tick && samplingcount == LAST_SAMPLE) begin 
                    nextstate = IDLE;
                end
            end
            default: nextstate = IDLE; 
        endcase 
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            bitcount <= 3'd0;
            samplingcount <= 4'd0;
            shiftreg <= 8'd0;
            data_out <= 8'd0;
            rx_done <= 1'b0;
        end
        else begin 
            rx_done <= 1'b0;
            
            case (state)
               IDLE : begin 
                    bitcount <= 3'd0;
                    samplingcount <= 4'd0;
               end

               START : begin 
                    if(rx_tick) begin 
                        if(samplingcount == MID_SAMPLE) begin 
                            samplingcount <= 4'd0;
                            bitcount <= 3'd0;
                        end
                        else begin
                            samplingcount <= samplingcount + 4'd1;
                        end
                    end
               end

               DATA : begin 
                    if(rx_tick) begin 
                        if (samplingcount == LAST_SAMPLE) begin 
                            samplingcount <= 4'd0;
                            shiftreg <= {rx,shiftreg[7:1]};
                            if (bitcount == 3'd7) begin
                                bitcount <= 3'd0;
                            end
                            else bitcount <= bitcount + 3'd1;
                        end
                        else begin 
                            samplingcount <= samplingcount + 4'd1;
                        end
                    end
               end

               STOP : begin 
                    if (rx_tick) begin
                        if (samplingcount == LAST_SAMPLE) begin
                            samplingcount <= 4'd0;
                            if(rx == 1'b1) begin 
                                data_out <= shiftreg;
                                rx_done <= 1'b1;
                            end
                        end
                        else samplingcount <= samplingcount + 4'd1;
                    end
               end
            endcase
        end
    end

endmodule