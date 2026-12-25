# ảnh vải quần áo phơi (lặp liền mạch): kẻ sọc, ca rô, hoa đồ bộ, bò, kaki, khăn bông. python3 tools/tao_vai.py <dự án>
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
R = (sys.argv[1] if len(sys.argv) > 1 else ".") + "/textures/rieng/"; N = 1024; rg = np.random.default_rng(5); Y, X = np.mgrid[0:N, 0:N]
def det(a, manh=.05, c=4):
    """vân dệt trơn: sợi ngang dọc c pixel, đậm nhạt từng sợi"""
    d = np.where(((X // c) + (Y // c)) % 2, 1 + manh, 1 - manh); s = np.repeat(rg.normal(0, manh * .6, N // c), c); t = np.repeat(rg.normal(0, manh * .6, N // c), c); return a * (d + s[None, :] * .7 + t[:, None] * .7)[..., None]
def luu(a, ten): Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(R + ten, quality=92)
def mau(c): return np.ones((N, N, 3)) * np.array(c, float)
def soc(nen, vach):
    a = mau(nen)
    for n, off, w, c, al in vach: P = N // n; m = ((X + off) % P) < w; a[m] = a[m] * (1 - al) + np.array(c) * al
    return a
luu(det(soc((226, 230, 236), [(16, 0, 14, (70, 104, 160), .85), (16, 32, 4, (120, 146, 188), .7)])), "vai_ke.jpg")
def caro(nen, vs):
    a = mau(nen)
    for n, off, w, c, al in vs:
        P = N // n
        for T in (X, Y): m = ((T + off) % P) < w; a[m] = a[m] * (1 - al) + np.array(c) * al
    return a
luu(det(caro((166, 40, 38), [(4, 0, 110, (30, 30, 42), .55), (4, 150, 10, (226, 206, 160), .6), (4, 182, 10, (24, 24, 34), .6)])), "vai_caro.jpg")
luu(det(caro((214, 218, 214), [(8, 0, 52, (54, 96, 112), .5), (8, 88, 6, (34, 58, 78), .5)])), "vai_caro2.jpg")
def hoa(nen, canh, la, ten, n=70):
    S = 2; im = Image.new("RGB", (N * S, N * S), nen); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y = rg.uniform(0, N * S, 2); r = rg.uniform(26, 50) * S; c = canh[rg.integers(len(canh))]; g0 = rg.uniform(0, 6.28)
        for dx in (-N * S, 0, N * S):
            for dy in (-N * S, 0, N * S):
                if not (-120 * S < x + dx < N * S + 120 * S and -120 * S < y + dy < N * S + 120 * S): continue
                for k in range(3): g = g0 + 2.1 * k + .5; a, b = x + dx + np.cos(g) * r * 1.15, y + dy + np.sin(g) * r * 1.15; e = [(a + np.cos(g) * r * .62 * np.cos(t) - np.sin(g) * r * .22 * np.sin(t), b + np.sin(g) * r * .62 * np.cos(t) + np.cos(g) * r * .22 * np.sin(t)) for t in np.linspace(0, 6.28, 18)]; d.polygon(e, fill=la)
                for k in range(5):
                    g = g0 + 1.2566 * k; a, b = x + dx + np.cos(g) * r * .5, y + dy + np.sin(g) * r * .5; e = [(a + np.cos(g) * r * .46 * np.cos(t) - np.sin(g) * r * .36 * np.sin(t), b + np.sin(g) * r * .46 * np.cos(t) + np.cos(g) * r * .36 * np.sin(t)) for t in np.linspace(0, 6.28, 20)]; d.polygon(e, fill=c, outline=tuple(int(v * .82) for v in c))
                d.ellipse([x + dx - r * .2, y + dy - r * .2, x + dx + r * .2, y + dy + r * .2], fill=(238, 206, 96))
    luu(det(np.asarray(im.resize((N, N), Image.LANCZOS)).astype(float), .035), ten)
hoa((92, 58, 120), [(232, 178, 210), (244, 226, 238), (206, 120, 172)], (70, 128, 96), "vai_hoa.jpg"); hoa((232, 214, 206), [(204, 70, 84), (226, 138, 128)], (88, 130, 98), "vai_hoa2.jpg", 54)
# bò: chéo go, sợi dọc chàm loang trắng
ch = ((X + Y) % 8 < 5); s = np.repeat(rg.normal(0, 1, N // 3 + 1), 3)[:N]; a = np.where(ch[..., None], np.array((44, 62, 98.)), np.array((112, 128, 156.))); a = a * (1 + .10 * s[None, :, None]) + rg.normal(0, 5, (N, N, 1)); luu(a, "vai_jean.jpg")
def tron(c, ten, m=.05): luu(det(mau(c), m), ten)
tron((150, 132, 100), "vai_kaki.jpg"); tron((38, 40, 46), "vai_den.jpg", .09); tron((232, 232, 228), "vai_trang.jpg", .04)
# khăn bông: vòng sợi nổi hạt
def khan(c, ten, vach=None):
    h = rg.normal(0, 1, (N // 5 + 1, N // 5 + 1)); h = np.kron(h, np.ones((5, 5)))[:N, :N]; g = .5 + .5 * np.sin(X * 2 * np.pi / 8) * np.sin(Y * 2 * np.pi / 8); a = mau(c)
    if vach is not None: m = (Y % (N // 4)) < N // 12; a[m] = vach
    luu(a * (.80 + .28 * g + .05 * h)[..., None], ten)
khan((196, 126, 134), "vai_khan.jpg"); khan((112, 158, 176), "vai_khan2.jpg", (206, 218, 220)); khan((206, 186, 128), "vai_khan3.jpg")
print("xong ảnh vải")
