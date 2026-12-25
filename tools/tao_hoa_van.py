# sinh gạch bông, lá cây có alpha, chữ sơn tường / tờ dán / vết bẩn (PIL + numpy): python tao_hoa_van.py <dự án> <font đậm>
import sys, os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R, FT = sys.argv[1], sys.argv[2]; O = R + "/textures/rieng/"; os.makedirs(O, exist_ok=True); rg = random.Random(7); nr = np.random.default_rng(7)
def nhieu(n, o, seed=0):
    r = np.random.default_rng(seed); s = np.zeros((n, n))
    for k in o:
        a = np.asarray(Image.fromarray((np.pad(r.random((k, k)), ((0, 1), (0, 1)), "wrap") * 255).astype("uint8")).resize((n + n // k, n + n // k), Image.BICUBIC), float)[:n, :n] / 255; s += a * (o[0] / k) ** .7
    s -= s.min(); return s / s.max()
# --- gạch bông 20x20 (2x2 viên, 0,4 m)
N = 512; t = Image.new("RGB", (N, N), (196, 184, 158)); d = ImageDraw.Draw(t); C = [(118, 52, 40), (62, 82, 86), (214, 203, 178), (150, 118, 72)]; c = N // 2
for x, y in ((0, 0), (N, 0), (0, N), (N, N)):
    for r, m in ((210, C[1]), (184, C[2]), (166, C[0]), (110, C[2]), (92, C[1]), (52, C[3])): d.ellipse([x - r, y - r, x + r, y + r], fill=m)
for k in range(4):
    a = k * math.pi / 2; P = lambda r, g: (c + r * math.cos(a + g), c + r * math.sin(a + g)); d.polygon([P(20, -1), P(120, -.34), P(238, 0), P(120, .34), P(20, 1)], fill=C[0]); d.polygon([P(40, -.5), P(110, -.18), P(190, 0), P(110, .18), P(40, .5)], fill=C[2])
    a += math.pi / 4; d.polygon([P(20, -.8), P(80, -.35), P(132, 0), P(80, .35), P(20, .8)], fill=C[1])
d.ellipse([c - 34, c - 34, c + 34, c + 34], fill=C[3]); d.ellipse([c - 16, c - 16, c + 16, c + 16], fill=C[0])
B = Image.new("RGB", (2 * N, 2 * N))
for i in range(2):
    for j in range(2): B.paste(t.rotate(90 * rg.randrange(4)).point(lambda v, k=rg.uniform(.93, 1.05): min(255, int(v * k))), (i * N, j * N))
A = np.asarray(B, float); n1 = nhieu(1024, [4, 8, 16, 64, 256], 1)[..., None]; n2 = nhieu(1024, [32, 128, 512], 2)[..., None]; A = A * (.78 + .3 * n1); A = A * (1 - .35 * np.clip((n2 - .62) * 5, 0, 1)) + 150 * .35 * np.clip((n2 - .62) * 5, 0, 1)
g = np.ones((1024, 1024)); yy, xx = np.mgrid[0:1024, 0:1024]; m = np.minimum(np.minimum(xx % N, N - xx % N), np.minimum(yy % N, N - yy % N)); g = np.clip(m / 4., 0, 1); A = A * g[..., None] + np.array([70, 64, 54]) * (1 - g[..., None])
Image.fromarray(A.clip(0, 255).astype("uint8")).save(O + "gach_bong_mau.jpg", quality=93)
h = g * 3 + n2[..., 0] * .8; gx = np.roll(h, 1, 1) - np.roll(h, -1, 1); gy = np.roll(h, 1, 0) - np.roll(h, -1, 0); z = np.ones_like(h) * 2; l = np.sqrt(gx ** 2 + gy ** 2 + z ** 2); Image.fromarray(np.stack([(gx / l * .5 + .5) * 255, (-gy / l * .5 + .5) * 255, (z / l * .5 + .5) * 255], -1).astype("uint8")).save(O + "gach_bong_nor.jpg", quality=95)
Image.fromarray(np.stack([255 * (.7 + .3 * g), 255 * (.38 + .3 * n1[..., 0] + .3 * (1 - g)).clip(0, 1), 0 * g], -1).astype("uint8")).save(O + "gach_bong_arm.jpg", quality=93)
# --- lá có alpha
q = R + "/models/ph/jacaranda_tree/textures/"
if os.path.exists(q):
    a = Image.open(q + "jacaranda_tree_leaves_diff_1k.jpg").convert("RGB"); v = np.asarray(a, float).max(-1); al = np.clip((v - 26) / 30, 0, 1); k = np.asarray(a, float); f = np.asarray(a.filter(ImageFilter.GaussianBlur(5)), float); fa = np.asarray(Image.fromarray((al * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(5)), float)[..., None] / 255; dn = np.where(fa > .02, f / np.maximum(fa, .02), 70); k = np.where(al[..., None] > .5, k, dn.clip(0, 190)); Image.fromarray(np.dstack([k.clip(0, 255), al * 255]).astype("uint8"), "RGBA").save(O + "la.png")
# --- chữ phun sơn trên tường
def son(ten, dong, mau, w=1024, cao=120, k=1):
    f = ImageFont.truetype(FT, cao); H = int(len(dong) * cao * 1.18 + 40); m = Image.new("L", (w, H), 0); d = ImageDraw.Draw(m)
    for i, s in enumerate(dong):
        l = d.textlength(s, font=f); e = Image.new("L", (int(l) + 20, int(cao * 1.35)), 0); ImageDraw.Draw(e).text((6, 0), s, font=f, fill=255); r = min(1, (w - 40) / e.width); e = e.resize((int(e.width * r), int(e.height * r))); m.paste(e, (20 + rg.randint(0, 14), 8 + int(i * cao * 1.15)), e)
    m = m.filter(ImageFilter.GaussianBlur(2.2)); a = np.asarray(m, float) / 255; n = nhieu(1024, [16, 64, 256, 512], hash(ten) % 999)[:H, :w]; a = np.clip((a - .32) * 3, 0, 1) * np.clip((n - .22) * 4, .12, 1) * .92; Image.fromarray(np.dstack([np.full((H, w), c) for c in mau] + [a * 255]).astype("uint8"), "RGBA").save(O + ten + ".png")
son("chu_khoan", ["KHOAN CẮT BÊ TÔNG", "09xx.xxx.660"], (150, 26, 22)); son("chu_vaxe", ["VÁ XE", "BƠM MÁY"], (28, 44, 110), 640, 150); son("chu_phot", ["HÚT BỂ PHỐT", "THÔNG TẮC CỐNG", "09xx.xxx.606"], (26, 60, 120)); son("chu_cam", ["CẤM ĐỔ RÁC"], (160, 30, 24), 1024, 130); son("chu_congtruong", ["CÔNG TRƯỜNG", "CẤM VÀO"], (225, 215, 190), 1024, 140)
# --- tờ rơi dán chồng
for i, (nen, dong) in enumerate((((236, 232, 220), ["CHO THUÊ PHÒNG", "khép kín - giờ tự do", "LH: 09xx xxx 616"]), ((240, 214, 90), ["GIA SƯ", "Toán - Lý - Hoá", "09xx xxx 061"]), ((225, 235, 240), ["SỬA ĐIỀU HOÀ", "TỦ LẠNH - MÁY GIẶT", "có mặt sau 15 phút"]))):
    W, H = 420, 300; m = Image.new("RGBA", (W, H), nen + (255,)); d = ImageDraw.Draw(m)
    for j, s in enumerate(dong):
        z = 46 if j == 0 else 28; f = ImageFont.truetype(FT, z)
        while d.textlength(s, font=f) > W - 30: z -= 2; f = ImageFont.truetype(FT, z)
        d.text((W / 2, 60 + j * 78), s, font=f, fill=(170, 20, 20) if j == 0 else (30, 30, 40), anchor="mm")
    n = nhieu(512, [4, 16, 64, 256], 40 + i)[:H, :W]; a = np.asarray(m, float); a[..., :3] *= (.7 + .35 * n[..., None]); ed = np.minimum(np.minimum(np.mgrid[0:H, 0:W][1], W - 1 - np.mgrid[0:H, 0:W][1]), np.minimum(np.mgrid[0:H, 0:W][0], H - 1 - np.mgrid[0:H, 0:W][0])); a[..., 3] = 255 * ((ed > 14 * n) & ~((n > .8) & (ed < 60))); Image.fromarray(a.clip(0, 255).astype("uint8"), "RGBA").save(O + "to_%d.png" % i)
# --- vết: dầu, nứt, ố chảy, lá rụng, vá nhựa
yy, xx = np.mgrid[-1:1:512j, -1:1:512j]; rr = np.sqrt(xx ** 2 + yy ** 2)
n = nhieu(512, [4, 8, 16, 64], 11); a = np.clip((.62 + n * .5 - rr * 1.25) * 3, 0, 1) * (.45 + .4 * n); Image.fromarray(np.dstack([xx * 0 + 14, xx * 0 + 13, xx * 0 + 12, a * 200]).astype("uint8"), "RGBA").save(O + "vet_dau.png")
m = Image.new("L", (1024, 1024), 0); d = ImageDraw.Draw(m)
def nut(x, y, g, l, w):
    while l > 0 and 0 < x < 1024 and 0 < y < 1024:
        g += rg.uniform(-.45, .45); s = rg.uniform(8, 22); x2, y2 = x + s * math.cos(g), y + s * math.sin(g); d.line([x, y, x2, y2], fill=255, width=max(1, int(w * rg.uniform(.6, 1.3)))); x, y = x2, y2; l -= s
        if rg.random() < .07: nut(x, y, g + rg.choice((-1, 1)) * rg.uniform(.5, 1.2), l * .5, w * .7)
nut(120, 500, 0, 950, 4); nut(520, 520, 1.4, 420, 3); a = np.asarray(m.filter(ImageFilter.GaussianBlur(1)), float) / 255; Image.fromarray(np.dstack([a * 0 + 18, a * 0 + 16, a * 0 + 14, a * 235]).astype("uint8"), "RGBA").save(O + "vet_nut.png")
c = np.repeat(np.asarray(Image.fromarray((nr.random((1, 60)) * 255).astype("uint8")).resize((512, 1), Image.BICUBIC), float), 512, 0) / 255; y = np.linspace(0, 1, 512)[:, None]; n = nhieu(512, [4, 16, 64], 12); a = np.clip(c * 1.5 - .45, 0, 1) * np.clip(1.15 - y * (1 + .8 * n), 0, 1) * np.clip(y * 30, 0, 1) * np.clip((1 - abs(np.linspace(-1, 1, 512))) * 5, 0, 1); Image.fromarray(np.dstack([a * 0 + 38, a * 0 + 34, a * 0 + 26, a * 190]).astype("uint8"), "RGBA").save(O + "vet_chay.png")
m = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
for i in range(170):
    r = abs(rg.gauss(0, .42)); g = rg.uniform(0, 6.28); x, y = 512 + 480 * r * math.cos(g), 512 + 480 * r * math.sin(g); L = rg.uniform(16, 34); e = Image.new("RGBA", (80, 80), (0, 0, 0, 0)); k = rg.choice([(122, 84, 36), (150, 116, 48), (96, 66, 34), (112, 108, 44), (84, 92, 40)]); de = ImageDraw.Draw(e); de.polygon([(40 - L, 40), (40 - L * .3, 40 - L * .42), (40 + L * .5, 40 - L * .34), (40 + L, 40), (40 + L * .5, 40 + L * .34), (40 - L * .3, 40 + L * .42)], fill=k + (255,)); de.line([(40 - L, 40), (40 + L, 40)], fill=tuple(int(v * .7) for v in k) + (255,), width=2); e = e.rotate(rg.uniform(0, 360), Image.BICUBIC); m.alpha_composite(e, (int(min(940, max(0, x - 40))), int(min(940, max(0, y - 40)))))
m.save(O + "la_rung.png")
n = nhieu(512, [8, 32, 128, 256], 14); e = np.maximum(abs(xx), abs(yy)); a = np.clip((.9 + (n - .5) * .08 - e) * 40, 0, 1); k = 34 + 26 * n; k = np.where(e > .83, k * .55, k); Image.fromarray(np.dstack([k, k, k * 1.02, a * 245]).astype("uint8"), "RGBA").save(O + "va_nhua.png")
print("XONG")
Image.fromarray((np.stack([nhieu(1024, [4, 8, 16, 32, 128], 21), nhieu(1024, [4, 8, 16, 64], 22), nhieu(1024, [16, 32, 64, 256], 23), nhieu(1024, [3, 6, 12], 24)], -1) * 255).astype("uint8"), "RGBA").save(O + "nhieu.png")
