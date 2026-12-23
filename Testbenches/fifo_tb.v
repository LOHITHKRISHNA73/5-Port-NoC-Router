
`timescale 1ns/1ps

module fifo_tb;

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

    integer i;
    integer errors;

    // FIFO instance
    fifo uut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .head_data(head_data),
        .full(full),
        .empty(empty),
        .occupancy(occupancy)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Write task
    task write_data;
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

    // Read and verify task
    task read_check;
        input [15:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;
            wr_en = 0;

            @(posedge clk);
            #1;

            if (data_out !== expected) begin
                $display("ERROR: Expected=%d Actual=%d",
                         expected, data_out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Read Data=%d", data_out);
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
        write_data(16'd10);
        write_data(16'd20);
        write_data(16'd30);

        #1;

        if (head_data !== 16'd10)
            errors = errors + 1;

        if (occupancy !== 3)
            errors = errors + 1;

        $display("TEST 2: Three packets written");

        // TEST 3: Check non-destructive head
        if (head_data === 16'd10)
            $display("PASS: Head data = 10");
        else
            errors = errors + 1;

        if (occupancy !== 3)
            errors = errors + 1;

        // TEST 4: Read packets in FIFO order
        read_check(16'd10);
        read_check(16'd20);
        read_check(16'd30);

        #1;

        if (empty !== 1 || occupancy !== 0)
            errors = errors + 1;

        $display("TEST 4: FIFO order verified");

        // TEST 5: Fill the FIFO completely
        for (i = 1; i <= 16; i = i + 1)
            write_data(i);

        #1;

        if (full !== 1 || occupancy !== 16)
            errors = errors + 1;

        $display("TEST 5: FIFO full condition verified");

        // TEST 6: Simultaneous read and write at full
        @(negedge clk);
        wr_en = 1;
        rd_en = 1;
        data_in = 16'd999;

        @(posedge clk);
        #1;

        wr_en = 0;
        rd_en = 0;

        if (data_out !== 16'd1)
            errors = errors + 1;

        if (occupancy !== 16)
            errors = errors + 1;

        if (head_data !== 16'd2)
            errors = errors + 1;

        $display("TEST 6: Full simultaneous read/write verified");

        // TEST 7: Read remaining packets
        for (i = 2; i <= 16; i = i + 1)
            read_check(i);

        read_check(16'd999);

        #1;

        if (empty !== 1 || occupancy !== 0)
            errors = errors + 1;

        $display("TEST 7: FIFO completely drained");

        // Final result
        if (errors == 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TEST FAILED: %0d errors", errors);

        #20;
        $finish;

    end

    // Waveform and console monitoring
    initial begin
        $monitor(
            "Time=%0t WR=%b RD=%b IN=%d OUT=%d HEAD=%d OCC=%d FULL=%b EMPTY=%b",
            $time,
            wr_en,
            rd_en,
            data_in,
            data_out,
            head_data,
            occupancy,
            full,
            empty
        );
    end

endmodule
