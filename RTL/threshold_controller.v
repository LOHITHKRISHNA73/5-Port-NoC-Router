
module threshold_controller #(
    parameter HIGH_THRESHOLD = 12,
    parameter LOW_THRESHOLD  = 4,
    parameter COUNT_WIDTH    = 5
)(
    input wire clk,
    input wire rst,

    // FIFO occupancy input
    input wire [COUNT_WIDTH-1:0] occupancy,

    // FIFO full status
    input wire fifo_full,

    // Controller outputs
    output wire backpressure,
    output wire allow_write
);

    // Controller states
    localparam NORMAL    = 1'b0;
    localparam CONGESTED = 1'b1;

    reg state;

    // State transition logic
    always @(posedge clk) begin

        if (rst) begin

            state <= NORMAL;

        end

        else begin

            case (state)

                NORMAL: begin

                    if (occupancy >= HIGH_THRESHOLD)
                        state <= CONGESTED;

                end

                CONGESTED: begin

                    if (occupancy <= LOW_THRESHOLD)
                        state <= NORMAL;

                end

                default: begin

                    state <= NORMAL;

                end

            endcase

        end

    end

    // Immediate backpressure at high threshold
    // Also assert backpressure when FIFO is full.
    assign backpressure =
        (state == CONGESTED) ||
        (occupancy >= HIGH_THRESHOLD) ||
        fifo_full;

    // Permit writing only when congestion is absent
    assign allow_write = !backpressure;

endmodule
