# -*- coding: utf-8 -*-
# Nhà hàng xóm ngay bên phải nhà cấp 4 mình thuê (chỉ để nhìn, không tương tác). Chạy trong Blender:
#   exec(LIB); VP_NO_RUN = True; OUT = ".../models/nha"; exec(van_phong.py); exec(nha_ben.py)
# Toạ độ Blender: X = bề ngang (mặt tiền 4,1 m, tâm x = 0), mặt tiền ở y = 0 quay về -Y (ra phố), thân nhà kéo
# về +Y (sâu 12,8 m), Z lên. Sang Godot: (x, z, -y).
#
# Nhà ống 3 tầng + tum xây khoảng những năm 2000 (khác nhà bà chủ trọ kiểu bao cấp):
#   - tầng trệt + hai trụ ốp gạch men kem 20x40, cửa cuốn tôn sóng đóng kín, hộp cuốn, dốc xi măng dắt xe,
#     biển "nhà có chó dữ", biển số nhà, bàn thờ thổ địa nhỏ ở chân trụ;
#   - tầng 2: ban công đua, lan can inox, cửa nhôm kính trượt 4 cánh, cục nóng điều hòa, giá phơi đồ,
#     chậu hoa giấy rủ xuống lan can;
#   - tầng 3: cửa sổ nhôm kính, "chuồng cọp" sắt sơn trắng mái tôn đua ra ngoài, cục nóng trên giá;
#   - mái: tường chắn mái, tum cầu thang lùi vào có mái tôn, máy nước nóng năng lượng mặt trời, bồn inox;
#   - tường hồi xi măng lộ ra trên nhà cấp 4 bên trái, chữ phun sơn "khoan cắt bê tông".
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler

R = random.Random(11)
M.update({
    "GachOp": mat("GachOp", (0.86, 0.8, 0.66), 0.35),
    "SonHong": mat("SonHong", (0.86, 0.7, 0.66), 0.9),
    "XiMang": mat("XiMang", (0.6, 0.59, 0.56), 0.95),
    "VuaKem": mat("VuaKem", (0.88, 0.82, 0.68), 0.85),
    "CuaCuon": mat("CuaCuon", (0.55, 0.57, 0.58), 0.45, 0.7),
    "NhomTrang": mat("NhomTrang", (0.82, 0.83, 0.84), 0.35, 0.8),
    "NhomKinh": mat("NhomKinh", (0.2, 0.32, 0.36), 0.08),
    "Inox": mat("Inox", (0.78, 0.78, 0.8), 0.22, 1.0),
    "SatTrang": mat("SatTrang", (0.85, 0.85, 0.82), 0.5, 0.3),
    "SatDen": mat("SatDen", (0.05, 0.05, 0.05), 0.5, 0.6),
    "Ton": mat("Ton", (0.36, 0.47, 0.56), 0.55, 0.35),
    "TonDo": mat("TonDo", (0.55, 0.16, 0.12), 0.6, 0.3),
    "NhuaTrang": mat("NhuaTrang", (0.88, 0.88, 0.85), 0.5),
    "NhuaDo": mat("NhuaDo", (0.6, 0.05, 0.04), 0.4),
    "ChauDat": mat("ChauDat", (0.55, 0.28, 0.16), 0.8),
    "Dat": mat("Dat", (0.2, 0.13, 0.08), 0.95),
    "La": mat("La", (0.16, 0.38, 0.14), 0.7),
    "HoaGiay": mat("HoaGiay", (0.78, 0.12, 0.45), 0.7),
    "OngNhiet": mat("OngNhiet", (0.05, 0.08, 0.1), 0.1),
    "BienSoNha11": mat("BienSoNha11", (0.1, 0.25, 0.6), 0.5),
    "BienCho": mat("BienCho", (0.9, 0.85, 0.2), 0.5),
    "QuangCaoTuong": mat("QuangCaoTuong", (0.1, 0.1, 0.1), 0.9),
    "DoTho": mat("DoTho", (0.6, 0.1, 0.06), 0.5),
    "DayDien": mat("DayDien", (0.03, 0.03, 0.03), 0.6),
    "QuanAoTrang": mat("QuanAoTrang", (0.88, 0.88, 0.84), 0.95),
    "QuanAoXanh": mat("QuanAoXanh", (0.15, 0.3, 0.55), 0.95),
    "QuanAoHoa": mat("QuanAoHoa", (0.75, 0.45, 0.5), 0.95),
})

