
module fifo #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH = 16,
    parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter COUNT_WIDTH = $clog2(DEPTH + 1)
)(
    input wire clk,
    input wire rst,

    // FIFO control
    input wire wr_en,
    input wire rd_en,

    // Input data
    input wire [DATA_WIDTH-1:0] data_in,

    // Registered read output
    output reg [DATA_WIDTH-1:0] data_out,

    // Non-destructive FIFO head output
    output wire [DATA_WIDTH-1:0] head_data,

    // FIFO status
    output wire full,
    output wire empty,

    // FIFO occupancy
    output wire [COUNT_WIDTH-1:0] occupancy
);

    // FIFO memory
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Pointers
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;

    // Occupancy counter
    reg [COUNT_WIDTH-1:0] count;

    // FIFO status
    assign full = (count == DEPTH);
    assign empty = (count == 0);

    assign occupancy = count;

    // Inspect first packet without removing it
    assign head_data = empty ?
                       {DATA_WIDTH{1'b0}} :
                       mem[rd_ptr];

    // Accepted operations
    wire read_accept;
    wire write_accept;

    assign read_accept = rd_en && !empty;

    // Permit replacement of an entry when full
    // if a read is also accepted on this clock.
    assign write_accept = wr_en && (!full || read_accept);

    // FIFO operation
    always @(posedge clk) begin

        if (rst) begin

            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
            data_out <= 0;

        end

        else begin

            // Write operation
            if (write_accept) begin

                mem[wr_ptr] <= data_in;

                if (wr_ptr == DEPTH-1)
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1'b1;

            end

            // Read operation
            if (read_accept) begin

                data_out <= mem[rd_ptr];

                if (rd_ptr == DEPTH-1)
                    rd_ptr <= 0;
                else
                    rd_ptr <= rd_ptr + 1'b1;

            end

            // Occupancy update
            case ({write_accept, read_accept})

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                2'b11:
                    count <= count;

                default:
                    count <= count;

            endcase

        end

    end

endmodule
