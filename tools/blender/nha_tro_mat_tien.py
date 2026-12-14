# -*- coding: utf-8 -*-
# Nhà trọ A14 (nhà ống 1 tầng, mặt tiền sơn vôi xanh ngọc) dựng tay thay mô hình Tripo, theo đúng bố cục bản Tripo:
# cửa đi sắt xanh bên trái (nhìn từ phố), cửa sổ song sắt hoa + mái tôn che bên phải, hàng gạch thông gió, gờ
# chỉ, tường chắn mái có ô lõm, công tơ + dây điện, biển số nhà, bồn nước inox + cột ăng-ten trên mái.
# Chạy trong Blender: exec(no60_lib.py); VP_NO_RUN = True; OUT = R + "models/nha"; exec(van_phong.py); exec(file này)
# Toạ độ như bản Tripo sau khi nhập (Blender (x, y, z) -> Godot (x, z, -y)): mặt tiền nhìn -Y, bản lề cửa ở
# (x -1,09; y 0,33), sàn phòng trọ cao 0,15. Phòng trọ (tools/blender/phong_tro.py) nằm ngay sau: tường trước của
# phòng y 0,34..0,54, phòng x ±1,85 (tường bên ±2,0), trần 3,55.
# - models/nha/nha_tro_mt.glb: mặt tiền + vỏ nhà (tường hồi, mái, tường sau) + đồ trước cửa
# - models/nha/nha_tro_cua.glb: cánh cửa đi, gốc ở bản lề
import bpy, bmesh, math
from mathutils import Vector

M.update({
    "VoiXanhNgoc": mat("VoiXanhNgoc", (0.45, 0.72, 0.66), 0.93),
    "XiMang": mat("XiMang", (0.55, 0.55, 0.52), 0.95),
    "ChanTuong": mat("ChanTuong", (0.33, 0.38, 0.35), 0.95),
    "SatXanh": mat("SatXanh", (0.2, 0.42, 0.33), 0.5, 0.3),
    "SonCuaXanh": mat("SonCuaXanh", (0.3, 0.52, 0.42), 0.55, 0.2),
    "SatTrang": mat("SatTrang", (0.82, 0.82, 0.78), 0.5, 0.2),
    "SatDen": mat("SatDen", (0.04, 0.04, 0.04), 0.5, 0.7),
    "KinhMo": mat("KinhMo", (0.7, 0.75, 0.72), 0.2, 0.0, 0.35),
    "Ton": mat("Ton", (0.62, 0.6, 0.56), 0.6, 0.5),
    "TonGi": mat("TonGi", (0.55, 0.36, 0.25), 0.85, 0.2),
    "DayDien": mat("DayDien", (0.03, 0.03, 0.03), 0.6),
    "NhuaTrang": mat("NhuaTrang", (0.85, 0.85, 0.82), 0.5),
    "NhuaXam": mat("NhuaXam", (0.55, 0.56, 0.55), 0.55),
    "DenTuyp": mat("DenTuyp", (0.62, 0.63, 0.62), 0.4),
    "BienSoNha": mat("BienSoNha", (0.15, 0.25, 0.6), 0.35),
    "Inox": mat("Inox", (0.8, 0.8, 0.8), 0.25, 1.0),
    "GachThongGio": mat("GachThongGio", (0.72, 0.72, 0.68), 0.9),
    "BongToi": mat("BongToi", (0.06, 0.07, 0.07), 0.95),
    "XopTrang": mat("XopTrang", (0.92, 0.92, 0.9), 0.8),
    "La": mat("La", (0.25, 0.5, 0.15), 0.7),
    "NhuaVang": mat("NhuaVang", (0.85, 0.62, 0.08), 0.45),
    "NhuaDo": mat("NhuaDo", (0.75, 0.1, 0.08), 0.45),
    "GoNhat": mat("GoNhat", (0.62, 0.5, 0.36), 0.8),
    "LongChoi": mat("LongChoi", (0.6, 0.45, 0.25), 0.95),
    "KhoaDong": mat("KhoaDong", (0.7, 0.55, 0.25), 0.35, 0.9),
})