W = 4.1
HW = W / 2
DEP = 12.8
F1, F2, F3 = 3.6, 6.8, 10.0
TR = 0.3                 # trụ ốp gạch hai bên
PAR = 1.05               # tường chắn mái


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def _move(rows, off):
    for row in rows:
        for v in row:
            v.co += Vector(off)


def ton_song(b, x0, x1, y0, y1, z0, z1, n=None, bien=0.02):
    n = n or max(4, int((x1 - x0) / 0.0381))
    for k in range(n):
        xa = x0 + (x1 - x0) * k / n
        xb = x0 + (x1 - x0) * (k + 1) / n
        za = bien * math.sin(k * math.pi / 2)
        zb = bien * math.sin((k + 1) * math.pi / 2)
        quad_uv(b, [(xa, y0, z0 + za), (xb, y0, z0 + zb), (xb, y1, z1 + zb), (xa, y1, z1 + za)])


def cuc_nong(p, x, y, z, rot=0.0):
    """cục nóng điều hòa 0,8 x 0,3 x 0,55, mặt quạt quay ra phố (-Y)"""
    box(p.bm("NhuaTrang", bevel=0.01), (x, y, z + 0.275), (0.8, 0.3, 0.55), rot=(0, 0, rot))
    cyl(p.bm("SatDen"), (x - 0.12, y - 0.151, z + 0.29), 0.2, 0.01, seg=20, rot=(math.pi / 2, 0, 0))
    for k in range(4):
        box(p.bm("NhuaTrang"), (x - 0.12, y - 0.16, z + 0.29), (0.4, 0.008, 0.012), rot=(0, k * math.pi / 4, 0))


def khung_nhom_kinh(p, x0, x1, z0, z1, y, n_canh, nhom="NhomTrang"):
    """cửa / cửa sổ nhôm kính: khung bao + n cánh, kính lùi sau khung"""
    nb = p.bm(nhom, bevel=0.003)
    box(nb, ((x0 + x1) / 2, y, z0 + 0.025), (x1 - x0, 0.07, 0.05))
    box(nb, ((x0 + x1) / 2, y, z1 - 0.025), (x1 - x0, 0.07, 0.05))
    for k in range(n_canh + 1):
        xx = x0 + 0.025 + k * (x1 - x0 - 0.05) / n_canh
        box(nb, (xx, y - (0.01 if k % 2 else 0.0), (z0 + z1) / 2), (0.05, 0.06, z1 - z0 - 0.1))
    quad_uv(p.bm("NhomKinh"), [(x0 + 0.04, y + 0.02, z0 + 0.05), (x1 - 0.04, y + 0.02, z0 + 0.05),
                               (x1 - 0.04, y + 0.02, z1 - 0.05), (x0 + 0.04, y + 0.02, z1 - 0.05)])


