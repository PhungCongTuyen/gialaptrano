# -*- coding: utf-8 -*-
# Quán photocopy: nhà thứ 4 cùng dãy (căn đầu dãy phía bắc, ngay sau khe có bụi cây thứ hai). Chạy trong Blender:
#   exec(LIB); VP_NO_RUN = True; OUT = ".../models/nha"; exec(van_phong.py); exec(quan_photo.py)
# Toạ độ Blender: X = bề ngang (mặt tiền 4,4 m, tâm x = 0), mặt tiền ở y = 0 quay về -Y (ra phố), thân kéo về +Y
# (sâu 12,8 m), Z lên. Sang Godot: (x, z, -y).
#
# Quán photo kiểu phố Hà Nội: nhà ống 3 tầng; tầng trệt mở toang (cửa cuốn kéo hết lên), khách đi thẳng vào.
#   Mặt tiền: biển hiệu xanh dương to che gần hết tầng 2, biển vẫy đỏ dọc trên trụ, biển chữ A trên vỉa hè.
#   Trong quán (sâu 7,6 m): quầy kính bày văn phòng phẩm + máy tính, máy in, dập ghim; hai máy photo lớn dọc
#   tường phải; bàn ép plastic, máy đóng gáy; kệ sắt chất ram giấy, bìa hồ sơ; bàn in ảnh thẻ; bảng giá, lịch,
#   đồng hồ, bàn thờ Thần Tài đèn đỏ; đèn tuýp, quạt trần; rèm vải che lối ra sau; ghế nhựa chờ, giấy vụn.
# Cửa cuốn có hai trạng thái (CuaCuonMo / CuaCuonDong) để Godot bật theo giờ mở cửa.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler

R = random.Random(4)
M.update({
    "SonKem": mat("SonKem", (0.9, 0.84, 0.7), 0.9),
    "GachOp": mat("GachOp", (0.86, 0.8, 0.66), 0.35),
    "XiMang": mat("XiMang", (0.6, 0.59, 0.56), 0.95),
    "VuaKem": mat("VuaKem", (0.88, 0.82, 0.68), 0.85),
    "TuongTrang": mat("TuongTrang", (0.9, 0.89, 0.85), 0.9),
    "TranTrang": mat("TranTrang", (0.92, 0.92, 0.9), 0.9),
    "GachLatSang": mat("GachLatSang", (0.85, 0.83, 0.78), 0.3),
    "CuaCuonMo": mat("CuaCuonMo", (0.55, 0.57, 0.58), 0.45, 0.7),
    "CuaCuonDong": mat("CuaCuonDong", (0.55, 0.57, 0.58), 0.45, 0.7),
    "NhomTrang": mat("NhomTrang", (0.82, 0.83, 0.84), 0.35, 0.8),
    "NhomKinh": mat("NhomKinh", (0.2, 0.32, 0.36), 0.08),
    "KinhQuay": mat("KinhQuay", (0.75, 0.85, 0.85), 0.05, 0.0, 0.25),
    "BienPhoto": mat("BienPhoto", (0.1, 0.3, 0.7), 0.5),
    "BienVay": mat("BienVay", (0.8, 0.1, 0.1), 0.5),
    "BangGia": mat("BangGia", (0.95, 0.95, 0.92), 0.8),
    "Standee": mat("Standee", (0.95, 0.95, 0.95), 0.6),
    "MayPhoto": mat("MayPhoto", (0.86, 0.86, 0.84), 0.45),
    "MayXam": mat("MayXam", (0.3, 0.31, 0.33), 0.5),
    "NhuaDen": mat("NhuaDen", (0.04, 0.04, 0.05), 0.4),
    "ManHinhMay": mat("ManHinhMay", (0.2, 0.3, 0.45), 0.2),
    "GoNau": mat("GoNau", (0.32, 0.19, 0.11), 0.55),
    "SatXam": mat("SatXam", (0.42, 0.44, 0.46), 0.5, 0.6),
    "SatDen": mat("SatDen", (0.05, 0.05, 0.05), 0.5, 0.6),
    "Inox": mat("Inox", (0.78, 0.78, 0.8), 0.22, 1.0),
    "Giay": mat("Giay", (0.95, 0.95, 0.93), 0.85),
    "GiayDo": mat("GiayDo", (0.75, 0.15, 0.12), 0.7),
    "GiayXanh": mat("GiayXanh", (0.12, 0.35, 0.7), 0.7),
    "GiayVang": mat("GiayVang", (0.9, 0.72, 0.15), 0.7),
    "GiayLa": mat("GiayLa", (0.2, 0.55, 0.25), 0.7),
    "NhuaDo": mat("NhuaDo", (0.6, 0.05, 0.04), 0.4),
    "NhuaXanhDuong": mat("NhuaXanhDuong", (0.05, 0.18, 0.55), 0.4),
    "NhuaTrang": mat("NhuaTrang", (0.88, 0.88, 0.85), 0.5),
    "NhuaKem": mat("NhuaKem", (0.7, 0.66, 0.56), 0.5),
    "DenTuyp": mat("DenTuyp", (0.95, 0.97, 1.0), 0.3),
    "DenDo": mat("DenDo", (1.0, 0.15, 0.08), 0.4),
    "DoTho": mat("DoTho", (0.6, 0.1, 0.06), 0.5),
    "TranhDo": mat("TranhDo", (0.7, 0.1, 0.1), 0.6),
    "Rem": mat("Rem", (0.35, 0.45, 0.55), 0.95),
    "NenToi": mat("NenToi", (0.03, 0.03, 0.03), 0.9),
    "Lich": mat("Lich", (0.9, 0.9, 0.88), 0.7),
    "Ton": mat("Ton", (0.36, 0.47, 0.56), 0.55, 0.35),
    "La": mat("La", (0.16, 0.38, 0.14), 0.7),
    "ChauDat": mat("ChauDat", (0.55, 0.28, 0.16), 0.8),
    "DayDien": mat("DayDien", (0.03, 0.03, 0.03), 0.6),
    "NhanCam": mat("NhanCam", (0.95, 0.45, 0.08), 0.6),
    "NhanXanh": mat("NhanXanh", (0.08, 0.25, 0.65), 0.6),
    "Carton": mat("Carton", (0.55, 0.4, 0.24), 0.9),
    "GoPallet": mat("GoPallet", (0.62, 0.5, 0.33), 0.85),
})

