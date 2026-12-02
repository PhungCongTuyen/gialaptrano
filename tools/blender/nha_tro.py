# -*- coding: utf-8 -*-
# Nhà cấp 4 nhân vật chính thuê đầu game (ngay bên phải nhà bà chủ trọ). Chạy trong Blender:
#   exec(LIB); VP_NO_RUN = True; OUT = ".../models/nha"; exec(van_phong.py); exec(nha_tro.py)
# Toạ độ Blender: X = bề ngang (mặt tiền 4,0 m, tâm x = 0), mặt tiền ở y = 0 quay về -Y (ra phố), thân nhà kéo
# về +Y (sâu 12,8 m), Z lên. Sang Godot: (x, z, -y) -> mặt tiền quay về +Z, thân kéo về -Z.
#
# Nhà cấp 4 cũ trong phố Hà Nội, kẹp giữa hai nhà ống cao tầng:
#   - một tầng, tường gạch trát vữa quét vôi xanh ngọc đã bạc, chân tường xi măng ẩm mốc, thềm xi măng một bậc;
#   - tường mặt tiền xây cao che mái (tường chắn mái), đỉnh có gờ, hàng gạch bông gió thông hơi trên cửa;
#   - cửa đi sắt một cánh sơn xanh rêu (ô kính mờ, hoa sắt), cửa sổ kính mờ có song sắt hoa bên ngoài;
#   - mái hiên tôn nhỏ trên giá sắt, dây phơi khăn; đèn tuýp trần trụi trên cửa;
#   - công tơ điện, búi dây điện, biển số nhà men xanh;
#   - mái tôn dốc về sau, gạch / lốp xe chặn tôn, bồn nước inox trên giá sắt, ăng-ten xương cá;
#   - thùng xốp trồng hành, ghế nhựa đỏ, xô, chổi, dép trước cửa.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler

R = random.Random(9)
M.update({
    "VoiXanh": mat("VoiXanh", (0.6, 0.76, 0.74), 0.92),
    "XiMang": mat("XiMang", (0.6, 0.59, 0.56), 0.95),
    "VuaKem": mat("VuaKem", (0.88, 0.82, 0.68), 0.85),
    "SatXanh": mat("SatXanh", (0.1, 0.3, 0.24), 0.5, 0.6),
    "SatDen": mat("SatDen", (0.05, 0.05, 0.05), 0.5, 0.6),
    "SatGi": mat("SatGi", (0.3, 0.15, 0.08), 0.8, 0.3),
    "KinhMo": mat("KinhMo", (0.55, 0.62, 0.6), 0.35),
    "NenToi": mat("NenToi", (0.03, 0.03, 0.03), 0.9),
    "Ton": mat("Ton", (0.36, 0.47, 0.56), 0.55, 0.35),   # tôn xanh dương đã bạc
    "TonGi": mat("TonGi", (0.45, 0.3, 0.2), 0.8, 0.3),
    "Inox": mat("Inox", (0.78, 0.78, 0.8), 0.25, 1.0),
    "DayDien": mat("DayDien", (0.03, 0.03, 0.03), 0.6),
    "NhuaTrang": mat("NhuaTrang", (0.88, 0.88, 0.85), 0.5),
    "NhuaXam": mat("NhuaXam", (0.55, 0.56, 0.55), 0.5),
    "NhuaDo": mat("NhuaDo", (0.6, 0.05, 0.04), 0.4),
    "NhuaXanhDuong": mat("NhuaXanhDuong", (0.05, 0.18, 0.55), 0.4),
    "BienSoNha": mat("BienSoNha", (0.1, 0.25, 0.6), 0.5),
    "DenTuyp": mat("DenTuyp", (0.95, 0.97, 1.0), 0.3),
    "Xop": mat("Xop", (0.92, 0.92, 0.9), 0.9),
    "Dat": mat("Dat", (0.2, 0.13, 0.08), 0.95),
    "LaHanh": mat("LaHanh", (0.22, 0.5, 0.16), 0.6),
    "CaoSu": mat("CaoSu", (0.06, 0.06, 0.06), 0.9),
    "GachDo": mat("GachDo", (0.6, 0.28, 0.18), 0.9),
    "Tre": mat("Tre", (0.62, 0.52, 0.3), 0.7),
    "QuanAoTrang": mat("QuanAoTrang", (0.88, 0.88, 0.84), 0.95),
    "QuanAoXanh": mat("QuanAoXanh", (0.15, 0.3, 0.55), 0.95),
    "KhanHong": mat("KhanHong", (0.8, 0.45, 0.5), 0.95),
    "DepTo": mat("DepTo", (0.1, 0.25, 0.5), 0.6),
})

