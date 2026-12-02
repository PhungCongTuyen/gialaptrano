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


def bien_so_nha(so="9", ten="bien_so_nha.png"):
    """biển số nhà men xanh dương, viền trắng (512 x 320)"""
    im = Image.new("RGB", (512, 320), (18, 62, 150))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([10, 10, 501, 309], radius=26, outline=(235, 238, 240), width=10)
    f1, f2 = _font(150, True), _font(40, True)
    d.text((256, 140), so, fill=(240, 242, 244), font=f1, anchor="mm")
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
    _save(a, ten)


def gach_op():
    """gạch men ốp mặt tiền 20 x 40 cm màu kem (1 x 1 m = 512 px), mạch vữa xám, viên lệch tông, ố bẩn, vài viên nứt"""
    N = 512
    img = np.zeros((N, N, 3))
    vh, vw = N // 5, N // 2.5            # 20 cm cao, 40 cm rộng
    base = np.array([0.86, 0.8, 0.66])
    yy, xx = np.mgrid[0:N, 0:N]
    hang = (yy // vh).astype(int)
    lech = (hang % 2) * (vw / 2)
    cot = ((xx + lech) // vw).astype(int)
    idx = hang * 7 + cot
    tong = rng.normal(0, 0.035, 200)[idx % 200]
    img[:] = base
    img *= (1 + tong)[..., None]
    img *= (1 + 0.025 * _n((N, N), 3))[..., None]
    # bóng men: dải sáng nhẹ theo từng viên
    fy = (yy % vh) / vh
    img *= (1 + 0.04 * np.exp(-((fy - 0.3) ** 2) / 0.02))[..., None]
    mach = ((yy % vh) < 3) | (((xx + lech) % vw) < 3)
    img[mach] = np.array([0.52, 0.5, 0.46])
    # ố bẩn chảy dọc + bụi mạch
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (40, 2), mode="wrap")
    v = np.clip(v / v.std() * 0.35 - 0.2, 0, 1)
    img = img * (1 - 0.25 * v[..., None]) + np.array([0.35, 0.32, 0.26]) * 0.25 * v[..., None]
    # vài vết nứt mảnh
    im = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    for k in range(3):
        x, y = rng.uniform(0, N), rng.uniform(0, N)
        pts = [(x, y)]
        for _ in range(6):
            x += rng.uniform(-14, 14); y += rng.uniform(4, 18)
            pts.append((x, y))
        d.line(pts, fill=(90, 84, 72), width=1)
    im.save(os.path.join(OUT, "gach_op.png"))


def son_hong():
    """sơn nước hồng phấn đã phai 2 x 2 m: loang, vệt mưa đen dưới gờ, vết rạn chân chim"""
    N = 1024
    base = np.array([0.86, 0.7, 0.66])
    img = base[None, None, :] * (1.0 + 0.06 * (_n((N, N), 60) + 0.4 * _n((N, N), 8)))[..., None]
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (90, 3), mode="wrap")
    v = np.clip(v / v.std() * 0.3 - 0.2, 0, 1) ** 1.3
    img = img * (1 - 0.3 * v[..., None]) + np.array([0.3, 0.28, 0.27]) * 0.3 * v[..., None]
    phai = np.clip(_n((N, N), 80) * 0.5, 0, 1)
    img = img * (1 - 0.2 * phai[..., None]) + np.array([0.9, 0.86, 0.8]) * 0.2 * phai[..., None]
    im = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    for k in range(10):
        x, y = rng.uniform(0, N), rng.uniform(0, N)
        for _ in range(5):
            a = rng.uniform(0, 6.28); L = rng.uniform(8, 30)
            x2, y2 = x + np.cos(a) * L, y + np.sin(a) * L
            d.line([(x, y), (x2, y2)], fill=(150, 118, 110), width=1)
            x, y = x2, y2
    im.save(os.path.join(OUT, "son_hong.png"))


