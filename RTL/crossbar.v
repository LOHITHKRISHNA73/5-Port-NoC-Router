
module crossbar (

    input wire [79:0] data_in,
    input wire [24:0] grant_matrix,

    output reg [79:0] data_out,
    output reg [4:0] output_valid

);

    integer i, j;

    always @(*) begin

        data_out = 80'b0;
        output_valid = 5'b00000;

        // Process each output port
        for (j = 0; j < 5; j = j + 1) begin

            // Search for a granted input
            for (i = 0; i < 5; i = i + 1) begin

                if (grant_matrix[j*5+i] &&
                    !output_valid[j]) begin

                    data_out[j*16 +: 16] =
                        data_in[i*16 +: 16];

                    output_valid[j] = 1'b1;

                end

            end

        end

    end

endmodule
