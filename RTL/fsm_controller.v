`timescale 1ns/1ps
module fsm_controller (

    input wire clk,
    input wire rst,

    // Packet availability
    input wire packet_valid,

    // Arbitration result
    input wire grant_valid,

    // Output port readiness
    input wire output_ready,

    // Control signals
    output reg route_enable,
    output reg arbiter_request,
    output reg transfer_enable,
    output reg fifo_read_en,

    output wire busy,
    output reg done

);

    // FSM state definitions
    localparam IDLE      = 2'b00;
    localparam ROUTE     = 2'b01;
    localparam ARBITRATE = 2'b10;
    localparam TRANSFER  = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // State register
    always @(posedge clk) begin

        if (rst)
            state <= IDLE;

        else
            state <= next_state;

    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE: begin

                if (packet_valid)
                    next_state = ROUTE;

            end

            ROUTE: begin

                next_state = ARBITRATE;

            end

            ARBITRATE: begin

                if (grant_valid)
                    next_state = TRANSFER;

            end

            TRANSFER: begin

                if (output_ready)
                    next_state = IDLE;

            end

            default: begin

                next_state = IDLE;

            end

        endcase

    end

    // Output control logic
    always @(*) begin

        route_enable = 0;
        arbiter_request = 0;
        transfer_enable = 0;
        fifo_read_en = 0;
        done = 0;

        case (state)

            IDLE: begin
            end

            ROUTE: begin

                route_enable = 1;

            end

            ARBITRATE: begin

                arbiter_request = 1;

            end

            TRANSFER: begin

                if (output_ready) begin

                    transfer_enable = 1;
                    fifo_read_en = 1;
                    done = 1;

                end

            end

            default: begin
            end

        endcase

    end

    assign busy = (state != IDLE);

endmodule
