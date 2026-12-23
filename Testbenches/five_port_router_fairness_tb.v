
`timescale 1ns/1ps

module five_port_router_fairness_tb;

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

    integer delivered;
    integer errors;
    integer timeout;
    integer send_index;

    integer count_a;
    integer count_b;
    integer count_c;

    reg [7:0] payload_a;
    reg [7:0] payload_b;
    reg [7:0] payload_c;
    reg [7:0] expected_payload;
    reg [15:0] expected_packet;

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

    // Monitor accepted NORTH output transfers
    always @(posedge clk) begin

        if (!rst && output_valid[1] && output_ready[1]) begin

            expected_payload = 8'hA0 + (delivered / 3);

            case (delivered % 3)

                0: begin
                    expected_packet = {4'd4, 4'd5, expected_payload};

                    if (output_data[31:16] !== expected_packet) begin
                        $display("FAIL: Expected LOCAL packet %h, got %h",
                                 expected_packet, output_data[31:16]);
                        errors = errors + 1;
                    end
                    else begin
                        count_a = count_a + 1;
                        $display("PASS: LOCAL input received service: %h",
                                 output_data[31:16]);
                    end
                end

                1: begin
                    expected_payload = 8'hB0 + (delivered / 3);
                    expected_packet = {4'd4, 4'd5, expected_payload};

                    if (output_data[31:16] !== expected_packet) begin
                        $display("FAIL: Expected NORTH packet %h, got %h",
                                 expected_packet, output_data[31:16]);
                        errors = errors + 1;
                    end
                    else begin
                        count_b = count_b + 1;
                        $display("PASS: NORTH input received service: %h",
                                 output_data[31:16]);
                    end
                end

                2: begin
                    expected_payload = 8'hC0 + (delivered / 3);
                    expected_packet = {4'd4, 4'd5, expected_payload};

                    if (output_data[31:16] !== expected_packet) begin
                        $display("FAIL: Expected SOUTH packet %h, got %h",
                                 expected_packet, output_data[31:16]);
                        errors = errors + 1;
                    end
                    else begin
                        count_c = count_c + 1;
                        $display("PASS: SOUTH input received service: %h",
                                 output_data[31:16]);
                    end
                end

            endcase

            delivered = delivered + 1;

        end

    end

    initial begin

        clk = 0;
        rst = 1;

        current_x = 4'd4;
        current_y = 4'd4;

        input_valid = 5'b00000;
        input_data = 80'b0;
        output_ready = 5'b00000;

        delivered = 0;
        errors = 0;
        timeout = 0;
        send_index = 0;

        count_a = 0;
        count_b = 0;
        count_c = 0;

        payload_a = 0;
        payload_b = 0;
        payload_c = 0;

        // RESET
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        $display("--------------------------------");
        $display("ROUND-ROBIN FAIRNESS TEST");
        $display("--------------------------------");

        // Inject three packets into each of three inputs.
        // All packets have destination (4,5) = NORTH.

        for (send_index = 0; send_index < 3;
             send_index = send_index + 1) begin

            @(negedge clk);

            payload_a = 8'hA0 + send_index;
            payload_b = 8'hB0 + send_index;
            payload_c = 8'hC0 + send_index;

            input_data[15:0]  = {4'd4, 4'd5, payload_a};
            input_data[31:16] = {4'd4, 4'd5, payload_b};
            input_data[47:32] = {4'd4, 4'd5, payload_c};

            input_valid = 5'b00111;

            // All three FIFO writes occur on the next rising edge.
            @(negedge clk);
            input_valid = 5'b00000;

        end

        $display("PASS: Nine packets injected");

        // Enable NORTH output
        @(negedge clk);
        output_ready = 5'b00010;

        // Wait for all nine accepted transfers
        timeout = 0;

        while (delivered < 9 && timeout < 500) begin
            @(negedge clk);
            timeout = timeout + 1;
        end

        // Stop output acceptance
        output_ready = 5'b00000;

        // Check total delivery
        if (delivered == 9)
            $display("PASS: All nine packets delivered");
        else begin
            $display("FAIL: Only %0d packets delivered", delivered);
            errors = errors + 1;
        end

        // Check equal service
        if (count_a == 3 &&
            count_b == 3 &&
            count_c == 3) begin

            $display("PASS: All three inputs received equal service");

        end
        else begin

            $display("FAIL: Service counts A=%0d B=%0d C=%0d",
                     count_a, count_b, count_c);

            errors = errors + 1;

        end

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL ROUND-ROBIN FAIRNESS TESTS PASSED");
        else
            $display("FAIRNESS TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule
