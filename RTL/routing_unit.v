
module routing_unit (

    // Current router coordinates
    input wire [3:0] current_x,
    input wire [3:0] current_y,

    // Destination coordinates
    input wire [3:0] dest_x,
    input wire [3:0] dest_y,

    // Selected output direction
    output reg [2:0] route

);

    // Five-port direction encoding
    localparam LOCAL = 3'b000;
    localparam NORTH = 3'b001;
    localparam SOUTH = 3'b010;
    localparam EAST  = 3'b011;
    localparam WEST  = 3'b100;

    // XY dimension-order routing
    always @(*) begin

        // Default route
        route = LOCAL;

        // First resolve X direction
        if (dest_x > current_x) begin

            route = EAST;

        end

        else if (dest_x < current_x) begin

            route = WEST;

        end

        // Resolve Y only when X coordinates match
        else if (dest_y > current_y) begin

            route = NORTH;

        end

        else if (dest_y < current_y) begin

            route = SOUTH;

        end

        // Destination reached
        else begin

            route = LOCAL;

        end

    end

endmodule
