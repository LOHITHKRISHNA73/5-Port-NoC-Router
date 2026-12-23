
`timescale 1ns/1ps

module five_port_router_tb;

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

    // DUT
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

    // 10 ns clock
    always #5 clk = ~clk;


    // ---------------------------------------------
    // TASK 1: SEND ONE PACKET AND CHECK ITS OUTPUT
    // ---------------------------------------------

    task send_and_check;

        input [3:0] dest_x;
        input [3:0] dest_y;
        input [7:0] payload;
        input integer expected_port;

        reg [15:0] expected_packet;

        begin

            expected_packet = {dest_x, dest_y, payload};

            // Write packet into input FIFO 0
            @(negedge clk);

            input_data[15:0] = expected_packet;
            input_valid[0] = 1'b1;

            @(negedge clk);

            input_valid[0] = 1'b0;

            // Wait for routing and grant capture
            timeout = 0;

            while (!output_valid[expected_port] &&
                   timeout < 10) begin

                @(posedge clk);
                #1;
                timeout = timeout + 1;

            end

            if (timeout >= 10) begin

                $display("FAIL: No output valid for port %0d",
                         expected_port);

                errors = errors + 1;

            end

            else if (
                output_data[expected_port*16 +: 16]
                !== expected_packet
            ) begin

                $display("FAIL: Port %0d data mismatch. Expected=%h Actual=%h",
                         expected_port,
                         expected_packet,
                         output_data[expected_port*16 +: 16]);

                errors = errors + 1;

            end

            else begin

                $display("PASS: Packet delivered to output port %0d",
                         expected_port);

            end

            // Accept packet
            @(negedge clk);
            output_ready = (5'b00001 << expected_port);

            @(posedge clk);
            #1;

            // Remove ready before next test
            @(negedge clk);
            output_ready = 5'b00000;

        end

    endtask


    // ---------------------------------------------
    // MAIN TEST SEQUENCE
    // ---------------------------------------------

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

        // RESET
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("--------------------------------");
        $display("FIVE PORT ROUTER TEST STARTED");
        $display("--------------------------------");


        // TEST 1: LOCAL ROUTING
        send_and_check(
            4'd4, 4'd4, 8'hA1, 0
        );


        // TEST 2: NORTH ROUTING
        send_and_check(
            4'd4, 4'd5, 8'hB2, 1
        );


        // TEST 3: SOUTH ROUTING
        send_and_check(
            4'd4, 4'd3, 8'hC3, 2
        );


        // TEST 4: EAST ROUTING
        send_and_check(
            4'd5, 4'd4, 8'hD4, 3
        );


        // TEST 5: WEST ROUTING
        send_and_check(
            4'd3, 4'd4, 8'hE5, 4
        );


        // -----------------------------------------
        // TEST 6: SIMULTANEOUS INDEPENDENT TRANSFERS
        // -----------------------------------------

        @(negedge clk);

        // Input 0 -> NORTH
        input_data[15:0] = {4'd4, 4'd5, 8'h51};

        // Input 1 -> EAST
        input_data[31:16] = {4'd5, 4'd4, 8'h62};

        input_valid = 5'b00011;

        @(negedge clk);
        input_valid = 5'b00000;

        timeout = 0;

        while (
            !(output_valid[1] && output_valid[3]) &&
            timeout < 10
        ) begin

            @(posedge clk);
            #1;
            timeout = timeout + 1;

        end

        if (timeout >= 10) begin

            $display("FAIL: TEST 6 Simultaneous outputs not ready");
            errors = errors + 1;

        end

        else if (
            output_data[31:16] !== {4'd4,4'd5,8'h51} ||
            output_data[63:48] !== {4'd5,4'd4,8'h62}
        ) begin

            $display("FAIL: TEST 6 Incorrect packet data");
            errors = errors + 1;

        end

        else begin

            $display("PASS: TEST 6 Simultaneous independent transfers");

        end

        // Accept both packets
        @(negedge clk);
        output_ready = 5'b01010;

        @(posedge clk);
        #1;

        @(negedge clk);
        output_ready = 5'b00000;


        // -----------------------------------------
        // TEST 7: BACKPRESSURE AND PACKET RETENTION
        // -----------------------------------------

        // Input 0 -> NORTH
        @(negedge clk);

        input_data[15:0] = {4'd4,4'd5,8'h77};
        input_valid[0] = 1'b1;

        @(negedge clk);
        input_valid[0] = 1'b0;

        timeout = 0;

        while (!output_valid[1] && timeout < 10) begin

            @(posedge clk);
            #1;
            timeout = timeout + 1;

        end

        if (timeout >= 10) begin

            $display("FAIL: TEST 7 Packet did not reach NORTH");
            errors = errors + 1;

        end

        else begin

            repeat (3) begin

                @(posedge clk);
                #1;

                if (
                    !output_valid[1] ||
                    output_data[31:16] !== {4'd4,4'd5,8'h77}
                ) begin

                    $display("FAIL: TEST 7 Packet not retained");
                    errors = errors + 1;

                end

            end

            if (
                output_valid[1] &&
                output_data[31:16] === {4'd4,4'd5,8'h77}
            )
                $display("PASS: TEST 7 Packet retained during backpressure");

            // Accept packet
            @(negedge clk);
            output_ready = 5'b00010;

            @(posedge clk);
            #1;

            @(negedge clk);
            output_ready = 5'b00000;

        end


        // -----------------------------------------
        // FINAL RESULT
        // -----------------------------------------

        repeat (2) @(posedge clk);

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL FIVE PORT ROUTER TESTS PASSED");

        else
            $display("FIVE PORT ROUTER TEST FAILED: %0d errors",
                     errors);

        $display("--------------------------------");

        $finish;

    end

endmodule
