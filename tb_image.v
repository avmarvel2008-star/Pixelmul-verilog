`ifndef DUT
`define DUT hybrid_mul8
`endif
module tb_image;
    reg  [7:0] A [0:16383], B [0:16383];
    reg  [7:0] a, b;
    wire [15:0] p;
    integer i, f;

    `DUT dut (.a(a), .b(b), .p(p));

    initial begin
        $readmemh("a.hex", A);
        $readmemh("b.hex", B);
        f = $fopen("out.hex", "w");
        for (i = 0; i < 16384; i = i + 1) begin
            a = A[i]; b = B[i];
            #10;
            $fwrite(f, "%02h\n", p[15:8]);
        end
        $fclose(f);
        $finish;
    end
endmodule
