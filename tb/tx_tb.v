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
            repeat(9) @(negedge clk); #1;
            tx_tick = 1'b1;
            @(negedge clk); #1;
            tx_tick = 1'b0;
        end
    end

    initial begin
        $dumpfile("tx.vcd");
        $dumpvars(0,tx_tb);

        reset = 1;
        tx_start = 0;
        data = 8'b01001001;

        repeat(2) @(negedge clk);
        reset = 0;

        if(tx === 1'b1) begin 
            $display("idle state shows correct ouput");
            passcount = passcount + 1;
        end
        else begin 
            failcount = failcount + 1;
            $display("idle condition is wrong");
        end

        @(negedge clk);
        tx_start = 1;
        @(negedge clk);
        tx_start = 0; 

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



    initial begin

        @(posedge tx_tick);
        @(posedge clk);
        #1;

        if (tx === 1'b0) begin

            passcount = passcount + 1;
            $display("Correct start bit");
        end
        else begin
            failcount = failcount + 1;
            $display("Incorrect start bit");
        end

        for (integer i = 0 ;i < 8 ; i = i +1 ) begin
            @(posedge tx_tick);
            @(posedge clk);
            #1;
            if (tx === data[i]) begin
                passcount = passcount +1;
                $display("correct bit transmitted");
            end
            else begin
                failcount = failcount + 1;
                $display("incorrect bit transmitted");
            end
        end
            @(posedge tx_tick);
        @(posedge clk);
        #1;

        if (tx === 1'b1) begin

            passcount = passcount + 1;
            $display("Correct stop bit");
        end
        else begin
            failcount = failcount + 1;
            $display("Incorrect stop bit");
        end
    end
endmodule