HW = 2.02           # nửa bề ngang nhà
WY = 0.33           # mặt phẳng bản lề / mép trong lỗ cửa
FY = 0.18           # mặt ngoài tường mặt tiền (tường dày 0,15: lỗ cửa có má cửa thật)
SAU = 12.8
CAO = 4.62          # đỉnh tường chắn mái
GO = 3.84           # gờ chỉ ngăn tầng trệt / tường chắn mái
CUA = (-1.09, 0.0, 0.15, 3.0)       # x0, x1, z0, z1
SO = (0.49, 1.44, 1.47, 2.84)


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def tuong_lo(b, x0, x1, z0, z1, y0, y1, lo):
    """mảng tường x0..x1, z0..z1 dày y0..y1, khoét các lỗ chữ nhật lo = [(x0, x1, z0, z1)] (lỗ không chồng nhau)"""
    lo = [(l[0], l[1], max(l[2], z0), min(l[3], z1)) for l in lo if l[3] > z0 and l[2] < z1]
    xs = sorted({x0, x1} | {a for l in lo for a in (l[0], l[1])})
    for i in range(len(xs) - 1):
        a, c = xs[i], xs[i + 1]
        zs = [z0]
        for l in lo:
            if l[0] <= a and c <= l[1]:
                zs += [l[2], l[3]]
        zs.append(z1)
        zs.sort()
        for k in range(0, len(zs) - 1, 2):
            if zs[k + 1] - zs[k] > 0.001:
                box(b, ((a + c) / 2, (y0 + y1) / 2, (zs[k] + zs[k + 1]) / 2), (c - a, y1 - y0, zs[k + 1] - zs[k]))


