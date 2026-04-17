`timescale 1ns/1ps

module tb_tiny_nn_layer;
    localparam N   = 8;
    localparam W   = 8;
    localparam ACCW= 32;

    // DUT I/O
    reg  clk=0, rst=1, en=0, clr=0;
    reg  [N*W-1:0]    a_col_bus;
    reg  [N*W-1:0]    b_row_bus;
    reg  [N*ACCW-1:0] bias_bus;
    wire [N*N*ACCW-1:0] C_out_relu;

    // DUT
    tiny_nn_layer #(.W(W),.ACCW(ACCW)) DUT (
        .clk(clk), .rst(rst), .en(en), .clr(clr),
        .a_col_bus(a_col_bus), .b_row_bus(b_row_bus),
        .bias_bus(bias_bus),
        .C_out_relu(C_out_relu)
    );

    // clock
    always #5 clk = ~clk;

    // helpers
    integer i,j,t;
    function integer CIDX; input integer ri,cj;
        begin CIDX=(ri*N+cj)*ACCW; end
    endfunction

    // matrices (signed 8-bit) and bias (32-bit per row)
    reg signed [W-1:0] A [0:N*N-1];
    reg signed [W-1:0] B [0:N*N-1];
    reg signed [ACCW-1:0] BIAS [0:N-1];

    // golden
    integer GOLD  [0:N*N-1];

    // pack one ?stream beat?: column t of A and row t of B
    task drive_col_row; input integer tsel; integer r;
        begin
            for (r=0; r<N; r=r+1) a_col_bus[r*W +: W] = A[r*N + tsel];
            for (r=0; r<N; r=r+1) b_row_bus[r*W +: W] = B[tsel*N + r];
        end
    endtask

    // compute golden C = ReLU(A*B + bias)
    task compute_golden;
        integer r,c,k; integer sum;
        begin
            for (r=0;r<N;r=r+1) begin
                for (c=0;c<N;c=c+1) begin
                    sum = 0;
                    for (k=0;k<N;k=k+1)
                        sum = sum + $signed(A[r*N+k]) * $signed(B[k*N+c]);
                    sum = sum + $signed(BIAS[r]);          // add row bias
                    if (sum < 0) sum = 0;                   // ReLU
                    GOLD[r*N+c] = sum;
                end
            end
        end
    endtask

    // check DUT vs GOLD
    task check_and_print; integer r,c; integer dutv;
        begin
            $display("\n--- NN Layer Output (DUT) ---");
            for (r=0;r<N;r=r+1) begin
                for (c=0;c<N;c=c+1) begin
                    dutv = $signed(C_out_relu[CIDX(r,c) +: ACCW]);
                    $write("%4d ", dutv);
                end
                $display("");
            end
            $display("\n--- Golden ---");
            for (r=0;r<N;r=r+1) begin
                for (c=0;c<N;c=c+1) $write("%4d ", GOLD[r*N+c]);
                $display("");
            end

            for (r=0;r<N;r=r+1) for (c=0;c<N;c=c+1) begin
                dutv = $signed(C_out_relu[CIDX(r,c) +: ACCW]);
                if (dutv !== GOLD[r*N+c]) begin
                    $display("Mismatch (%0d,%0d): got %0d exp %0d",
                             r,c,dutv,GOLD[r*N+c]);
                    $fatal(1, "FAIL");
                end
            end
            $display("PASS");
        end
    endtask

    // one full run: stream 8 beats + flush 8 beats + 1 extra wait
    task run_once;
        begin
            // reset/clear
            rst=1; en=0; clr=0; a_col_bus='0; b_row_bus='0; bias_bus='0;
            repeat(2) @(posedge clk);
            rst=0; clr=1; @(posedge clk); clr=0;

            // >>> set bias BEFORE streaming <<<
            for (i=0;i<N;i=i+1) bias_bus[i*ACCW +: ACCW] = BIAS[i];

            // stream 8 beats
            en=1;
            for (t=0; t<N; t=t+1) begin
                drive_col_row(t);
                @(posedge clk);
            end

            // flush 8 beats
            a_col_bus='0; b_row_bus='0;
            for (t=0; t<N; t=t+1) @(posedge clk);
            en=0;

            // >>> wait one extra cycle for bottom-right PE to settle <<<
            @(posedge clk);

            // compare & print
            compute_golden();
            check_and_print();
        end
    endtask

    // ============== TEST SEQUENCE ==============
    initial begin
        // -------- Test 1: A = Identity, B = Ones, Bias = +1 (expect all 2s) --------
        for (i=0;i<N;i=i+1) for (j=0;j<N;j=j+1) A[i*N+j] = (i==j)?1:0;
        for (i=0;i<N;i=i+1) for (j=0;j<N;j=j+1) B[i*N+j] = 1;
        for (i=0;i<N;i=i+1) BIAS[i] = 1;
        run_once();

        // -------- Test 2: A = Ones, B = Identity, Bias = -1 (expect all 0s via ReLU) --------
        for (i=0;i<N;i=i+1) for (j=0;j<N;j=j+1) A[i*N+j] = 1;
        for (i=0;i<N;i=i+1) for (j=0;j<N;j=j+1) B[i*N+j] = (i==j)?1:0;
        for (i=0;i<N;i=i+1) BIAS[i] = -1;
        run_once();

        $display("\nAll tests passed ");
        $finish;
    end
endmodule

