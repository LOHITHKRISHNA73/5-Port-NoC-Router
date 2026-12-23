
module grant_hold_controller (
    input wire clk,
    input wire rst,

    // Grant from round-robin arbiter
    input wire [4:0] arbiter_grant,
    input wire arbiter_valid,

    // Downstream output readiness
    input wire output_ready,

    // Held grant for crossbar
    output reg [4:0] held_grant,
    output wire grant_held,

    // Asserted when the packet is accepted
    output wire transfer_accept
);

    // A grant remains held until transfer acceptance.
    assign grant_held = |held_grant;

    assign transfer_accept =
        grant_held && output_ready;

    always @(posedge clk) begin

        if (rst) begin
            held_grant <= 5'b00000;
        end

        else begin

            if (grant_held) begin

                // Release grant after successful transfer
                if (output_ready)
                    held_grant <= 5'b00000;

            end

            else if (arbiter_valid) begin

                // Capture the arbiter's one-hot grant
                held_grant <= arbiter_grant;

            end

        end

    end

endmodule
