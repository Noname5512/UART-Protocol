`timescale 1ns/1ps

module baud_tb;

    parameter CLK_FREQ = 50000000;
    parameter BAUD_RATE = 9600;
    parameter OVERSAMPLE = 16;

    reg clk, reset;
    wire tx_tick, rx_tick;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .OVERSAMPLE(OVERSAMPLE)
    ) baud_gen (
        .clk(clk),
        .reset(reset),
        .tx_tick(tx_tick),
        .rx_tick(rx_tick)
    );

    localparam integer tx_divisor = CLK_FREQ/BAUD_RATE;
    localparam integer rx_divisor = CLK_FREQ/(BAUD_RATE*OVERSAMPLE);

    localparam real CLK_PERIOD = 1.0e9/CLK_FREQ;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer counttx = 0;
    integer countrx = 0;

    integer passcount = 0;
    integer failcount = 0;

    initial begin
        $dumpfile("baud_gen.vcd");
        $dumpvars(0, baud_tb);

        // Checking reset behaviour
        reset = 1;
        @(posedge clk);
        #1;

        if (baud_gen.tx_count === 0 &&
            baud_gen.rx_count === 0 &&
            tx_tick === 0 &&
            rx_tick === 0) begin

            passcount = passcount + 1;
            $display("Reset test PASS");
        end
        else begin
            failcount = failcount + 1;
            $display("Reset test FAIL");
        end

        @(negedge clk);
        reset = 0;

        // Run simulation for 10 ms
        #10000000;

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

    // TX tick verification
    always @(posedge clk) begin
        #1;

        if (reset) begin
            counttx = 0;
        end
        else begin
            counttx = counttx + 1;

            if (tx_tick === 1'b1) begin
                if (counttx == tx_divisor) begin
                    $display("TX test PASS");
                    passcount = passcount + 1;
                end
                else begin
                    failcount = failcount + 1;
                    $display("TX test FAIL: Expected %0d, Got %0d",
                             tx_divisor, counttx);
                end

                counttx = 0;
            end
            else if (tx_tick !== 1'b0) begin
                failcount = failcount + 1;
                $display("TX test FAIL: Unknown tick value");
            end
            else if (counttx == tx_divisor) begin
                failcount = failcount + 1;
                $display("TX test FAIL: Missing tick");
            end
        end
    end

    // RX tick verification
    always @(posedge clk) begin
        #1;

        if (reset) begin
            countrx = 0;
        end
        else begin
            countrx = countrx + 1;

            if (rx_tick === 1'b1) begin
                if (countrx == rx_divisor) begin
                    $display("RX test PASS");
                    passcount = passcount + 1;
                end
                else begin
                    failcount = failcount + 1;
                    $display("RX test FAIL: Expected %0d, Got %0d",
                             rx_divisor, countrx);
                end

                countrx = 0;
            end
            else if (rx_tick !== 1'b0) begin
                failcount = failcount + 1;
                $display("RX test FAIL: Unknown tick value");
            end
            else if (countrx == rx_divisor) begin
                failcount = failcount + 1;
                $display("RX test FAIL: Missing tick");
            end
        end
    end

endmodule