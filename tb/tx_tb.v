`timescale 1ns/1ps

module tx_tb;
    reg tx_start,reset;
    reg clk = 0;
    reg tx_tick = 0;
    reg [7:0] data;
    wire tx;

    always #10 clk = ~clk;

    initial begin
        forever begin
            repeat(9) 
        end
    end
endmodule