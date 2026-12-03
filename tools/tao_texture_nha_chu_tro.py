# -*- coding: utf-8 -*-
"""Texture nhà bà chủ trọ (nhà ống cũ Hà Nội): vữa sơn vàng ố mốc, vữa xi măng xám, sơn xanh lá cũ trên gỗ
(cửa chớp), bạt sọc che nắng, gạch hoa xi măng, biển cho thuê trọ. Chạy: python3 tools/tao_texture_nha_chu_tro.py"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(GOC, "textures", "nha_chu_tro")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1985)


def _font(sz, bold=False):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),
              "C:/Windows/Fonts/arial%s.ttf" % ("bd" if bold else "")]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()


def _save(a, name):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name))


def _n(shape, s, wrap=True):
    """nhiễu mịn đã chuẩn hoá (độ lệch chuẩn = 1) để trộn các tầng nhiễu theo đúng tỉ lệ"""
    a = gaussian_filter(rng.normal(0, 1, shape), s, mode="wrap" if wrap else "reflect")
    return a / (a.std() + 1e-9)


def vua_vang():
    """vữa sơn vàng 2 x 2 m (1024 px): loang màu, vệt mưa chảy dọc, mảng tróc lộ xi măng, mốc đen chân tường"""
    N = 1024
    y, x = np.mgrid[0:N, 0:N] / N
    base = np.array([0.86, 0.66, 0.26])
    loang = _n((N, N), 40) * 1.0 + _n((N, N), 8) * 0.35 + _n((N, N), 1.5) * 0.15
    img = base[None, None, :] * (1.0 + 0.07 * loang[..., None])
    # vệt bẩn chảy dọc (mưa) - nhiễu kéo dài theo trục đứng
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (60, 2.5), mode="wrap")
    v = np.clip(v / v.std() * 0.45, 0, 1) ** 1.5
    img = img * (1.0 - 0.28 * v[..., None]) + np.array([0.28, 0.24, 0.18]) * 0.28 * v[..., None]
    # mảng sơn tróc: lộ vữa xám, viền tối
    t = _n((N, N), 45) + _n((N, N), 7) * 0.35 + _n((N, N), 2) * 0.08
    troc = t > np.percentile(t, 95.5)
    vien = (t > np.percentile(t, 94.3)) & ~troc
    xam = np.array([0.6, 0.58, 0.54]) * (1 + 0.05 * _n((N, N), 2)[..., None])
    img = np.where(troc[..., None], xam, img)
    img = np.where(vien[..., None], img * 0.78, img)
    # rêu mốc ở phần dưới ảnh (lặp theo tầng nên nhẹ)
    moc = np.clip(_n((N, N), 15) * 0.4 + (y - 0.75) * 4, 0, 1) * 0.35
    img = img * (1 - moc[..., None]) + np.array([0.22, 0.24, 0.16]) * moc[..., None]
    _save(img, "vua_vang.png")
    # độ nhám (tróc nhám hơn)
    r = 0.88 + 0.03 * _n((N, N), 3) + 0.05 * troc
    _save(np.repeat(r[..., None], 3, 2), "vua_vang_rough.png")


def xi_mang():
    N = 1024
    img = np.array([0.6, 0.59, 0.56])[None, None, :] * (1 + 0.06 * (_n((N, N), 30) + 0.4 * _n((N, N), 3)))[..., None]
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (70, 3), mode="wrap")
    v = np.clip(v / v.std() * 0.4, 0, 1)
    img = img * (1 - 0.35 * v[..., None])
    _save(img, "xi_mang.png")


def son_xanh_go():
    """sơn xanh lá cũ trên gỗ: vân gỗ theo chiều dọc, sơn bạc màu, tróc lộ gỗ nâu ở mép"""
    N = 512
    y, x = np.mgrid[0:N, 0:N] / N
    van = np.sin(x * 140 + _n((N, N), 12) * 1.2) * 0.5 + 0.5
    xanh = np.array([0.14, 0.42, 0.3]) * (0.9 + 0.12 * van[..., None] + 0.05 * _n((N, N), 20)[..., None])
    t = gaussian_filter(rng.normal(0, 1, (N, N)), (12, 3), mode="wrap")
    troc = t > np.percentile(t, 92)
    go = np.array([0.42, 0.3, 0.2]) * (0.85 + 0.2 * van[..., None])
    img = np.where(troc[..., None], go, xanh)
    bac = np.clip(_n((N, N), 30) * 0.5, 0, 1) * 0.25
    img = img * (1 - bac[..., None]) + np.array([0.55, 0.62, 0.55]) * bac[..., None]
    _save(img, "son_xanh_go.png")


def bat_soc():
    """bạt che nắng sọc xanh dương - trắng (UV: u ngang, v xuôi dốc), có vết bẩn"""
    W, H = 1024, 512
    x = np.arange(W)[None, :].repeat(H, 0)
    soc = ((x // 64) % 2 == 0)
    img = np.where(soc[..., None], np.array([0.12, 0.32, 0.62]), np.array([0.9, 0.9, 0.86]))
    img = img * (1 + 0.04 * _n((H, W), 6)[..., None])
    ban = np.clip(_n((H, W), 20) * 0.5, 0, 1) * 0.3
    img = img * (1 - ban[..., None]) + np.array([0.35, 0.32, 0.25]) * ban[..., None]
    _save(img, "bat_soc.png")


def gach_hoa():
    """gạch hoa xi măng 20 cm (512 px = 0,4 m: 2 x 2 viên) họa tiết bông hoa đỏ - vàng - xám"""
    N = 512
    t = N // 2
    im = Image.new("RGB", (N, N), (190, 180, 160))
    d = ImageDraw.Draw(im)
    for i in range(2):
        for j in range(2):
            ox, oy = i * t, j * t
            d.rectangle([ox, oy, ox + t - 1, oy + t - 1], fill=(196, 186, 164))
            c = (ox + t // 2, oy + t // 2)
            for k in range(4):
                import math
                a = k * math.pi / 2
                px, py = c[0] + math.cos(a) * t * 0.22, c[1] + math.sin(a) * t * 0.22
                d.ellipse([px - t * 0.14, py - t * 0.14, px + t * 0.14, py + t * 0.14], fill=(150, 60, 45))
            d.ellipse([c[0] - t * 0.09, c[1] - t * 0.09, c[0] + t * 0.09, c[1] + t * 0.09], fill=(210, 170, 70))
            for (cx, cy) in ((ox, oy), (ox + t, oy), (ox, oy + t), (ox + t, oy + t)):
                d.pieslice([cx - t * 0.2, cy - t * 0.2, cx + t * 0.2, cy + t * 0.2], 0, 360, fill=(90, 95, 90))
            d.rectangle([ox, oy, ox + t - 1, oy + t - 1], outline=(120, 112, 100), width=3)
    a = np.asarray(im).astype(float) / 255.0
    a = a * (1 + 0.04 * _n((N, N), 4)[..., None]) * (1 - 0.15 * np.clip(_n((N, N), 25) * 0.5, 0, 1)[..., None])
    _save(a, "gach_hoa.png")


def bien_cho_thue():
    """mặt biển hộp đèn đứng trước cửa (dọc 0,62 x 0,92 m): nền xanh lá, viền trắng, chữ to đậm kiểu biển quảng cáo
    phố: CHO THUÊ (trắng) / TRỌ (đỏ viền trắng, rất to) / GIÁ RẺ (vàng). Ảnh 512 x 768."""
    W, H = 512, 768
    im = Image.new("RGB", (W, H), (18, 128, 62))
    d = ImageDraw.Draw(im)
    d.rectangle([10, 10, W - 11, H - 11], outline=(245, 245, 240), width=10)

    def mont(sz):
        f = ImageFont.truetype(os.path.join(GOC, "fonts", "Montserrat-VF.ttf"), sz)
        try:
            f.set_variation_by_axes([850])
        except Exception:
            pass
        return f

    def dong(txt, sz, y, mau, vien=None, vien_w=0):
        f = mont(sz)
        w = d.textlength(txt, font=f)
        while w > W - 60:
            sz -= 4
            f = mont(sz)
            w = d.textlength(txt, font=f)
        x = (W - w) / 2
        if vien:
            d.text((x, y), txt, font=f, fill=mau, stroke_width=vien_w, stroke_fill=vien)
        else:
            d.text((x, y), txt, font=f, fill=mau)

    dong("CHO THUÊ", 104, 70, (255, 255, 255))
    dong("TRỌ", 250, 205, (225, 25, 30), (255, 255, 255), 9)
    dong("GIÁ RẺ", 128, 530, (255, 222, 40), (120, 60, 0), 4)
    a = np.asarray(im).astype(float) / 255.0
    a = a * (1 - 0.06 * np.clip(_n((H, W), 18, False) * 0.5, 0, 1)[..., None])
    _save(a, "bien_cho_thue.png")


def lich_ban_tho():
    """giấy đỏ câu đối / tranh treo trong nhà (thấy qua cửa xếp)"""
    im = Image.new("RGB", (256, 512), (170, 20, 20))
    d = ImageDraw.Draw(im)
    d.rectangle([12, 12, 243, 499], outline=(230, 190, 60), width=6)
    f = _font(150, True)
    d.text((60, 160), "福", font=_font(180, True) if os.path.exists("C:/Windows/Fonts/msyh.ttc") else f, fill=(240, 200, 70))
    _save(np.asarray(im).astype(float) / 255.0, "tranh_do.png")


def la_bui():
    """chùm lá bụi cây (RGBA, nền trong suốt): nhiều lá hình giọt nước xoay ngẫu nhiên, gân giữa, đậm nhạt khác nhau"""
    import math
    N = 512
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for k in range(70):
        cx, cy = rng.uniform(60, N - 60), rng.uniform(60, N - 60)
        L = rng.uniform(55, 95)
        W = L * rng.uniform(0.32, 0.45)
        a = rng.uniform(0, 2 * math.pi)
        g = rng.uniform(0.55, 1.0)
        col = (int(40 * g + rng.uniform(-8, 8)), int(105 * g + rng.uniform(-15, 15)), int(35 * g), 255)
        pts = []
        for t in np.linspace(0, 1, 18):
            w = W * math.sin(math.pi * t) * (1 - 0.35 * t)
            pts.append((t * L - L / 2, w / 2))
        for t in np.linspace(1, 0, 18):
            w = W * math.sin(math.pi * t) * (1 - 0.35 * t)
            pts.append((t * L - L / 2, -w / 2))
        ca, sa = math.cos(a), math.sin(a)
        P = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in pts]
        d.polygon(P, fill=col)
        d.line([(cx - L / 2 * ca, cy - L / 2 * sa), (cx + L / 2 * ca, cy + L / 2 * sa)], fill=(int(col[0] * 1.4), int(col[1] * 1.25), int(col[2] * 1.2), 255), width=2)
    im.save(os.path.join(OUT, "la_bui.png"))


vua_vang(); xi_mang(); la_bui(); son_xanh_go(); bat_soc(); gach_hoa(); bien_cho_thue(); lich_ban_tho()
print("xong", sorted(os.listdir(OUT)))
