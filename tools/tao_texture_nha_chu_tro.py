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
    """mặt biển hộp đèn đứng trước cửa (dọc 0,62 x 0,92 m): nền đỏ, viền vàng, chữ vàng to đậm kiểu biển quảng cáo
    phố: CHO THUÊ / TRỌ (rất to) / GIÁ RẺ. Ảnh 512 x 768."""
    W, H = 512, 768
    im = Image.new("RGB", (W, H), (200, 16, 22))
    d = ImageDraw.Draw(im)
    d.rectangle([10, 10, W - 11, H - 11], outline=(255, 214, 30), width=10)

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

    dong("CHO THUÊ", 104, 70, (255, 220, 40), (110, 0, 0), 3)
    dong("TRỌ", 250, 205, (255, 220, 40), (110, 0, 0), 7)
    dong("GIÁ RẺ", 128, 530, (255, 220, 40), (110, 0, 0), 4)
    a = np.asarray(im).astype(float) / 255.0
    a = a * (1 - 0.06 * np.clip(_n((H, W), 18, False) * 0.5, 0, 1)[..., None])
    _save(a, "bien_cho_thue.png")





def _serif(sz, bold=True):
    for p_ in ["/usr/share/fonts/truetype/dejavu/DejaVuSerif%s.ttf" % ("-Bold" if bold else ""),
               "C:/Windows/Fonts/times%s.ttf" % ("bd" if bold else "")]:
        if os.path.exists(p_):
            return ImageFont.truetype(p_, sz)
    return _font(sz, bold)