def hoa_giay(p, x, y, z, rong, rui):
    """chậu hoa giấy: thân dây vươn lên rồi rủ qua lan can, chùm hoa hồng sẫm lẫn lá"""
    rows = lathe(p.bm("ChauDat"), [(0.0, 0.0), (0.14, 0.0), (0.2, 0.32), (0.22, 0.35), (0.19, 0.35), (0.0, 0.33)], seg=16)
    _move(rows, (x, y, z))
    th = p.bm("La")
    hg = p.bm("HoaGiay", solid=0.003)
    la = p.bm("La", solid=0.003)
    for k in range(9):
        sx = x + R.uniform(-rong / 2, rong / 2)
        pts = [(x + R.uniform(-0.05, 0.05), y, z + 0.33), (sx * 0.5 + x * 0.5, y - 0.2, z + 1.1), (sx, y - 0.55, z + 1.05),
               (sx + R.uniform(-0.1, 0.1), y - 0.62, z + 1.05 - rui * R.uniform(0.4, 1.0))]
        tb(th, pts, 0.008, seg=4, caps=False)
        for t in range(18):
            a = t / 17
            i = min(2, int(a * 3))
            pa, pb = Vector(pts[i]), Vector(pts[i + 1])
            c = pa.lerp(pb, a * 3 - i) + Vector((R.uniform(-0.12, 0.12), R.uniform(-0.08, 0.08), R.uniform(-0.1, 0.1)))
            b_ = hg if R.random() < 0.55 else la
            sz = R.uniform(0.05, 0.09)
            rot = Euler((R.uniform(0, 3), R.uniform(0, 3), R.uniform(0, 3))).to_matrix()
            quad_uv(b_, [tuple(c + rot @ Vector(v) * sz) for v in ((-0.5, 0, -0.5), (0.5, 0, -0.5), (0.5, 0, 0.5), (-0.5, 0, 0.5))])


