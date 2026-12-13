`timescale 1ns/1ps

module tx_tb;
    reg tx_start,reset;
    reg clk = 0;
    reg tx_tick = 0;
    reg [7:0] data;
    wire tx;

    integer passcount = 0;
    integer failcount = 0;
    integer bitcount = 0;

    transmitter DUT (
        .clk(clk),
        .tx_tick(tx_tick),
        .reset(reset),
        .data(data),
        .tx_start(tx_start),
        .tx(tx)
    );
    
    always #10 clk = ~clk;

    initial begin
        forever begin
            repeat(9) @(posedge clk); #1;
            tx_tick = 1'b1;
            @(negedge clk); #1;
            tx_tick = 1'b0;
        end
    end

    initial begin
        data = 8'b01001001;
        for (integer i = 0 ;i < 7 ; i = i +1 ) begin
            @(tx_tick) #1;
            if (transmitter.tx === data[i]) begin
                passcount = passcount +1;
                $display("correct bit transmitted");
            end
            else begin
                failcount = failcount + 1;
                $display("incorrect bit transmitted");
            end
        end
    end
endmodule