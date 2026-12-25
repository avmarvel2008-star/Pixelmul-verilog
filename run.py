import subprocess
import numpy as np
from PIL import Image
from skimage.metrics import structural_similarity

def load(name, hexfile):
    img = np.array(Image.open(name).convert("L").resize((128, 128)))
    np.savetxt(hexfile, img.flatten(), fmt="%02x")
    return img.astype(np.uint16)

def sim(dut, tb):
    subprocess.run(["iverilog", f"-DDUT={dut}", "-o", "sim", "design.v", tb], check=True)
    subprocess.run(["vvp", "sim"], check=True)

a = load("img1.jpg", "a.hex")
b = load("img2.jpg", "b.hex")
exact = ((a * b) >> 8).astype(np.uint8)
Image.fromarray(exact).save("exact.png")

for dut in ["approx_mul8", "hybrid_mul8"]:
    print("\n=====", dut, "=====")
    sim(dut, "tb_error.v")
    sim(dut, "tb_image.v")
    with open("out.hex") as f:
        out = np.array([int(x, 16) for x in f.read().split()], np.uint8).reshape(128, 128)
    mse = np.mean((exact.astype(float) - out) ** 2)
    print("PSNR:", 10 * np.log10(255**2 / mse) if mse else "infinite", "dB")
    print("SSIM:", structural_similarity(exact, out, data_range=255))
    Image.fromarray(out).save(dut + ".png")