W = 4.4
HW = W / 2
DEP = 12.8
F1, F2, F3 = 3.6, 6.8, 10.0
TR = 0.25
XI = HW - 0.2            # mặt trong tường hồi
IN = 7.6                 # chiều sâu quán
ZT = 3.35                # trần quán
MO = HW - TR             # nửa bề rộng ô cửa
PAR = 1.0


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def _move(rows, off):
    for row in rows:
        for v in row:
            v.co += Vector(off)


def khung_nhom_kinh(p, x0, x1, z0, z1, y, n_canh):
    nb = p.bm("NhomTrang", bevel=0.003)
    box(nb, ((x0 + x1) / 2, y, z0 + 0.025), (x1 - x0, 0.07, 0.05))
    box(nb, ((x0 + x1) / 2, y, z1 - 0.025), (x1 - x0, 0.07, 0.05))
    for k in range(n_canh + 1):
        xx = x0 + 0.025 + k * (x1 - x0 - 0.05) / n_canh
        box(nb, (xx, y - (0.01 if k % 2 else 0.0), (z0 + z1) / 2), (0.05, 0.06, z1 - z0 - 0.1))
    # kính là tấm mỏng 2 mặt (mặt phẳng đơn có thể bị lật pháp tuyến khi xuất -> mất kính)
    box(p.bm("NhomKinh"), ((x0 + x1) / 2, y + 0.02, (z0 + z1) / 2), (x1 - x0 - 0.08, 0.008, z1 - z0 - 0.1))


def cuc_nong(p, x, y, z):
    box(p.bm("NhuaTrang", bevel=0.01), (x, y, z + 0.275), (0.8, 0.3, 0.55))
    cyl(p.bm("SatDen"), (x - 0.12, y - 0.151, z + 0.29), 0.2, 0.01, seg=20, rot=(math.pi / 2, 0, 0))


def ram_giay(p, x, y, z, xoay=0.0, mau="GiayDo"):
    """một ram giấy A4 (21 x 29,7 x 5 cm): bọc giấy trắng, sọc màu thương hiệu"""
    box(p.bm("Giay", bevel=0.003), (x, y, z + 0.025), (0.3, 0.215, 0.05), rot=(0, 0, xoay))
    box(p.bm(mau), (x, y, z + 0.025), (0.302, 0.06, 0.051), rot=(0, 0, xoay))


def may_photo(p, x, y, quay=1):
    """máy photocopy văn phòng cỡ lớn (kiểu Ricoh / Toshiba): thân trắng xám, ngăn giấy, khay ra, ADF, bảng điều khiển.
    quay = 1: mặt trước hướng -X (ra lối đi khi đặt sát tường phải)"""
    mp = p.bm("MayPhoto", bevel=0.012)
    mx = p.bm("MayXam", bevel=0.006)
    sx = -quay
    # thân + 3 ngăn giấy (vạch chia + tay kéo)
    box(mp, (x, y, 0.55), (0.66, 0.62, 1.0))
    for k in range(3):
        z = 0.14 + k * 0.17
        box(mx, (x + sx * 0.331, y, z + 0.17), (0.006, 0.6, 0.008))
        box(mx, (x + sx * 0.335, y, z + 0.09), (0.012, 0.22, 0.03))
    # thân trên lùi vào, khe ra giấy, khay ra giấy bên hông
    box(mp, (x + quay * 0.04, y, 1.13), (0.58, 0.6, 0.16))
    box(p.bm("NenToi"), (x + sx * 0.25, y, 1.02), (0.02, 0.5, 0.05))
    box(mx, (x + sx * 0.36, y - 0.05, 1.0), (0.12, 0.34, 0.012), rot=(0, sx * 0.15, 0))
    box(p.bm("Giay"), (x + sx * 0.36, y - 0.05, 1.012), (0.1, 0.3, 0.008), rot=(0, sx * 0.15, 0))
    # nắp kính + bộ nạp bản gốc (ADF) trên cùng
    box(mx, (x + quay * 0.04, y, 1.235), (0.56, 0.58, 0.05))
    box(mp, (x + quay * 0.06, y + 0.04, 1.3), (0.46, 0.42, 0.09))
    box(p.bm("Giay"), (x + quay * 0.06, y + 0.02, 1.35), (0.3, 0.21, 0.012))
    # bảng điều khiển nghiêng, màn hình cảm ứng sáng
    box(mx, (x + sx * 0.34, y + 0.18, 1.2), (0.12, 0.24, 0.05), rot=(0, sx * -0.5, 0))
    quad_uv(p.bm("ManHinhMay"), [(x + sx * 0.37, y + 0.1, 1.2), (x + sx * 0.37, y + 0.24, 1.2),
                                 (x + sx * 0.395, y + 0.24, 1.24), (x + sx * 0.395, y + 0.1, 1.24)] if quay > 0 else
            [(x + sx * 0.37, y + 0.24, 1.2), (x + sx * 0.37, y + 0.1, 1.2), (x + sx * 0.395, y + 0.1, 1.24), (x + sx * 0.395, y + 0.24, 1.24)])
    # chân bánh xe
    for dx in (-0.28, 0.28):
        for dy in (-0.26, 0.26):
            cyl(p.bm("NhuaDen"), (x + dx, y + dy, 0.03), 0.03, 0.05, seg=8, rot=(math.pi / 2, 0, 0))


