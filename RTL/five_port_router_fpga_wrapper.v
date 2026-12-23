module five_port_router_fpga_wrapper #(
    parameter DEPTH = 16,
    parameter HIGH_THRESHOLD = 12,
    parameter LOW_THRESHOLD = 4
)(
    input wire clk,
    input wire rst,

    input wire [3:0] current_x,
    input wire [3:0] current_y,

    input wire input_valid,
    output wire input_ready,
    input wire [2:0] input_port,
    input wire [15:0] input_data,

    input wire output_ready,
    input wire [2:0] output_port,
    output reg [15:0] output_data,
    output reg output_valid,

    output wire [4:0] fifo_full,
    output wire [4:0] fifo_empty,
    output wire [4:0] backpressure
);

    reg [4:0] router_input_valid;
    wire [4:0] router_input_ready;
    reg [79:0] router_input_data;

    wire [4:0] router_output_valid;
    reg [4:0] router_output_ready;
    wire [79:0] router_output_data;

    always @(*) begin
        router_input_valid = 5'b00000;
        router_input_data = 80'b0;

        if (input_port < 5) begin
            router_input_valid[input_port] = input_valid;
            router_input_data[input_port*16 +: 16] = input_data;
        end
    end

    assign input_ready =
        (input_port < 5) ? router_input_ready[input_port] : 1'b0;

    always @(*) begin
        router_output_ready = 5'b00000;

        if (output_port < 5)
            router_output_ready[output_port] = output_ready;
    end

    always @(*) begin
        output_data = 16'b0;
        output_valid = 1'b0;

        if (output_port < 5) begin
            output_data = router_output_data[output_port*16 +: 16];
            output_valid = router_output_valid[output_port];
        end
    end

    five_port_router #(
        .DATA_WIDTH(16),
        .DEPTH(DEPTH),
        .HIGH_THRESHOLD(HIGH_THRESHOLD),
        .LOW_THRESHOLD(LOW_THRESHOLD)
    ) router_core (
        .clk(clk),
        .rst(rst),
        .current_x(current_x),
        .current_y(current_y),
        .input_valid(router_input_valid),
        .input_ready(router_input_ready),
        .input_data(router_input_data),
        .output_valid(router_output_valid),
        .output_ready(router_output_ready),
        .output_data(router_output_data),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .backpressure(backpressure)
    );

endmodule