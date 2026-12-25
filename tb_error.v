`ifndef DUT
`define DUT hybrid_mul8
`endif
module tb_error;
    reg  [7:0] a, b;
    wire [15:0] p;
    integer i, exact, ed, errors, total, worst;

    `DUT dut (.a(a), .b(b), .p(p));

    initial begin
        errors = 0; total = 0; worst = 0;
        for (i = 0; i < 65536; i = i + 1) begin
            {a, b} = i;
            #10;
            exact = a * b;
            ed = exact - p;
            if (ed < 0) ed = -ed;
            if (ed != 0) errors = errors + 1;
            total = total + ed;
            if (ed > worst) worst = ed;
        end
        $display("Error rate: %0.2f %%", errors * 100.0 / 65536);
        $display("Mean error distance: %0.3f", total / 65536.0);
        $display("Worst-case error: %0d", worst);
        $finish;
    end
endmodule