# Kho sau rèm (việc "bưng bê, sắp kho", scripts/viec_kho_photo.gd): phòng 3,9 x 4,8 m, sàn xi măng, đèn tuýp,
# 4 kệ sắt dọc hai tường (giấy, mực in | ghim, băng dính) + giá dựng cuộn banner ở tường cuối; mỗi kệ một biển màu.
# Toạ độ kệ phải khớp KE_KHO trong scripts/town.gd (va chạm + chỗ xếp hàng).
KH0, KH1 = IN + 0.1, 12.55
KE = [  # (id, x0, x1, y0, y1, mau bien)
    ("giay", -XI + 0.03, -XI + 0.55, 8.0, 9.8, "NhanXanh"),
    ("muc", -XI + 0.03, -XI + 0.55, 10.2, 12.0, "NhuaDen"),
    ("ghim", XI - 0.55, XI - 0.03, 8.0, 9.8, "GiayVang"),
    ("bang_dinh", XI - 0.55, XI - 0.03, 10.2, 12.0, "NhanCam"),
]
KE_BANNER = ("banner", -0.9, 0.9, 11.95, 12.5, "GiayLa")
TANG_KE = (0.1, 0.55, 1.0, 1.45, 1.9)


def ke_sat(p, x0, x1, y0, y1, mau):
    ks = p.bm("SatXam", bevel=0.003)
    for xx in (x0 + 0.02, x1 - 0.02):
        for yy in (y0 + 0.02, y1 - 0.02):
            box(ks, (xx, yy, 1.0), (0.035, 0.035, 2.0))
    for zz in TANG_KE:
        box(ks, ((x0 + x1) / 2, (y0 + y1) / 2, zz), (x1 - x0, y1 - y0, 0.02))
    # biển màu trên đỉnh kệ, quay ra lối đi (chữ do Godot dán lên)
    phai = x0 > 0
    xb = x0 - 0.012 if phai else x1 + 0.012
    box(p.bm(mau, bevel=0.004), (xb, (y0 + y1) / 2, 2.08), (0.02, 0.9, 0.22))


