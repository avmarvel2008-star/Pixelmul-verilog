`timescale 1ns/1ps
// Reads a 24-bit BMP, applies a vignette with all three multipliers
module tb_bmp;
    reg [7:0] img [0:8000000];
    reg [7:0] a, b;
    wire [15:0] pe, pa, ph;
    integer fin, fe, fa, fh, size, offset, w, h, row, x, y, c, i, n;
    real dx, dy, g, sa, sh;

    exact_mul8  u0 (.a(a), .b(b), .p(pe));
    approx_mul8 u1 (.a(a), .b(b), .p(pa));
    hybrid_mul8 u2 (.a(a), .b(b), .p(ph));

    initial begin
        fin = $fopen("C:/Verilog_Projects/images/input.bmp", "rb");
        if (fin == 0) begin $display("ERROR: input.bmp not found"); $finish; end
        size = $fread(img, fin);
        $fclose(fin);
        offset = {img[13], img[12], img[11], img[10]};
        w = {img[21], img[20], img[19], img[18]};
        h = {img[25], img[24], img[23], img[22]};
        if (h < 0) h = -h;
        if (img[28] != 24) begin $display("ERROR: save as 24-bit BMP"); $finish; end
        row = ((w * 3 + 3) / 4) * 4;

        fe = $fopen("C:/Verilog_Projects/images/exact.bmp", "wb");
        fa = $fopen("C:/Verilog_Projects/images/approx.bmp", "wb");
        fh = $fopen("C:/Verilog_Projects/images/hybrid.bmp", "wb");
        for (i = 0; i < offset; i = i + 1) begin
            $fwrite(fe, "%c", img[i]);
            $fwrite(fa, "%c", img[i]);
            $fwrite(fh, "%c", img[i]);
        end

        sa = 0; sh = 0; n = 0;
        for (y = 0; y < h; y = y + 1)
            for (x = 0; x < row; x = x + 1) begin
                dx = 2.0 * (x / 3) / w - 1.0;
                dy = 2.0 * y / h - 1.0;
                g = 255.0 * (1.0 - 0.35 * (dx*dx + dy*dy));
                if (g < 0) g = 0;
                a = img[offset + y*row + x];
                b = $rtoi(g);
                #10;
                $fwrite(fe, "%c", pe[15:8]);
                $fwrite(fa, "%c", pa[15:8]);
                $fwrite(fh, "%c", ph[15:8]);
                if (x < w * 3) begin
                    c = pe[15:8]; c = c - pa[15:8]; sa = sa + c*c;
                    c = pe[15:8]; c = c - ph[15:8]; sh = sh + c*c;
                    n = n + 1;
                end
            end
        $fclose(fe); $fclose(fa); $fclose(fh);
        $display("Image: %0d x %0d", w, h);
        if (sa > 0) $display("Approximate PSNR: %0.2f dB", 10.0 * $log10(65025.0 * n / sa));
        else        $display("Approximate: identical to exact");
        if (sh > 0) $display("Hybrid PSNR: %0.2f dB", 10.0 * $log10(65025.0 * n / sh));
        else        $display("Hybrid: identical to exact");
        $finish;
    end
endmodule
