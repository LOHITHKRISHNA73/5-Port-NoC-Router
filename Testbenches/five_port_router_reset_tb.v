
`timescale 1ns/1ps

module five_port_router_reset_tb;

    reg clk;
    reg rst;

    reg [3:0] current_x;
    reg [3:0] current_y;

    reg [4:0] input_valid;
    wire [4:0] input_ready;
    reg [79:0] input_data;

    wire [4:0] output_valid;
    reg [4:0] output_ready;
    wire [79:0] output_data;

    wire [4:0] fifo_full;
    wire [4:0] fifo_empty;
    wire [4:0] backpressure;

    integer errors;
    integer timeout;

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

    initial begin

        clk = 0;
        rst = 1;

        current_x = 4'd4;
        current_y = 4'd4;

        input_valid = 5'b00000;
        input_data = 80'b0;
        output_ready = 5'b00000;

        errors = 0;
        timeout = 0;

        // ------------------------------------
        // TEST 1: INITIAL RESET
        // ------------------------------------

        repeat (3) @(posedge clk);
        @(negedge clk);
        #1;

        rst = 0;

        if (fifo_empty == 5'b11111 &&
            fifo_full == 5'b00000 &&
            output_valid == 5'b00000) begin

            $display("PASS: TEST 1 Initial reset clears router");

        end
        else begin

            $display("FAIL: TEST 1 Initial reset");
            errors = errors + 1;

        end

        // ------------------------------------
        // TEST 2: INSERT PACKET
        // Input 0 -> NORTH
        // ------------------------------------

        @(negedge clk);

        input_data[15:0] = 16'h45A5;
        input_valid[0] = 1'b1;

        @(negedge clk);
        input_valid[0] = 1'b0;

        // Wait until packet becomes visible
        timeout = 0;

        while (!output_valid[1] && timeout < 10) begin
            @(negedge clk);
            timeout = timeout + 1;
        end

        if (output_valid[1] &&
            output_data[31:16] == 16'h45A5) begin

            $display("PASS: TEST 2 Packet entered router");

        end
        else begin

            $display("FAIL: TEST 2 Packet not visible");
            errors = errors + 1;

        end

        // ------------------------------------
        // TEST 3: RESET WHILE PACKET IS HELD
        // ------------------------------------

        @(negedge clk);

        rst = 1;

        repeat (2) @(posedge clk);

        @(negedge clk);
        #1;

        if (fifo_empty == 5'b11111 &&
            output_valid == 5'b00000) begin

            $display("PASS: TEST 3 Reset clears queued packet and grant");

        end
        else begin

            $display("FAIL: TEST 3 Reset did not clear router state");
            $display("FIFO empty=%b output valid=%b",
                     fifo_empty, output_valid);
            errors = errors + 1;

        end

        // ------------------------------------
        // TEST 4: RECOVERY AFTER RESET
        // ------------------------------------

        rst = 0;

        @(negedge clk);

        input_data[15:0] = 16'h54B6;
        input_valid[0] = 1'b1;

        @(negedge clk);
        input_valid[0] = 1'b0;

        timeout = 0;

        while (!output_valid[3] && timeout < 10) begin
            @(negedge clk);
            timeout = timeout + 1;
        end

        if (output_valid[3] &&
            output_data[63:48] == 16'h54B6) begin

            $display("PASS: TEST 4 Router recovered after reset");

        end
        else begin

            $display("FAIL: TEST 4 Router recovery");
            errors = errors + 1;

        end

        // Accept recovery packet
        @(negedge clk);
        output_ready[3] = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);
        output_ready[3] = 1'b0;

        repeat (3) @(posedge clk);
        #1;

        // ------------------------------------
        // TEST 5: FINAL IDLE STATE
        // ------------------------------------

        if (fifo_empty == 5'b11111 &&
            output_valid == 5'b00000) begin

            $display("PASS: TEST 5 Router returns to idle");

        end
        else begin

            $display("FAIL: TEST 5 Router did not return to idle");
            errors = errors + 1;

        end

        // ------------------------------------
        // FINAL RESULT
        // ------------------------------------

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL RESET AND RECOVERY TESTS PASSED");
        else
            $display("RESET TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule
