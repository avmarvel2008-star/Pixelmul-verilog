// PixelMul: exact, approximate and hybrid 8x8 multipliers
module approx_mul2 (input [1:0] a, b, output [3:0] p);
    assign p[0] = a[0] & b[0];
    assign p[1] = (a[1] & b[0]) | (a[0] & b[1]);
    assign p[2] = a[1] & b[1];
    assign p[3] = 1'b0;
endmodule

module exact_mul2 (input [1:0] a, b, output [3:0] p);
    wire x = a[1] & b[0], y = a[0] & b[1], c = x & y;
    assign p[0] = a[0] & b[0];
    assign p[1] = x ^ y;
    assign p[2] = (a[1] & b[1]) ^ c;
    assign p[3] = (a[1] & b[1]) & c;
endmodule

module approx_mul4 (input [3:0] a, b, output [7:0] p);
    wire [3:0] ll, lh, hl, hh;
    approx_mul2 m0 (a[1:0], b[1:0], ll);
    approx_mul2 m1 (a[1:0], b[3:2], lh);
    approx_mul2 m2 (a[3:2], b[1:0], hl);
    approx_mul2 m3 (a[3:2], b[3:2], hh);
    assign p = ll + ({4'b0, lh} << 2) + ({4'b0, hl} << 2) + ({4'b0, hh} << 4);
endmodule

module exact_mul4 (input [3:0] a, b, output [7:0] p);
    wire [3:0] ll, lh, hl, hh;
    exact_mul2 m0 (a[1:0], b[1:0], ll);
    exact_mul2 m1 (a[1:0], b[3:2], lh);
    exact_mul2 m2 (a[3:2], b[1:0], hl);
    exact_mul2 m3 (a[3:2], b[3:2], hh);
    assign p = ll + ({4'b0, lh} << 2) + ({4'b0, hl} << 2) + ({4'b0, hh} << 4);
endmodule

module exact_mul8 (input [7:0] a, b, output [15:0] p);
    wire [7:0] ll, lh, hl, hh;
    exact_mul4 m0 (a[3:0], b[3:0], ll);
    exact_mul4 m1 (a[3:0], b[7:4], lh);
    exact_mul4 m2 (a[7:4], b[3:0], hl);
    exact_mul4 m3 (a[7:4], b[7:4], hh);
    assign p = ll + ({8'b0, lh} << 4) + ({8'b0, hl} << 4) + ({8'b0, hh} << 8);
endmodule

module approx_mul8 (input [7:0] a, b, output [15:0] p);
    wire [7:0] ll, lh, hl, hh;
    approx_mul4 m0 (a[3:0], b[3:0], ll);
    approx_mul4 m1 (a[3:0], b[7:4], lh);
    approx_mul4 m2 (a[7:4], b[3:0], hl);
    approx_mul4 m3 (a[7:4], b[7:4], hh);
    assign p = ll + ({8'b0, lh} << 4) + ({8'b0, hl} << 4) + ({8'b0, hh} << 8);
endmodule

// Hybrid: only the lowest 4x4 block is approximate
module hybrid_mul8 (input [7:0] a, b, output [15:0] p);
    wire [7:0] ll, lh, hl, hh;
    approx_mul4 m0 (a[3:0], b[3:0], ll);
    exact_mul4  m1 (a[3:0], b[7:4], lh);
    exact_mul4  m2 (a[7:4], b[3:0], hl);
    exact_mul4  m3 (a[7:4], b[7:4], hh);
    assign p = ll + ({8'b0, lh} << 4) + ({8'b0, hl} << 4) + ({8'b0, hh} << 8);
endmodule
