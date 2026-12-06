`timescale 1ns/1ps

module baud_tb ;
    
    parameter CLK_FREQ = 50000000;
    parameter BAUD_RATE = 9600;
    parameter OVERSAMPLE = 16;

    reg clk,reset;
    wire tx_tick,rx_tick;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clk(clk),
        .reset(reset),
        .tx_tick(tx_tick),
        .rx_tick(rx_tick)
    );

    localparam integer tx_divisor = CLK_FREQ/BAUD_RATE;
    localparam integer rx_divisor = CLK_FREQ/(BAUD_RATE*OVERSAMPLE);
    localparam TX_WIDTH = (tx_divisor > 1) ? $clog2(tx_divisor) : 1;
    localparam RX_WIDTH = (rx_divisor > 1) ? $clog2(rx_divisor) : 1;

    localparam CLK_PERIOD = 1.0e9/CLK_FREQ;

    initial clk=0;
    always #(CLK_PERIOD/2) clk = ~clk;

    reg [TX_WIDTH-1:0] counttx = 0;
    reg [RX_WIDTH-1:0] countrx = 0;

    reg [5:0] passcount , failcount;

    initial begin
        $dumpfile("baud_gen.vcd");
        $dumpvars(0,baud_tb);

        //checking reset behaviour
        reset = 1;
        @(posedge clk);
        #1;
        if (baud_gen.tx_count === 0 &&
            baud_gen.rx_count === 0 &&
            tx_tick === 0 &&
            rx_tick === 0) begin
                passcount = passcount +1;
            $display("Reset test PASS");
            end
        else begin
        $display("Reset test FAIL");
        failcount = failcount +1;
        end


        #10000000 $finish;
    end

    initial begin
        @(posedge clk ) begin
            #1;
            if (reset) begin
                counttx = 0;
            end
            else counttx = counttx + 1;
            if(tx_tick) begin 
                if(counttx == tx_divisor ) begin 
                    $display("TX test pass");
                    passcount = passcount +1;
                end
                else if(counttx >= tx_divisor) begin 
                    failcount = failcount +1;
                    $display("tx_tick missing");
                end
                else begin 
                    failcount = failcount +1;
                    $display("TX test missing");
                end
            end
        end
    end

    initial begin
        @(posedge clk ) begin
            #1;
            if (reset) begin
                countrx = 0;
            end
            else countrx = countrx + 1;
            if(rx_tick) begin 
                if(countrx == rx_divisor ) begin 
                    $display("RX test pass");
                    passcount = passcount +1;
                end
                else if(countrx >= tx_divisor) begin 
                    failcount = failcount +1;
                    $display("rx_tick missing");
                end
                else begin 
                    failcount = failcount +1;
                    $display("RX test missing");
                end
            end
        end
    end

endmodule
