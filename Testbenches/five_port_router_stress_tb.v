
`timescale 1ns/1ps

module five_port_router_stress_tb;

    reg clk, rst;
    reg [3:0] current_x, current_y;

    reg [4:0] input_valid;
    wire [4:0] input_ready;
    reg [79:0] input_data;

    wire [4:0] output_valid;
    reg [4:0] output_ready;
    wire [79:0] output_data;

    wire [4:0] fifo_full, fifo_empty, backpressure;

    integer errors;
    integer received;
    integer timeout_count;
    integer p, n;

    five_port_router dut (
        .clk(clk),
        .rst(rst),
        .current_x(current_x),
        .current_y(current_y),
        .input_valid(input_valid),
        .input_ready(input_ready),
        .input_data(input_data),
        .output_valid(output_valid),
        .output_ready(output_ready),
        .output_data(output_data),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .backpressure(backpressure)
    );

    always #5 clk = ~clk;

    // Count successful output transfers on the local output.
    always @(posedge clk) begin
        if (!rst && output_valid[0] && output_ready[0])
            received = received + 1;
    end

    // Send one packet into the selected input FIFO.
    // All packets are addressed to this router (LOCAL).
    task send_packet;
        input integer port_num;
        input [7:0] payload;
        begin
            @(negedge clk);

            while (!input_ready[port_num])
                @(negedge clk);

            input_data[port_num*16 +: 16] =
                {4'd4, 4'd4, payload};

            input_valid[port_num] = 1'b1;

            @(posedge clk);
            @(negedge clk);

            input_valid[port_num] = 1'b0;
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        current_x = 4'd4;
        current_y = 4'd4;

        input_valid = 5'b00000;
        input_data = 80'b0;
        output_ready = 5'b00000;

        errors = 0;
        received = 0;
        timeout_count = 0;

        $display("--------------------------------");
        $display("FIVE PORT ROUTER STRESS TEST");
        $display("--------------------------------");

        // TEST 1: Initial reset
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        repeat (2) @(posedge clk);

        if (fifo_empty == 5'b11111)
            $display("PASS: Initial reset");
        else begin
            $display("FAIL: Initial reset, empty=%b", fifo_empty);
            errors = errors + 1;
        end

        // TEST 2: Reset while a packet is pending
        send_packet(0, 8'hA1);

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        repeat (2) @(posedge clk);

        if (fifo_empty == 5'b11111 &&
            output_valid == 5'b00000)
            $display("PASS: Reset clears pending packet and outputs");
        else begin
            $display("FAIL: Reset recovery, empty=%b valid=%b",
                     fifo_empty, output_valid);
            errors = errors + 1;
        end

        // TEST 3: Fill all five FIFOs to the high threshold.
        // Keep the output blocked so packets remain queued.
        for (p = 0; p < 5; p = p + 1) begin
            for (n = 0; n < 12; n = n + 1) begin
                send_packet(p, (p*12+n));
            end
        end

        repeat (2) @(posedge clk);

        if (backpressure == 5'b11111)
            $display("PASS: High threshold reached on all five FIFOs");
        else begin
            $display("FAIL: Backpressure=%b", backpressure);
            errors = errors + 1;
        end

        // TEST 4: Drain all 60 packets through the local output.
        @(negedge clk);
        output_ready = 5'b00001;

        timeout_count = 0;
        while (received < 60 && timeout_count < 1000) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        @(negedge clk);
        output_ready = 5'b00000;

        if (received == 60)
            $display("PASS: All 60 queued packets transferred");
        else begin
            $display("FAIL: Received %0d of 60 packets", received);
            errors = errors + 1;
        end

        // TEST 5: Verify FIFOs drained and congestion released.
        repeat (3) @(posedge clk);

        if (fifo_empty == 5'b11111 &&
            backpressure == 5'b00000)
            $display("PASS: FIFOs drained and backpressure released");
        else begin
            $display("FAIL: Empty=%b Backpressure=%b",
                     fifo_empty, backpressure);
            errors = errors + 1;
        end

        // FINAL RESULT
        $display("--------------------------------");
        $display("Packets received = %0d", received);

        if (errors == 0)
            $display("ALL ROUTER STRESS TESTS PASSED");
        else
            $display("ROUTER STRESS TEST FAILED: %0d errors", errors);

        $display("--------------------------------");
        $finish;
    end

endmodule
