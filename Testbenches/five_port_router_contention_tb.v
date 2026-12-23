
`timescale 1ns/1ps

module five_port_router_contention_tb;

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

    reg [4:0] received;
    integer deliveries;
    integer errors;
    integer timeout;
    integer i;

    reg [15:0] packet;
    integer packet_id;
    integer expected_port;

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

    // ---------------------------------------------
    // MONITOR ALL ACCEPTED OUTPUT TRANSFERS
    // ---------------------------------------------

    always @(posedge clk) begin

        if (!rst) begin

            for (i = 0; i < 5; i = i + 1) begin

                if (output_valid[i] && output_ready[i]) begin

                    packet = output_data[i*16 +: 16];

                    packet_id = -1;
                    expected_port = -1;

                    case (packet)

                        16'h45A0: begin
                            packet_id = 0;
                            expected_port = 1;
                        end

                        16'h45B1: begin
                            packet_id = 1;
                            expected_port = 1;
                        end

                        16'h43C2: begin
                            packet_id = 2;
                            expected_port = 2;
                        end

                        16'h54D3: begin
                            packet_id = 3;
                            expected_port = 3;
                        end

                        16'h34E4: begin
                            packet_id = 4;
                            expected_port = 4;
                        end

                        default: begin
                            packet_id = -1;
                            expected_port = -1;
                        end

                    endcase

                    if (packet_id < 0) begin

                        $display(
                            "FAIL: Unknown packet %h at output %0d",
                            packet, i
                        );

                        errors = errors + 1;

                    end

                    else if (expected_port != i) begin

                        $display(
                            "FAIL: Packet %h reached wrong output %0d",
                            packet, i
                        );

                        errors = errors + 1;

                    end

                    else if (received[packet_id]) begin

                        $display(
                            "FAIL: Duplicate packet %h",
                            packet
                        );

                        errors = errors + 1;

                    end

                    else begin

                        received[packet_id] = 1'b1;
                        deliveries = deliveries + 1;

                        $display(
                            "PASS: Packet %h delivered to output %0d",
                            packet, i
                        );

                    end

                end

            end

        end

    end

    // ---------------------------------------------
    // MAIN TEST
    // ---------------------------------------------

    initial begin

        clk = 0;
        rst = 1;

        current_x = 4'd4;
        current_y = 4'd4;

        input_valid = 5'b00000;
        input_data = 80'b0;

        output_ready = 5'b00000;

        received = 5'b00000;
        deliveries = 0;
        errors = 0;
        timeout = 0;

        // RESET
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("--------------------------------------");
        $display("FIVE PORT CONTENTION TEST");
        $display("--------------------------------------");

        // -----------------------------------------
        // TEST 1: INJECT FIVE PACKETS SIMULTANEOUSLY
        // -----------------------------------------

        @(negedge clk);

        // Input 0 -> NORTH
        input_data[15:0] = 16'h45A0;

        // Input 1 -> NORTH (competes with input 0)
        input_data[31:16] = 16'h45B1;

        // Input 2 -> SOUTH
        input_data[47:32] = 16'h43C2;

        // Input 3 -> EAST
        input_data[63:48] = 16'h54D3;

        // Input 4 -> WEST
        input_data[79:64] = 16'h34E4;

        input_valid = 5'b11111;

        // Wait for all five FIFO writes
        @(negedge clk);

        input_valid = 5'b00000;

        $display("PASS: Five input packets presented");

        // -----------------------------------------
        // TEST 2: ENABLE ALL OUTPUTS
        // -----------------------------------------

        @(negedge clk);

        output_ready = 5'b11111;

        // Wait for all five packets
        timeout = 0;

        while (received != 5'b11111 && timeout < 100) begin

            @(negedge clk);
            timeout = timeout + 1;

        end

        // Disable output readiness
        output_ready = 5'b00000;

        // -----------------------------------------
        // TEST 3: CHECK ALL PACKETS DELIVERED
        // -----------------------------------------

        if (received == 5'b11111) begin

            $display("PASS: All five packets delivered");

        end
        else begin

            $display(
                "FAIL: Missing packets. Received mask=%b",
                received
            );

            errors = errors + 1;

        end

        if (deliveries == 5) begin

            $display("PASS: Exactly five transfers observed");

        end
        else begin

            $display(
                "FAIL: Expected 5 transfers, observed %0d",
                deliveries
            );

            errors = errors + 1;

        end

        // -----------------------------------------
        // TEST 4: CHECK ALL FIFOS EMPTY
        // -----------------------------------------

        repeat (3) @(posedge clk);
        #1;

        if (fifo_empty == 5'b11111) begin

            $display("PASS: All five FIFOs empty");

        end
        else begin

            $display(
                "FAIL: FIFO empty status=%b",
                fifo_empty
            );

            errors = errors + 1;

        end

        // -----------------------------------------
        // FINAL RESULT
        // -----------------------------------------

        $display("--------------------------------------");

        if (errors == 0)
            $display("ALL CONTENTION TESTS PASSED");
        else
            $display("CONTENTION TEST FAILED: %0d errors", errors);

        $display("Packets delivered: %0d", deliveries);
        $display("Received mask: %b", received);

        $display("--------------------------------------");

        $finish;

    end

endmodule
