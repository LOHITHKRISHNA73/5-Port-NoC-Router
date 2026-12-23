
`timescale 1ns/1ps

module adaptive_fifo_tb;

    reg clk;
    reg rst;

    reg wr_en;
    reg rd_en;

    reg [15:0] data_in;

    wire [15:0] data_out;
    wire [15:0] head_data;

    wire full;
    wire empty;

    wire [4:0] occupancy;

    wire backpressure;
    wire allow_write;

    integer i;
    integer errors;

    // Adaptive FIFO instance
    adaptive_fifo uut (
        .clk(clk),
        .rst(rst),

        .wr_en(wr_en),
        .rd_en(rd_en),

        .data_in(data_in),

        .data_out(data_out),
        .head_data(head_data),

        .full(full),
        .empty(empty),

        .occupancy(occupancy),

        .backpressure(backpressure),
        .allow_write(allow_write)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Write packet task
    task write_packet;
        input [15:0] value;

        begin
            @(negedge clk);

            wr_en = 1;
            rd_en = 0;
            data_in = value;

            @(posedge clk);
            #1;

            wr_en = 0;
        end
    endtask

    // Read and verify packet task
    task read_packet;
        input [15:0] expected;

        begin
            @(negedge clk);

            wr_en = 0;
            rd_en = 1;

            @(posedge clk);
            #1;

            if (data_out !== expected) begin

                $display(
                    "ERROR: Expected=%d Actual=%d",
                    expected, data_out
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: Read packet=%d",
                    data_out
                );

            end

            rd_en = 0;

        end
    endtask

    initial begin

        clk = 0;
        rst = 1;

        wr_en = 0;
        rd_en = 0;

        data_in = 0;

        errors = 0;

        // TEST 1: Reset
        #20;
        rst = 0;

        @(negedge clk);
        #1;

        if (occupancy !== 0 || empty !== 1)
            errors = errors + 1;

        $display("TEST 1: Reset completed");

        // TEST 2: Write three packets
        write_packet(16'd10);
        write_packet(16'd20);
        write_packet(16'd30);

        #1;

        if (occupancy !== 3)
            errors = errors + 1;

        if (head_data !== 16'd10)
            errors = errors + 1;

        $display("TEST 2: Three packets written");

        // TEST 3: Head data inspection
        if (head_data === 16'd10)
            $display("PASS: Head data = 10");
        else
            errors = errors + 1;

        if (occupancy !== 3)
            errors = errors + 1;

        // TEST 4: Read packets in FIFO order
        read_packet(16'd10);
        read_packet(16'd20);
        read_packet(16'd30);

        #1;

        if (empty !== 1 || occupancy !== 0)
            errors = errors + 1;

        $display("TEST 4: FIFO read order verified");

        // TEST 5: Write until high threshold
        for (i = 1; i <= 12; i = i + 1)
            write_packet(i);

        #1;

        if (occupancy !== 12)
            errors = errors + 1;

        if (backpressure !== 1)
            errors = errors + 1;

        if (allow_write !== 0)
            errors = errors + 1;

        $display("TEST 5: High threshold reached");
        $display("Occupancy = %d", occupancy);
        $display("Backpressure = %b", backpressure);

        // TEST 6: Attempt write during congestion
        write_packet(16'd100);

        #1;

        if (occupancy !== 12)
            errors = errors + 1;

        if (head_data !== 16'd1)
            errors = errors + 1;

        $display("TEST 6: Congestion write blocked");

        // TEST 7: Drain FIFO from 12 to 4
        for (i = 1; i <= 8; i = i + 1)
            read_packet(i);

        // Allow controller to release congestion
        @(posedge clk);
        #1;

        if (occupancy !== 4)
            errors = errors + 1;

        if (backpressure !== 0)
            errors = errors + 1;

        if (allow_write !== 1)
            errors = errors + 1;

        $display("TEST 7: Congestion released");

        // TEST 8: Writing resumes
        write_packet(16'd200);

        #1;

        if (occupancy !== 5)
            errors = errors + 1;

        if (head_data !== 16'd9)
            errors = errors + 1;

        $display("TEST 8: Writing resumed");

        // TEST 9: Read remaining packets
        read_packet(16'd9);
        read_packet(16'd10);
        read_packet(16'd11);
        read_packet(16'd12);
        read_packet(16'd200);

        #1;

        if (empty !== 1 || occupancy !== 0)
            errors = errors + 1;

        $display("TEST 9: FIFO completely drained");

        // FINAL RESULT
        if (errors == 0)
            $display("ALL ADAPTIVE FIFO TESTS PASSED");
        else
            $display(
                "ADAPTIVE FIFO TEST FAILED: %0d errors",
                errors
            );

        #20;
        $finish;

    end

    // Monitor
    initial begin

        $monitor(
            "Time=%0t WR=%b RD=%b IN=%d OUT=%d HEAD=%d OCC=%d FULL=%b EMPTY=%b BP=%b ALLOW=%b",
            $time,
            wr_en,
            rd_en,
            data_in,
            data_out,
            head_data,
            occupancy,
            full,
            empty,
            backpressure,
            allow_write
        );

    end

endmodule