def _anh_cu(im, mau=(0.62, 0.5, 0.36), phai=0.25, vet=True):
    """ảnh chụp cũ: chuyển sang tông nâu đỏ (sepia) hoặc màu bạc, hạt phim, viền tối, vết ố, góc trắng"""
    a = np.asarray(im).astype(float) / 255.0
    h, w = a.shape[:2]
    y, x = np.mgrid[0:h, 0:w]
    a = gaussian_filter(a, (1.2, 1.2, 0))
    lum = a @ np.array([0.3, 0.55, 0.15])
    sep = lum[..., None] * np.array(mau) / max(mau) * 1.05 + np.array([0.08, 0.06, 0.03])
    a = a * phai + sep * (1 - phai)
    a += rng.normal(0, 0.035, a.shape[:2])[..., None]                     # hạt phim
    r = np.sqrt(((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2)
    a *= (1 - 0.35 * np.clip(r - 0.55, 0, 1))[..., None]                   # viền tối
    if vet:
        o = _n((h, w), 18, False)
        a = np.where((o > 2.0)[..., None], a * 0.82 + np.array([0.6, 0.5, 0.3]) * 0.18, a)   # vết ố nước
    # viền giấy trắng ngà quanh ảnh
    b = 10
    vien = (x < b) | (x >= w - b) | (y < b) | (y >= h - b)
    a = np.where(vien[..., None], np.array([0.88, 0.84, 0.74]), a)
    return np.clip(a, 0, 1)


def _nguoi(d, cx, top, s, ao, toc=(25, 20, 18), da=(200, 170, 140), nu=False, khan=False, non=False):
    """vẽ một người bán thân trong ảnh (đầu, tóc, cổ, vai áo) - đủ đọc ra là người khi nhìn từ xa"""
    hw, hh = int(0.33 * s), int(0.42 * s)
    # vai + thân áo
    d.ellipse([cx - int(0.95 * s), top + int(0.95 * s), cx + int(0.95 * s), top + int(2.6 * s)], fill=ao)
    d.polygon([(cx - int(0.18 * s), top + int(0.95 * s)), (cx + int(0.18 * s), top + int(0.95 * s)), (cx, top + int(1.25 * s))], fill=tuple(min(255, c + 60) for c in ao))
    d.rectangle([cx - int(0.12 * s), top + int(0.7 * s), cx + int(0.12 * s), top + int(1.0 * s)], fill=da)   # cổ
    # tóc sau đầu (nữ tóc dài / búi)
    if nu:     # tóc dài buông hai bên vai (không phủ xuống cằm)
        d.ellipse([cx - hw - int(0.07 * s), top - int(0.04 * s), cx + hw + int(0.07 * s), top + int(0.75 * s)], fill=toc)
        for sx in (-1, 1):
            x0_ = cx + sx * (hw + int(0.02 * s))
            d.rectangle([min(x0_, x0_ - sx * int(0.12 * s)), top + int(0.3 * s), max(x0_, x0_ - sx * int(0.12 * s)), top + int(1.05 * s)], fill=toc)
    d.ellipse([cx - hw, top, cx + hw, top + 2 * hh], fill=da)               # mặt
    # tóc trên đầu
    d.chord([cx - hw - 2, top - 4, cx + hw + 2, top + int(1.0 * hh)], 180, 360, fill=toc)
    if khan:   # khăn vấn của bà cụ
        d.chord([cx - hw - 6, top - 10, cx + hw + 6, top + int(0.9 * hh)], 180, 360, fill=(60, 45, 40))
        d.rectangle([cx - hw - 6, top + int(0.2 * hh), cx + hw + 6, top + int(0.42 * hh)], fill=(60, 45, 40))
    if non:    # mũ cối / mũ bộ đội
        d.chord([cx - hw - 6, top - int(0.42 * s), cx + hw + 6, top + int(0.75 * hh)], 180, 360, fill=(110, 122, 80))
        d.ellipse([cx - hw - 16, top + int(0.22 * hh), cx + hw + 16, top + int(0.5 * hh)], fill=(95, 108, 68))   # vành mũ cối
        d.ellipse([cx - 7, top - int(0.18 * s), cx + 7, top - int(0.18 * s) + 14], fill=(200, 60, 50))          # ngôi sao
    # mắt, mày, mũi, miệng (nhạt, kiểu ảnh cũ)
    ey = top + int(0.95 * hh)
    for sx in (-1, 1):
        ex = cx + sx * int(0.13 * s)
        d.ellipse([ex - int(0.05 * s), ey - int(0.025 * s), ex + int(0.05 * s), ey + int(0.025 * s)], fill=(50, 40, 35))
        d.line([ex - int(0.07 * s), ey - int(0.08 * s), ex + int(0.06 * s), ey - int(0.09 * s)], fill=(60, 45, 40), width=max(1, int(0.025 * s)))
    d.line([cx, ey + int(0.05 * s), cx - int(0.03 * s), ey + int(0.25 * s)], fill=tuple(int(c * 0.8) for c in da), width=max(1, int(0.02 * s)))
    d.line([cx - int(0.09 * s), ey + int(0.4 * s), cx + int(0.09 * s), ey + int(0.4 * s)], fill=(120, 70, 60), width=max(1, int(0.03 * s)))


def anh_gia_dinh():
    """3 khung ảnh cũ trên tường phòng khách nhà bà Năm: chân dung ông (đen trắng, mũ cối - ảnh thờ kiểu cũ),
    ảnh cưới hai ông bà (nâu đỏ), ảnh cả nhà con cháu (màu phai)"""
    W_, H_ = 256, 320
    # 1. chân dung ông thời trẻ, áo bộ đội, mũ cối, phông xám
    im = Image.new("RGB", (W_, H_), (150, 150, 145))
    d = ImageDraw.Draw(im)
    for k in range(40):
        d.ellipse([128 - 200 + k * 3, 140 - 200 + k * 3, 128 + 200 - k * 3, 140 + 200 - k * 3], fill=(150 + k * 2, 150 + k * 2, 145 + k * 2))
    _nguoi(d, 128, 70, 118, (90, 105, 70), non=True)
    _save(_anh_cu(im, (0.55, 0.55, 0.53), 0.0), "anh_cu_1.png")
    # 2. ảnh cưới: hai người đứng sát nhau, bà áo dài trắng, ông áo vest, phông vẽ hoa
    im = Image.new("RGB", (W_, H_), (170, 150, 120))
    d = ImageDraw.Draw(im)
    for k in range(30):
        xx, yy = int(rng.integers(0, W_)), int(rng.integers(0, 140))
        d.ellipse([xx - 9, yy - 9, xx + 9, yy + 9], fill=(190, 160, 140))
    _nguoi(d, 85, 80, 72, (55, 50, 50), toc=(20, 18, 16))
    _nguoi(d, 168, 95, 66, (235, 230, 220), nu=True)
    d.ellipse([140, 230, 200, 290], fill=(200, 80, 90))                         # bó hoa cô dâu
    _save(_anh_cu(im, (0.66, 0.5, 0.34), 0.1), "anh_cu_2.png")
    # 3. ảnh gia đình con cháu, màu phai: bà ngồi giữa, con cháu đứng sau, sân có cây
    im = Image.new("RGB", (W_, H_), (120, 150, 120))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 200, W_, H_], fill=(170, 160, 140))
    for k in range(18):
        xx, yy = int(rng.integers(0, W_)), int(rng.integers(0, 120))
        d.ellipse([xx - 22, yy - 22, xx + 22, yy + 22], fill=(70 + int(rng.integers(0, 40)), 110, 60))
    for (cx, top, s, ao, nu) in ((60, 95, 44, (200, 60, 60), True), (128, 82, 46, (60, 80, 140), False), (196, 92, 44, (230, 200, 90), True)):
        _nguoi(d, cx, top, s, ao, nu=nu)
    _nguoi(d, 128, 165, 52, (120, 80, 120), toc=(200, 200, 195), nu=True, khan=True)
    _nguoi(d, 52, 200, 34, (240, 240, 240))
    _nguoi(d, 204, 205, 32, (250, 120, 160), nu=True)
    _save(_anh_cu(im, (0.7, 0.55, 0.4), 0.6), "anh_cu_3.png")


