
module adaptive_fifo #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter COUNT_WIDTH = $clog2(DEPTH + 1),
    parameter HIGH_THRESHOLD = 12,
    parameter LOW_THRESHOLD = 4
)(
    input wire clk,
    input wire rst,

    // FIFO control inputs
    input wire wr_en,
    input wire rd_en,

    // Input packet
    input wire [DATA_WIDTH-1:0] data_in,

    // FIFO outputs
    output wire [DATA_WIDTH-1:0] data_out,
    output wire [DATA_WIDTH-1:0] head_data,

    // FIFO status
    output wire full,
    output wire empty,

    // Occupancy information
    output wire [COUNT_WIDTH-1:0] occupancy,

    // Adaptive threshold signals
    output wire backpressure,
    output wire allow_write
);

    // Internal FIFO write enable
    wire fifo_wr_en;

    // Accept external writes only when permitted.
    // The FIFO itself provides final full protection.
    assign fifo_wr_en = wr_en && allow_write;

    // FIFO instance
    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .COUNT_WIDTH(COUNT_WIDTH)
    ) fifo_inst (
        .clk(clk),
        .rst(rst),

        .wr_en(fifo_wr_en),
        .rd_en(rd_en),

        .data_in(data_in),
        .data_out(data_out),
        .head_data(head_data),

        .full(full),
        .empty(empty),

        .occupancy(occupancy)
    );

    // Threshold controller instance
    threshold_controller #(
        .HIGH_THRESHOLD(HIGH_THRESHOLD),
        .LOW_THRESHOLD(LOW_THRESHOLD),
        .COUNT_WIDTH(COUNT_WIDTH)
    ) threshold_inst (
        .clk(clk),
        .rst(rst),

        .occupancy(occupancy),
        .fifo_full(full),

        .backpressure(backpressure),
        .allow_write(allow_write)
    );

endmodule
