# -*- coding: utf-8 -*-
"""Texture cho phòng trọ (PIL + numpy): gạch lát 40x40, tường vàng ố, ga giường hoa, rèm,
vải tủ, màn hình game, lịch treo tường, áp phích. Chạy: python3 tools/tao_texture_phong_tro.py"""
import os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy.ndimage import gaussian_filter

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(GOC, "textures", "phong_tro")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(2026)


def _font(sz, bold=False):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if bold else ""),
              "C:/Windows/Fonts/arial%s.ttf" % ("bd" if bold else "")]:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()


def _save(a, name):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name))


def _noise(shape, s, amp=1.0):
    return gaussian_filter(rng.normal(0, 1, shape), s) * amp


def gach_lat():
    """2 x 2 viên gạch men 40 cm (ảnh 1024 = 0,8 m): kem vân đá nhạt, ron xám, chỗ mòn ố"""
    N = 1024
    t = N // 2
    img = np.zeros((N, N, 3))
    base = np.array([0.86, 0.82, 0.74])
    for i in range(2):
        for j in range(2):
            v = _noise((t, t), 18, 1) * 0.04 + _noise((t, t), 3, 1) * 0.015
            vein = np.abs(np.sin((np.mgrid[0:t, 0:t][0] * 0.02 + np.mgrid[0:t, 0:t][1] * 0.013 + _noise((t, t), 25, 30)) )) ** 12 * 0.05
            tile = base * (1 + v[..., None]) - vein[..., None]
            tile *= 1.0 + rng.uniform(-0.03, 0.03)
            img[i * t:(i + 1) * t, j * t:(j + 1) * t] = tile
    g = 6
    for k in range(0, N + 1, t):
        img[max(0, k - g // 2):k + g // 2, :] = [0.48, 0.46, 0.42]
        img[:, max(0, k - g // 2):k + g // 2] = [0.48, 0.46, 0.42]
    dirt = np.clip(_noise((N, N), 60, 1), 0, None) * 0.12
    img *= (1 - dirt[..., None])
    _save(img, "gach_lat.png")


def tuong_vang():
    """tường sơn vàng kem cũ (ảnh 1024 = 2 m): loang màu, vết ố nước từ chân tường, vệt nứt chân chim"""
    N = 1024
    y = np.linspace(0, 1, N)[:, None] * np.ones((1, N))     # 0 = trên, 1 = dưới
    img = np.ones((N, N, 3)) * np.array([0.86, 0.79, 0.58])
    img *= (1 + _noise((N, N), 40, 1)[..., None] * 0.05 + _noise((N, N), 4, 1)[..., None] * 0.015)
    # ố nước chân tường: vệt nâu xám loang lên ~25 cm, mép răng cưa
    edge = 0.86 + _noise((1, N), 12, 1)[0] * 0.06
    damp = np.clip((y - edge[None, :]) * 9, 0, 1)
    img = img * (1 - damp[..., None] * 0.35) + np.array([0.45, 0.38, 0.25]) * damp[..., None] * 0.3
    # vết mốc lốm đốm
    spots = np.clip(_noise((N, N), 6, 1) - 1.4, 0, None) * (y > 0.6)
    img *= (1 - np.clip(spots, 0, 0.4)[..., None])
    im = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(im)
    for _ in range(5):
        x, yy = rng.uniform(0, N), rng.uniform(0.2 * N, 0.7 * N)
        for _ in range(int(rng.integers(6, 14))):
            nx, ny = x + rng.uniform(-30, 30), yy + rng.uniform(5, 30)
            d.line([(x, yy), (nx, ny)], fill=(120, 105, 75), width=1)
            x, yy = nx, ny
    im.save(os.path.join(OUT, "tuong_vang.png"))


def ga_hoa():
    """ga giường cotton hoa nhí hồng / xanh trên nền trắng ngà (ảnh 512 = 0,5 m)"""
    N = 512
    im = Image.new("RGB", (N, N), (232, 226, 214))
    d = ImageDraw.Draw(im)
    for _ in range(90):
        x, y = rng.uniform(0, N), rng.uniform(0, N)
        c = [(214, 120, 140), (120, 160, 205), (230, 170, 90)][int(rng.integers(0, 3))]
        r = rng.uniform(6, 11)
        for k in range(5):
            a = k * 2 * math.pi / 5 + rng.uniform(0, 1)
            cx, cy = x + math.cos(a) * r * 0.7, y + math.sin(a) * r * 0.7
            for ox in (-N, 0, N):
                for oy in (-N, 0, N):
                    d.ellipse([cx - r * 0.5 + ox, cy - r * 0.5 + oy, cx + r * 0.5 + ox, cy + r * 0.5 + oy], fill=c)
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                d.ellipse([x - 3 + ox, y - 3 + oy, x + 3 + ox, y + 3 + oy], fill=(245, 220, 120))
        lx, ly = x + rng.uniform(-14, 14), y + rng.uniform(-14, 14)
        d.ellipse([lx - 6, ly - 3, lx + 6, ly + 3], fill=(110, 160, 100))
    im = im.filter(ImageFilter.GaussianBlur(0.6))
    im.save(os.path.join(OUT, "ga_hoa.png"))


def rem():
    """rèm vải kẻ caro xanh nhạt đã bạc màu"""
    N = 512
    x = np.arange(N)
    a = ((x // 32) % 2)[None, :] * 0.5 + ((x // 32) % 2)[:, None] * 0.5
    img = np.ones((N, N, 3)) * np.array([0.72, 0.8, 0.82])
    img -= a[..., None] * np.array([0.18, 0.12, 0.08])
    img *= (1 + _noise((N, N), 2, 1)[..., None] * 0.03)
    _save(img, "rem.png")


def vai_tu():
    """vải tủ quần áo khung sắt: nền xanh than in hoạ tiết hình học nhạt"""
    N = 512
    im = Image.new("RGB", (N, N), (38, 52, 78))
    d = ImageDraw.Draw(im)
    for i in range(0, N, 64):
        for j in range(0, N, 64):
            d.rectangle([i + 8, j + 8, i + 56, j + 56], outline=(70, 90, 120), width=3)
            d.ellipse([i + 26, j + 26, i + 38, j + 38], fill=(90, 110, 140))
    im.save(os.path.join(OUT, "vai_tu.png"))


def man_hinh_game():
    """màn hình 16:10 đang mở một game nhập vai góc nhìn từ trên (tự vẽ, không thương hiệu)"""
    Wd, Ht = 1024, 640
    im = Image.new("RGB", (Wd, Ht), (40, 90, 50))
    d = ImageDraw.Draw(im)
    for _ in range(400):
        x, y = rng.uniform(0, Wd), rng.uniform(0, Ht)
        g = int(rng.uniform(60, 120))
        d.ellipse([x, y, x + 18, y + 12], fill=(30, g, 40))
    d.polygon([(0, 380), (300, 300), (620, 420), (1024, 330), (1024, 460), (600, 520), (0, 500)], fill=(150, 130, 90))   # đường đất
    d.rectangle([0, 0, Wd, 60], fill=(15, 18, 25))
    for k, c in enumerate(((200, 40, 40), (40, 90, 200))):
        d.rectangle([20, 14 + k * 20, 20 + 260, 26 + k * 20], fill=(50, 50, 55))
        d.rectangle([20, 14 + k * 20, 20 + int(260 * (0.7 - 0.3 * k)), 26 + k * 20], fill=c)
    d.rectangle([Wd - 210, Ht - 210, Wd - 10, Ht - 10], fill=(20, 30, 25), outline=(180, 170, 120), width=3)   # bản đồ nhỏ
    d.ellipse([Wd - 120, Ht - 120, Wd - 108, Ht - 108], fill=(240, 220, 60))
    for i in range(6):
        d.rectangle([330 + i * 62, Ht - 70, 380 + i * 62, Ht - 20], fill=(30, 30, 35), outline=(160, 150, 110), width=2)
    d.ellipse([480, 330, 520, 380], fill=(230, 200, 150))
    d.rectangle([488, 360, 512, 400], fill=(60, 80, 160))
    im.save(os.path.join(OUT, "man_hinh_game.png"))


def lich():
    """lịch treo tường kiểu bloc: tranh phong cảnh trên, bảng ngày dưới (số giả)"""
    Wd, Ht = 400, 600
    im = Image.new("RGB", (Wd, Ht), (240, 236, 228))
    d = ImageDraw.Draw(im)
    for y in range(0, 300):
        t = y / 300
        d.line([(0, y), (Wd, y)], fill=(int(120 + 100 * t), int(170 + 40 * t), int(210 - 40 * t)))
    d.polygon([(0, 300), (120, 170), (220, 260), (320, 150), (400, 230), (400, 300)], fill=(60, 110, 70))
    f = _font(26, True)
    d.text((Wd / 2, 330), "THÁNG 11", font=f, fill=(180, 30, 30), anchor="mm")
    f2 = _font(18)
    for i in range(30):
        r, c = divmod(i, 7)
        d.text((40 + c * 52, 380 + r * 40), str(i + 1), font=f2, fill=(200, 40, 40) if c == 6 else (40, 40, 40), anchor="mm")
    im.save(os.path.join(OUT, "lich.png"))


def ap_phich():
    """áp phích giải đấu game tự vẽ (không tên thật)"""
    Wd, Ht = 400, 560
    im = Image.new("RGB", (Wd, Ht), (20, 16, 40))
    d = ImageDraw.Draw(im)
    for k in range(40):
        a = rng.uniform(0, 2 * math.pi)
        d.line([(200, 260), (200 + math.cos(a) * 400, 260 + math.sin(a) * 400)], fill=(int(rng.uniform(60, 140)), 30, int(rng.uniform(100, 200))), width=3)
    d.ellipse([130, 170, 270, 350], fill=(230, 140, 40))
    d.polygon([(200, 120), (250, 230), (150, 230)], fill=(250, 210, 80))
    d.text((200, 450), "ĐẤU TRƯỜNG", font=_font(40, True), fill=(250, 230, 120), anchor="mm")
    d.text((200, 500), "MÙA GIẢI 7", font=_font(24), fill=(220, 220, 240), anchor="mm")
    im.save(os.path.join(OUT, "ap_phich.png"))


if __name__ == "__main__":
    gach_lat(); tuong_vang(); ga_hoa(); rem(); vai_tu(); man_hinh_game(); lich(); ap_phich()
    print("xong:", sorted(os.listdir(OUT)))