def nha_ben():
    p = Prop("nha_ben")
    xm = p.bm("XiMang")
    sh = p.bm("SonHong")
    go = p.bm("GachOp")
    kem = p.bm("VuaKem", bevel=0.01)
    ZT = F3 + PAR

    # ---------------- thân: tường hồi xi măng (cao tới tường chắn mái), tường sau, sàn mái
    box(xm, (-HW + 0.1, (0.3 + DEP) / 2, ZT / 2), (0.2, DEP - 0.3, ZT))
    box(xm, (HW - 0.1, (0.3 + DEP) / 2, ZT / 2), (0.2, DEP - 0.3, ZT))
    box(xm, (0, DEP - 0.1, ZT / 2), (W - 0.4, 0.2, ZT))
    box(xm, (0, DEP / 2, F3 + 0.08), (W - 0.4, DEP - 0.6, 0.16))
    # chữ phun sơn quảng cáo trên tường hồi trái (lộ ra phía trên mái nhà cấp 4)
    quad_uv(p.bm("QuangCaoTuong"), [(-HW - 0.012, 6.8, 5.2), (-HW - 0.012, 2.2, 5.2), (-HW - 0.012, 2.2, 7.5), (-HW - 0.012, 6.8, 7.5)])

    # ---------------- hai trụ mặt tiền ốp gạch men, suốt chiều cao
    for sd in (-1, 1):
        x = sd * (HW - TR / 2)
        box(go, (x, 0.1, ZT / 2), (TR, 0.4, ZT))
        box(kem, (x, 0.08, ZT + 0.04), (TR + 0.04, 0.46, 0.08))

    # ---------------- TẦNG TRỆT: cửa cuốn đóng, hộp cuốn, dải ốp gạch trên
    XI = HW - TR
    box(go, (0, 0.2, (F1 - 0.35 + F1) / 2), (2 * XI, 0.4, 0.35))
    cc = p.bm("CuaCuon")
    zc = F1 - 0.35 - 0.3
    box(p.bm("CuaCuon", bevel=0.01), (0, 0.0, zc + 0.15), (2 * XI - 0.04, 0.32, 0.3))          # hộp cuốn
    n = int(zc / 0.075)
    for k in range(n):
        z = k * zc / n
        box(cc, (0, 0.22, z + zc / n / 2), (2 * XI - 0.02, 0.025, zc / n - 0.006))           # nan cửa
        box(cc, (0, 0.205, z + zc / n - 0.005), (2 * XI - 0.02, 0.012, 0.012))               # gờ nối nan
    for sd in (-1, 1):
        box(p.bm("NhomTrang"), (sd * (XI - 0.03), 0.2, zc / 2), (0.05, 0.08, zc))             # ray
    box(p.bm("CuaCuon", bevel=0.005), (0, 0.19, 0.06), (2 * XI - 0.06, 0.06, 0.12))           # đáy cửa
    box(p.bm("SatDen"), (0.0, 0.15, 0.1), (0.14, 0.04, 0.05))                                  # tay kéo
    box(p.bm("SatDen"), (-1.2, 0.155, 0.08), (0.06, 0.03, 0.08))                              # khóa sàn
    box(p.bm("SatDen"), (1.2, 0.155, 0.08), (0.06, 0.03, 0.08))
    # mảng tường sau cửa cuốn (không nhìn xuyên vào nhà qua khe)
    box(sh, (0, 0.45, zc / 2), (2 * XI, 0.1, zc))
    # dốc xi măng dắt xe trước cửa
    box(xm, (0, -0.32, 0.03), (2 * XI - 0.2, 0.64, 0.12), rot=(math.radians(-10), 0, 0))
    # biển số nhà, biển "nhà có chó dữ", bàn thờ thổ địa ở chân trụ trái
    quad_uv(p.bm("BienSoNha11"), [(HW - 0.28, -0.102, 2.1), (HW - 0.02, -0.102, 2.1), (HW - 0.02, -0.102, 2.26), (HW - 0.28, -0.102, 2.26)])
    box(p.bm("CuaCuon", bevel=0.004), (HW - 0.15, -0.106, 1.55), (0.26, 0.012, 0.18))
    quad_uv(p.bm("BienCho"), [(HW - 0.27, -0.113, 1.47), (HW - 0.03, -0.113, 1.47), (HW - 0.03, -0.113, 1.63), (HW - 0.27, -0.113, 1.63)])
    tho = p.bm("DoTho", bevel=0.005)
    box(tho, (-HW + 0.15, -0.25, 0.22), (0.26, 0.2, 0.3))
    box(tho, (-HW + 0.15, -0.25, 0.4), (0.3, 0.24, 0.04))
    cyl(p.bm("ChauDat"), (-HW + 0.15, -0.3, 0.27), 0.04, 0.06, seg=10)
    for k in range(3):
        tb(p.bm("SatDen"), [(-HW + 0.12 + k * 0.03, -0.3, 0.29), (-HW + 0.12 + k * 0.03, -0.3, 0.42)], 0.002, seg=3)

    # ---------------- TẦNG 2: tường sơn, ban công đua, lan can inox, cửa nhôm kính trượt
    box(sh, (0, 0.1, (F1 + F2) / 2), (2 * XI, 0.2, F2 - F1))     # mảng tường (lỗ cửa phủ bằng khung nhôm kính phía trước)
    BC = 0.9
    box(xm, (0, -BC / 2, F1 + 0.075), (2 * XI, BC, 0.15))
    box(go, (0, -BC - 0.01, F1 + 0.075), (2 * XI, 0.02, 0.17))
    khung_nhom_kinh(p, -1.4, 1.4, F1 + 0.15, F2 - 0.55, -0.07, 4)
    ix = p.bm("Inox")
    zr = F1 + 0.15
    for k in range(9):
        xx = -XI + 0.06 + k * (2 * XI - 0.12) / 8
        tb(ix, [(xx, -BC + 0.05, zr), (xx, -BC + 0.05, zr + 1.0)], 0.018, seg=8)
    for zz, r in ((zr + 1.0, 0.025), (zr + 0.6, 0.012), (zr + 0.35, 0.012), (zr + 0.1, 0.012)):
        tb(ix, [(-XI + 0.02, -0.05, zz), (-XI + 0.02, -BC + 0.05, zz), (XI - 0.02, -BC + 0.05, zz), (XI - 0.02, -0.05, zz)], r, seg=8)
    cuc_nong(p, 1.35, -0.55, zr)
    # giá phơi inox + quần áo
    tb(ix, [(-1.5, -0.6, zr + 1.55), (0.6, -0.6, zr + 1.55)], 0.012, seg=6)
    for sx in (-1.5, 0.6):
        tb(ix, [(sx, -0.6, zr), (sx, -0.6, zr + 1.55)], 0.012, seg=6)
    for (x, mau, rong, dai) in ((-1.25, "QuanAoTrang", 0.4, 0.6), (-0.75, "QuanAoHoa", 0.35, 0.7), (-0.25, "QuanAoXanh", 0.45, 0.55), (0.25, "QuanAoTrang", 0.3, 0.4)):
        q = p.bm(mau, solid=0.004)
        quad_uv(q, [(x - rong / 2, -0.6, zr + 1.5 - dai), (x + rong / 2, -0.6, zr + 1.5 - dai), (x + rong / 2, -0.6, zr + 1.5), (x - rong / 2, -0.6, zr + 1.5)])
    hoa_giay(p, -1.55, -0.7, zr, 1.2, 1.1)
    # gờ chia tầng
    box(kem, (0, -0.06, F2), (2 * XI, 0.16, 0.12))

    # ---------------- TẦNG 3: cửa sổ nhôm kính + chuồng cọp sắt trắng mái tôn
    box(sh, (0, 0.1, (F2 + F3) / 2), (2 * XI, 0.2, F3 - F2))
    WX0, WX1, WZ0, WZ1 = -1.25, 1.25, F2 + 0.9, F2 + 2.5
    khung_nhom_kinh(p, WX0, WX1, WZ0, WZ1, -0.07, 2)
    st = p.bm("SatTrang", bevel=0.003)
    CY = -0.6
    CZ0, CZ1 = WZ0 - 0.15, WZ1 + 0.25
    for (xx, yy) in ((WX0 - 0.12, CY), (WX1 + 0.12, CY), (WX0 - 0.12, -0.02), (WX1 + 0.12, -0.02)):
        box(st, (xx, yy, (CZ0 + CZ1) / 2), (0.04, 0.04, CZ1 - CZ0))
    for zz in (CZ0, CZ1, CZ0 + 0.45):
        box(st, ((WX0 + WX1) / 2, CY, zz), (WX1 - WX0 + 0.28, 0.04, 0.04))
        for sx in (WX0 - 0.12, WX1 + 0.12):
            box(st, (sx, CY / 2, zz), (0.04, abs(CY), 0.04))
    for k in range(14):
        xx = WX0 - 0.05 + k * (WX1 - WX0 + 0.1) / 13
        cyl(st, (xx, CY, (CZ0 + CZ1) / 2), 0.008, CZ1 - CZ0, seg=6)
    for k in range(4):
        yy = CY + k * abs(CY) / 4
        for sx in (WX0 - 0.12, WX1 + 0.12):
            cyl(st, (sx, yy, (CZ0 + CZ1) / 2), 0.008, CZ1 - CZ0, seg=6)
    box(st, ((WX0 + WX1) / 2, CY / 2, CZ0 - 0.02), (WX1 - WX0 + 0.28, abs(CY), 0.03))            # sàn lưới chuồng cọp
    ton_song(p.bm("TonDo"), WX0 - 0.2, WX1 + 0.2, 0.0, CY - 0.15, CZ1 + 0.18, CZ1 + 0.02)
    for (xx, la) in ((-0.8, 0.3), (0.0, 0.25), (0.75, 0.35)):
        rows = lathe(p.bm("ChauDat"), [(0.0, 0.0), (0.09, 0.0), (0.12, 0.18), (0.0, 0.17)], seg=12)
        _move(rows, (xx, CY + 0.25, CZ0))
        ell(p.bm("La"), (xx, CY + 0.25, CZ0 + 0.18 + la * 0.5), (0.16, 0.14, la * 0.6), seg=10, rings=6)
    # cục nóng trên giá sắt dưới cửa sổ, ống đồng bọc bảo ôn
    sd_ = p.bm("SatDen")
    for xx in (1.15, 1.75):
        tb(sd_, [(xx, 0.0, F2 + 0.35), (xx, -0.42, F2 + 0.35), (xx, 0.0, F2 + 0.05)], 0.012, seg=5)
    cuc_nong(p, 1.45, -0.22, F2 + 0.37)
    tb(p.bm("NhuaTrang"), [(1.2, -0.08, F2 + 0.7), (1.0, -0.05, F2 + 0.95), (0.95, -0.03, WZ0 - 0.1)], 0.02, seg=6)
    box(kem, (0, -0.08, F3), (2 * XI, 0.2, 0.14))

    # ---------------- MÁI: tường chắn mái, tum cầu thang, máy nước nóng mặt trời, bồn inox
    box(sh, (0, 0.1, F3 + PAR / 2), (2 * XI, 0.2, PAR))
    box(kem, (0, 0.08, ZT + 0.04), (2 * XI, 0.3, 0.08))
    for k in range(5):                                    # ô hoa trang trí trên tường chắn mái
        xx = -1.2 + k * 0.6
        box(p.bm("NhomKinh"), (xx, -0.005, F3 + 0.55), (0.3, 0.01, 0.3), rot=(0, math.pi / 4, 0))
    TY0, TY1 = 3.5, 7.5
    TX0, TX1 = -HW + 0.2, 0.6
    box(sh, ((TX0 + TX1) / 2, (TY0 + TY1) / 2, F3 + 1.3), (TX1 - TX0, TY1 - TY0, 2.6))
    khung_nhom_kinh(p, -1.2, -0.3, F3 + 1.2, F3 + 2.1, TY0 - 0.07, 2)
    ton_song(p.bm("Ton"), TX0 - 0.15, TX1 + 0.15, TY0 - 0.3, TY1 + 0.2, F3 + 2.75, F3 + 2.45)
    # máy nước nóng năng lượng mặt trời: giá nghiêng, ống chân không, bình trụ trắng
    ox, oy, oz = 1.1, 1.4, F3 + 0.16
    nt = p.bm("NhuaTrang")
    cyl(p.bm("Inox"), (ox, oy + 1.0, oz + 1.25), 0.2, 1.4, seg=20, rot=(0, math.pi / 2, 0))
    for k in range(10):
        xx = ox - 0.6 + k * 1.2 / 9
        tb(p.bm("OngNhiet"), [(xx, oy + 0.95, oz + 1.08), (xx, oy - 0.2, oz + 0.3)], 0.028, seg=8)
    for sx in (ox - 0.68, ox + 0.68):
        tb(p.bm("Inox"), [(sx, oy - 0.25, oz), (sx, oy - 0.25, oz + 0.28), (sx, oy + 1.05, oz + 1.1)], 0.015, seg=5)
        tb(p.bm("Inox"), [(sx, oy + 1.05, oz), (sx, oy + 1.05, oz + 1.1)], 0.015, seg=5)
    cyl(p.bm("Inox"), (1.2, 4.6, F3 + 0.16 + 0.55), 0.5, 1.1, seg=24)
    cyl(p.bm("Inox"), (1.2, 4.6, F3 + 0.16 + 1.12), 0.1, 0.06, seg=12)
    # dây điện vào nhà
    for k in range(3):
        tb(p.bm("DayDien"), [(HW - 0.2 - k * 0.04, -0.12, F1 + 0.1), (HW - 0.25 - k * 0.04, -0.3, F1 - 0.2 + k * 0.05), (HW - 0.1, -1.2, F1 + 0.6)], 0.006, seg=4, caps=False)

    done(p)


nha_ben()
result = {"log": LOG}
