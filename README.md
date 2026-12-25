# PixelMul: Approximate Multiplier in Verilog HDL

Exact, approximate and hybrid 8x8 multipliers for error-tolerant image processing.
The hybrid approximates only the lowest 4x4 block. The 2x2 approximate block (3 x 3 = 7)
is from Kulkarni, Gupta and Ercegovac (2011).

![Results](pixelmul_results.png)

## Results
| Design | LUTs | Delay (ns) | Est. dynamic power (W) | Error rate | Worst error | PSNR (dB) |
|---|---|---|---|---|---|---|
| Exact | 76 | 7.564 | 0.392 | 0% | 0 | reference |
| Approximate | 77 | 6.951 | 0.472 | 46.73% | 14450 | 27.91 |
| Hybrid | 76 | 7.059 | 0.402 | 19.14% | 50 | 65.48 |

Vivado 2026.2, Artix-7 xc7a12ticsg325-1L, out-of-context implementation.
PSNR: vignette effect on one 640 x 1195 photo, in simulation.

**Limitations:** one implementation run per design, vectorless power estimates,
no testing on hardware.

## Files
- `design.v`: multipliers
- `tb_error.v`: exhaustive error test (all 65,536 input pairs)
- `tb_bmp.v`: vignette test on a 24-bit BMP (edit the file paths inside)
- `tb_image.v`, `run.py`: two-image blending test (needs `img1.jpg`, `img2.jpg`)
- `timing.xdc`: delay constraint

## Run
    iverilog -o sim design.v tb_error.v
    vvp sim
