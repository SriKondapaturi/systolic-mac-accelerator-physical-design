`timescale 1ns/1ps
module systolic_array_8 #(
    parameter W    = 8,
    parameter ACCW = 32
)(
    input                     clk,
    input                     rst,
    input                     en,
    input                     clr,
    input      [8*W-1:0]      a_in_bus,
    input      [8*W-1:0]      b_in_bus,
    output     [8*8*ACCW-1:0] c_out_bus
);
    localparam N = 8;

    wire signed [W-1:0] a_in [0:N-1];
    wire signed [W-1:0] b_in [0:N-1];

    genvar gi;
    generate
        for (gi=0; gi<N; gi=gi+1) begin : UNPACK
            assign a_in[gi] = a_in_bus[gi*W +: W];
            assign b_in[gi] = b_in_bus[gi*W +: W];
        end
    endgenerate

    wire signed [W-1:0] a_bus [0:N][0:N-1];
    wire signed [W-1:0] b_bus [0:N-1][0:N];
    wire signed [ACCW-1:0] acc_mat [0:N-1][0:N-1];

    generate
        for (gi=0; gi<N; gi=gi+1) begin : INJ
            assign a_bus[0][gi] = a_in[gi];
            assign b_bus[gi][0] = b_in[gi];
        end
    endgenerate

    genvar i, j;
    generate
        for (i=0; i<N; i=i+1) begin : ROW
            for (j=0; j<N; j=j+1) begin : COL
                pe_mac #(.W(W), .ACCW(ACCW)) u_pe (
                    .clk(clk), .rst(rst), .en(en), .clr(clr),
                    .a_in(a_bus[j][i]), .b_in(b_bus[i][j]),
                    .a_out(a_bus[j+1][i]), .b_out(b_bus[i][j+1]),
                    .acc(acc_mat[i][j])
                );
            end
        end
    endgenerate

    generate
        for (i=0; i<N; i=i+1) begin : PACK_I
            for (j=0; j<N; j=j+1) begin : PACK_J
                assign c_out_bus[(i*N+j)*ACCW +: ACCW] = acc_mat[i][j];
            end
        end
    endgenerate
endmodule