W = 4.0
HW = W / 2
DEP = 12.8
PT = 3.95          # đỉnh tường chắn mái mặt tiền
CHAN = 0.5         # chân tường xi măng
T = 0.2            # tường mặt tiền dày
# lỗ cửa đi / cửa sổ (x0, x1, z0, z1)
CUA = (0.1, 1.1, 0.15, 2.25)
SO = (-1.55, -0.45, 1.0, 2.1)
BG = (2.48, 2.76)  # dải gạch bông gió


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def _move(rows, off):
    for row in rows:
        for v in row:
            v.co += Vector(off)


def cot_tuong(p, x0, x1, z0, z1):
    """một mảng tường mặt tiền (chia chân tường xi măng nhô 2 cm và phần quét vôi)"""
    if z1 <= z0:
        return
    xm = p.bm("XiMang")
    vx = p.bm("VoiXanh")
    cx, w = (x0 + x1) / 2, x1 - x0
    if z0 < CHAN:
        zt = min(z1, CHAN)
        box(xm, (cx, (T - 0.02) / 2, (z0 + zt) / 2), (w, T + 0.02, zt - z0))
    if z1 > CHAN:
        zb = max(z0, CHAN)
        box(vx, (cx, T / 2, (zb + z1) / 2), (w, T, z1 - zb))


def ton_song(b, x0, x1, y0, y1, z0, z1, n=None, bien=0.022):
    """tấm tôn sóng: dải quad lượn sóng theo X, nghiêng từ (y0, z0) tới (y1, z1)"""
    n = n or max(4, int((x1 - x0) / 0.0381))
    for k in range(n):
        xa = x0 + (x1 - x0) * k / n
        xb = x0 + (x1 - x0) * (k + 1) / n
        za = bien * math.sin(k * math.pi / 2)
        zb = bien * math.sin((k + 1) * math.pi / 2)
        quad_uv(b, [(xa, y0, z0 + za), (xb, y0, z0 + zb), (xb, y1, z1 + zb), (xa, y1, z1 + za)])


