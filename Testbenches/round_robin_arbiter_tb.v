
`timescale 1ns/1ps

module round_robin_arbiter_tb;

    reg clk;
    reg rst;

    reg [4:0] request;

    wire [4:0] grant;
    wire grant_valid;

    integer i;
    integer errors;

    reg [4:0] expected_grant;

    // Instantiate arbiter
    round_robin_arbiter uut (

        .clk(clk),
        .rst(rst),

        .request(request),

        .grant(grant),
        .grant_valid(grant_valid)

    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        request = 0;
        errors = 0;

        // TEST 1: Reset
        #20;
        rst = 0;

        // TEST 2: All five requesters active
        @(negedge clk);
        request = 5'b11111;

        $display("--------------------------------");
        $display("TEST 2: ROUND ROBIN FAIRNESS");
        $display("--------------------------------");

        // Expected rotation:
        // North -> South -> East -> West -> Local

        for (i = 0; i < 5; i = i + 1) begin

            case (i)

                0: expected_grant = 5'b00001;
                1: expected_grant = 5'b00010;
                2: expected_grant = 5'b00100;
                3: expected_grant = 5'b01000;
                4: expected_grant = 5'b10000;

            endcase

            #1;

            if (grant !== expected_grant) begin

                $display(
                    "FAIL: Turn %0d Expected=%b Actual=%b",
                    i+1,
                    expected_grant,
                    grant
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: Turn %0d Grant=%b",
                    i+1,
                    grant
                );

            end

            @(posedge clk);
            #1;

        end

        // TEST 3: Only East requests
        @(negedge clk);
        request = 5'b00100;

        #1;

        if (grant === 5'b00100 && grant_valid) begin

            $display("PASS: East only request");

        end

        else begin

            $display("FAIL: East only request");
            errors = errors + 1;

        end

        // TEST 4: No requests
        @(negedge clk);
        request = 5'b00000;

        #1;

        if (grant == 0 && !grant_valid) begin

            $display("PASS: No request condition");

        end

        else begin

            $display("FAIL: No request condition");
            errors = errors + 1;

        end

        // Final result
        $display("--------------------------------");

        if (errors == 0)

            $display("ALL ARBITER TESTS PASSED");

        else

            $display(
                "ARBITER TEST FAILED: %0d errors",
                errors
            );

        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