def mat_tien():
    p = Prop("nha_tro_mt")
    vx = p.bm("VoiXanhNgoc")
    xm = p.bm("XiMang")
    # ---- tường mặt tiền tầng trệt (dày 0,15) có lỗ cửa đi, cửa sổ; chân tường sẫm màu
    # mặt sau tường chồm 1,5 cm vào tường trước phòng trọ (y 0,34): má cửa liền, không hở khe ghép
    tuong_lo(vx, -HW, HW, 0.3, GO, FY, WY + 0.015, [(CUA[0], CUA[1], 0.0, CUA[3]), SO])
    tuong_lo(p.bm("ChanTuong"), -HW, HW, 0.0, 0.3, FY - 0.005, WY + 0.015, [(CUA[0], CUA[1], 0.0, 0.3)])
    # hai trụ áp tường hai bên, nhô 6 cm
    for sx in (-1, 1):
        box(vx, (sx * (HW - 0.14), FY - 0.03, GO / 2), (0.28, 0.06, GO))
    # gờ chỉ ngang + tường chắn mái có ô lõm, mũ tường
    box(vx, (0, FY - 0.09, GO - 0.05), (2 * HW + 0.12, 0.3, 0.12))
    box(vx, (0, FY + 0.05, (GO + CAO) / 2), (2 * HW, 0.3, CAO - GO))
    for sx in (-1, 1):
        box(vx, (sx * (HW - 0.12), FY - 0.03, (GO + CAO) / 2), (0.24, 0.06, CAO - GO))
    box(vx, (0, FY - 0.03, CAO - 0.07), (2 * HW, 0.06, 0.1))
    box(vx, (0, FY - 0.03, GO + 0.07), (2 * HW, 0.06, 0.06))
    box(vx, (0, FY + 0.06, CAO + 0.03), (2 * HW + 0.06, 0.36, 0.06))
    # ---- hàng gạch thông gió hoa (15 viên 0,2 m) trên cửa: khung xi măng, nền tối phía sau
    n = 15
    x0 = -1.5
    box(p.bm("BongToi"), (x0 + n * 0.1, FY + 0.06, 3.385), (n * 0.2, 0.02, 0.2))
    gt = p.bm("GachThongGio")
    for i in range(n + 1):
        box(gt, (x0 + i * 0.2, FY + 0.02, 3.385), (0.03, 0.06, 0.22))
    for zz in (3.27, 3.5):
        box(gt, (x0 + n * 0.1, FY + 0.02, zz), (n * 0.2 + 0.03, 0.06, 0.03))
    for i in range(n):
        cx = x0 + 0.1 + i * 0.2
        for (dx, dz) in ((-0.045, -0.045), (0.045, -0.045), (-0.045, 0.045), (0.045, 0.045)):
            cyl(gt, (cx + dx, FY + 0.02, 3.385 + dz), 0.038, 0.05, seg=10, rot=(math.pi / 2, 0, 0))
    # vữa che lại chỗ dầm sau hàng gạch (phần tường giữa gờ và gạch thông gió đã có trong tuong_lo)
    # ---- khuôn cửa đi sắt xanh ôm mép lỗ (mặt trong khuôn trùng mép lỗ, cánh cửa đóng vào khuôn)
    s = p.bm("SatXanh", bevel=0.003)
    for xx in (CUA[0] + 0.015, CUA[1] - 0.015):
        box(s, (xx, WY, (CUA[2] + CUA[3]) / 2), (0.03, 0.07, CUA[3] - CUA[2]))
    box(s, ((CUA[0] + CUA[1]) / 2, WY, CUA[3] - 0.015), (CUA[1] - CUA[0], 0.07, 0.03))
    # ---- bậc thềm xi măng trước cửa, ngưỡng cửa
    box(xm, (-0.545, -0.06, 0.075), (1.4, 0.78, 0.15))
    box(xm, ((CUA[0] + CUA[1]) / 2, (FY + WY) / 2 + 0.01, 0.075), (CUA[1] - CUA[0], WY - FY + 0.02, 0.15))
    # ---- cửa sổ: khung sắt xanh ở mép ngoài, song sắt đứng + hoa sắt uốn ở nửa dưới, bậu xi măng, mái tôn che
    for xx in (SO[0] + 0.025, SO[1] - 0.025):
        box(s, (xx, FY + 0.04, (SO[2] + SO[3]) / 2), (0.05, 0.08, SO[3] - SO[2]))
    for zz in (SO[2] + 0.025, SO[3] - 0.025):
        box(s, ((SO[0] + SO[1]) / 2, FY + 0.04, zz), (SO[1] - SO[0], 0.08, 0.05))
    box(s, ((SO[0] + SO[1]) / 2, FY + 0.04, SO[2] + 0.42), (SO[1] - SO[0], 0.05, 0.03))
    # nẹp khuôn trong ở chỗ giáp tường phòng trọ (che đường ghép)
    for xx in (SO[0] + 0.015, SO[1] - 0.015):
        box(s, (xx, WY, (SO[2] + SO[3]) / 2), (0.03, 0.07, SO[3] - SO[2]))
    for zz in (SO[2] + 0.015, SO[3] - 0.015):
        box(s, ((SO[0] + SO[1]) / 2, WY, zz), (SO[1] - SO[0], 0.07, 0.03))
    ys = FY + 0.05
    nb = 7
    for i in range(nb):
        xx = SO[0] + 0.08 + i * (SO[1] - SO[0] - 0.16) / (nb - 1)
        tb(s, [(xx, ys, SO[2] + 0.04), (xx, ys, SO[3] - 0.04)], 0.009, seg=6)
    # hoa sắt: chữ C uốn đối xứng trong 3 ô dưới (sơn trắng ngà như bản Tripo)
    ht = p.bm("SatTrang")
    oc = (SO[1] - SO[0] - 0.1) / 3
    for k in range(3):
        cx = SO[0] + 0.05 + oc * (k + 0.5)
        for sgn in (-1, 1):
            pts = []
            for j in range(9):
                a = math.pi * 0.15 + j * math.pi * 1.4 / 8
                pts.append((cx + sgn * (0.06 + 0.06 * math.cos(a)), ys - 0.012, SO[2] + 0.22 + 0.11 * math.sin(a)))
            tb(ht, pts, 0.007, seg=5)
            pts = []
            for j in range(7):
                a = math.pi * 1.1 + j * math.pi * 1.1 / 6
                pts.append((cx + sgn * (0.06 + 0.05 * math.cos(a)), ys - 0.012, SO[2] + 0.2 + 0.05 * math.sin(a)))
            tb(ht, pts, 0.007, seg=5)
    box(xm, ((SO[0] + SO[1]) / 2, FY - 0.04, SO[2] - 0.03), (SO[1] - SO[0] + 0.14, 0.14, 0.06))
    # mái tôn sóng che cửa sổ trên hai thanh sắt chống
    ton = p.bm("TonGi")
    ax0, ax1 = SO[0] - 0.24, SO[1] + 0.2
    y_tr, y_ng, z_tr, z_ng = FY, FY - 0.55, 3.1, 2.9
    song = 14
    for i in range(song * 4):
        u0, u1 = i / (song * 4), (i + 1) / (song * 4)
        xa, xb = ax0 + (ax1 - ax0) * u0, ax0 + (ax1 - ax0) * u1
        da, db = 0.012 * math.sin(u0 * song * 2 * math.pi), 0.012 * math.sin(u1 * song * 2 * math.pi)
        v = [ton.verts.new((xa, y_tr, z_tr + da)), ton.verts.new((xb, y_tr, z_tr + db)),
             ton.verts.new((xb, y_ng, z_ng + db)), ton.verts.new((xa, y_ng, z_ng + da))]
        ton.faces.new(v)
    sd = p.bm("SatDen")
    for xx in (ax0 + 0.1, ax1 - 0.1):
        tb(sd, [(xx, FY, 2.72), (xx, y_ng + 0.05, z_ng - 0.01)], 0.008, seg=5)
    # ---- đèn tuýp trên cửa, công tơ điện, dây điện chằng chịt, biển số nhà
    box(p.bm("NhuaTrang"), ((CUA[0] + CUA[1]) / 2, FY - 0.02, 3.13), (0.95, 0.04, 0.06))
    cyl(p.bm("DenTuyp"), ((CUA[0] + CUA[1]) / 2, FY - 0.05, 3.12), 0.017, 0.9, seg=10, rot=(0, math.pi / 2, 0))
    nx = p.bm("NhuaXam", bevel=0.008)
    box(nx, (-1.45, FY - 0.06, 2.97), (0.3, 0.12, 0.36))
    box(p.bm("KinhMo"), (-1.45, FY - 0.125, 3.02), (0.2, 0.01, 0.14))
    dd = p.bm("DayDien")
    import random
    rr = random.Random(7)
    for k in range(5):
        z = 3.62 - k * 0.025
        pts = [(-HW - 0.05, FY - 0.04, z + 0.05)]
        for i in range(1, 9):
            xx = -HW + i * (2 * HW) / 8
            pts.append((xx, FY - 0.05 - 0.01 * k, z - 0.04 * math.sin(i * math.pi / 8) - rr.uniform(0, 0.02)))
        pts.append((HW + 0.05, FY - 0.04, z + 0.06))
        tb(dd, pts, 0.008, seg=5)
    for k in range(3):
        tb(dd, [(-1.45 + 0.08 * (k - 1), FY - 0.06, 3.15), (-1.45 + 0.08 * (k - 1), FY - 0.06, 3.55)], 0.008, seg=5)
    # cuộn dây thừa buông bên trái công tơ, dây buông bên phải cửa sổ
    pts = []
    for j in range(25):
        a = j * 2 * math.pi / 12
        pts.append((-1.78 + 0.12 * math.cos(a), FY - 0.06 - 0.004 * j, 2.95 + 0.25 * math.sin(a) - j * 0.012))
    tb(dd, pts, 0.008, seg=5)
    tb(dd, [(1.78, FY - 0.05, 3.55), (1.8, FY - 0.06, 3.0), (1.77, FY - 0.07, 2.5), (1.82, FY - 0.06, 2.3), (1.76, FY - 0.06, 2.42)], 0.009, seg=5)
    box(p.bm("NhuaTrang"), (-1.375, FY - 0.006, 2.325), (0.27, 0.012, 0.17))
    quad_uv(p.bm("BienSoNha"), [(-1.495, FY - 0.013, 2.255), (-1.255, FY - 0.013, 2.255), (-1.255, FY - 0.013, 2.395), (-1.495, FY - 0.013, 2.395)])
    # ---- vỏ nhà phía sau mặt tiền: tường hồi, tường sau, mái bằng (chỉ mặt ngoài; trong nhà là phòng trọ)
    for sx in (-1, 1):
        box(xm, (sx * (HW - 0.05), (FY + SAU) / 2 + 0.15, CAO / 2 - 0.1), (0.1, SAU - FY - 0.3, CAO - 0.2))
    box(xm, (0, SAU - 0.05, CAO / 2 - 0.1), (2 * HW, 0.1, CAO - 0.2))
    box(xm, (0, (WY + SAU) / 2 + 0.2, CAO - 0.22), (2 * HW - 0.1, SAU - WY - 0.4, 0.12))
    # bồn nước inox nằm trên chân sắt, cột ăng-ten tre
    ino = p.bm("Inox")
    cyl(ino, (-0.9, 1.6, CAO + 0.38), 0.34, 1.35, seg=24, rot=(0, math.pi / 2, 0))
    for xx in (-1.45, -0.35):
        box(sd, (xx, 1.6, CAO - 0.06 + 0.06), (0.05, 0.6, 0.12))
    cyl(ino, (-0.9, 1.6, CAO + 0.76), 0.06, 0.06, seg=12)
    tb(p.bm("GoNhat"), [(1.4, 1.2, CAO - 0.1), (1.4, 1.2, 6.4)], 0.025, seg=8)
    tb(sd, [(1.0, 1.2, 6.2), (1.8, 1.2, 6.2)], 0.008, seg=5)
    tb(dd, [(1.4, 1.2, 6.0), (1.1, 0.6, CAO + 0.4), (1.0, FY + 0.1, CAO + 0.06)], 0.006, seg=5)
    # ---- đồ trước cửa: thùng xốp trồng hành, xô nhựa vàng, chổi chít dựng tường (bỏ ghế nhựa đỏ: vướng lối đi)
    box(p.bm("XopTrang", bevel=0.01), (-1.53, -0.33, 0.16), (0.75, 0.4, 0.32))
    la = p.bm("La")
    rr = random.Random(3)
    for k in range(36):
        bx = -1.53 + rr.uniform(-0.32, 0.32)
        by = -0.33 + rr.uniform(-0.15, 0.15)
        h = rr.uniform(0.25, 0.5)
        a = rr.uniform(0, math.pi)
        dx, dy = 0.012 * math.cos(a), 0.012 * math.sin(a)
        lean = rr.uniform(-0.12, 0.12)
        v = [la.verts.new((bx - dx, by - dy, 0.3)), la.verts.new((bx + dx, by + dy, 0.3)),
             la.verts.new((bx + lean, by + lean * 0.5, 0.3 + h))]
        la.faces.new(v)
    rows = lathe(p.bm("NhuaVang"), [(0.0, 0.0), (0.13, 0.0), (0.16, 0.3), (0.15, 0.3), (0.12, 0.01), (0.0, 0.01)], seg=20)
    for row in rows:
        for v in row:
            v.co += Vector((1.15, -0.2, 0.0))
    tb(sd, [(1.0, -0.2, 0.3), (1.15, -0.2, 0.42), (1.3, -0.2, 0.3)], 0.004, seg=4)
    tb(p.bm("GoNhat"), [(1.66, -0.12, 0.25), (1.72, FY - 0.02, 1.45)], 0.012, seg=6)
    box(p.bm("LongChoi"), (1.64, -0.16, 0.12), (0.22, 0.06, 0.25), rot=(0.12, 0, 0))
    box(p.bm("NhuaDo"), (1.65, -0.14, 0.26), (0.2, 0.05, 0.05), rot=(0.12, 0, 0))
    done(p)