def lich_bloc():
    """lịch bloc treo tường: tấm bìa in hoa sen + tên ngân hàng giả, bloc giấy xé từng ngày (số ngày đỏ to,
    thứ, tháng, ngày âm lịch), kẹp sắt trên đầu"""
    im = Image.new("RGB", (256, 384), (190, 30, 30))
    d = ImageDraw.Draw(im)
    # bìa trên: tranh hoa sen
    d.rectangle([0, 0, 256, 150], fill=(235, 220, 180))
    d.rectangle([8, 8, 248, 142], fill=(120, 170, 160))
    for k in range(6):
        lx, ly = 30 + k * 40, 115 + (k % 2) * 10
        d.ellipse([lx - 26, ly - 10, lx + 26, ly + 10], fill=(60, 120, 70))      # lá sen
    for (fx, fy) in ((80, 70), (170, 60)):
        d.line([fx, fy + 20, fx + 4, 125], fill=(70, 110, 60), width=3)
        for a in range(-2, 3):
            d.ellipse([fx + a * 9 - 10, fy - 18 + abs(a) * 5, fx + a * 9 + 10, fy + 18], fill=(235, 140 + abs(a) * 15, 170))
    d.text((128, 22), "XUÂN BÌNH AN", font=_serif(18), fill=(150, 20, 20), anchor="mm")
    # bloc giấy trắng
    d.rectangle([22, 150, 234, 376], fill=(245, 242, 232))
    for k in range(5):
        d.line([22, 376 - k * 2, 234, 376 - k * 2], fill=(215, 210, 200))
    d.text((128, 170), "THÁNG BẢY", font=_serif(20), fill=(30, 30, 30), anchor="mm")
    d.text((128, 255), "15", font=_serif(120), fill=(205, 25, 25), anchor="mm")
    d.text((128, 328), "THỨ SÁU", font=_serif(22), fill=(30, 30, 30), anchor="mm")
    d.text((128, 356), "Ngày 1 tháng 6 Âm lịch", font=_font(13), fill=(60, 60, 60), anchor="mm")
    # kẹp sắt
    d.rectangle([108, 140, 148, 158], fill=(170, 170, 175))
    a = np.asarray(im).astype(float) / 255.0
    a = a * (1 + 0.03 * _n(a.shape[:2], 2, False)[..., None])
    _save(a, "lich_bloc.png")


