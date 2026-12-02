# -*- coding: utf-8 -*-
"""Texture nhà cấp 4 nhân vật chính thuê: tường quét vôi xanh ngọc đã bạc (lộ lớp vôi vàng cũ, vữa xám, mốc),
biển số nhà xanh dương kiểu Hà Nội. Chạy: python3 tools/tao_texture_nha_tro.py"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(GOC, "textures", "nha_tro")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(2009)


def _font(sz, bold=False):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),
              "C:/Windows/Fonts/arial%s.ttf" % ("bd" if bold else "")]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()


def _save(a, name):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name))


def _n(shape, s, wrap=True):
    a = gaussian_filter(rng.normal(0, 1, shape), s, mode="wrap" if wrap else "reflect")
    return a / (a.std() + 1e-9)


def voi_xanh():
    """vôi xanh ngọc 2 x 2 m (1024 px): quét chổi nhiều lượt nên loang, vệt mưa, chỗ bong lộ vôi vàng lớp cũ
    rồi tới vữa xám, đốm mốc đen xanh"""
    N = 1024
    base = np.array([0.6, 0.76, 0.74])
    loang = _n((N, N), 50) * 1.0 + _n((N, N), 10) * 0.4 + _n((N, N), 1.5) * 0.12
    img = base[None, None, :] * (1.0 + 0.08 * loang[..., None])
    # vệt chổi quét vôi: nhiễu kéo ngang rất nhẹ
    q = gaussian_filter(rng.normal(0, 1, (N, N)), (1.2, 30), mode="wrap")
    img *= (1.0 + 0.018 * (q / q.std()))[..., None]
    # vôi bạc phấn: chỗ sáng hơn, ngả trắng
    bac = np.clip(_n((N, N), 70) * 0.6, 0, 1)
    img = img * (1 - 0.25 * bac[..., None]) + np.array([0.86, 0.88, 0.84]) * 0.25 * bac[..., None]
    # vệt mưa chảy dọc
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (70, 2.2), mode="wrap")
    v = np.clip(v / v.std() * 0.35 - 0.15, 0, 1) ** 1.6
    img = img * (1.0 - 0.13 * v[..., None]) + np.array([0.3, 0.32, 0.28]) * 0.13 * v[..., None]
    # bong tróc 2 lớp: lớp vôi vàng cũ, chỗ sâu hơn lộ vữa xám
    t = _n((N, N), 30) + _n((N, N), 6) * 0.45 + _n((N, N), 1.8) * 0.12
    vang = t > np.percentile(t, 96.6)
    xam = t > np.percentile(t, 98.4)
    vien = (t > np.percentile(t, 96.0)) & ~vang
    img = np.where(vang[..., None], np.array([0.78, 0.7, 0.46]) * (1 + 0.06 * _n((N, N), 3)[..., None]), img)
    img = np.where(xam[..., None], np.array([0.58, 0.57, 0.54]) * (1 + 0.06 * _n((N, N), 2)[..., None]), img)
    img = np.where(vien[..., None], img * 0.82, img)
    # đốm mốc
    m = _n((N, N), 6) + _n((N, N), 25) * 0.8
    moc = np.clip((m - np.percentile(m, 96)) / 1.0, 0, 1) * 0.4
    img = img * (1 - moc[..., None]) + np.array([0.14, 0.17, 0.13]) * moc[..., None]
    _save(img, "voi_xanh.png")


def bien_so_nha():
    """biển số nhà men xanh dương, viền trắng (512 x 320)"""
    im = Image.new("RGB", (512, 320), (18, 62, 150))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([10, 10, 501, 309], radius=26, outline=(235, 238, 240), width=10)
    f1, f2 = _font(150, True), _font(40, True)
    d.text((256, 140), "9", fill=(240, 242, 244), font=f1, anchor="mm")
    d.line([(60, 232), (452, 232)], fill=(235, 238, 240), width=5)
    d.text((256, 270), "NGÕ 60 · TỔ 12", fill=(240, 242, 244), font=f2, anchor="mm")
    a = np.asarray(im).astype(float) / 255.0
    # men bạc màu, gỉ ở mép
    H, W = a.shape[:2]
    a *= (1 + 0.05 * _n((H, W), 20, False))[..., None]
    yy, xx = np.mgrid[0:H, 0:W]
    mep = np.minimum.reduce([xx, yy, W - 1 - xx, H - 1 - yy]) < 14
    gi = (_n((H, W), 4, False) > 1.2) & mep
    a[gi] = a[gi] * 0.4 + np.array([0.45, 0.25, 0.12]) * 0.6
    _save(a, "bien_so_nha.png")


voi_xanh(); bien_so_nha()
print("xong", sorted(os.listdir(OUT)))
