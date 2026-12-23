
`timescale 1ns/1ps

module routing_unit_tb;

    reg [3:0] current_x;
    reg [3:0] current_y;

    reg [3:0] dest_x;
    reg [3:0] dest_y;

    wire [2:0] route;

    integer errors;

    // Direction encodings
    localparam LOCAL = 3'b000;
    localparam NORTH = 3'b001;
    localparam SOUTH = 3'b010;
    localparam EAST  = 3'b011;
    localparam WEST  = 3'b100;

    // Instantiate routing unit
    routing_unit uut (

        .current_x(current_x),
        .current_y(current_y),

        .dest_x(dest_x),
        .dest_y(dest_y),

        .route(route)

    );

    // Routing verification task
    task check_route;

        input [3:0] dx;
        input [3:0] dy;
        input [2:0] expected;
        input [160*8-1:0] test_name;

        begin

            dest_x = dx;
            dest_y = dy;

            #5;

            if (route !== expected) begin

                $display(
                    "FAIL: %0s Expected=%b Actual=%b",
                    test_name,
                    expected,
                    route
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: %0s Route=%b",
                    test_name,
                    route
                );

            end

        end

    endtask

    initial begin

        errors = 0;

        // Current router position = (1,1)
        current_x = 4'd1;
        current_y = 4'd1;

        dest_x = 0;
        dest_y = 0;

        #5;

        // TEST 1: East
        check_route(
            4'd3, 4'd1,
            EAST,
            "EAST ROUTING"
        );

        // TEST 2: West
        check_route(
            4'd0, 4'd1,
            WEST,
            "WEST ROUTING"
        );

        // TEST 3: North
        check_route(
            4'd1, 4'd3,
            NORTH,
            "NORTH ROUTING"
        );

        // TEST 4: South
        check_route(
            4'd1, 4'd0,
            SOUTH,
            "SOUTH ROUTING"
        );

        // TEST 5: Local
        check_route(
            4'd1, 4'd1,
            LOCAL,
            "LOCAL ROUTING"
        );

        // TEST 6: X priority
        // Both X and Y differ.
        // East must be selected first.
        check_route(
            4'd3, 4'd3,
            EAST,
            "XY PRIORITY EAST"
        );

        // TEST 7: X priority in the opposite direction
        check_route(
            4'd0, 4'd3,
            WEST,
            "XY PRIORITY WEST"
        );

        // TEST 8: Maximum X coordinate
        check_route(
            4'd15, 4'd1,
            EAST,
            "MAXIMUM X EAST"
        );

        // TEST 9: Maximum Y coordinate
        check_route(
            4'd1, 4'd15,
            NORTH,
            "MAXIMUM Y NORTH"
        );

        // TEST 10: Origin destination
        current_x = 4'd0;
        current_y = 4'd0;

        check_route(
            4'd0, 4'd0,
            LOCAL,
            "ORIGIN LOCAL"
        );

        // Final result
        $display("--------------------------------");

        if (errors == 0)

            $display(
                "ALL ROUTING UNIT TESTS PASSED"
            );

        else

            $display(
                "ROUTING UNIT TEST FAILED: %0d errors",
                errors
            );

        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule
