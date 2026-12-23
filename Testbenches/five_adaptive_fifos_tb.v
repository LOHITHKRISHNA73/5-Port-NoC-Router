
`timescale 1ns/1ps

module five_adaptive_fifos_tb;

    reg clk;
    reg rst;

    reg [4:0] wr_en;
    reg [4:0] rd_en;

    reg [79:0] data_in;

    wire [79:0] data_out;
    wire [79:0] head_data;

    wire [4:0] full;
    wire [4:0] empty;

    wire [24:0] occupancy;

    wire [4:0] backpressure;
    wire [4:0] allow_write;

    integer i;
    integer errors;

    // Instantiate five adaptive FIFOs
    five_adaptive_fifos uut (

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

    // Clock generation
    always #5 clk = ~clk;

    // Write packet to selected FIFO
    task write_packet;

        input integer port_index;
        input [15:0] value;

        begin

            @(negedge clk);

            wr_en[port_index] = 1;
            rd_en[port_index] = 0;

            data_in[port_index*16 +: 16] = value;

            @(posedge clk);
            #1;

            wr_en[port_index] = 0;

        end

    endtask

    // Read and verify packet from selected FIFO
    task read_packet;

        input integer port_index;
        input [15:0] expected;

        begin

            @(negedge clk);

            wr_en[port_index] = 0;
            rd_en[port_index] = 1;

            @(posedge clk);
            #1;

            if (data_out[port_index*16 +: 16] !== expected) begin

                $display(
                    "ERROR: Port=%0d Expected=%d Actual=%d",
                    port_index,
                    expected,
                    data_out[port_index*16 +: 16]
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: Port=%0d Read=%d",
                    port_index,
                    data_out[port_index*16 +: 16]
                );

            end

            rd_en[port_index] = 0;

        end

    endtask

    initial begin

        clk = 0;
        rst = 1;

        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        errors = 0;

        // TEST 1: Reset all five FIFOs
        #20;
        rst = 0;

        @(negedge clk);
        #1;

        if (occupancy !== 25'd0)
            errors = errors + 1;

        if (empty !== 5'b11111)
            errors = errors + 1;

        $display("TEST 1: All five FIFOs reset");

        // TEST 2: Write to North and South
        write_packet(0, 16'd10);
        write_packet(0, 16'd20);
        write_packet(0, 16'd30);

        write_packet(1, 16'd110);
        write_packet(1, 16'd120);

        #1;

        if (occupancy[4:0] !== 3)
            errors = errors + 1;

        if (occupancy[9:5] !== 2)
            errors = errors + 1;

        if (head_data[15:0] !== 16'd10)
            errors = errors + 1;

        if (head_data[31:16] !== 16'd110)
            errors = errors + 1;

        $display("TEST 2: Independent writes verified");

        // TEST 3: Read independently
        read_packet(0, 16'd10);
        read_packet(1, 16'd110);

        #1;

        if (occupancy[4:0] !== 2)
            errors = errors + 1;

        if (occupancy[9:5] !== 1)
            errors = errors + 1;

        $display("TEST 3: Independent reads verified");

        // TEST 4: Test East, West and Local ports
        write_packet(2, 16'd210);
        write_packet(3, 16'd310);
        write_packet(4, 16'd410);

        #1;

        if (head_data[47:32] !== 16'd210)
            errors = errors + 1;

        if (head_data[63:48] !== 16'd310)
            errors = errors + 1;

        if (head_data[79:64] !== 16'd410)
            errors = errors + 1;

        $display("TEST 4: All five ports verified");

        // TEST 5: Fill North FIFO to high threshold
        for (i = 4; i <= 13; i = i + 1)
            write_packet(0, i);

        #1;

        if (occupancy[4:0] !== 12)
            errors = errors + 1;

        if (backpressure[0] !== 1)
            errors = errors + 1;

        if (allow_write[0] !== 0)
            errors = errors + 1;

        $display("TEST 5: North congestion detected");

        // TEST 6: Verify other ports remain independent
        if (backpressure[1] !== 0 ||
            backpressure[2] !== 0 ||
            backpressure[3] !== 0 ||
            backpressure[4] !== 0)
            errors = errors + 1;

        $display("TEST 6: Independent congestion control");

        // TEST 7: Attempt blocked write to North
        write_packet(0, 16'd999);

        #1;

        if (occupancy[4:0] !== 12)
            errors = errors + 1;

        if (head_data[15:0] !== 16'd20)
            errors = errors + 1;

        $display("TEST 7: Congestion write blocked");

        // TEST 8: Drain North from 12 to 4
        read_packet(0, 16'd20);
        read_packet(0, 16'd30);
        read_packet(0, 16'd4);
        read_packet(0, 16'd5);
        read_packet(0, 16'd6);
        read_packet(0, 16'd7);
        read_packet(0, 16'd8);
        read_packet(0, 16'd9);

        @(posedge clk);
        #1;

        if (occupancy[4:0] !== 4)
            errors = errors + 1;

        if (backpressure[0] !== 0)
            errors = errors + 1;

        if (allow_write[0] !== 1)
            errors = errors + 1;

        $display("TEST 8: North congestion released");

        // TEST 9: Verify writing resumes
        write_packet(0, 16'd200);

        #1;

        if (occupancy[4:0] !== 5)
            errors = errors + 1;

        $display("TEST 9: North writing resumed");

        // TEST 10: Drain remaining North packets
        read_packet(0, 16'd10);
        read_packet(0, 16'd11);
        read_packet(0, 16'd12);
        read_packet(0, 16'd13);
        read_packet(0, 16'd200);

        // Drain remaining packets from other ports
        read_packet(1, 16'd120);
        read_packet(2, 16'd210);
        read_packet(3, 16'd310);
        read_packet(4, 16'd410);

        #1;

        if (occupancy !== 25'd0)
            errors = errors + 1;

        if (empty !== 5'b11111)
            errors = errors + 1;

        $display("TEST 10: All five FIFOs drained");

        // Final result
        if (errors == 0)
            $display("ALL FIVE ADAPTIVE FIFO TESTS PASSED");
        else
            $display(
                "FIVE ADAPTIVE FIFO TEST FAILED: %0d errors",
                errors
            );

        #20;
        $finish;

    end

    // Waveform monitoring
    initial begin

        $monitor(
            "Time=%0t WR=%b RD=%b OCC=%h FULL=%b EMPTY=%b BP=%b ALLOW=%b",
            $time,
            wr_en,
            rd_en,
            occupancy,
            full,
            empty,
            backpressure,
            allow_write
        );

    end

endmodule