def quang_cao_tuong():
    """chữ phun sơn quảng cáo trên tường hồi (RGBA 1024 x 512): khoan cắt bê tông + số điện thoại giả"""
    im = Image.new("RGBA", (1024, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f1, f2 = _font(84, True), _font(118, True)
    d.text((512, 150), "KHOAN CẮT BÊ TÔNG", fill=(25, 25, 25, 235), font=f1, anchor="mm")
    d.text((512, 340), "0912 xxx xxx", fill=(170, 20, 15, 235), font=f2, anchor="mm")
    a = np.asarray(im).astype(float) / 255.0
    # phun sơn: mép nhoè, chỗ đậm chỗ nhạt, vết chảy
    al = gaussian_filter(a[..., 3], 1.6)
    al *= np.clip(0.75 + 0.35 * _n(al.shape, 6, False), 0.3, 1.0)
    chay = np.zeros_like(al)
    for x in rng.integers(0, 1024, 40):
        y0 = int(rng.integers(100, 400)); L = int(rng.integers(20, 90))
        if al[y0, x] > 0.5:
            chay[y0:y0 + L, x:x + 3] = np.linspace(0.8, 0, min(L, 512 - y0))[:, None]
    al = np.clip(np.maximum(al, chay), 0, 1)
    a[..., 3] = al
    Image.fromarray((a * 255).astype(np.uint8)).save(os.path.join(OUT, "quang_cao_tuong.png"))


voi_xanh(); bien_so_nha()
def bien_cho():
    """biển tôn vàng chữ đỏ 'NHÀ CÓ CHÓ DỮ' (512 x 340), gỉ góc"""
    im = Image.new("RGB", (512, 340), (232, 205, 40))
    d = ImageDraw.Draw(im)
    d.rectangle([8, 8, 503, 331], outline=(170, 20, 15), width=8)
    f = _font(78, True)
    d.text((256, 115), "NHÀ CÓ", fill=(175, 18, 12), font=f, anchor="mm")
    d.text((256, 230), "CHÓ DỮ", fill=(175, 18, 12), font=f, anchor="mm")
    a = np.asarray(im).astype(float) / 255.0
    H, W = a.shape[:2]
    a *= (1 + 0.06 * _n((H, W), 15, False))[..., None]
    gi = _n((H, W), 5, False) + np.clip(1.5 - np.minimum.reduce([np.mgrid[0:H, 0:W][1], np.mgrid[0:H, 0:W][0], W - 1 - np.mgrid[0:H, 0:W][1], H - 1 - np.mgrid[0:H, 0:W][0]]) / 25.0, 0, 3)
    m = gi > 2.2
    a[m] = a[m] * 0.35 + np.array([0.42, 0.22, 0.1]) * 0.65
    _save(a, "bien_cho.png")


gach_op(); son_hong(); quang_cao_tuong(); bien_so_nha("11", "bien_so_nha_11.png")
bien_cho()


# ---------------------------------------------------------------- quán photocopy (nhà thứ 4 cùng dãy)
FB = "/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf"


def _mf(sz, w=700):
    try:
        f = ImageFont.truetype(FB, sz)
        f.set_variation_by_axes([w])
        return f
    except Exception:
        return _font(sz, w >= 600)


def _cu(a, ten, ri=8.0):
    """làm cũ ảnh biển: bạc màu loang, bụi bám mép, vệt mưa nhẹ"""
    H, W = a.shape[:2]
    a = a * (1 + 0.06 * _n((H, W), 25, False))[..., None]
    v = gaussian_filter(rng.normal(0, 1, (H, W)), (H / 6, 2), mode="reflect")
    v = np.clip(v / v.std() * 0.3 - 0.15, 0, 1)
    a = a * (1 - 0.18 * v[..., None])
    _save(a, ten)


def bien_photo():
    """biển hiệu chính 4,2 x 1,1 m: nền xanh dương, PHOTO COPY trắng lớn, dịch vụ vàng, số điện thoại giả"""
    W, H = 2048, 536
    im = Image.new("RGB", (W, H), (16, 72, 168))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W - 1, 22], fill=(240, 200, 40))
    d.rectangle([0, H - 23, W - 1, H - 1], fill=(240, 200, 40))
    d.text((W / 2, 175), "PHOTO COPY", fill=(255, 255, 255), font=_mf(196, 800), anchor="mm")
    d.text((W / 2, 335), "IN MÀU  ·  SCAN  ·  ÉP PLASTIC  ·  ĐÓNG GÁY  ·  IN ẢNH THẺ", fill=(255, 214, 60), font=_mf(66, 700), anchor="mm")
    d.text((W / 2, 445), "Nhận đánh máy vi tính, in tài liệu, hồ sơ xin việc  —  ĐT: 0912 xxx xxx", fill=(235, 240, 250), font=_mf(46, 600), anchor="mm")
    _cu(np.asarray(im).astype(float) / 255.0, "bien_photo.png")


