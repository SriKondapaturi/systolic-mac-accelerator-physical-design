// Processing Element (PE) with Pipelined Multiply-Accumulate (MAC)
// Stage 1: register product = a_in * b_in
// Stage 2: acc <= acc + product_from_previous_cycle
//
// This breaks the long multiplier+adder critical path into two
// shorter stages at the cost of 1 extra cycle of latency per PE.

`timescale 1ns/1ps
module pe_mac #(parameter W = 8, parameter ACCW = 32)
(
    input  clk,
    input  rst,
    input  en,
    input  clr,
    input  signed [W-1:0]    a_in,
    input  signed [W-1:0]    b_in,
    output reg signed [W-1:0] a_out,
    output reg signed [W-1:0] b_out,
    output reg signed [ACCW-1:0] acc
);

    // New pipeline register for the product
    reg signed [ACCW-1:0] prod_reg;

    always @(posedge clk) begin
        if (rst) begin
            a_out    <= 0;
            b_out    <= 0;
            acc      <= 0;
            prod_reg <= 0;
        end else begin
            // Forward inputs along the systolic paths
            a_out <= a_in;
            b_out <= b_in;

            if (clr) begin
                // Clear accumulator and product when "clr" is asserted
                acc      <= 0;
                prod_reg <= 0;
            end else if (en) begin
                // Stage 2: accumulate previous cycle's product
                acc <= acc + prod_reg;

                // Stage 1: compute this cycle's product for next cycle
                prod_reg <= a_in * b_in;
            end
            // If en == 0 and clr == 0, hold values (no update)
        end
    end

endmodule

