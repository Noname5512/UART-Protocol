`timescale 1ns/1ps
`default_nettype none

module uart_tb;
    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] data_in;
    wire rx_done;
    wire [7:0] data_out;
    
    integer passcount = 0;
    integer failcount = 0;

    parameter CLK_FREQ = 50000000;
    parameter BAUD_RATE = 115200;
    parameter OVERSAMPLE = 32;

    localparam CLK_PERIOD = 1.0e9/CLK_FREQ;

    uart #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(OVERSAMPLE)
    ) DUT(
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .data_in(data_in),
        .rx_done(rx_done),
        .data_out(data_out)
    );

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk; 

    initial begin
        #(100.0 * 1.0e9);
        $display("FAIL: Simulation timeout");
        $finish;
    end

    task test_uart;
        input [7:0] test_data;
        begin 
            @(negedge clk);
            data_in = test_data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            @(posedge rx_done);
            #1;

            if (data_out === test_data) begin
                passcount = passcount +1;
                $display("PASS : sent : %h, received : %h",test_data,data_out);
            end
            else begin 
                failcount = failcount + 1;
                $display("FAIL : sent : %h, received : %h",test_data,data_out);
            end
        end
    endtask

    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0,uart_tb);

        reset = 1;

        repeat(2) @(negedge clk);

        if (data_out === 8'd0 && rx_done === 1'b0) begin
            passcount = passcount + 1;
            $display("reset test PASS");
        end
        else begin 
            failcount = failcount +1;
            $display("reset test FAIL");
        end

        repeat(2) @(negedge clk);
            reset = 0;

        for(integer i=0; i<= 255 ; i = i+1) begin 
            test_uart(i[7:0]);
        end

        // Verification summary
        $display("--------------------------------");
        $display("Verification Summary");
        $display("Passed: %0d", passcount);
        $display("Failed: %0d", failcount);

        if (failcount == 0)
            $display("OVERALL RESULT: PASS");
        else
            $display("OVERALL RESULT: FAIL");

        $display("--------------------------------");

        $finish;
    end
    
endmodule 

`default_nettype wire