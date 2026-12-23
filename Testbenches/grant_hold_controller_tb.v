
`timescale 1ns/1ps

module grant_hold_controller_tb;

    reg clk;
    reg rst;
    reg [4:0] arbiter_grant;
    reg arbiter_valid;
    reg output_ready;

    wire [4:0] held_grant;
    wire grant_held;
    wire transfer_accept;

    integer errors;

    grant_hold_controller dut (
        .clk(clk),
        .rst(rst),
        .arbiter_grant(arbiter_grant),
        .arbiter_valid(arbiter_valid),
        .output_ready(output_ready),
        .held_grant(held_grant),
        .grant_held(grant_held),
        .transfer_accept(transfer_accept)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        arbiter_grant = 5'b00000;
        arbiter_valid = 0;
        output_ready = 0;
        errors = 0;

        // Reset
        #12;
        rst = 0;

        // TEST 1: Capture grant
        @(negedge clk);
        arbiter_grant = 5'b00100;
        arbiter_valid = 1;

        @(posedge clk);
        #1;

        if (held_grant == 5'b00100 && grant_held)
            $display("PASS: TEST 1 Grant captured");
        else begin
            $display("FAIL: TEST 1");
            errors = errors + 1;
        end

        // TEST 2: Hold grant while output is not ready
        @(negedge clk);
        arbiter_valid = 0;
        arbiter_grant = 0;
        output_ready = 0;

        repeat (3) begin
            @(posedge clk);
            #1;

            if (held_grant != 5'b00100) begin
                $display("FAIL: TEST 2 Grant was not held");
                errors = errors + 1;
            end
        end

        if (held_grant == 5'b00100)
            $display("PASS: TEST 2 Grant held during backpressure");

        // TEST 3: Accept transfer
        @(negedge clk);
        output_ready = 1;
        #1;

        if (transfer_accept)
            $display("PASS: TEST 3 Transfer accepted");
        else begin
            $display("FAIL: TEST 3");
            errors = errors + 1;
        end

        // Grant releases at the accepting clock edge
        @(posedge clk);
        #1;

        if (held_grant == 5'b00000 && !grant_held)
            $display("PASS: TEST 4 Grant released");
        else begin
            $display("FAIL: TEST 4");
            errors = errors + 1;
        end

        // TEST 5: Capture another grant
        @(negedge clk);
        output_ready = 0;
        arbiter_grant = 5'b10000;
        arbiter_valid = 1;

        @(posedge clk);
        #1;

        if (held_grant == 5'b10000)
            $display("PASS: TEST 5 Next grant captured");
        else begin
            $display("FAIL: TEST 5");
            errors = errors + 1;
        end

        // Finish
        @(negedge clk);

        if (errors == 0)
            $display("ALL GRANT HOLD TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
