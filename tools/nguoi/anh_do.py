# -*- coding: utf-8 -*-
# Ảnh da tay chân và quần áo: python3 tools/nguoi/anh_do.py <Ten> <ten_file>
import sys, os, math, numpy as np, cv2
from PIL import Image
T, F = sys.argv[1:3]; M = "_tam/nguoi/ra/%s/MH_%s/Maps/" % (T, T); D = "textures/nguoi/%s/" % F; A = "_tam/ue/ao/tex/"
def doc(f, k): return Image.open(f).convert("RGB").resize((k, k), Image.LANCZOS)
def luu(im, t, q=93): im.save(D + t, quality=q, subsampling=0)
luu(doc(M + "Body_Basecolor.png", 2048), "than_mau.jpg"); luu(doc(M + "Body_Normal.png", 2048), "than_nor.jpg", 95); luu(doc(M + "Body_SRMF.png", 1024), "than_srm.jpg")
for a, b in (("T_F_Casual_Shirt", "ao"), ("T_F_Casual_Pant", "quan"), ("T_Casual_Slipper", "dep")): luu(doc(A + a + "_Normal.png", 2048), b + "_nor.jpg", 95); luu(doc(A + a + "_OcclusionRoughnessMetallic.png", 1024), b + "_orm.jpg")
luu(doc(A + "T_F_Casual_Shirt_Mask_RGB.png", 1024), "ao_vien.jpg")
# vải lanh in hoa nhỏ, nền mận chín đã giặt nhiều; ô 24 cm lặp kín
K = 2048; rd = np.random.default_rng(12); im = np.empty((K, K, 3), "f4"); im[:] = (92, 44, 58)
def ve(pts, mau, a=1.0):          # đa giác lặp qua mép
    global im
    p = np.array(pts); x0, y0 = p.min(0); x1, y1 = p.max(0)
    for dx in (-K, 0, K):
        for dy in (-K, 0, K):
            if x1 + dx < 0 or y1 + dy < 0 or x0 + dx > K or y0 + dy > K: continue
            X0, Y0, X1, Y1 = max(0, int(x0 + dx) - 2), max(0, int(y0 + dy) - 2), min(K, int(x1 + dx) + 3), min(K, int(y1 + dy) + 3)
            if X1 <= X0 or Y1 <= Y0: continue
            m = np.zeros((Y1 - Y0, X1 - X0), "u1"); cv2.fillPoly(m, [np.round((p + [dx - X0, dy - Y0]) * 16).astype("i4")], 255, cv2.LINE_AA, 4); w = (m / 255. * a)[..., None]; im[Y0:Y1, X0:X1] = im[Y0:Y1, X0:X1] * (1 - w) + np.array(mau, "f4") * w
def canh(c, g, dai, rong, xoe=1.55):
    t = np.linspace(0, 1, 14); w = rong * np.sin(np.pi * t ** xoe) ** .62; u = np.array([math.cos(g), math.sin(g)]); v = np.array([-u[1], u[0]]); return np.concatenate([c + np.outer(t * dai, u) + np.outer(w, v), (c + np.outer(t * dai, u) - np.outer(w, v))[::-1]])
def la(c, g, d, m): ve(canh(c, g, d, d * .20, .8), m); u = np.array([math.cos(g), math.sin(g)]); ve(canh(c, g, d * .9, d * .018, 1), np.array(m) * .72)
XANH = [(104, 118, 88), (84, 102, 80), (126, 132, 100)]; HOA = [((226, 206, 190), (196, 150, 142)), ((206, 142, 146), (160, 84, 98)), ((214, 178, 128), (170, 116, 74))]
diem = []
for r, n in ((150, 26), (92, 46), (46, 130)):
    k = 0
    for _ in range(9000):
        p = rd.uniform(0, K, 2)
        if all(np.hypot(*(np.minimum(abs(p - q), K - abs(p - q)))) > (r + s) * .86 for q, s in diem): diem.append((p, r)); k += 1
        if k >= n: break
for p, r in diem:
    g0 = rd.uniform(0, 6.28)
    if r < 60:          # chấm nụ, lá đơn
        if rd.random() < .5: la(p, g0, r * 1.1, XANH[rd.integers(3)])
        else:
            h = HOA[rd.integers(3)]
            for i in range(5): ve(canh(p, g0 + i * 1.2566, r * .52, r * .19), h[0], .9)
            ve(canh(p - [r * .12, 0], 0, r * .24, r * .12, 1), h[1])
        continue
    for i in range(rd.integers(2, 5)): la(p + rd.normal(0, 4, 2), g0 + i * 2.1 + rd.normal(0, .3), r * rd.uniform(.95, 1.25), XANH[rd.integers(3)])
    h = HOA[rd.choice(3, p=[.45, .4, .15])]; n = 5 if r < 120 else 6
    for v, (tl, a) in enumerate(((.80, 1), (.52, 1))):
        for i in range(n):
            g = g0 + (i + .5 * v) * 2 * math.pi / n + rd.normal(0, .06); d = r * tl * rd.uniform(.93, 1.05); c0 = np.array(h[0]) * (1 - .10 * v); ve(canh(p, g, d, d * .40), np.array(h[1])); ve(canh(p, g, d * .955, d * .365), c0)
            for e in (-.16, 0, .16): ve(canh(p, g + e, d * .6, d * .02, 1), h[1], .75)
    for i in range(9): q = p + r * .10 * np.array([math.cos(i * .7), math.sin(i * .7)]); ve(canh(q, i * .7, r * .09, r * .04, 1), (206, 164, 84))
# mực in ngấm vải, sợi dệt, bạc màu loang
im = cv2.GaussianBlur(np.pad(im, ((16, 16), (16, 16), (0, 0)), "wrap"), (0, 0), 1.3)[16:-16, 16:-16]
y, x = np.mgrid[0:K, 0:K]; det = 1 + .055 * np.sin(x * 2 * np.pi * 256 / K) * np.sin(y * 2 * np.pi * 256 / K) + .03 * rd.normal(0, 1, (K, K))
soi = rd.normal(0, 1, (K, 1)) * .022 + rd.normal(0, 1, (1, K)) * .022; im = im * (det + soi)[..., None]; xam = im.mean(2, keepdims=True); im = im * .80 + xam * .20; im = np.where(im > 120, 120 + (im - 120) * .62, im) + 5
luu(Image.fromarray(np.clip(im, 0, 255).astype("u1")), "vai_bo.jpg", 92)
