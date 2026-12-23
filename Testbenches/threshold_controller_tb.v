
`timescale 1ns/1ps

module threshold_controller_tb;

    reg clk;
    reg rst;

    reg [4:0] occupancy;
    reg fifo_full;

    wire backpressure;
    wire allow_write;

    integer errors;

    // Instantiate threshold controller
    threshold_controller uut (
        .clk(clk),
        .rst(rst),
        .occupancy(occupancy),
        .fifo_full(fifo_full),
        .backpressure(backpressure),
        .allow_write(allow_write)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        occupancy = 0;
        fifo_full = 0;
        errors = 0;

        // TEST 1: Reset
        #12;
        rst = 0;
        #1;

        if (backpressure !== 0 || allow_write !== 1)
            errors = errors + 1;

        $display("TEST 1: Reset completed");

        // TEST 2: Normal occupancy
        @(negedge clk);
        occupancy = 3;
        #1;

        if (backpressure !== 0 || allow_write !== 1)
            errors = errors + 1;

        $display("TEST 2: Normal occupancy");

        // TEST 3: Reach high threshold
        @(negedge clk);
        occupancy = 12;
        #1;

        if (backpressure !== 1 || allow_write !== 0)
            errors = errors + 1;

        $display("TEST 3: High threshold");

        // TEST 4: Remain congested
        @(negedge clk);
        occupancy = 8;
        #1;

        if (backpressure !== 1 || allow_write !== 0)
            errors = errors + 1;

        $display("TEST 4: Congestion maintained at occupancy 8");

        // TEST 4A: Remain congested above low threshold
        @(negedge clk);
        occupancy = 5;
        #1;

        if (backpressure !== 1 || allow_write !== 0)
            errors = errors + 1;

        $display("TEST 4A: Congestion maintained at occupancy 5");

        // TEST 5: Release congestion
        @(negedge clk);
        occupancy = 4;

        @(posedge clk);
        #1;

        if (backpressure !== 0 || allow_write !== 1)
            errors = errors + 1;

        $display("TEST 5: Congestion released");

        // TEST 6: FIFO full
        @(negedge clk);
        occupancy = 16;
        fifo_full = 1;
        #1;

        if (backpressure !== 1 || allow_write !== 0)
            errors = errors + 1;

        $display("TEST 6: FIFO full protection");

        // TEST 7: FIFO becomes available
        @(negedge clk);
        occupancy = 2;
        fifo_full = 0;

        @(posedge clk);
        #1;

        if (backpressure !== 0 || allow_write !== 1)
            errors = errors + 1;

        $display("TEST 7: Normal operation restored");

        // Final result
        if (errors == 0)
            $display("ALL THRESHOLD CONTROLLER TESTS PASSED");
        else
            $display("THRESHOLD CONTROLLER TEST FAILED: %0d errors",
                     errors);

        #20;
        $finish;

    end

    // Monitor
    initial begin
        $monitor(
            "Time=%0t Occupancy=%d Full=%b Backpressure=%b Allow_Write=%b",
            $time,
            occupancy,
            fifo_full,
            backpressure,
            allow_write
        );
    end

endmodule
