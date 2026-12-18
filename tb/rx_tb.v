`timescale 1ns/1ps

module rx_tb;
    reg clk = 0;
    reg rx,reset;
    reg rx_tick = 0;
    wire rx_done;
    wire [7:0] data_out ;

    integer passcount = 0;
    integer failcount = 0;

    localparam OVERSAMPLE = 16;
    
    receiver #(
        .OVERSAMPLE(OVERSAMPLE)
    ) DUT (
        .clk(clk),
        .rx(rx),
        .rx_tick(rx_tick),
        .data_out(data_out),
        .rx_done(rx_done),
        .reset(reset)
    );  

    always #10 clk = ~clk;

    initial begin 
        forever begin
            repeat(9) @(negedge clk) #1;
            rx_tick = 1'b1;
            @(negedge clk) #1;
            rx_tick = 1'b0;
        end
    end

    task receiver_test;
        input [7:0] test_data;
        begin
            
            rx = 1'b1;
            @(negedge rx_tick);

            rx = 1'b0;
            repeat(OVERSAMPLE) @(negedge rx_tick);

            for (integer i = 0; i <= 7 ; i = i + 1 ) begin
                rx = test_data[i];
                repeat(OVERSAMPLE) @(negedge rx_tick);
            end

            rx = 1'b1;

            /*
            here i decided implement a fork join block because my stop bit is being validated at midpoint and rx_done pusle is asserted for
            only one sys clock cycle , with my previous if(rx_done) block it is checking after stop bit duration by which rx_done is 
            missed and never checked
            new concept , how fork join works
            simultaniously maintain stop bit for one clk cycle and monitor rx_done during stop bit transmition
            */
            fork

                begin 
                    repeat(OVERSAMPLE) @(negedge rx_tick);
                end

                begin 
                    @(posedge rx_done) 
                        #1;
                        if (data_out === test_data) begin
                            passcount = passcount + 1;
                            $display("PASS: sent : %h , received : %h",test_data,data_out);
                        end
                        else begin 
                            failcount = failcount + 1;
                            $display("FAIL: sent : %h , received : %h",test_data,data_out);
                        end
                end
            join
        end
    endtask

    initial begin
        $dumpfile("rx.vcd");
        $dumpvars(0,rx_tb);

        reset = 1;
        rx = 1'b1;

        if (reset) begin
            @(posedge rx_tick);
            @(posedge clk);
            #1;
            if (data_out === 8'd0) begin
                passcount = passcount + 1;
                $display("reset successful");
            end
            else begin 
                failcount = failcount + 1;
                $display("reset failed");
            end
        end

        repeat(2) @(negedge clk);
            reset = 0;


        receiver_test(8'h49);
        receiver_test(8'h00);
        receiver_test(8'hFF);
        receiver_test(8'hAA);
        receiver_test(8'h55);
        receiver_test(8'h80);
        receiver_test(8'h01);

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

