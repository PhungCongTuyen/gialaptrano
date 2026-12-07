# -*- coding: utf-8 -*-
"""Vẽ texture tờ "Quyết định chấm dứt hợp đồng lao động" (A4, 1024 x 1448) cho tờ giấy giám đốc đưa ở intro.

Chạy:  python tools/tao_giay_thoi_viec.py   ->  textures/giay/giay_thoi_viec.png
Thể thức văn bản hành chính VN: tên cơ quan + số hiệu bên trái, quốc hiệu - tiêu ngữ bên phải, địa danh ngày
tháng, tên loại văn bản, căn cứ, các điều, nơi nhận, chức vụ + chữ ký + con dấu đỏ đè lên chữ ký.
Tên công ty, người ký là tên bịa. Cần font Liberation Serif (giống Times New Roman, đủ dấu tiếng Việt).
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter, ImageFont

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(GOC, "textures", "giay", "giay_thoi_viec.png")
FONT_DIR = "/usr/share/fonts/truetype/liberation/"
W, H = 1024, 1448
LE = 92          # lề trái / phải (px), ~1,9 cm trên giấy A4 thật

random.seed(14)


def f(kieu, co):
    ten = {"r": "LiberationSerif-Regular.ttf", "b": "LiberationSerif-Bold.ttf",
           "i": "LiberationSerif-Italic.ttf", "bi": "LiberationSerif-BoldItalic.ttf"}[kieu]
    return ImageFont.truetype(FONT_DIR + ten, co)


im = Image.new("RGB", (W, H), (247, 246, 241))
# giấy in: hơi ngả, có vân mờ
nen = Image.effect_noise((W, H), 6).convert("L")
im = Image.composite(im, Image.new("RGB", (W, H), (238, 236, 229)), nen.point(lambda v: 255 - max(0, v - 120)))
d = ImageDraw.Draw(im)
MUC = (28, 28, 34)


def giua(text, font, cx, y, mau=MUC, gach=False):
    w = d.textlength(text, font=font)
    d.text((cx - w / 2, y), text, font=font, fill=mau)
    if gach:
        h = font.size
        d.line((cx - w * 0.32, y + h + 4, cx + w * 0.32, y + h + 4), fill=mau, width=2)
    return y + font.size + 6


def doan(text, font, x, y, rong, gian=1.28, thut=0, mau=MUC, can_deu=True):
    """xuống dòng theo bề rộng, căn đều hai bên (văn bản hành chính)"""
    tu = text.split()
    dong, cur = [], []
    for t in tu:
        thu = " ".join(cur + [t])
        if d.textlength(thu, font=font) + (thut if not dong else 0) > rong and cur:
            dong.append(cur)
            cur = [t]
        else:
            cur.append(t)
    if cur:
        dong.append(cur)
    for i, ws in enumerate(dong):
        x0 = x + (thut if i == 0 else 0)
        rr = rong - (thut if i == 0 else 0)
        if can_deu and i < len(dong) - 1 and len(ws) > 1:
            tong = sum(d.textlength(w_, font=font) for w_ in ws)
            gap = (rr - tong) / (len(ws) - 1)
            xx = x0
            for w_ in ws:
                d.text((xx, y), w_, font=font, fill=mau)
                xx += d.textlength(w_, font=font) + gap
        else:
            d.text((x0, y), " ".join(ws), font=font, fill=mau)
        y += int(font.size * gian)
    return y


# ---- đầu văn bản: hai cột
cot_t, cot_p = LE + 175, W - LE - 245
y = 70
y1 = giua("CÔNG TY CP CÔNG NGHỆ", f("r", 21), cot_t, y)
y1 = giua("TRƯỜNG AN", f("b", 22), cot_t, y1, gach=True)
y1 = giua("Số: 127/2026/QĐ-TA", f("r", 21), cot_t, y1 + 14)
y2 = giua("CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM", f("b", 21), cot_p, y)
y2 = giua("Độc lập - Tự do - Hạnh phúc", f("b", 22), cot_p, y2, gach=True)
y2 = giua("Hà Nội, ngày 14 tháng 11 năm 2026", f("i", 21), cot_p, y2 + 14)
y = max(y1, y2) + 46

# ---- tên loại văn bản
y = giua("QUYẾT ĐỊNH", f("b", 34), W / 2, y)
y = giua("Về việc chấm dứt hợp đồng lao động", f("b", 24), W / 2, y + 2, gach=True)
y += 30
y = giua("GIÁM ĐỐC CÔNG TY CỔ PHẦN CÔNG NGHỆ TRƯỜNG AN", f("b", 22), W / 2, y)
y += 18

R = f("r", 22)
B = f("b", 22)
rong = W - 2 * LE
for cc in ["Căn cứ Bộ luật Lao động số 45/2019/QH14 ngày 20 tháng 11 năm 2019;",
           "Căn cứ Điều 42 Bộ luật Lao động về nghĩa vụ của người sử dụng lao động trong trường hợp thay đổi cơ cấu, công nghệ;",
           "Căn cứ Phương án sử dụng lao động khi đưa hệ thống trí tuệ nhân tạo vào vận hành đã được Hội đồng quản trị thông qua;",
           "Xét đề nghị của Trưởng phòng Hành chính - Nhân sự,"]:
    y = doan(cc, f("i", 22), LE, y, rong, thut=40)
y += 14
y = giua("QUYẾT ĐỊNH:", f("b", 25), W / 2, y)
y += 12


def dieu(so, noi_dung):
    global y
    tieu = "Điều %d. " % so
    w0 = d.textlength(tieu, font=B)
    d.text((LE + 40, y), tieu, font=B, fill=MUC)
    # dòng đầu nối tiếp sau "Điều n." rồi các dòng sau về lề
    y = doan(noi_dung, R, LE, y, rong, thut=40 + w0)
    y += 8


dieu(1, "Chấm dứt hợp đồng lao động đối với nhân viên mã số VH-0217, Phòng Vận hành, kể từ ngày ký Quyết định này.")
dieu(2, "Lý do: thay đổi cơ cấu, công nghệ - công việc của vị trí đã được hệ thống AI của Công ty đảm nhận.")
dieu(3, "Người lao động được thanh toán tiền lương những ngày làm việc trong tháng, trợ cấp mất việc làm theo quy định và có trách nhiệm bàn giao công việc, tài sản trước ngày nghỉ.")
dieu(4, "Phòng Hành chính - Nhân sự, Phòng Kế toán, Phòng Vận hành và người lao động có tên tại Điều 1 chịu trách nhiệm thi hành Quyết định này.")

# ---- nơi nhận (trái) + chữ ký (phải)
y += 30
yk = y
d.text((LE, y), "Nơi nhận:", font=f("bi", 19), fill=MUC)
for i, t in enumerate(["- Như Điều 4;", "- Lưu: VT, HCNS."]):
    d.text((LE, y + 28 + i * 24), t, font=f("r", 18), fill=MUC)
cx = W - LE - 190
giua("GIÁM ĐỐC", f("b", 24), cx, yk)

# chữ ký mực xanh: nét lượn nối nhau
ky = Image.new("RGBA", (W, H), (0, 0, 0, 0))
dk = ImageDraw.Draw(ky)
pts = []
x0, y0 = cx - 120, yk + 118
for k in range(90):
    t = k / 89
    pts.append((x0 + 240 * t + 18 * math.sin(t * 19), y0 - 30 * math.sin(t * 7.5) * (1 - t * 0.5) - 25 * t + 10 * math.cos(t * 23)))
dk.line(pts, fill=(28, 46, 140, 235), width=4, joint="curve")
dk.line([(x0 + 30, y0 + 14), (x0 + 205, y0 - 26)], fill=(28, 46, 140, 220), width=3)

# con dấu đỏ tròn: viền đôi, chữ chạy vòng, ngôi sao giữa, đè lên chữ ký (lệch trái như dấu thật)
dau = Image.new("RGBA", (260, 260), (0, 0, 0, 0))
dd = ImageDraw.Draw(dau)
DO = (200, 28, 36, 215)
dd.ellipse((8, 8, 252, 252), outline=DO, width=7)
dd.ellipse((26, 26, 234, 234), outline=DO, width=3)
dd.ellipse((72, 72, 188, 188), outline=DO, width=3)
vong = "CÔNG TY CỔ PHẦN CÔNG NGHỆ TRƯỜNG AN * HÀ NỘI * "
fv = f("b", 19)
for i, ch in enumerate(vong):
    a = -math.pi / 2 + 2 * math.pi * i / len(vong)
    lop = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
    ImageDraw.Draw(lop).text((20, 20), ch, font=fv, fill=DO, anchor="mm")
    lop = lop.rotate(-math.degrees(a) - 90, resample=Image.BICUBIC)
    r_ = 103
    dau.alpha_composite(lop, (int(130 + r_ * math.cos(a) - 20), int(130 + r_ * math.sin(a) - 20)))
sao = [(130 + 34 * math.cos(-math.pi / 2 + k * math.pi / 5) * (1 if k % 2 == 0 else 0.42),
        130 + 34 * math.sin(-math.pi / 2 + k * math.pi / 5) * (1 if k % 2 == 0 else 0.42)) for k in range(10)]
dd.polygon(sao, fill=DO)
# mực dấu không đều: chỗ đậm chỗ nhạt
mask = Image.effect_noise((260, 260), 60).convert("L").point(lambda v: 255 if v > 70 else 120)
a_ = dau.split()[3]
dau.putalpha(Image.composite(a_, a_.point(lambda v: v // 2), mask))
dau = dau.rotate(-11, resample=Image.BICUBIC).resize((206, 206), Image.LANCZOS)
ky.alpha_composite(dau, (int(cx - 215), int(yk + 34)))   # dấu đè 1/3 trái chữ ký, không che tên người ký
im = im.convert("RGBA")
im.alpha_composite(ky)
d = ImageDraw.Draw(im)
giua("Phạm Quốc Hưng", f("b", 23), cx, yk + 215)

im = im.convert("RGB").filter(ImageFilter.GaussianBlur(0.35))
os.makedirs(os.path.dirname(OUT), exist_ok=True)
im.save(OUT, optimize=True)
print("ghi", OUT, im.size)