def tranh_phong_canh():
    """tranh in phong cảnh Vịnh Hạ Long khung gỗ (treo chiếu nghỉ): núi đá vôi, thuyền buồm nâu, nước xanh"""
    W_, H_ = 384, 256
    y, x = np.mgrid[0:H_, 0:W_] / np.array([H_, W_])[:, None, None]
    troi = np.array([0.98, 0.85, 0.62]) * (1 - y[..., None]) + np.array([0.62, 0.78, 0.88]) * y[..., None]
    a = troi.copy()
    nuoc_y = 0.62
    nuoc = np.array([0.18, 0.42, 0.45]) + 0.05 * _n((H_, W_), (1, 12), False)[..., None]
    a = np.where((y > nuoc_y)[..., None], nuoc, a)
    # các lớp núi đá vôi xa -> gần (xa nhạt, gần đậm)
    for (n_, mau, h0, rr) in ((7, (0.55, 0.62, 0.66), 0.35, 0.09), (5, (0.33, 0.45, 0.42), 0.25, 0.11), (3, (0.16, 0.26, 0.2), 0.12, 0.14)):
        for k in range(n_):
            cx = rng.uniform(0.02, 0.98)
            top = nuoc_y - rng.uniform(h0 * 0.5, h0 * 1.4)
            prof = top + ((x - cx) / rr) ** 2 * 0.5 + 0.02 * _n((H_, W_), 3, False)
            m = (y > prof) & (y < nuoc_y + 0.02) & (np.abs(x - cx) < rr)
            a = np.where(m[..., None], np.array(mau) * (1 + 0.15 * _n((H_, W_), 2, False))[..., None], a)
            # bóng núi dưới nước
            ref = (y > nuoc_y) & (y < nuoc_y + (nuoc_y - prof) * 0.6) & (np.abs(x - cx) < rr * 0.9)
            a = np.where(ref[..., None], a * 0.75, a)
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    for (bx, by, s) in ((250, 190, 1.0), (110, 175, 0.6)):                    # thuyền buồm nâu
        d.polygon([(bx - 30 * s, by), (bx + 30 * s, by), (bx + 22 * s, by + 10 * s), (bx - 22 * s, by + 10 * s)], fill=(60, 35, 25))
        for k in range(3):
            ox = bx - 18 * s + k * 16 * s
            d.polygon([(ox, by - 2), (ox, by - 55 * s), (ox + 14 * s, by - 50 * s), (ox + 15 * s, by - 4)], fill=(170, 70, 35))
    a = np.asarray(im).astype(float) / 255.0
    a = gaussian_filter(a, (0.7, 0.7, 0)) * (1 + 0.04 * _n((H_, W_), 1, False)[..., None])
    _save(a, "tranh_phong_canh.png")


def gach_do():
    """gạch đỏ (gạch lá nem / gạch tàu) lát nền bếp: 4 x 4 viên 30 cm, mạch vữa xám, sứt mẻ, loang dầu mỡ"""
    N, k = 512, 4
    y, x = np.mgrid[0:N, 0:N]
    o = N // k
    a = np.zeros((N, N, 3))
    for i in range(k):
        for j in range(k):
            c = np.array([0.62, 0.28, 0.18]) * rng.uniform(0.85, 1.12)
            a[i * o:(i + 1) * o, j * o:(j + 1) * o] = c
    a *= (1 + 0.08 * _n((N, N), 6) + 0.05 * _n((N, N), 1.2))[..., None]
    mach = ((x % o) < 5) | ((y % o) < 5)
    a = np.where(mach[..., None], np.array([0.42, 0.4, 0.36]) * (1 + 0.1 * _n((N, N), 1)[..., None]), a)
    mo = np.clip(_n((N, N), 30) * 0.5 - 0.3, 0, 1)                              # vệt dầu mỡ, bẩn
    a = a * (1 - 0.3 * mo[..., None])
    _save(a, "gach_do.png")


def lich_ban_tho():
    """giấy đỏ chữ Phúc (thư pháp Việt) treo tường"""
    im = Image.new("RGB", (256, 512), (170, 20, 20))
    d = ImageDraw.Draw(im)
    d.rectangle([12, 12, 243, 499], outline=(230, 190, 60), width=6)
    d.text((128, 230), "Phúc", font=_serif(62), fill=(240, 200, 70), anchor="mm")
    d.text((128, 380), "AN KHANG", font=_serif(26), fill=(240, 200, 70), anchor="mm")
    _save(np.asarray(im).astype(float) / 255.0, "tranh_do.png")