def nha_tro():
    p = Prop("nha_tro")
    xm = p.bm("XiMang")
    kem = p.bm("VuaKem", bevel=0.01)

    # ---------------- thân nhà: hai tường hồi cao hơn mái (lộ khi nhà bên thấp), tường sau
    HH = 3.75
    box(xm, (-HW + 0.1, (T + DEP) / 2, HH / 2), (0.2, DEP - T, HH))
    box(xm, (HW - 0.1, (T + DEP) / 2, HH / 2), (0.2, DEP - T, HH))
    box(xm, (0, DEP - 0.1, HH / 2), (W - 0.4, 0.2, HH))
    box(kem, (-HW + 0.1, (T + DEP) / 2, HH + 0.03), (0.24, DEP - T - 0.02, 0.06))
    box(kem, (HW - 0.1, (T + DEP) / 2, HH + 0.03), (0.24, DEP - T - 0.02, 0.06))

    # ---------------- tường mặt tiền: các cột tường quanh lỗ cửa / cửa sổ (dải bông gió để trống)
    cot_tuong(p, -HW, SO[0], 0, PT)
    cot_tuong(p, SO[0], SO[1], 0, SO[2])
    cot_tuong(p, SO[0], SO[1], SO[3], BG[0])
    cot_tuong(p, SO[1], CUA[0], 0, BG[0])
    cot_tuong(p, CUA[0], CUA[1], CUA[3], BG[0])
    cot_tuong(p, CUA[1], HW, 0, PT)
    cot_tuong(p, SO[0], CUA[1], BG[1], PT)
    # bậu dưới lỗ cửa đi (ngưỡng xi măng)
    box(xm, ((CUA[0] + CUA[1]) / 2, T / 2, CUA[2] / 2), (CUA[1] - CUA[0], T, CUA[2]))
    # gờ đỉnh tường chắn mái + gờ chỉ ngang dưới đỉnh
    box(kem, (0, T / 2 - 0.02, PT + 0.05), (W - 0.02, T + 0.12, 0.1))
    box(kem, (0, -0.02, PT - 0.3), (W - 0.06, 0.06, 0.06))
    # dải gạch bông gió: khung ô vuông 20 cm, mỗi ô một hoa chữ thập, phía sau tối (gầm mái)
    bx0, bx1 = SO[0], CUA[1]
    quad_uv(p.bm("NenToi"), [(bx0, T * 0.6, BG[0]), (bx1, T * 0.6, BG[0]), (bx1, T * 0.6, BG[1]), (bx0, T * 0.6, BG[1])])
    bg = p.bm("VuaKem")
    n = int(round((bx1 - bx0) / 0.2))
    o = (bx1 - bx0) / n
    zc = (BG[0] + BG[1]) / 2
    hb = BG[1] - BG[0]
    for k in range(n + 1):
        box(bg, (bx0 + k * o, T * 0.4, zc), (0.03, T * 0.8, hb))
    for zz in (BG[0] + 0.015, BG[1] - 0.015):
        box(bg, ((bx0 + bx1) / 2, T * 0.4, zz), (bx1 - bx0, T * 0.8, 0.03))
    for k in range(n):
        cx = bx0 + (k + 0.5) * o
        box(bg, (cx, T * 0.3, zc), (0.018, T * 0.5, hb - 0.03), rot=(0, math.pi / 4, 0))
        box(bg, (cx, T * 0.3, zc), (0.018, T * 0.5, hb - 0.03), rot=(0, -math.pi / 4, 0))

    # ---------------- cửa đi: khung sắt, cánh sắt sơn xanh rêu, ô kính mờ phía trên + hoa sắt, khóa móc
    sx = p.bm("SatXanh", bevel=0.004)
    cx = (CUA[0] + CUA[1]) / 2
    cw = CUA[1] - CUA[0]
    yc = 0.11
    for xx in (CUA[0] + 0.025, CUA[1] - 0.025):
        box(sx, (xx, yc, (CUA[2] + CUA[3]) / 2), (0.05, 0.07, CUA[3] - CUA[2]))
    box(sx, (cx, yc, CUA[3] - 0.025), (cw - 0.1, 0.07, 0.05))
    lw = cw - 0.1
    box(sx, (cx, yc + 0.01, (CUA[2] + 1.2) / 2 + 0.03), (lw, 0.04, 1.2 - CUA[2]))         # nửa dưới đặc
    for zz in (0.45, 0.75, 1.05):
        box(sx, (cx, yc - 0.015, zz), (lw - 0.14, 0.012, 0.035))                        # gân dập ngang
    box(sx, (cx, yc + 0.005, 1.24), (lw, 0.05, 0.06))                                    # đố ngang
    box(sx, (cx, yc + 0.005, CUA[3] - 0.08), (lw, 0.05, 0.06))
    for xx in (CUA[0] + 0.08, CUA[1] - 0.08):
        box(sx, (xx, yc + 0.005, (1.24 + CUA[3] - 0.08) / 2), (0.06, 0.05, CUA[3] - 0.08 - 1.24))
    quad_uv(p.bm("KinhMo"), [(CUA[0] + 0.1, yc + 0.03, 1.27), (CUA[1] - 0.1, yc + 0.03, 1.27),
                             (CUA[1] - 0.1, yc + 0.03, CUA[3] - 0.11), (CUA[0] + 0.1, yc + 0.03, CUA[3] - 0.11)])
    # hoa sắt trước ô kính: song đứng + hai vòng chữ C
    sd = p.bm("SatXanh")
    for k in range(5):
        xx = CUA[0] + 0.2 + k * (cw - 0.4) / 4
        cyl(sd, (xx, yc - 0.012, (1.27 + CUA[3] - 0.11) / 2), 0.008, CUA[3] - 0.11 - 1.27, seg=6)
    for zz, s_ in ((1.5, 1), (1.85, -1)):
        pts = [(cx + 0.18 * math.cos(a) * s_, yc - 0.012, zz + 0.14 * math.sin(a)) for a in [math.pi * (0.25 + 1.5 * i / 10) for i in range(11)]]
        tb(sd, pts, 0.007, seg=5, caps=False)
    # tay nắm + khóa móc
    box(p.bm("Inox", bevel=0.003), (CUA[0] + 0.15, yc - 0.03, 1.05), (0.03, 0.03, 0.14))
    box(p.bm("SatDen"), (CUA[0] + 0.15, yc - 0.035, 0.92), (0.06, 0.02, 0.05))
    tb(p.bm("Inox"), [(CUA[0] + 0.135, yc - 0.06, 0.88), (CUA[0] + 0.135, yc - 0.06, 0.84), (CUA[0] + 0.165, yc - 0.06, 0.84), (CUA[0] + 0.165, yc - 0.06, 0.88)], 0.004, seg=4)
    box(p.bm("Inox", bevel=0.004), (CUA[0] + 0.15, yc - 0.06, 0.81), (0.05, 0.025, 0.05))

    # ---------------- cửa sổ: khung sắt, 2 cánh kính mờ, song sắt hoa bên ngoài, bậu xi măng
    sw = SO[1] - SO[0]
    scx = (SO[0] + SO[1]) / 2
    ys = 0.12
    for xx in (SO[0] + 0.025, SO[1] - 0.025, scx):
        box(sx, (xx, ys, (SO[2] + SO[3]) / 2), (0.05 if xx != scx else 0.04, 0.06, SO[3] - SO[2]))
    for zz in (SO[2] + 0.025, SO[3] - 0.025, (SO[2] + SO[3]) / 2):
        box(sx, (scx, ys, zz), (sw - 0.1, 0.06, 0.04))
    quad_uv(p.bm("KinhMo"), [(SO[0] + 0.05, ys + 0.02, SO[2] + 0.05), (SO[1] - 0.05, ys + 0.02, SO[2] + 0.05),
                             (SO[1] - 0.05, ys + 0.02, SO[3] - 0.05), (SO[0] + 0.05, ys + 0.02, SO[3] - 0.05)])
    box(xm, (scx, -0.05, SO[2] - 0.03), (sw + 0.16, 0.14, 0.06))                         # bậu cửa
    sdn = p.bm("SatDen")
    yg = -0.07
    for k in range(7):
        xx = SO[0] + 0.06 + k * (sw - 0.12) / 6
        cyl(sdn, (xx, yg, (SO[2] + SO[3]) / 2), 0.008, SO[3] - SO[2], seg=6)
    for zz in (SO[2] + 0.04, SO[3] - 0.04, (SO[2] + SO[3]) / 2):
        box(sdn, (scx, yg, zz), (sw + 0.04, 0.015, 0.02))
    for zz in (SO[2] + 0.28, SO[3] - 0.28):                                              # hoa trám
        for s_ in (-1, 1):
            tb(sdn, [(scx - 0.2, yg, zz), (scx, yg, zz + s_ * 0.2), (scx + 0.2, yg, zz)], 0.006, seg=4, caps=False)
    for xx in (SO[0] - 0.02, SO[1] + 0.02):                                              # tai bắt vít vào tường
        for zz in (SO[2] + 0.1, SO[3] - 0.1):
            box(sdn, (xx, -0.03, zz), (0.05, 0.08, 0.02))

    # ---------------- thềm xi măng trước cửa (một bậc), vệt nứt
    box(xm, (cx - 0.25, -0.22, 0.075), (2.3, 0.44, 0.15))

    # ---------------- mái hiên tôn trên cửa đi + cửa sổ, giá sắt tam giác, dây phơi
    ton = p.bm("Ton")
    ax0, ax1 = SO[0] - 0.25, CUA[1] + 0.2
    ZH, ZT = 2.44, 2.22
    YH = -0.8
    ton_song(ton, ax0, ax1, -0.01, YH, ZH, ZT)
    box(p.bm("TonGi"), ((ax0 + ax1) / 2, YH - 0.01, ZT - 0.03), (ax1 - ax0, 0.02, 0.08))   # diềm gỉ
    for xx in (ax0 + 0.1, ax1 - 0.1):
        tb(sdn, [(xx, -0.01, ZH - 0.02), (xx, YH + 0.05, ZT - 0.02)], 0.012, seg=6)
        tb(sdn, [(xx, -0.01, ZH - 0.42), (xx, YH * 0.55, ZT - 0.05)], 0.012, seg=6)
    tb(sdn, [(ax0 + 0.1, YH + 0.1, ZT - 0.1), ((ax0 + ax1) / 2, YH + 0.1, ZT - 0.17), (ax1 - 0.1, YH + 0.1, ZT - 0.1)], 0.003, seg=4, caps=False)
    for (xx, mau, rong, dai) in ((ax0 + 0.6, "KhanHong", 0.35, 0.55), (ax0 + 1.15, "QuanAoXanh", 0.42, 0.6), (ax0 + 1.6, "QuanAoTrang", 0.3, 0.45)):
        q = p.bm(mau, solid=0.004)
        zz = ZT - 0.13
        quad_uv(q, [(xx - rong / 2, YH + 0.1, zz - dai), (xx + rong / 2, YH + 0.1, zz - dai), (xx + rong / 2, YH + 0.1, zz), (xx - rong / 2, YH + 0.1, zz)])
    # đèn tuýp trần trụi trên cửa, dây đi nổi
    box(p.bm("NhuaTrang", bevel=0.003), (cx, -0.03, 2.38), (0.64, 0.05, 0.04))
    cyl(p.bm("DenTuyp"), (cx, -0.06, 2.36), 0.013, 0.6, seg=10, rot=(0, math.pi / 2, 0))

    # ---------------- công tơ điện, búi dây điện, biển số nhà
    box(p.bm("NhuaXam", bevel=0.006), (1.55, -0.05, 1.95), (0.26, 0.1, 0.34))
    quad_uv(p.bm("KinhMo"), [(1.46, -0.101, 1.98), (1.64, -0.101, 1.98), (1.64, -0.101, 2.08), (1.46, -0.101, 2.08)])
    dd = p.bm("DayDien")
    for k, (dx, dz) in enumerate(((0.0, 0.0), (0.03, 0.02), (-0.03, 0.01))):
        tb(dd, [(1.55 + dx, -0.06, 2.12), (1.6 + dx, -0.05 - k * 0.01, 2.8), (1.7 + dx, -0.04, PT - 0.05), (1.72 + dx, 0.05, PT + 0.14),
                (1.75 + dx, 0.6, PT + 0.2 + dz)], 0.007, seg=5)
    tb(dd, [(1.5, -0.06, 1.78), (1.4, -0.07, 1.2), (1.25, -0.06, 0.6), (1.2, -0.03, 0.3)], 0.006, seg=5)
    # cuộn dây thừa quấn lủng lẳng
    for k in range(5):
        a0 = k * 0.25
        pts = [(1.82 + 0.09 * math.cos(a), -0.07 + 0.02 * math.sin(a * 2), 2.65 + 0.11 * math.sin(a) + a0 * 0.02) for a in [i * math.pi / 8 for i in range(17)]]
        tb(dd, pts, 0.005, seg=4, caps=False)
    box(p.bm("NhuaTrang"), (1.82, -0.04, 2.9), (0.04, 0.06, 0.04))
    quad_uv(p.bm("BienSoNha"), [(1.38, -0.012, 2.25), (1.72, -0.012, 2.25), (1.72, -0.012, 2.46), (1.38, -0.012, 2.46)])

    # ---------------- mái tôn dốc về sau, gạch + lốp chặn tôn, bồn nước inox, ăng-ten
    ZM0, ZM1 = 3.62, 3.05
    ton_song(ton, -HW + 0.2, HW - 0.2, T, DEP - 0.2, ZM0, ZM1)
    gi = p.bm("TonGi")
    for xx in (-1.0, 0.3, 1.2):
        ton_song(gi, xx, xx + 0.5, 2.0 + xx, 4.5 + xx, ZM0 - (2.0 + xx - T) / (DEP - 0.2 - T) * (ZM0 - ZM1) + 0.012,
                 ZM0 - (4.5 + xx - T) / (DEP - 0.2 - T) * (ZM0 - ZM1) + 0.012, n=12)
    def z_mai(y):
        return ZM0 - (y - T) / (DEP - 0.2 - T) * (ZM0 - ZM1)
    gd = p.bm("GachDo", bevel=0.005)
    for (xx, yy) in ((-1.4, 1.2), (-0.2, 1.4), (1.1, 1.1), (-1.2, 5.0), (0.9, 6.2), (0.1, 9.0), (-1.5, 10.5)):
        box(gd, (xx, yy, z_mai(yy) + 0.06), (0.22, 0.1, 0.06), rot=(0, 0, R.uniform(-0.4, 0.4)))
    # lốp xe cũ
    rows = lathe(p.bm("CaoSu"), [(0.18, 0.0), (0.28, 0.0), (0.3, 0.05), (0.28, 0.1), (0.18, 0.1), (0.17, 0.05), (0.18, 0.0)], seg=20, cap_bottom=False, cap_top=False)
    _move(rows, (1.2, 3.2, z_mai(3.2) + 0.01))
    # bồn nước inox nằm trên giá sắt (nhô lên khỏi tường chắn mái)
    yb = 1.6
    zb = z_mai(yb)
    for xx in (-1.45, -0.35):
        for yy in (yb - 0.35, yb + 0.35):
            box(sdn, (xx, yy, zb + 0.3), (0.05, 0.05, 0.6))
        box(sdn, (xx, yb, zb + 0.6), (0.06, 0.8, 0.06))
    cyl(p.bm("Inox"), (-0.9, yb, zb + 1.08), 0.47, 1.35, seg=24, rot=(0, math.pi / 2, 0))
    for xx in (-1.45, -0.35):
        cyl(p.bm("Inox"), (xx + (0.05 if xx < -1 else -0.05), yb, zb + 1.08), 0.49, 0.05, seg=24, rot=(0, math.pi / 2, 0))
    cyl(p.bm("Inox"), (-0.9, yb, zb + 1.6), 0.09, 0.08, seg=12)
    tb(p.bm("NhuaTrang"), [(-0.4, yb + 0.2, zb + 0.8), (0.0, yb + 0.4, zb + 0.3), (0.2, yb + 0.6, zb + 0.05)], 0.02, seg=6)
    # ăng-ten xương cá trên sào tre
    tb(p.bm("Tre"), [(1.4, 5.5, z_mai(5.5)), (1.42, 5.5, z_mai(5.5) + 3.0)], 0.025, seg=6)
    ze = z_mai(5.5) + 2.85
    tb(sdn, [(1.42, 5.5 - 0.6, ze), (1.42, 5.5 + 0.7, ze)], 0.008, seg=4)
    for k in range(7):
        yy = 5.5 - 0.5 + k * 0.18
        rr = 0.42 - k * 0.04
        tb(sdn, [(1.42 - rr, yy, ze), (1.42 + rr, yy, ze)], 0.005, seg=4)
    tb(dd, [(1.42, 5.6, ze - 0.05), (1.3, 5.0, ze - 1.4), (1.0, 3.0, z_mai(3.0) + 0.05), (0.8, 0.8, z_mai(0.8) + 0.05), (0.9, T + 0.05, PT + 0.1)], 0.005, seg=4)

    # ---------------- đồ lặt vặt trước cửa
    # thùng xốp trồng hành trên thềm (bên trái cửa, dưới cửa sổ)
    xp = p.bm("Xop", bevel=0.01)
    xx, yy = -1.0, -0.28
    box(xp, (xx, yy, 0.15 + 0.13), (0.55, 0.36, 0.26))
    box(p.bm("Dat"), (xx, yy, 0.15 + 0.255), (0.5, 0.31, 0.02))
    lh = p.bm("LaHanh")
    for k in range(34):
        bx = xx + R.uniform(-0.22, 0.22)
        by = yy + R.uniform(-0.13, 0.13)
        h = R.uniform(0.18, 0.34)
        a = R.uniform(0, 6.28)
        ng = R.uniform(0.0, 0.12)
        tube(lh, [(bx, by, 0.41), (bx + math.cos(a) * ng * 0.4 * h, by + math.sin(a) * ng * 0.4 * h, 0.41 + h * 0.6),
                  (bx + math.cos(a) * ng * h, by + math.sin(a) * ng * h, 0.41 + h)], [0.005, 0.004, 0.0015], seg=4)
    # ghế nhựa đỏ thấp cạnh cửa
    gn = p.bm("NhuaDo", bevel=0.008)
    gx, gy = 1.55, -0.45
    box(gn, (gx, gy, 0.42), (0.3, 0.3, 0.035))
    for sx_ in (-1, 1):
        for sy_ in (-1, 1):
            box(gn, (gx + sx_ * 0.12, gy + sy_ * 0.12, 0.21), (0.04, 0.04, 0.42), rot=(sy_ * 0.06, -sx_ * 0.06, 0))
    # xô nhựa xanh + chổi dựng tường
    rows = lathe(p.bm("NhuaXanhDuong"), [(0.0, 0.0), (0.12, 0.0), (0.15, 0.3), (0.155, 0.31), (0.14, 0.31), (0.13, 0.02), (0.0, 0.02)], seg=18)
    _move(rows, (1.85, -0.22, 0.0))
    tb(p.bm("Tre"), [(-1.88, -0.06, 0.25), (-1.82, -0.05, 1.3)], 0.012, seg=6)
    for k in range(14):
        a = (k / 13 - 0.5) * 0.7
        tb(p.bm("Tre"), [(-1.88, -0.06, 0.28), (-1.88 + math.sin(a) * 0.14, -0.08, 0.0)], 0.004, seg=3)
    # dép tổ ong trước cửa
    dp = p.bm("DepTo", bevel=0.004)
    for (xx, rz) in ((0.45, 0.1), (0.62, -0.15), (0.85, 0.3)):
        box(dp, (xx, -0.25, 0.165), (0.1, 0.26, 0.025), rot=(0, 0, rz))

    done(p)


nha_tro()
result = {"log": LOG}
