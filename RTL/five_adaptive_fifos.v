
module five_adaptive_fifos #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH = 16,
    parameter HIGH_THRESHOLD = 12,
    parameter LOW_THRESHOLD = 4
)(
    input wire clk,
    input wire rst,

    // Five independent write enables
    input wire [4:0] wr_en,

    // Five independent read enables
    input wire [4:0] rd_en,

    // Five 16-bit input packets
    input wire [5*DATA_WIDTH-1:0] data_in,

    // Five FIFO output packets
    output wire [5*DATA_WIDTH-1:0] data_out,

    // Five FIFO head packets (non-destructive inspection)
    output wire [5*DATA_WIDTH-1:0] head_data,

    // Individual FIFO status
    output wire [4:0] full,
    output wire [4:0] empty,

    // Five 5-bit occupancy counters
    output wire [5*5-1:0] occupancy,

    // Individual congestion signals
    output wire [4:0] backpressure,

    // Individual write permissions
    output wire [4:0] allow_write
);

    genvar i;

    // Generate five independent adaptive FIFOs
    generate

        for (i = 0; i < 5; i = i + 1) begin : FIFO_PORTS

            adaptive_fifo #(
                .DATA_WIDTH(DATA_WIDTH),
                .DEPTH(DEPTH),
                .HIGH_THRESHOLD(HIGH_THRESHOLD),
                .LOW_THRESHOLD(LOW_THRESHOLD)
            ) adaptive_fifo_inst (

                .clk(clk),
                .rst(rst),

                .wr_en(wr_en[i]),
                .rd_en(rd_en[i]),

                .data_in(
                    data_in[i*DATA_WIDTH +: DATA_WIDTH]
                ),

                .data_out(
                    data_out[i*DATA_WIDTH +: DATA_WIDTH]
                ),

                .head_data(
                    head_data[i*DATA_WIDTH +: DATA_WIDTH]
                ),

                .full(full[i]),
                .empty(empty[i]),

                .occupancy(
                    occupancy[i*5 +: 5]
                ),

                .backpressure(backpressure[i]),
                .allow_write(allow_write[i])

            );

        end

    endgenerate

endmodule
