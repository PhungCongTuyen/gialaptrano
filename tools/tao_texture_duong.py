"""Texture mặt đường nhựa cũ (phố nhỏ Hà Nội) + bó vỉa bê tông + vệt bẩn mép đường + nắp cống.

Chạy: python tools/tao_texture_duong.py  ->  textures/duong/*.png
- nhua_albedo / nhua_normal / nhua_rough: 1024 px, lặp mỗi 4 m. Đá dăm lộ, nhựa bạc màu, vết vá,
  vết nứt chân chim mảnh, vệt dầu loang. Liền mép (tileable) vì mọi nhiễu đều tính theo chu kỳ.
- bo_via_albedo / bo_via_normal: bê tông đúc sẵn, mép mòn, vết bẩn chân bó vỉa.
- ban_mep: dải bẩn sát bó vỉa (alpha), trải dọc mép đường.
- nap_cong: nắp cống gang ô lưới (alpha cho khe).
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

OUT = os.path.join(os.path.dirname(__file__), "..", "textures", "duong")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1960)
N = 1024


def nhieu(n, so_o, seed):
    """Nhiễu giá trị lặp liền mép (tileable), mượt."""
    r = np.random.default_rng(seed)
    g = r.random((so_o, so_o))
    g = np.tile(g, (3, 3))
    big = ndimage.zoom(g, n * 3 / (so_o * 3), order=3, mode="grid-wrap")
    return big[n:2 * n, n:2 * n]


def fbm(n, seed, oct=5, base=4):
    s = np.zeros((n, n))
    a, tot = 1.0, 0.0
    for i in range(oct):
        s += nhieu(n, base * 2 ** i, seed + i) * a
        tot += a
        a *= 0.5
    return s / tot


def chuan(x):
    return (x - x.min()) / (x.max() - x.min() + 1e-9)


def normal_tu_cao(h, k):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    nz = np.ones_like(h)
    l = np.sqrt(gx ** 2 + gy ** 2 + nz ** 2)
    n = np.stack([-gx / l, gy / l, nz / l], -1)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)


def luu(a, ten):
    Image.fromarray(a).save(os.path.join(OUT, ten))
    print("->", ten)


# ------------------------------------------------------------------ nhựa đường
lon = fbm(N, 10, 4, 3)                 # mảng sáng tối lớn (nhựa bạc màu không đều)
vua = fbm(N, 20, 5, 12)
# đá dăm: các hạt sáng nhỏ + hạt tối, phân bố đều, lặp liền mép
hat = np.zeros((N, N))
for so, r0, val in [(20000, 1.2, 0.7), (7000, 2.0, 0.55), (20000, 1.0, -0.9)]:
    xs = rng.integers(0, N, so)
    ys = rng.integers(0, N, so)
    m = np.zeros((N, N))
    m[ys, xs] = val * rng.uniform(0.5, 1.0, so)
    hat += ndimage.gaussian_filter(m, r0, mode="wrap") * r0 * r0 * 6.0
hat = np.clip(hat, -1, 1)
# vết vá: mảng chữ nhật hơi xiên, màu tối và mới hơn
va = np.zeros((N, N))
yy, xx = np.mgrid[0:N, 0:N]
for _ in range(2):
    cx, cy = rng.integers(0, N, 2)
    w, h = rng.integers(120, 300, 2)
    ang = rng.uniform(-0.15, 0.15)
    dx = ((xx - cx + N / 2) % N) - N / 2
    dy = ((yy - cy + N / 2) % N) - N / 2
    u = dx * np.cos(ang) + dy * np.sin(ang)
    v = -dx * np.sin(ang) + dy * np.cos(ang)
    va = np.maximum(va, ((np.abs(u) < w / 2) & (np.abs(v) < h / 2)).astype(float))
va = ndimage.gaussian_filter(va, 1.2, mode="wrap")
# nứt chân chim: đường nứt từ ngẫu nhiên đi bộ, chỉ ở vài vùng
nut = np.zeros((N, N))
vung_nut = chuan(fbm(N, 77, 3, 3)) > 0.62
for _ in range(70):
    x, y = rng.uniform(0, N, 2)
    if not vung_nut[int(y) % N, int(x) % N]:
        continue
    a = rng.uniform(0, np.pi * 2)
    for _s in range(rng.integers(40, 160)):
        a += rng.normal(0, 0.35)
        x = (x + np.cos(a) * 1.5) % N
        y = (y + np.sin(a) * 1.5) % N
        nut[int(y), int(x)] = 1.0
        if rng.random() < 0.02:
            a += rng.choice([-1.2, 1.2])
nut = np.clip(ndimage.gaussian_filter(nut, 0.6, mode="wrap") * 3.0, 0, 1)
# vệt dầu loang
dau = np.clip((chuan(fbm(N, 91, 4, 5)) - 0.72) * 5.0, 0, 1)

g = 0.30 + (lon - 0.5) * 0.10 + (vua - 0.5) * 0.06 + hat * 0.11
g = g * (1 - 0.09 * va) - nut * 0.12 - dau * 0.07
alb = np.stack([g * 0.98, g * 0.98, g * 1.03], -1)
alb = np.clip(alb, 0, 1)
luu((alb * 255).astype(np.uint8), "nhua_albedo.png")
cao = hat * 0.7 + (vua - 0.5) * 0.4 - nut * 1.2 + va * 0.25
luu(normal_tu_cao(cao, 2.2), "nhua_normal.png")
ro = np.clip(0.88 + (lon - 0.5) * 0.08 - hat.clip(0, 1) * 0.12 - dau * 0.35 - va * 0.05, 0.3, 1)
luu((np.stack([ro] * 3, -1) * 255).astype(np.uint8), "nhua_rough.png")

# ------------------------------------------------------------------ bó vỉa (512 x 128: dài 2 m, cao/rộng ~0.5 m)
W, H = 512, 128
b = fbm(W, 300, 4, 6)[:H, :] if False else None
bn = np.zeros((H, W))
r2 = np.random.default_rng(5)
for i in range(4):
    s = 4 * 2 ** i
    gg = r2.random((s // 4 + 2, s + 2))
    z = ndimage.zoom(gg, (H / (s // 4 + 2) * 1.05, W / (s + 2) * 1.05), order=3)[:H, :W]
    bn += z * 0.5 ** i
bn = chuan(bn)
ro_bt = np.zeros((H, W))
xs = r2.integers(0, W, 3000)
ys = r2.integers(0, H, 3000)
ro_bt[ys, xs] = 1
ro_bt = ndimage.gaussian_filter(ro_bt, 0.8) * 4
c = 0.62 + (bn - 0.5) * 0.1 - np.clip(ro_bt, 0, 1) * 0.06
# mạch nối giữa các viên bó vỉa (mỗi 1 m)
for x0 in (0, W // 2):
    c[:, max(0, x0 - 1):x0 + 2] *= 0.55
# chân bó vỉa (phía dưới ảnh) bẩn hơn
ban = np.linspace(0, 1, H)[:, None] ** 2.2
c = c * (1 - 0.35 * ban)
alb_b = np.stack([c * 1.0, c * 0.98, c * 0.94], -1)
luu((np.clip(alb_b, 0, 1) * 255).astype(np.uint8), "bo_via_albedo.png")
luu(normal_tu_cao(bn * 0.6 - ro_bt * 0.8, 2.0), "bo_via_normal.png")

# ------------------------------------------------------------------ dải bẩn mép đường (256 x 64, alpha)
W, H = 512, 64
n1 = np.random.default_rng(8).random((H // 8 + 2, W // 8 + 2))
n1 = ndimage.zoom(n1, (H / (H // 8 + 2) * 1.1, W / (W // 8 + 2) * 1.1), order=3)[:H, :W]
n1 = chuan(n1)
doc = (1 - np.linspace(0, 1, H)[:, None]) ** 1.6     # sát bó vỉa (trên) đậm, ra giữa đường nhạt
a = np.clip(doc * (0.55 + 0.6 * n1), 0, 1)
# mép lề không thẳng tắp: lổn nhổn theo nhiễu
a = a * np.clip((doc + (n1 - 0.5) * 0.35) * 2.2, 0, 1)
col = np.zeros((H, W, 4))
col[..., 0] = 0.11
col[..., 1] = 0.10
col[..., 2] = 0.085
col[..., 3] = a * 0.75
luu((col * 255).astype(np.uint8), "ban_mep.png")

# ------------------------------------------------------------------ nắp cống gang (256 x 256)
S = 256
yy, xx = np.mgrid[0:S, 0:S] / S
khung = (np.minimum(np.minimum(xx, 1 - xx), np.minimum(yy, 1 - yy)) < 0.09)
khe = (((xx * 9) % 1) < 0.42) & ~khung
khe &= (yy > 0.12) & (yy < 0.88)
gang = 0.17 + chuan(fbm(S, 400, 4, 6)) * 0.08
gang = np.where(khung, gang * 1.05, gang)
rgb = np.stack([gang * 1.05, gang * 0.92, gang * 0.82], -1)    # gang hơi gỉ
img = np.concatenate([rgb, np.ones((S, S, 1))], -1)
img[khe] = [0.02, 0.02, 0.02, 1.0]
luu((np.clip(img, 0, 1) * 255).astype(np.uint8), "nap_cong.png")


# ------------------------------------------------------------------ nắp hố ga tròn bằng gang (512 x 512, alpha ngoài vòng)
S = 512
yy, xx = np.mgrid[0:S, 0:S]
cx = cy = (S - 1) / 2
r = np.hypot(xx - cx, yy - cy) / (S / 2)
ang = np.arctan2(yy - cy, xx - cx)
cao = np.zeros((S, S))
# khung ngoài (vành bê tông + vành gang), mặt nắp có gờ hình thoi, vòng chữ, tâm tròn
vanh = (r > 0.9) & (r <= 1.0)
nap = r <= 0.88
u = (xx - cx) / S * 22
v = (yy - cy) / S * 22
thoi = (np.abs(np.mod(u + v, 2) - 1) < 0.18) | (np.abs(np.mod(u - v, 2) - 1) < 0.18)
cao[nap & thoi & (r < 0.62)] = 1.0
vong = (r > 0.64) & (r < 0.8)
# "chữ" nổi quanh vòng: các vạch ngắn đều nhau
chu = vong & (np.mod(ang * 36 / np.pi, 2) < 1.1) & (r > 0.67) & (r < 0.77)
cao[chu] = 0.8
cao[(r > 0.62) & (r < 0.64)] = 1.0
cao[(r > 0.8) & (r < 0.82)] = 1.0
cao[r < 0.08] = 0.6
cao[vanh] = 0.7
cao = ndimage.gaussian_filter(cao, 1.0)
gang = 0.16 + chuan(fbm(S, 500, 4, 6)) * 0.06
ri = np.clip(chuan(fbm(S, 520, 4, 4)) - 0.55, 0, 1) * 1.4          # gỉ sét loang ở rìa
mau = np.stack([gang + ri * 0.18, gang * 0.95 + ri * 0.08, gang * 0.9], -1)
mau = mau * (0.85 + 0.3 * cao[..., None])                          # gờ nổi mòn bóng sáng hơn
mau[vanh] = mau[vanh] * 0.9
alpha = (r <= 1.0).astype(float)
img = np.concatenate([np.clip(mau, 0, 1), alpha[..., None]], -1)
luu((img * 255).astype(np.uint8), "nap_ho_ga.png")
luu(normal_tu_cao(cao, 3.0), "nap_ho_ga_normal.png")
