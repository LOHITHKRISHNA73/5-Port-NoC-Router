
`timescale 1ns/1ps

module fsm_controller_tb;

    reg clk;
    reg rst;

    reg packet_valid;
    reg grant_valid;
    reg output_ready;

    wire route_enable;
    wire arbiter_request;
    wire transfer_enable;
    wire fifo_read_en;
    wire busy;
    wire done;

    // DUT instantiation
    fsm_controller uut (
        .clk(clk),
        .rst(rst),
        .packet_valid(packet_valid),
        .grant_valid(grant_valid),
        .output_ready(output_ready),
        .route_enable(route_enable),
        .arbiter_request(arbiter_request),
        .transfer_enable(transfer_enable),
        .fifo_read_en(fifo_read_en),
        .busy(busy),
        .done(done)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;

        packet_valid = 0;
        grant_valid = 0;
        output_ready = 0;

        // Reset
        #20;
        rst = 0;

        // TEST 1: Packet arrives
        @(negedge clk);
        packet_valid = 1;

        @(negedge clk);
        packet_valid = 0;
        #1;

        if (route_enable)
            $display("PASS: ROUTE STATE");
        else
            $display("FAIL: ROUTE STATE");

        // TEST 2: Arbitration state
        @(negedge clk);
        #1;

        if (arbiter_request)
            $display("PASS: ARBITRATION STATE");
        else
            $display("FAIL: ARBITRATION STATE");

        // TEST 3: Grant received
        @(negedge clk);
        grant_valid = 1;

        @(negedge clk);
        grant_valid = 0;

        // TEST 4: Output ready
        output_ready = 1;
        #1;

        if (transfer_enable && fifo_read_en && done)
            $display("PASS: TRANSFER STATE");
        else
            $display("FAIL: TRANSFER STATE");

        $display("TRANSFER ENABLE = %b", transfer_enable);
        $display("FIFO READ       = %b", fifo_read_en);
        $display("DONE            = %b", done);

        // Finish transfer
        @(negedge clk);
        output_ready = 0;

        #10;

        if (!busy)
            $display("PASS: FSM RETURNED TO IDLE");
        else
            $display("FAIL: FSM DID NOT RETURN TO IDLE");

        $display("--------------------------------");
        $display("FSM CONTROLLER TEST COMPLETED");
        $display("--------------------------------");

        $finish;

    end

endmodule
