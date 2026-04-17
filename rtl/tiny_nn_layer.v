// ============================================================
// Tiny Neural Network Layer Accelerator
// Performs: C = ReLU( A*B + Bias )
// - A*B via systolic array
// - Bias added per row (one bias per row of outputs)
// - ReLU activation applied per output element
// ============================================================
`timescale 1ns/1ps
module tiny_nn_layer #(
    parameter W    = 8,
    parameter ACCW = 32
)(
    input                      clk,
    input                      rst,
    input                      en,
    input                      clr,
    input      [8*W-1:0]       a_col_bus,
    input      [8*W-1:0]       b_row_bus,
    input      [8*ACCW-1:0]    bias_bus,     // one bias per row (8 total)
    output     [8*8*ACCW-1:0]  C_out_relu
);

    wire [8*8*ACCW-1:0] C_raw;

    // systolic array
    systolic_array_8 #(.W(W), .ACCW(ACCW)) U_ARRAY (
        .clk(clk), .rst(rst), .en(en), .clr(clr),
        .a_in_bus(a_col_bus), .b_in_bus(b_row_bus),
        .c_out_bus(C_raw)
    );

    // add bias per row + ReLU, REGISTERED
    genvar i,j;
    generate
        for (i=0; i<8; i=i+1) begin : ROW
            for (j=0; j<8; j=j+1) begin : COL
                reg signed [ACCW-1:0] c_val_reg;
                wire signed [ACCW-1:0] c_val_comb;

                // add bias of row i to element (i,j)
                assign c_val_comb = $signed(C_raw[(i*8+j)*ACCW +: ACCW]) +
                                    $signed(bias_bus[i*ACCW +: ACCW]);

                // register + apply ReLU
                always @(posedge clk or posedge rst) begin
                    if (rst)
                        c_val_reg <= 0;
                    else if (c_val_comb < 0)
                        c_val_reg <= 0;
                    else
                        c_val_reg <= c_val_comb;
                end

                // output assignment
                assign C_out_relu[(i*8+j)*ACCW +: ACCW] = c_val_reg;
            end
        end
    endgenerate
endmodule