def kho(p):
    xm = p.bm("XiMang")
    quad_uv(xm, [(-XI, KH0 - 0.1, 0.05), (XI, KH0 - 0.1, 0.05), (XI, KH1, 0.05), (-XI, KH1, 0.05)],
            ((0, 0), (2 * XI / 1.2, 0), (2 * XI / 1.2, (KH1 - KH0) / 1.2), (0, (KH1 - KH0) / 1.2)))
    box(p.bm("TranTrang"), (0, (KH0 + KH1) / 2, ZT + 0.04), (2 * XI, KH1 - KH0 + 0.1, 0.08))
    vk = p.bm("VuaKem")
    box(vk, (-XI + 0.03, (KH0 + KH1) / 2, ZT / 2), (0.06, KH1 - KH0, ZT))
    box(vk, (XI - 0.03, (KH0 + KH1) / 2, ZT / 2), (0.06, KH1 - KH0, ZT))
    box(vk, (0, KH1 + 0.03, ZT / 2), (2 * XI, 0.06, ZT))
    box(p.bm("NhuaTrang", bevel=0.003), (0, (KH0 + KH1) / 2, ZT - 0.03), (0.1, 1.26, 0.05))
    cyl(p.bm("DenTuyp"), (0, (KH0 + KH1) / 2, ZT - 0.07), 0.016, 1.2, seg=10)
    for (_id, x0, x1, y0, y1, mau) in KE:
        ke_sat(p, x0, x1, y0, y1, mau)
    # giá dựng cuộn banner: khung sắt thấp, thanh ngăn đứng
    _id, x0, x1, y0, y1, mau = KE_BANNER
    ks = p.bm("SatDen", bevel=0.003)
    for zz in (0.12, 0.75):
        box(ks, ((x0 + x1) / 2, y0 + 0.03, zz), (x1 - x0, 0.03, 0.03))
        box(ks, ((x0 + x1) / 2, y1 - 0.03, zz), (x1 - x0, 0.03, 0.03))
    for k in range(7):
        xx = x0 + (x1 - x0) * k / 6
        box(ks, (xx, (y0 + y1) / 2, 0.4), (0.03, y1 - y0, 0.8) if k in (0, 6) else (0.02, y1 - y0, 0.03))
        box(ks, (xx, y0 + 0.03, 0.4), (0.03, 0.03, 0.8))
    box(p.bm(mau, bevel=0.004), ((x0 + x1) / 2, y0 - 0.01, 1.3), (0.9, 0.02, 0.22))
    # góc cạnh cửa: pallet gỗ + mấy thùng carton cũ, xe đẩy hàng
    gp = p.bm("GoPallet")
    for k in range(3):
        box(gp, (-1.25, KH0 + 0.35 + k * 0.25, 0.1), (0.8, 0.09, 0.025))
    for k in range(3):
        box(gp, (-1.25 + (k - 1) * 0.35, KH0 + 0.6, 0.06), (0.08, 0.8, 0.07))
    ct = p.bm("Carton", bevel=0.004)
    box(ct, (-1.4, KH0 + 0.45, 0.3), (0.45, 0.32, 0.36), rot=(0, 0, 0.08))
    box(ct, (-1.05, KH0 + 0.5, 0.3), (0.4, 0.3, 0.36), rot=(0, 0, -0.05))
    box(ct, (-1.25, KH0 + 0.48, 0.64), (0.42, 0.3, 0.3), rot=(0, 0, 0.15))
    sx = p.bm("SatXam")
    box(sx, (1.15, KH0 + 0.35, 0.03), (0.42, 0.32, 0.02))
    tb(sx, [(1.0, KH0 + 0.52, 0.03), (1.0, KH0 + 0.55, 1.1)], 0.012, seg=6)
    tb(sx, [(1.3, KH0 + 0.52, 0.03), (1.3, KH0 + 0.55, 1.1)], 0.012, seg=6)
    tb(sx, [(1.0, KH0 + 0.55, 1.1), (1.3, KH0 + 0.55, 1.1)], 0.012, seg=6)
    for sxx in (0.97, 1.33):
        cyl(p.bm("NhuaDen"), (sxx, KH0 + 0.55, 0.08), 0.07, 0.04, seg=14, rot=(0, math.pi / 2, 0))


