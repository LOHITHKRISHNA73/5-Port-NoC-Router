
module five_port_router #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH = 16,
    parameter HIGH_THRESHOLD = 12,
    parameter LOW_THRESHOLD = 4
)(
    input wire clk,
    input wire rst,

    input wire [3:0] current_x,
    input wire [3:0] current_y,

    input wire [4:0] input_valid,
    output wire [4:0] input_ready,
    input wire [5*DATA_WIDTH-1:0] input_data,

    output wire [4:0] output_valid,
    input wire [4:0] output_ready,
    output wire [5*DATA_WIDTH-1:0] output_data,

    output wire [4:0] fifo_full,
    output wire [4:0] fifo_empty,
    output wire [4:0] backpressure
);

    // FIFO bank signals
    wire [5*DATA_WIDTH-1:0] fifo_head_data;

    wire [4:0] fifo_wr_en;
    wire [4:0] fifo_rd_en;

    wire [4:0] allow_write;

    assign input_ready = allow_write;
    assign fifo_wr_en = input_valid & input_ready;

    // Five adaptive FIFOs
    five_adaptive_fifos #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .HIGH_THRESHOLD(HIGH_THRESHOLD),
        .LOW_THRESHOLD(LOW_THRESHOLD)
    ) fifo_bank (

        .clk(clk),
        .rst(rst),

        .wr_en(fifo_wr_en),
        .rd_en(fifo_rd_en),

        .data_in(input_data),
        .data_out(),
        .head_data(fifo_head_data),

        .full(fifo_full),
        .empty(fifo_empty),

        .occupancy(),
        .backpressure(backpressure),
        .allow_write(allow_write)

    );

    // Routing units
    wire [14:0] route_select;

    genvar i;
    genvar j;

    generate
        for (i = 0; i < 5; i = i + 1) begin : ROUTING_UNITS

            routing_unit routing_inst (

                .current_x(current_x),
                .current_y(current_y),

                .dest_x(
                    fifo_head_data[i*DATA_WIDTH+12 +: 4]
                ),

                .dest_y(
                    fifo_head_data[i*DATA_WIDTH+8 +: 4]
                ),

                .route(route_select[i*3 +: 3])

            );

        end
    endgenerate

    // Build 5 x 5 routing request matrix
    wire [24:0] route_request;

    generate
        for (j = 0; j < 5; j = j + 1) begin : REQUEST_ROWS

            for (i = 0; i < 5; i = i + 1) begin : REQUEST_COLS

                assign route_request[j*5+i] =
                    !fifo_empty[i] &&
                    (route_select[i*3 +: 3] == j);

            end

        end
    endgenerate

    // Five-output grant controller
    wire [24:0] held_grant_matrix;
    wire [4:0] transfer_accept;

    five_output_grant_controller grant_controller (

        .clk(clk),
        .rst(rst),

        .route_request(route_request),
        .output_ready(output_ready),

        .held_grant_matrix(held_grant_matrix),
        .transfer_accept(transfer_accept),
        .grant_held()

    );

    // Crossbar
    crossbar crossbar_inst (

        .data_in(fifo_head_data),
        .grant_matrix(held_grant_matrix),

        .data_out(output_data),
        .output_valid(output_valid)

    );

    // FIFO read control
    generate
        for (i = 0; i < 5; i = i + 1) begin : FIFO_READ_CONTROL

            assign fifo_rd_en[i] =
                (transfer_accept[0] & held_grant_matrix[0*5+i]) |
                (transfer_accept[1] & held_grant_matrix[1*5+i]) |
                (transfer_accept[2] & held_grant_matrix[2*5+i]) |
                (transfer_accept[3] & held_grant_matrix[3*5+i]) |
                (transfer_accept[4] & held_grant_matrix[4*5+i]);

        end
    endgenerate

endmodule
