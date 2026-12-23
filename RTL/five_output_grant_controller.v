
module five_output_grant_controller (

    input wire clk,
    input wire rst,

    input wire [24:0] route_request,
    input wire [4:0] output_ready,

    output wire [24:0] held_grant_matrix,
    output wire [4:0] transfer_accept,
    output wire [4:0] grant_held

);

    wire [24:0] arbiter_request;
    wire [24:0] arbiter_grant;
    wire [4:0] arbiter_valid;

    wire [24:0] held_grants_internal;

    // Five stages of input reservation.
    // Five bits per stage.
    wire [24:0] used_inputs;

    assign held_grant_matrix = held_grants_internal;

    // Reserve inputs already held by outputs
    assign used_inputs[4:0] =
        held_grants_internal[4:0]   |
        held_grants_internal[9:5]   |
        held_grants_internal[14:10] |
        held_grants_internal[19:15] |
        held_grants_internal[24:20];

    genvar i;

    generate
        for (i = 0; i < 5; i = i + 1) begin : OUTPUT_CONTROLLERS

            assign arbiter_request[i*5 +: 5] =
                route_request[i*5 +: 5] &
                ~used_inputs[i*5 +: 5] &
                {5{~grant_held[i]}};

            round_robin_arbiter arbiter_inst (
                .clk(clk),
                .rst(rst),
                .request(arbiter_request[i*5 +: 5]),
                .grant(arbiter_grant[i*5 +: 5]),
                .grant_valid(arbiter_valid[i])
            );

            grant_hold_controller hold_inst (
                .clk(clk),
                .rst(rst),
                .arbiter_grant(arbiter_grant[i*5 +: 5]),
                .arbiter_valid(arbiter_valid[i]),
                .output_ready(output_ready[i]),
                .held_grant(held_grants_internal[i*5 +: 5]),
                .grant_held(grant_held[i]),
                .transfer_accept(transfer_accept[i])
            );

            // Only stages 1 through 4 are required.
            if (i < 4) begin : RESERVATION_STAGE

                assign used_inputs[(i+1)*5 +: 5] =
                    used_inputs[i*5 +: 5] |
                    arbiter_grant[i*5 +: 5];

            end

        end
    endgenerate

endmodule
