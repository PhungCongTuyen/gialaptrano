# -*- coding: utf-8 -*-
"""Texture cho các minigame việc làm ở quán photo (scripts/mg_*.gd): mặt bàn gỗ, thanh gỗ khung banner,
giấy, nhựa vỏ máy scan, sơn búa vỏ máy xén, thảm cắt, inox xước, bạt hiflex, viền tối (vignette).
Chạy trong container: python3 tools/tao_texture_minigame.py  ->  textures/minigame/*.png
"""
import os
import numpy as np
import cv2

OUT = os.path.join(os.path.dirname(__file__), "..", "textures", "minigame")
os.makedirs(OUT, exist_ok=True)
R = np.random.default_rng(60)


def fbm(h, w, scales=(4, 8, 16, 32, 64), weights=None, rng=R):
    """Nhiễu mượt nhiều tầng (0..1), lặp liền mép theo cả hai chiều."""
    acc = np.zeros((h, w), np.float32)
    tot = 0.0
    weights = weights or [1.0 / (i + 1) for i in range(len(scales))]
    for s, wt in zip(scales, weights):
        sh, sw = max(2, h * s // max(h, w)), max(2, w * s // max(h, w))
        g = rng.random((sh, sw)).astype(np.float32)
        g = np.pad(g, ((0, 1), (0, 1)), mode="wrap")
        up = cv2.resize(g, (w + w // sw, h + h // sh), interpolation=cv2.INTER_CUBIC)[:h, :w]
        acc += up * wt
        tot += wt
    a = acc / tot
    return (a - a.min()) / (a.max() - a.min() + 1e-6)


def streak(h, w, dai=60, rng=R):
    """Vệt sợi dài theo trục x (thớ gỗ, inox xước)."""
    g = rng.random((h, max(2, w // dai))).astype(np.float32)
    g = np.pad(g, ((0, 0), (0, 1)), mode="wrap")
    return cv2.resize(g, (w + w // (w // dai), h), interpolation=cv2.INTER_LINEAR)[:, :w]


def mix(c0, c1, t):
    c0 = np.array(c0, np.float32)
    c1 = np.array(c1, np.float32)
    return c0[None, None, :] * (1 - t[..., None]) + c1[None, None, :] * t[..., None]


def save(name, img):
    img = np.clip(img, 0, 255).astype(np.uint8)
    if img.ndim == 3 and img.shape[2] == 3:
        img = cv2.cvtColor(img, cv2.COLOR_RGB2BGR)
    elif img.ndim == 3 and img.shape[2] == 4:
        img = cv2.cvtColor(img, cv2.COLOR_RGBA2BGRA)
    cv2.imwrite(os.path.join(OUT, name), img)
    print("ok", name, img.shape)


def go(w, h, n_van, toi, sang, vet, ten, joint=True):
    """Mặt gỗ ghép ván, thớ chạy dọc trục x."""
    out = np.zeros((h, w, 3), np.float32)
    ph = h // n_van
    for k in range(n_van):
        rng = np.random.default_rng(100 + k * 7 + len(ten))
        y = np.arange(ph, dtype=np.float32)[:, None]
        x = np.arange(w, dtype=np.float32)[None, :]
        k_ph = ph / 128.0
        warp = (fbm(ph, w, (3, 6, 12), rng=rng) * 18.0 + fbm(ph, w, (2, 4), rng=rng) * 34.0) * k_ph
        # vân núi (cathedral): vòng gỗ cong thành vòm theo chiều dài ván
        xc = rng.uniform(0.2, 0.8) * w
        warp += rng.uniform(25, 70) * k_ph * np.clip(1.0 - ((x - xc) / (w * 0.45)) ** 2, -1.5, 1.0)
        tan = rng.uniform(0.32, 0.5) / k_ph
        vong = np.sin((y + warp + x * rng.uniform(-0.01, 0.01)) * tan) * 0.5 + 0.5
        vong = vong ** 4.0
        soi = streak(ph, w, 60, rng) * 0.45 + streak(ph, w, 18, rng) * 0.35 + streak(ph, w, 5, rng) * 0.2
        t = np.clip(0.32 * (1 - vong) + 0.45 * soi + 0.3 * fbm(ph, w, (6, 12, 24), rng=rng), 0, 1)
        tam = mix(toi, sang, t)
        tam *= rng.uniform(0.88, 1.1)
        # mắt gỗ
        for _ in range(rng.integers(0, 3)):
            cx, cy = rng.uniform(0, w), rng.uniform(ph * 0.2, ph * 0.8)
            rr = rng.uniform(5, 12)
            d = np.sqrt(((x - cx) / 2.6) ** 2 + (y - cy) ** 2)
            tam *= (1 - 0.45 * np.exp(-(d / rr) ** 2))[..., None]
        # mép ván tối
        e = np.minimum(y, ph - 1 - y)
        tam *= (0.55 + 0.45 * np.clip(e / 3.0, 0, 1))[..., None] if joint else 1.0
        out[k * ph:(k + 1) * ph] = tam
        if joint:
            jx = int(rng.uniform(0.15, 0.85) * w)
            out[k * ph:(k + 1) * ph, max(0, jx - 1):jx + 1] *= 0.5
    # vệt mòn / bóng
    out *= (0.92 + 0.16 * fbm(h, w, (2, 4, 8)))[..., None]
    out += (vet * fbm(h, w, (16, 32, 64)) - vet / 2)[..., None]
    save(ten, out)


# ---- mặt bàn gỗ óc chó tối (bàn máy scan, máy xén)
go(2048, 1024, 4, (50, 31, 19), (108, 70, 44), 10, "go_toi.png")
# ---- mặt bàn gỗ sồi (bàn dán banner)
go(2048, 1024, 5, (122, 84, 52), (184, 136, 88), 12, "go_ban.png")
# ---- thanh gỗ thông bào nhẵn (khung banner), thớ dọc trục x
go(512, 64, 1, (168, 118, 70), (222, 178, 120), 8, "thanh_go.png", joint=False)

# ---- giấy: sợi mịn gần trắng (tô màu bằng modulate)
h = w = 512
n = fbm(h, w, (32, 64, 128, 256)) * 0.6 + R.random((h, w)).astype(np.float32) * 0.4
soi = np.zeros((h, w), np.float32)
for _ in range(900):
    x0, y0 = R.uniform(0, w), R.uniform(0, h)
    a = R.uniform(0, np.pi)
    L = R.uniform(4, 16)
    cv2.line(soi, (int(x0), int(y0)), (int(x0 + np.cos(a) * L), int(y0 + np.sin(a) * L)), 1.0, 1, cv2.LINE_AA)
v = 246 - n * 9 - soi * 6
save("giay.png", np.dstack([v, v, v - 2]))

# ---- nhựa vỏ máy (sần rất mịn)
n = fbm(512, 512, (64, 128, 256)) * 0.5 + R.random((512, 512)).astype(np.float32) * 0.5
v = 205 + (n - 0.5) * 22
save("nhua.png", np.dstack([v, v, v]))

# ---- sơn búa (vỏ máy xén): vân lõm tròn
n = fbm(512, 512, (24, 48, 96))
k = cv2.Laplacian(cv2.GaussianBlur(n, (0, 0), 2.2), cv2.CV_32F) * 900
v = 150 + np.clip(k, -45, 45) + (R.random((512, 512)) - 0.5) * 10
save("son_bua.png", np.dstack([v, v, v]))

# ---- inox xước ngang
s = streak(128, 512, 80) * 0.5 + streak(128, 512, 20) * 0.3 + R.random((128, 512)).astype(np.float32) * 0.2
v = 168 + (s - 0.5) * 60
save("inox.png", np.dstack([v, v * 1.01, v * 1.03]))

# ---- thảm cắt xanh: nhựa sần + lưới mảnh, vết dao cắt cũ
h, w = 512, 1024
n = fbm(h, w, (64, 128)) * 0.6 + R.random((h, w)).astype(np.float32) * 0.4
img = mix((40, 96, 76), (56, 120, 96), n)
for gx in range(0, w, 32):
    img[:, gx:gx + 1] = img[:, gx:gx + 1] * 0.8 + 45
for gy in range(0, h, 32):
    img[gy:gy + 1, :] = img[gy:gy + 1, :] * 0.8 + 45
vet = np.zeros((h, w), np.float32)
for _ in range(140):
    x0, y0 = R.uniform(0, w), R.uniform(0, h)
    a = R.choice([0, np.pi / 2]) + R.uniform(-0.03, 0.03)
    L = R.uniform(40, 300)
    cv2.line(vet, (int(x0), int(y0)), (int(x0 + np.cos(a) * L), int(y0 + np.sin(a) * L)), 1.0, 1, cv2.LINE_AA)
img = img * (1 - 0.25 * vet[..., None]) + 30 * vet[..., None] * 0.3
save("tham_cat.png", img)

# ---- bạt hiflex: lưới sợi + nhiễu (nhân với màu in)
h = w = 256
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
luoi = (np.sin(xx * np.pi / 2.0) * np.sin(yy * np.pi / 2.0)) * 0.5 + 0.5
n = fbm(h, w, (16, 32, 64))
v = 236 + luoi * 10 + (n - 0.5) * 14
save("hiflex.png", np.dstack([v, v, v]))

# ---- viền tối quanh màn hình (vignette), chỉ kênh alpha
h, w = 360, 640
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
d = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)
a = np.clip((d - 0.55) / 0.75, 0, 1) ** 1.6 * 200
save("vignette.png", np.dstack([np.zeros_like(a), np.zeros_like(a), np.zeros_like(a), a]))

# ---- bóng mềm (vết tròn mờ, dùng kéo giãn làm bóng đổ dưới đồ vật)
h = w = 128
yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
d = np.sqrt(((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)
a = np.clip(1 - d, 0, 1) ** 1.8 * 255
save("bong.png", np.dstack([np.zeros_like(a), np.zeros_like(a), np.zeros_like(a), a]))