def quan_photo():
    p = Prop("quan_photo")
    xm = p.bm("XiMang")
    sk = p.bm("SonKem")
    go = p.bm("GachOp")
    kem = p.bm("VuaKem", bevel=0.01)
    ZR = F3 + PAR

    # ================= vỏ nhà
    box(xm, (-HW + 0.1, (0.3 + DEP) / 2, ZR / 2), (0.2, DEP - 0.3, ZR))
    box(xm, (HW - 0.1, (0.3 + DEP) / 2, ZR / 2), (0.2, DEP - 0.3, ZR))
    box(xm, (0, DEP - 0.1, ZR / 2), (W - 0.4, 0.2, ZR))
    box(xm, (0, DEP / 2, F3 + 0.08), (W - 0.4, DEP - 0.6, 0.16))
    for sd in (-1, 1):                                                            # trụ ốp gạch men
        box(go, (sd * (HW - TR / 2), 0.1, ZR / 2), (TR, 0.4, ZR))
        box(kem, (sd * (HW - TR / 2), 0.08, ZR + 0.04), (TR + 0.04, 0.46, 0.08))
    # dầm trên ô cửa + hộp cửa cuốn (cuốn hết lên khi mở)
    box(go, (0, 0.2, (ZT + F1) / 2 + 0.05), (2 * MO, 0.4, F1 - ZT + 0.1))
    box(p.bm("CuaCuonMo", bevel=0.01), (0, 0.02, ZT - 0.16), (2 * MO - 0.04, 0.3, 0.32))
    box(p.bm("NhomTrang"), (-MO + 0.03, 0.16, (ZT - 0.32) / 2), (0.05, 0.08, ZT - 0.32))
    box(p.bm("NhomTrang"), (MO - 0.03, 0.16, (ZT - 0.32) / 2), (0.05, 0.08, ZT - 0.32))
    # cửa cuốn khi đóng (chỉ hiện ngoài giờ mở cửa)
    cd = p.bm("CuaCuonDong")
    zc = ZT - 0.32
    nn = int(zc / 0.075)
    for k in range(nn):
        z = k * zc / nn
        box(cd, (0, 0.18, z + zc / nn / 2), (2 * MO - 0.08, 0.025, zc / nn - 0.006))
        box(cd, (0, 0.165, z + zc / nn - 0.005), (2 * MO - 0.08, 0.012, 0.012))
    # nền quán nhích cao 5 cm, mép bậc lát đá
    box(xm, (0, -0.15, 0.025), (2 * MO, 0.3, 0.05))

    # ================= trong quán
    tt = p.bm("TuongTrang")
    # tường trong mỏng 6 cm lùi khỏi mặt trong tường hồi (không trùng mặt -> không nhấp nháy)
    box(tt, (-XI + 0.03, (0.4 + IN) / 2, ZT / 2), (0.06, IN - 0.4, ZT))
    box(tt, (XI - 0.03, (0.4 + IN) / 2, ZT / 2), (0.06, IN - 0.4, ZT))
    box(tt, ((-XI - 0.3) / 2, IN + 0.05, ZT / 2), (XI - 0.3, 0.1, ZT))          # tường sau, trái lối rèm
    box(tt, ((0.7 + XI) / 2, IN + 0.05, ZT / 2), (XI - 0.7, 0.1, ZT))
    box(tt, (0.2, IN + 0.05, 2.65 + (ZT - 2.65) / 2), (1.0, 0.1, ZT - 2.65))
    kho(p)                                                                        # kho phía sau rèm
    # rèm vải che lối ra sau (nếp sóng)
    rm = p.bm("Rem", ang=60)
    cols = 12
    vs = []
    for i in range(cols + 1):
        xx = -0.3 + 1.0 * i / cols
        yy = IN - 0.02 + 0.03 * math.sin(i * math.pi)
        vs.append((rm.verts.new((xx, yy, 2.6)), rm.verts.new((xx, yy, 0.12))))
    for i in range(cols):
        rm.faces.new([vs[i][1], vs[i + 1][1], vs[i + 1][0], vs[i][0]])
    tb(p.bm("SatDen"), [(-0.35, IN - 0.02, 2.62), (0.75, IN - 0.02, 2.62)], 0.008, seg=6)
    # sàn gạch men sáng, trần thạch cao
    quad_uv(p.bm("GachLatSang"), [(-XI, 0.0, 0.05), (XI, 0.0, 0.05), (XI, IN, 0.05), (-XI, IN, 0.05)],
            ((0, 0), (2 * XI / 0.6, 0), (2 * XI / 0.6, IN / 0.6), (0, IN / 0.6)))
    box(p.bm("TranTrang"), (0, IN / 2 + 0.2, ZT + 0.04), (2 * XI, IN, 0.08))
    box(p.bm("GoNau"), (-XI + 0.07, IN / 2 + 0.2, 0.11), (0.02, IN - 0.4, 0.12))
    box(p.bm("GoNau"), (XI - 0.07, IN / 2 + 0.2, 0.11), (0.02, IN - 0.4, 0.12))
    # đèn tuýp trần (2 bộ) + quạt trần
    for yy in (2.0, 5.0):
        box(p.bm("NhuaTrang", bevel=0.003), (0, yy, ZT - 0.03), (1.26, 0.1, 0.05))
        cyl(p.bm("DenTuyp"), (0, yy, ZT - 0.07), 0.016, 1.2, seg=10, rot=(0, math.pi / 2, 0))
    cyl(p.bm("Inox"), (0, 3.5, ZT - 0.2), 0.012, 0.4, seg=8)
    cyl(p.bm("NhuaTrang"), (0, 3.5, ZT - 0.42), 0.12, 0.12, seg=18, r2=0.09)
    for k in range(3):
        a = k * 2 * math.pi / 3 + 0.4
        box(p.bm("NhuaKem", bevel=0.004), (math.cos(a) * 0.45, 3.5 + math.sin(a) * 0.45, ZT - 0.43), (0.68, 0.13, 0.008), rot=(0.06, 0, a))

    # ---- quầy kính ngang quán bên trái (khách đứng phía trước, chủ quán đứng sau quầy)
    QX0, QX1, QY, QD, QH = -XI + 0.06, -0.6, 2.3, 0.55, 0.98     # chừa lối đi giữa quầy và máy photo ~1,9 m
    nb = p.bm("NhomTrang", bevel=0.004)
    for xx in (QX0 + 0.02, QX1 - 0.02):
        for yy in (QY - QD / 2 + 0.02, QY + QD / 2 - 0.02):
            box(nb, (xx, yy, QH / 2), (0.03, 0.03, QH))
    for zz in (0.05, 0.45, QH - 0.02):
        box(nb, ((QX0 + QX1) / 2, QY - QD / 2 + 0.02, zz), (QX1 - QX0, 0.03, 0.03))
        box(nb, ((QX0 + QX1) / 2, QY + QD / 2 - 0.02, zz), (QX1 - QX0, 0.03, 0.03))
    box(p.bm("GoNau"), ((QX0 + QX1) / 2, QY, 0.04), (QX1 - QX0, QD, 0.06))
    box(p.bm("Giay"), ((QX0 + QX1) / 2, QY, 0.45), (QX1 - QX0 - 0.06, QD - 0.06, 0.012))       # đợt kính giữa
    kq = p.bm("KinhQuay")
    quad_uv(kq, [(QX0, QY - QD / 2, 0.06), (QX1, QY - QD / 2, 0.06), (QX1, QY - QD / 2, QH), (QX0, QY - QD / 2, QH)])
    quad_uv(kq, [(QX1, QY - QD / 2, 0.06), (QX1, QY + QD / 2, 0.06), (QX1, QY + QD / 2, QH), (QX1, QY - QD / 2, QH)])
    box(p.bm("KinhQuay"), ((QX0 + QX1) / 2, QY, QH + 0.006), (QX1 - QX0, QD, 0.012))
    # văn phòng phẩm trong quầy: hộp bút, vở, file, thước
    mau = ["GiayDo", "GiayXanh", "GiayVang", "GiayLa", "NhuaXanhDuong", "NhuaDo"]
    for lop, z0 in ((0, 0.07), (1, 0.46)):
        x = QX0 + 0.12
        while x < QX1 - 0.1:
            w = R.uniform(0.06, 0.16)
            h = R.uniform(0.05, 0.22) if lop == 0 else R.uniform(0.03, 0.12)
            box(p.bm(R.choice(mau), bevel=0.003), (x + w / 2, QY + R.uniform(-0.12, 0.12), z0 + h / 2), (w * 0.9, R.uniform(0.08, 0.3), h))
            x += w + 0.02
    # trên quầy: màn hình + bàn phím (quay về phía chủ quán), máy in nhỏ, dập ghim, xấp giấy, hộp tiền
    mx = -1.3
    box(p.bm("NhuaDen", bevel=0.004), (mx, QY + 0.12, QH + 0.03), (0.2, 0.16, 0.02))
    box(p.bm("NhuaDen"), (mx, QY + 0.12, QH + 0.15), (0.04, 0.03, 0.24))
    box(p.bm("NhuaDen", bevel=0.006), (mx, QY + 0.08, QH + 0.33), (0.5, 0.03, 0.3))
    quad_uv(p.bm("ManHinhMay"), [(mx + 0.23, QY + 0.098, QH + 0.2), (mx - 0.23, QY + 0.098, QH + 0.2),
                                 (mx - 0.23, QY + 0.098, QH + 0.46), (mx + 0.23, QY + 0.098, QH + 0.46)])
    box(p.bm("NhuaDen", bevel=0.003), (mx, QY + 0.2, QH + 0.022), (0.42, 0.13, 0.02))
    box(p.bm("NhuaDen", bevel=0.008), (-0.85, QY + 0.05, QH + 0.1), (0.42, 0.33, 0.18))           # máy in phun màu
    box(p.bm("Giay"), (-0.85, QY - 0.12, QH + 0.12), (0.22, 0.1, 0.005), rot=(-0.4, 0, 0))
    box(p.bm("Giay"), (-1.6, QY - 0.13, QH + 0.03), (0.21, 0.3, 0.04), rot=(0, 0, 0.1))
    box(p.bm("NhuaDo", bevel=0.004), (-1.82, QY - 0.12, QH + 0.03), (0.14, 0.05, 0.05))          # dập ghim
    box(p.bm("NhuaKem", bevel=0.004), (-1.72, QY + 0.15, QH + 0.05), (0.26, 0.2, 0.09))          # hộp tiền
    # ---- dọc tường phải: hai máy photo lớn quay ra lối đi
    may_photo(p, XI - 0.36, 1.6)
    may_photo(p, XI - 0.36, 3.0)
    # bàn nhỏ: máy ép plastic + máy đóng gáy lò xo
    bt = p.bm("GoNau", bevel=0.005)
    box(bt, (XI - 0.3, 4.55, 0.74), (0.55, 1.0, 0.04))
    for dy in (-0.45, 0.45):
        for dx in (-0.22, 0.22):
            box(p.bm("SatXam"), (XI - 0.3 + dx, 4.55 + dy, 0.36), (0.03, 0.03, 0.72))
    box(p.bm("MayPhoto", bevel=0.01), (XI - 0.3, 4.3, 0.82), (0.38, 0.22, 0.12))                 # máy ép plastic
    box(p.bm("NenToi"), (XI - 0.49, 4.3, 0.83), (0.01, 0.16, 0.012))
    box(p.bm("MayXam", bevel=0.008), (XI - 0.3, 4.8, 0.84), (0.34, 0.3, 0.16))                    # máy đóng gáy
    tb(p.bm("NhuaDen"), [(XI - 0.3, 4.85, 0.92), (XI - 0.3, 4.95, 1.05)], 0.012, seg=6)
    box(p.bm("GiayXanh"), (XI - 0.3, 4.6, 0.77), (0.22, 0.3, 0.01))
    # ---- kệ sắt sát tường sau phải: ram giấy, bìa hồ sơ, hộp mực
    kx0, kx1, ky = 0.9, XI - 0.05, IN - 0.25
    ks = p.bm("SatXam", bevel=0.003)
    for xx in (kx0, kx1):
        for yy in (ky - 0.2, ky + 0.2):
            box(ks, (xx, yy, 1.0), (0.035, 0.035, 2.0))
    for zz in (0.1, 0.55, 1.0, 1.45, 1.95):
        box(ks, ((kx0 + kx1) / 2, ky, zz), (kx1 - kx0, 0.42, 0.02))
    for zz in (0.12, 0.57, 1.02):
        x = kx0 + 0.18
        while x < kx1 - 0.15:
            n = R.randint(2, 5)
            mm = R.choice(["GiayDo", "GiayXanh", "GiayLa"])
            for k in range(n):
                ram_giay(p, x, ky, zz + k * 0.051, R.uniform(-0.04, 0.04), mm)
            x += 0.33
    for k in range(9):                                                             # bìa hồ sơ dựng đứng tầng trên
        box(p.bm(R.choice(mau), bevel=0.003), (kx0 + 0.1 + k * 0.1, ky, 1.47 + 0.16), (0.06, 0.3, 0.32), rot=(0, R.uniform(-0.08, 0.08), 0))
    # ---- góc trái phía sau (sau quầy): bàn máy tính in ảnh thẻ + máy in lớn, ghế xoay, phông nền xanh chụp ảnh thẻ
    box(p.bm("GoNau", bevel=0.005), (-XI + 0.35, 4.4, 0.74), (0.6, 1.3, 0.04))
    for dy in (-0.6, 0.6):
        box(p.bm("SatXam"), (-XI + 0.35, 4.4 + dy, 0.36), (0.55, 0.03, 0.72))
    box(p.bm("NhuaDen", bevel=0.006), (-XI + 0.18, 4.2, 1.05), (0.03, 0.55, 0.32))
    quad_uv(p.bm("ManHinhMay"), [(-XI + 0.2, 3.95, 0.92), (-XI + 0.2, 4.45, 0.92), (-XI + 0.2, 4.45, 1.19), (-XI + 0.2, 3.95, 1.19)])
    box(p.bm("NhuaDen"), (-XI + 0.12, 4.2, 0.85), (0.05, 0.06, 0.18))
    box(p.bm("MayPhoto", bevel=0.01), (-XI + 0.33, 4.85, 0.88), (0.45, 0.38, 0.24))              # máy in A3
    box(p.bm("NhuaDen", bevel=0.004), (-XI + 0.45, 4.2, 0.775), (0.15, 0.4, 0.02))
    quad_uv(p.bm("NhuaXanhDuong"), [(-XI + 0.065, 5.6, 0.5), (-XI + 0.065, 6.6, 0.5), (-XI + 0.065, 6.6, 2.3), (-XI + 0.065, 5.6, 2.3)])
    # ghế nhựa chờ cho khách (phía trước bên phải)
    for (gx, gy, gr) in ((0.2, 0.9, 0.3), (0.65, 0.75, -0.2)):
        gn = p.bm("NhuaDo", bevel=0.008)
        box(gn, (gx, gy, 0.47), (0.3, 0.3, 0.035), rot=(0, 0, gr))
        for sx in (-1, 1):
            for sy in (-1, 1):
                c, s = math.cos(gr), math.sin(gr)
                ox, oy = sx * 0.12, sy * 0.12
                box(gn, (gx + ox * c - oy * s, gy + ox * s + oy * c, 0.25), (0.04, 0.04, 0.42))
    # sọt rác + giấy vụn
    rows = lathe(p.bm("NhuaXanhDuong"), [(0.0, 0.05), (0.13, 0.05), (0.16, 0.4), (0.15, 0.4), (0.12, 0.07), (0.0, 0.07)], seg=16)
    _move(rows, (0.5, 3.8, 0.0))
    for k in range(10):
        x, y = R.uniform(-0.4, 1.4), R.uniform(0.6, 6.5)
        if -XI < x < XI:
            box(p.bm("Giay"), (x, y, 0.052), (R.uniform(0.04, 0.12), R.uniform(0.04, 0.1), 0.002), rot=(0, 0, R.uniform(0, 3)))
    # ---- tường trái: bảng giá, lịch, đồng hồ, bàn thờ Thần Tài đèn đỏ
    quad_uv(p.bm("BangGia"), [(-XI + 0.065, 1.35, 1.2), (-XI + 0.065, 0.6, 1.2), (-XI + 0.065, 0.6, 2.2), (-XI + 0.065, 1.35, 2.2)],
            ((1, 0), (0, 0), (0, 1), (1, 1)))
    quad_uv(p.bm("Lich"), [(-XI + 0.065, 3.6, 1.55), (-XI + 0.065, 3.2, 1.55), (-XI + 0.065, 3.2, 2.15), (-XI + 0.065, 3.6, 2.15)])
    cyl(p.bm("NhuaTrang"), (XI - 0.075, 2.3, 2.75), 0.15, 0.03, seg=24, rot=(0, math.pi / 2, 0))
    box(p.bm("NhuaDen"), (XI - 0.095, 2.3, 2.78), (0.005, 0.01, 0.1))
    box(p.bm("NhuaDen"), (XI - 0.095, 2.33, 2.75), (0.005, 0.07, 0.01))
    th = p.bm("DoTho", bevel=0.005)
    box(th, (-XI + 0.18, 6.6, 2.3), (0.34, 0.5, 0.03))
    box(th, (-XI + 0.18, 6.6, 2.46), (0.3, 0.42, 0.3))
    box(p.bm("NenToi"), (-XI + 0.34, 6.6, 2.46), (0.005, 0.34, 0.24))
    cyl(p.bm("DenDo"), (-XI + 0.34, 6.45, 2.62), 0.02, 0.05, seg=8)
    cyl(p.bm("DenDo"), (-XI + 0.34, 6.75, 2.62), 0.02, 0.05, seg=8)

    # ================= mặt tiền tầng 2 + 3, mái
    box(sk, (0, 0.1, (F1 + F2) / 2), (2 * MO, 0.2, F2 - F1))
    # biển hiệu lớn che gần hết tầng 2 (khung sắt, bắt nghiêng nhẹ)
    box(p.bm("SatDen"), (0, -0.12, F1 + 0.9), (W - 0.1, 0.06, 1.3))
    quad_uv(p.bm("BienPhoto"), [(-HW + 0.08, -0.155, F1 + 0.3), (HW - 0.08, -0.155, F1 + 0.3), (HW - 0.08, -0.155, F1 + 1.5), (-HW + 0.08, -0.155, F1 + 1.5)])
    khung_nhom_kinh(p, -1.2, 1.2, F1 + 1.75, F2 - 0.3, -0.1, 2)
    # biển vẫy dọc trên trụ phải
    box(p.bm("SatDen"), (HW - 0.12, -0.45, F1 - 0.2), (0.04, 0.7, 0.04))
    box(p.bm("SatDen"), (HW - 0.12, -0.45, F1 + 1.9), (0.04, 0.7, 0.04))
    vy = p.bm("BienVay")
    quad_uv(vy, [(HW - 0.1, -0.8, F1 - 0.15), (HW - 0.1, -0.15, F1 - 0.15), (HW - 0.1, -0.15, F1 + 1.85), (HW - 0.1, -0.8, F1 + 1.85)],
            ((1, 0), (0, 0), (0, 1), (1, 1)))
    quad_uv(vy, [(HW - 0.14, -0.15, F1 - 0.15), (HW - 0.14, -0.8, F1 - 0.15), (HW - 0.14, -0.8, F1 + 1.85), (HW - 0.14, -0.15, F1 + 1.85)])
    box(kem, (0, -0.06, F2), (2 * MO, 0.16, 0.12))
    box(sk, (0, 0.1, (F2 + F3) / 2), (2 * MO, 0.2, F3 - F2))
    khung_nhom_kinh(p, -1.3, 1.3, F2 + 0.9, F2 + 2.5, -0.07, 4)
    box(p.bm("VuaKem"), (0, -0.12, F2 + 0.85), (2.8, 0.25, 0.05))
    cuc_nong(p, 1.35, -0.3, F2 + 0.3)
    for xx in (1.05, 1.65):
        tb(p.bm("SatDen"), [(xx, 0.0, F2 + 0.28), (xx, -0.48, F2 + 0.28), (xx, 0.0, F2 + 0.0)], 0.012, seg=5)
    box(kem, (0, -0.08, F3), (2 * MO, 0.2, 0.14))
    box(sk, (0, 0.1, F3 + PAR / 2), (2 * MO, 0.2, PAR))
    box(kem, (0, 0.08, ZR + 0.04), (2 * MO, 0.3, 0.08))
    cyl(p.bm("Inox"), (-0.9, 2.2, F3 + 0.16 + 0.55), 0.5, 1.1, seg=24)
    ton_x = p.bm("Ton")
    for k in range(40):
        xa = -HW + 0.3 + (W - 0.6) * k / 40
        xb = -HW + 0.3 + (W - 0.6) * (k + 1) / 40
        za, zb = 0.02 * math.sin(k * math.pi / 2), 0.02 * math.sin((k + 1) * math.pi / 2)
        quad_uv(ton_x, [(xa, 4.0, F3 + 2.6 + za), (xb, 4.0, F3 + 2.6 + zb), (xb, 8.0, F3 + 2.3 + zb), (xa, 8.0, F3 + 2.3 + za)])
    for sx in (-HW + 0.35, HW - 0.35):
        for sy in (4.1, 7.9):
            box(p.bm("SatDen"), (sx, sy, F3 + 1.3), (0.06, 0.06, 2.3))
    # dây điện vào nhà
    for k in range(3):
        tb(p.bm("DayDien"), [(-HW + 0.2 + k * 0.04, -0.15, F1 + 0.1), (-HW + 0.25 + k * 0.04, -0.35, F1 - 0.15), (-HW + 0.1, -1.2, F1 + 0.6)], 0.006, seg=4, caps=False)
    done(p)


