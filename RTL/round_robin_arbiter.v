
module round_robin_arbiter (

    input wire clk,
    input wire rst,

    input wire [4:0] request,
    output reg [4:0] grant,
    output wire grant_valid

);

    reg [2:0] last_grant;

    integer k;
    integer idx;

    // Combinational round-robin arbitration
    always @(*) begin

        grant = 5'b00000;
        idx = 0;

        for (k = 0; k < 5; k = k + 1) begin

            // Use integer arithmetic for the index
            idx = last_grant;
            idx = (idx + 1 + k) % 5;

            if (request[idx] && (grant == 5'b00000)) begin
                grant[idx] = 1'b1;
            end

        end

    end

    assign grant_valid = |grant;

    // Update priority after successful grant
    always @(posedge clk) begin

        if (rst) begin
            last_grant <= 3'd4;
        end

        else if (grant_valid) begin

            case (grant)
                5'b00001: last_grant <= 3'd0;
                5'b00010: last_grant <= 3'd1;
                5'b00100: last_grant <= 3'd2;
                5'b01000: last_grant <= 3'd3;
                5'b10000: last_grant <= 3'd4;

                default: last_grant <= last_grant;
            endcase

        end

    end

endmodule