def canh_cua():
    """cánh cửa sắt xanh: ô kính mờ trên, ô hoa sắt uốn, pa-nô tôn dưới; gốc ở bản lề (x 0..1,07)"""
    p = Prop("nha_tro_cua")
    W_, Z0, Z1, T_ = 1.06, 0.17, 2.96, 0.04       # cánh nằm giữa hai đố khuôn (x 0,03..1,06 tính từ bản lề)
    s = p.bm("SonCuaXanh", bevel=0.004)
    for xx in (0.065, W_ - 0.035):
        box(s, (xx, 0, (Z0 + Z1) / 2), (0.07, T_, Z1 - Z0))
    for zz in (Z0 + 0.04, 1.2, 1.85, 2.42, Z1 - 0.035):
        box(s, (W_ / 2, 0, zz), (W_ - 0.1, T_, 0.07 if zz in (Z0 + 0.04, Z1 - 0.035) else 0.05))
    box(s, (W_ / 2, 0, (2.42 + Z1) / 2), (0.04, T_, Z1 - 2.42))
    box(s, (W_ / 2, 0, (1.2 + 2.42) / 2), (0.035, T_, 1.22))
    # pa-nô dưới: tôn phẳng có gờ nổi
    box(s, (W_ / 2, 0, (Z0 + 1.2) / 2), (W_ - 0.12, 0.016, 1.2 - Z0 - 0.06))
    for zz in (0.32, 1.06):
        box(s, (W_ / 2, -0.012, zz), (W_ - 0.2, 0.008, 0.02))
    for xx in (0.11, W_ - 0.11):
        box(s, (xx, -0.012, 0.69), (0.02, 0.008, 0.76))
    # kính mờ ô trên và ô giữa (sau hoa sắt)
    km = p.bm("KinhMo")
    for (za, zb) in ((2.42, Z1 - 0.06), (1.2, 2.42)):
        for (xa, xb) in ((0.07, W_ / 2 - 0.02), (W_ / 2 + 0.02, W_ - 0.07)):
            box(km, ((xa + xb) / 2, 0.006, (za + zb) / 2), (xb - xa, 0.006, zb - za - 0.03))
    # hoa sắt: mỗi ô giữa (4 ô) một cặp chữ S cuộn
    ht = p.bm("SatTrang")
    for (cz, ch) in ((1.53, 0.6), (2.13, 0.55)):
        for cx in (W_ * 0.27, W_ * 0.73):
            for sgn in (-1, 1):
                pts = []
                for j in range(16):
                    t = j / 15
                    a = t * 2 * math.pi * 0.85
                    rr_ = 0.03 + 0.1 * (1 - abs(2 * t - 1))
                    pts.append((cx + sgn * (0.09 + rr_ * math.cos(a)) * 0.9, -0.022, cz + (t - 0.5) * ch * 0.85 + rr_ * 0.35 * math.sin(a)))
                tb(ht, pts, 0.006, seg=5)
    # tay nắm, ổ khoá móc
    k = p.bm("KhoaDong")
    box(k, (W_ - 0.09, -0.035, 1.17), (0.04, 0.03, 0.1))
    box(k, (W_ - 0.09, -0.05, 1.07), (0.05, 0.025, 0.06))
    tb(p.bm("Inox"), [(W_ - 0.105, -0.05, 1.1), (W_ - 0.105, -0.05, 1.14), (W_ - 0.075, -0.05, 1.14), (W_ - 0.075, -0.05, 1.1)], 0.005, seg=5)
    tb(p.bm("SatDen"), [(W_ - 0.12, -0.045, 1.25), (W_ - 0.06, -0.045, 1.25)], 0.008, seg=6)
    done(p)


mat_tien()
canh_cua()
result = {"log": LOG}
