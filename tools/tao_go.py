# vân gỗ sạch, thớ dọc, lặp liền mạch: python3 tools/tao_go.py <dự án>
import sys, numpy as np
from PIL import Image, ImageFilter
R = (sys.argv[1] if len(sys.argv) > 1 else ".") + "/textures/rieng/"; N = 1024
def lop(rg, fx, fy):
    f = np.fft.fftfreq(N) * N; KX, KY = np.meshgrid(f, f); a = np.exp(-(KX / fx) ** 2 - (KY / fy) ** 2) * (rg.normal(size=(N, N)) + 1j * rg.normal(size=(N, N))); a = np.fft.ifft2(a).real; return a / a.std()
def go(c0, c1, ten, seed, van=1.):
    rg = np.random.default_rng(seed); X = np.arange(N) / N; g = lop(rg, 7, 1.6) * .55; v = np.sin(2 * np.pi * (X[None, :] * 14 + g * 1.5)); th = lop(rg, 260, 5); lo = lop(rg, 90, 3); t = np.clip(.5 + .20 * v * van + .10 * th + .10 * lo, 0, 1)[..., None]; a = np.array(c0) * (1 - t) + np.array(c1) * t; Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(R + ten, quality=93)
go((84, 34, 20), (138, 66, 38), "go_canh_gian.jpg", 1); go((150, 108, 66), (196, 152, 102), "go_soi.jpg", 2, .8); go((58, 38, 27), (98, 68, 48), "go_oc_cho.jpg", 3); go((112, 62, 32), (164, 100, 54), "go_dinh.jpg", 4)
print("xong gỗ")