def noi_that():
    """texture nội thất nhà bà (sạch hơn mặt ngoài): vôi vàng trong nhà, vôi xanh bếp, trần vôi trắng,
    gạch men trắng 20 cm ốp bếp, vải rèm hoa nhí"""
    N = 512
    y, x = np.mgrid[0:N, 0:N] / N
    def voi(base, ten, moc=0.0):
        l = _n((N, N), 50) * 0.6 + _n((N, N), 10) * 0.3 + _n((N, N), 1.2) * 0.12
        a = np.array(base)[None, None, :] * (1 + 0.035 * l[..., None])
        # vệt chổi quét vôi ngang rất nhẹ
        a *= (1 + 0.012 * gaussian_filter(rng.normal(0, 1, (N, N)), (0.6, 25), mode="wrap") / 0.05)[..., None] ** 0
        if moc:
            m = np.clip(_n((N, N), 6) - 2.6, 0, 1) * moc
            a = a * (1 - m[..., None]) + np.array([0.45, 0.42, 0.36]) * m[..., None]
        _save(a, ten)
    voi([0.93, 0.85, 0.64], "voi_vang_trong.png", 0.3)
    voi([0.72, 0.84, 0.8], "voi_xanh_bep.png", 0.5)
    voi([0.92, 0.91, 0.87], "tran_voi.png")
    # gạch men 20 cm (512 px = 1 m -> 5 viên), mạch xám, men hơi lệch màu từng viên
    o = N // 5
    a = np.zeros((N, N, 3))
    for i in range(5):
        for j in range(5):
            a[i * o:(i + 1) * o, j * o:(j + 1) * o] = np.array([0.93, 0.93, 0.9]) * rng.uniform(0.96, 1.02)
    a *= (1 + 0.015 * _n((N, N), 4))[..., None]
    xx, yy = np.mgrid[0:N, 0:N]
    mach = ((xx % o) < 3) | ((yy % o) < 3)
    a = np.where(mach[..., None], np.array([0.62, 0.6, 0.56]), a)
    _save(a, "gach_men_bep.png")
    # vải rèm hoa nhí: nền đỏ trầm, hoa 5 cánh vàng / trắng
    im = Image.new("RGB", (256, 256), (150, 45, 50))
    d = ImageDraw.Draw(im)
    for k in range(60):
        cx, cy = int(rng.integers(0, 256)), int(rng.integers(0, 256))
        mau = [(235, 200, 90), (240, 235, 220), (90, 140, 80)][k % 3]
        for a_ in range(5):
            ang = a_ * 2 * np.pi / 5
            px, py = cx + np.cos(ang) * 5, cy + np.sin(ang) * 5
            d.ellipse([px - 4, py - 4, px + 4, py + 4], fill=mau)
        d.ellipse([cx - 2, cy - 2, cx + 2, cy + 2], fill=(200, 120, 40))
    _save(gaussian_filter(np.asarray(im).astype(float) / 255.0, (0.6, 0.6, 0)), "rem_hoa.png")


def vua_vang_nhat():
    """vữa vàng nhạt cho tầng trệt nhà bà, cùng màu với mặt tiền Tripo phía trên (trung vị màu tường Tripo ~ 190,178,131):
    đổi màu vua_vang.png theo độ sáng, giữ nguyên các mảng tróc lộ vữa xám (độ bão hoà thấp)"""
    a = np.asarray(Image.open(os.path.join(OUT, "vua_vang.png")).convert("RGB")).astype(float) / 255.0
    lum = a @ np.array([0.3, 0.55, 0.15])
    mx_, mn_ = a.max(2), a.min(2)
    sat = (mx_ - mn_) / np.maximum(mx_, 1e-4)
    w = np.clip((sat - 0.15) / 0.2, 0, 1)[..., None]
    dich = np.array([190, 178, 131]) / 255.0 * (lum / np.median(lum))[..., None]
    _save(w * dich + (1 - w) * a, "vua_vang_nhat.png")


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
anh_gia_dinh(); lich_bloc(); tranh_phong_canh(); gach_do(); noi_that(); vua_vang_nhat()
print("xong", sorted(os.listdir(OUT)))