def standee_photo():
    """biển chữ A gấp đặt trên vỉa hè trước quán (cao 1,0 m)"""
    p = Prop("standee_photo")
    st = p.bm("SatDen")
    a = 0.22
    for sy in (-1, 1):
        y0 = sy * 0.02
        y1 = sy * 0.32
        for sx in (-0.3, 0.3):
            tb(st, [(sx, y1, 0.0), (sx, y0, 1.0)], 0.012, seg=5)
        tb(st, [(-0.3, (y0 + y1) / 2, 0.5), (0.3, (y0 + y1) / 2, 0.5)], 0.008, seg=4)
    # hai mặt in
    for sy in (-1, 1):
        n = Vector((0, sy * 0.32, -1.0)).normalized()
        def P(x, t):
            return (x, sy * (0.02 + 0.3 * (1 - t)) + sy * 0.014, 0.04 + 0.92 * t)
        c = [P(-0.28, 0.0), P(0.28, 0.0), P(0.28, 1.0), P(-0.28, 1.0)]
        if sy > 0:
            c = [P(0.28, 0.0), P(-0.28, 0.0), P(-0.28, 1.0), P(0.28, 1.0)]
        quad_uv(p.bm("Standee"), c)
    done(p)


quan_photo()
standee_photo()
result = {"log": LOG}