def bien_vay():
    """biển vẫy dọc đỏ treo trên trụ: P H O T O"""
    W, H = 256, 1024
    im = Image.new("RGB", (W, H), (196, 28, 30))
    d = ImageDraw.Draw(im)
    d.rectangle([10, 10, W - 11, H - 11], outline=(255, 230, 120), width=8)
    for k, ch in enumerate("PHOTO"):
        d.text((W / 2, 120 + k * 175), ch, fill=(255, 255, 255), font=_mf(150, 800), anchor="mm")
    _cu(np.asarray(im).astype(float) / 255.0, "bien_vay.png")


def bang_gia():
    """bảng giá dán tường (giấy trắng in, hơi ố)"""
    W, H = 768, 1024
    im = Image.new("RGB", (W, H), (246, 244, 236))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W - 1, 150], fill=(16, 72, 168))
    d.text((W / 2, 78), "BẢNG GIÁ", fill=(255, 255, 255), font=_mf(84, 800), anchor="mm")
    dong = [("Photo A4 (1 mặt)", "500đ"), ("Photo A4 (2 mặt)", "800đ"), ("Photo A3", "1.500đ"), ("In đen trắng", "1.000đ"),
            ("In màu A4", "3.000đ"), ("Scan / trang", "2.000đ"), ("Ép plastic A4", "5.000đ"), ("Đóng gáy lò xo", "15.000đ"),
            ("Ảnh thẻ 3x4 (6 ảnh)", "25.000đ"), ("Đánh máy / trang", "10.000đ")]
    f = _mf(38, 600)
    for k, (ten, gia) in enumerate(dong):
        y = 200 + k * 78
        d.text((48, y), ten, fill=(30, 30, 34), font=f)
        d.text((W - 48, y), gia, fill=(190, 24, 24), font=f, anchor="ra")
        d.line([(48, y + 60), (W - 48, y + 60)], fill=(200, 200, 196), width=2)
    a = np.asarray(im).astype(float) / 255.0
    o = np.clip(_n((H, W), 60, False) * 0.5, 0, 1)
    a = a * (1 - 0.12 * o[..., None]) + np.array([0.75, 0.66, 0.42]) * 0.12 * o[..., None]
    _save(a, "bang_gia.png")


def standee():
    """biển chữ A đặt trên vỉa hè"""
    W, H = 512, 768
    im = Image.new("RGB", (W, H), (250, 250, 248))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W - 1, 170], fill=(196, 28, 30))
    d.text((W / 2, 90), "PHOTO", fill=(255, 255, 255), font=_mf(120, 800), anchor="mm")
    for k, t in enumerate(["IN MÀU", "ÉP PLASTIC", "ĐÓNG GÁY", "ẢNH THẺ", "SCAN"]):
        d.text((W / 2, 250 + k * 100), t, fill=(16, 72, 168), font=_mf(62, 700), anchor="mm")
    _cu(np.asarray(im).astype(float) / 255.0, "standee.png")


def son_kem():
    """sơn nước màu kem đã cũ 2 x 2 m: loang, vệt đen dưới gờ, vài mảng mốc"""
    N = 1024
    base = np.array([0.9, 0.84, 0.7])
    img = base[None, None, :] * (1.0 + 0.05 * (_n((N, N), 60) + 0.4 * _n((N, N), 8)))[..., None]
    v = gaussian_filter(rng.normal(0, 1, (N, N)), (90, 3), mode="wrap")
    v = np.clip(v / v.std() * 0.3 - 0.15, 0, 1) ** 1.3
    img = img * (1 - 0.28 * v[..., None]) + np.array([0.32, 0.3, 0.27]) * 0.28 * v[..., None]
    m = _n((N, N), 10) + _n((N, N), 30) * 0.7
    moc = np.clip((m - np.percentile(m, 97)) / 1.2, 0, 1) * 0.35
    img = img * (1 - moc[..., None]) + np.array([0.2, 0.22, 0.17]) * moc[..., None]
    _save(img, "son_kem.png")


bien_photo(); bien_vay(); bang_gia(); standee(); son_kem()
print("xong", sorted(os.listdir(OUT)))
