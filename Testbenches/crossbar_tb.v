
`timescale 1ns/1ps

module crossbar_tb;

    reg [79:0] data_in;
    reg [24:0] grant_matrix;

    wire [79:0] data_out;
    wire [4:0] output_valid;

    reg [79:0] expected_data;
    reg [4:0] expected_valid;

    integer errors;

    // Instantiate crossbar
    crossbar uut (

        .data_in(data_in),
        .grant_matrix(grant_matrix),

        .data_out(data_out),
        .output_valid(output_valid)

    );

    // Check expected results
    task check_result;

        input integer test_number;

        begin

            #1;

            if ((data_out !== expected_data) ||
                (output_valid !== expected_valid)) begin

                $display(
                    "FAIL: TEST %0d Data=%h Valid=%b",
                    test_number,
                    data_out,
                    output_valid
                );

                $display(
                    "Expected Data=%h Valid=%b",
                    expected_data,
                    expected_valid
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: TEST %0d Data=%h Valid=%b",
                    test_number,
                    data_out,
                    output_valid
                );

            end

        end

    endtask

    initial begin

        errors = 0;

        // Input packet values
        data_in[15:0]  = 16'd100;  // North
        data_in[31:16] = 16'd200;  // South
        data_in[47:32] = 16'd300;  // East
        data_in[63:48] = 16'd400;  // West
        data_in[79:64] = 16'd500;  // Local

        grant_matrix = 0;
        expected_data = 0;
        expected_valid = 0;

        #10;

        // TEST 1: North input -> East output
        grant_matrix = 0;
        grant_matrix[2*5+0] = 1'b1;

        expected_data = 0;
        expected_data[47:32] = 16'd100;
        expected_valid = 5'b00100;

        check_result(1);

        // TEST 2: South input -> North output
        grant_matrix = 0;
        grant_matrix[0*5+1] = 1'b1;

        expected_data = 0;
        expected_data[15:0] = 16'd200;
        expected_valid = 5'b00001;

        check_result(2);

        // TEST 3: Three simultaneous transfers
        grant_matrix = 0;

        grant_matrix[0*5+1] = 1'b1;
        grant_matrix[1*5+2] = 1'b1;
        grant_matrix[2*5+3] = 1'b1;

        expected_data = 0;
        expected_data[15:0]  = 16'd200;
        expected_data[31:16] = 16'd300;
        expected_data[47:32] = 16'd400;

        expected_valid = 5'b00111;

        check_result(3);

        // TEST 4: All five simultaneous transfers
        grant_matrix = 0;

        grant_matrix[0*5+0] = 1'b1;
        grant_matrix[1*5+1] = 1'b1;
        grant_matrix[2*5+2] = 1'b1;
        grant_matrix[3*5+3] = 1'b1;
        grant_matrix[4*5+4] = 1'b1;

        expected_data = data_in;
        expected_valid = 5'b11111;

        check_result(4);

        // TEST 5: No grants
        grant_matrix = 0;

        expected_data = 0;
        expected_valid = 0;

        check_result(5);

        // TEST 6: Multiple inputs granted to same output
        // Input 0 has priority over input 1
        grant_matrix = 0;

        grant_matrix[0*5+0] = 1'b1;
        grant_matrix[0*5+1] = 1'b1;

        expected_data = 0;
        expected_data[15:0] = 16'd100;
        expected_valid = 5'b00001;

        check_result(6);

        // Final result
        $display("--------------------------------");

        if (errors == 0)

            $display("ALL CROSSBAR TESTS PASSED");

        else

            $display(
                "CROSSBAR TEST FAILED: %0d errors",
                errors
            );

        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule
