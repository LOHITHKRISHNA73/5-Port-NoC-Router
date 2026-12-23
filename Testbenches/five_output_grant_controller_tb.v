
`timescale 1ns/1ps

module five_output_grant_controller_tb;

    reg clk;
    reg rst;

    reg [24:0] route_request;
    reg [4:0] output_ready;

    wire [24:0] held_grant_matrix;
    wire [4:0] transfer_accept;
    wire [4:0] grant_held;

    integer errors;

    five_output_grant_controller dut (
        .clk(clk),
        .rst(rst),
        .route_request(route_request),
        .output_ready(output_ready),
        .held_grant_matrix(held_grant_matrix),
        .transfer_accept(transfer_accept),
        .grant_held(grant_held)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        route_request = 25'h000000;
        output_ready = 5'b00000;
        errors = 0;

        // RESET
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // TEST 1: Two outputs request different inputs
        // Output 0 -> Input 0 (bit 0)
        // Output 1 -> Input 1 (bit 6)

        route_request = 25'h000041;

        @(posedge clk);
        #1;

        if (held_grant_matrix == 25'h000041)
            $display("PASS: TEST 1 Independent grants captured");
        else begin
            $display("FAIL: TEST 1 Matrix=%h",
                     held_grant_matrix);
            errors = errors + 1;
        end

        // TEST 2: Hold grants during backpressure

        route_request = 25'h000000;

        repeat (3) begin
            @(posedge clk);
            #1;

            if (held_grant_matrix != 25'h000041) begin
                $display("FAIL: TEST 2 Grants not held");
                errors = errors + 1;
            end
        end

        if (held_grant_matrix == 25'h000041)
            $display("PASS: TEST 2 Grants held");

        // TEST 3: Both outputs accept transfers

        @(negedge clk);
        output_ready = 5'b00011;

        #1;

        if (transfer_accept == 5'b00011)
            $display("PASS: TEST 3 Both transfers accepted");
        else begin
            $display("FAIL: TEST 3");
            errors = errors + 1;
        end

        @(posedge clk);
        #1;

        // TEST 4: Both grants released

        if (held_grant_matrix == 25'h000000)
            $display("PASS: TEST 4 Both grants released");
        else begin
            $display("FAIL: TEST 4 Matrix=%h",
                     held_grant_matrix);
            errors = errors + 1;
        end

        // TEST 5: Two outputs compete for the same input
        // Output 0 -> Input 2 (bit 2)
        // Output 1 -> Input 2 (bit 7)
        // Output 0 has priority.

        @(negedge clk);
        output_ready = 5'b00000;
        route_request = 25'h000084;

        @(posedge clk);
        #1;

        if (held_grant_matrix == 25'h000004)
            $display("PASS: TEST 5 Duplicate input prevented");
        else begin
            $display("FAIL: TEST 5 Matrix=%h",
                     held_grant_matrix);
            errors = errors + 1;
        end

        // TEST 6: Release output 0's grant

        @(negedge clk);
        route_request = 25'h000000;
        output_ready = 5'b00001;

        @(posedge clk);
        #1;

        if (held_grant_matrix == 25'h000000)
            $display("PASS: TEST 6 Grant released");
        else begin
            $display("FAIL: TEST 6 Matrix=%h",
                     held_grant_matrix);
            errors = errors + 1;
        end

        // TEST 7: Output 1 receives the waiting request
        // Output 1 -> Input 2 (bit 7)

        @(negedge clk);
        output_ready = 5'b00000;
        route_request = 25'h000080;

        @(posedge clk);
        #1;

        if (held_grant_matrix == 25'h000080)
            $display("PASS: TEST 7 Waiting output receives grant");
        else begin
            $display("FAIL: TEST 7 Matrix=%h",
                     held_grant_matrix);
            errors = errors + 1;
        end

        // FINAL RESULT

        @(negedge clk);

        if (errors == 0)
            $display("ALL FIVE-OUTPUT GRANT TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
