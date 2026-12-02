# -*- coding: utf-8 -*-
# Nhà bà chủ trọ: nhà ống cũ kiểu Hà Nội (xây từ thời bao cấp, cơi nới tầng thượng), ngay bên trái nhà trọ của
# nhân vật chính. Chạy trong Blender:
#   exec(LIB); VP_NO_RUN = True; OUT = ".../models/nha"; exec(van_phong.py); exec(nha_chu_tro.py)
# Toạ độ Blender: X = bề ngang (mặt tiền 4,2 m, tâm x = 0), mặt tiền ở y = 0 quay về -Y (ra phố), thân nhà kéo
# về +Y (sâu 12,8 m), Z lên. Sang Godot: (x, z, -y) -> mặt tiền quay về +Z, thân kéo về -Z.
#
# Đặc điểm lấy từ nhà phố cũ Hà Nội: mặt tiền hẹp, hai trụ áp tường hai bên, gờ phào chia tầng;
#   tầng trệt: cửa xếp sắt sơn xanh mở một nửa, bạt sọc che nắng, biển "cho thuê phòng trọ", công tơ điện, chậu cây;
#   tầng 2: ban công đua, lan can con tiện, hai bộ cửa chớp gỗ sơn xanh (một bộ mở), ô thoáng vòm, dây phơi đồ;
#   tầng 3: cửa sổ chớp, "chuồng cọp" khung sắt đua ra ngoài, cục nóng điều hòa, cây cảnh;
#   mái: tường chắn mái có trụ trang trí, tầng cơi nới lùi vào trong, mái tôn, bồn nước inox, ăng-ten.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler

R = random.Random(47)
M.update({
    "VuaVang": mat("VuaVang", (0.86, 0.66, 0.26), 0.9),
    "XiMang": mat("XiMang", (0.6, 0.59, 0.56), 0.95),
    "VuaKem": mat("VuaKem", (0.88, 0.82, 0.68), 0.85),
    "SonXanhGo": mat("SonXanhGo", (0.14, 0.42, 0.3), 0.7),
    "SatXanh": mat("SatXanh", (0.1, 0.3, 0.24), 0.5, 0.6),
    "SatDen": mat("SatDen", (0.05, 0.05, 0.05), 0.5, 0.6),
    "SatGi": mat("SatGi", (0.3, 0.15, 0.08), 0.8, 0.3),
    "KinhToi": mat("KinhToi", (0.12, 0.15, 0.16), 0.08),
    "BatSoc": mat("BatSoc", (0.5, 0.6, 0.8), 0.9),
    "BienChoThue": mat("BienChoThue", (0.8, 0.1, 0.1), 0.6),
    "GachHoa": mat("GachHoa", (0.7, 0.6, 0.5), 0.6),
    "TuongTrong": mat("TuongTrong", (0.7, 0.62, 0.45), 0.9),
    "GoNau": mat("GoNau", (0.3, 0.17, 0.1), 0.5),
    "NhuaDo": mat("NhuaDo", (0.6, 0.05, 0.04), 0.4),
    "NhuaXanhDuong": mat("NhuaXanhDuong", (0.05, 0.18, 0.55), 0.4),
    "Inox": mat("Inox", (0.78, 0.78, 0.8), 0.25, 1.0),
    "Ton": mat("Ton", (0.45, 0.55, 0.6), 0.5, 0.6),
    "TonGi": mat("TonGi", (0.45, 0.3, 0.2), 0.8, 0.3),
    "La": mat("La", (0.16, 0.38, 0.14), 0.7),
    "LaVang": mat("LaVang", (0.35, 0.45, 0.12), 0.7),
    "ChauDat": mat("ChauDat", (0.55, 0.28, 0.16), 0.8),
    "NhuaTrang": mat("NhuaTrang", (0.88, 0.88, 0.85), 0.5),
    "DenDo": mat("DenDo", (1.0, 0.15, 0.08), 0.4),
    "DenTuyp": mat("DenTuyp", (0.95, 0.97, 1.0), 0.3),
    "TranhDo": mat("TranhDo", (0.7, 0.1, 0.1), 0.6),
    "QuanAoXanh": mat("QuanAoXanh", (0.15, 0.3, 0.55), 0.95),
    "QuanAoHoa": mat("QuanAoHoa", (0.75, 0.45, 0.5), 0.95),
    "QuanAoTrang": mat("QuanAoTrang", (0.88, 0.88, 0.84), 0.95),
    "DayDien": mat("DayDien", (0.03, 0.03, 0.03), 0.6),
    "BangSo": mat("BangSo", (0.1, 0.25, 0.6), 0.5),
})

W = 4.2           # bề ngang mặt tiền
HW = W / 2
DEP = 12.8        # chiều sâu thân nhà
F0, F1, F2, F3 = 0.0, 3.5, 6.7, 9.9    # cao độ sàn các tầng
TR = 0.3          # bề rộng trụ áp tường hai bên
FW = 0.3          # mặt tường tầng trên lùi vào so với mép trụ


def _move(rows, off):
    for row in rows:
        for v in row:
            v.co += Vector(off)


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def quad_xz(b, x0, x1, z0, z1, y, u_m=None, v_m=None, flip=False):
    """mặt phẳng đứng song song mặt tiền, UV theo mét (u_m, v_m: số mét ứng với 1 lần lặp ảnh) hoặc 0..1"""
    us = (0, (x1 - x0) / u_m) if u_m else (0, 1)
    vs = (0, (z1 - z0) / v_m) if v_m else (0, 1)
    c = [(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)]
    uv = ((us[0], vs[0]), (us[1], vs[0]), (us[1], vs[1]), (us[0], vs[1]))
    if flip:
        c = list(reversed(c)); uv = tuple(reversed(uv))
    return quad_uv(b, c, uv)


def phao(b, z, y0, nho, rong=W, x=0.0):
    """gờ phào chia tầng: 3 bậc nhô ra dần"""
    box(b, (x, y0 - nho * 0.35, z - 0.12), (rong, nho * 0.7, 0.1))
    box(b, (x, y0 - nho * 0.6, z - 0.04), (rong, nho * 1.2, 0.08))
    box(b, (x, y0 - nho * 0.85, z + 0.04), (rong, nho * 1.7, 0.08))


def con_tien(b, x, y, z0, h):
    """một con tiện lan can (tiện tròn, phình giữa)"""
    rows = lathe(b, [(0.045, 0.0), (0.045, 0.05), (0.03, 0.08), (0.025, 0.16), (0.05, h * 0.5), (0.03, h - 0.12), (0.025, h - 0.08), (0.045, h - 0.04), (0.045, h)], seg=10)
    _move(rows, (x, y, z0))


def la_chop(b, frame, x0, x1, z0, z1, y, buoc=0.075):
    """cánh cửa chớp: khung + các lá sách nghiêng"""
    box(frame, ((x0 + x1) / 2, y, z1 - 0.04), (x1 - x0, 0.05, 0.08))
    box(frame, ((x0 + x1) / 2, y, z0 + 0.06), (x1 - x0, 0.05, 0.12))
    box(frame, (x0 + 0.03, y, (z0 + z1) / 2), (0.06, 0.05, z1 - z0))
    box(frame, (x1 - 0.03, y, (z0 + z1) / 2), (0.06, 0.05, z1 - z0))
    box(frame, ((x0 + x1) / 2, y, (z0 + z1) / 2), (x1 - x0, 0.05, 0.06))   # đố ngang giữa
    z = z0 + 0.14
    while z < z1 - 0.1:
        if abs(z - (z0 + z1) / 2) > 0.05:
            box(b, ((x0 + x1) / 2, y, z), (x1 - x0 - 0.1, 0.012, 0.07), rot=(math.radians(-40), 0, 0))
        z += buoc


def cua_chop(p, cx, z0, w, h, y, mo=0.0, phia=1):
    """bộ cửa chớp hai cánh trong khung (cx tâm, z0 chân, w rộng, h cao) ở mặt y; mo: góc mở cánh (độ)"""
    g = p.bm("SonXanhGo", bevel=0.004)
    s = p.bm("SonXanhGo")
    kem = p.bm("VuaKem", bevel=0.01)
    # khung bao + ô thoáng vòm phía trên
    box(kem, (cx - w / 2 - 0.06, y - 0.03, z0 + h / 2 + 0.2), (0.12, 0.1, h + 0.4))
    box(kem, (cx + w / 2 + 0.06, y - 0.03, z0 + h / 2 + 0.2), (0.12, 0.1, h + 0.4))
    box(kem, (cx, y - 0.04, z0 + h + 0.48), (w + 0.3, 0.12, 0.12))
    # vòm ô thoáng: kính tối + nan quạt
    kt = p.bm("KinhToi")
    quad_uv(kt, [(cx - w / 2, y + 0.02, z0 + h), (cx + w / 2, y + 0.02, z0 + h), (cx + w / 2, y + 0.02, z0 + h + 0.38), (cx - w / 2, y + 0.02, z0 + h + 0.38)])
    for k in range(5):
        a = math.pi * (k + 1) / 6
        box(g, (cx + math.cos(a) * 0.2 * w, y - 0.005, z0 + h + 0.03 + math.sin(a) * 0.17), (0.02, 0.02, 0.36), rot=(0, a - math.pi / 2, 0))
    box(g, (cx, y - 0.005, z0 + h + 0.02), (w, 0.04, 0.05))
    # phía sau cánh: cửa kính tối (nhìn vào nhà)
    quad_uv(kt, [(cx - w / 2, y + 0.06, z0), (cx + w / 2, y + 0.06, z0), (cx + w / 2, y + 0.06, z0 + h), (cx - w / 2, y + 0.06, z0 + h)])
    # hai cánh chớp
    for sd in (-1, 1):
        hx = cx + sd * w / 2           # bản lề ở mép ngoài
        a = math.radians(mo) * sd
        # dựng cánh ở gốc toạ độ bản lề rồi xoay quanh trục Z (chỉ xoay các đỉnh mới thêm)
        cu_s, cu_g = set(s.verts), set(g.verts)
        x0, x1 = (0.0, w / 2) if sd < 0 else (-w / 2, 0.0)
        la_chop(s, g, x0, x1, 0.0, h, 0.0)
        Mx = Matrix.Translation(Vector((hx, y - 0.03, z0))) @ Matrix.Rotation(a, 4, 'Z')   # mở ra phía ngoài phố
        bmesh.ops.transform(s, matrix=Mx, verts=[v for v in s.verts if v not in cu_s])
        bmesh.ops.transform(g, matrix=Mx, verts=[v for v in g.verts if v not in cu_g])
        # bản lề / chốt sắt
        box(p.bm("SatDen"), (hx, y - 0.03, z0 + 0.3), (0.03, 0.03, 0.08))
        box(p.bm("SatDen"), (hx, y - 0.03, z0 + h - 0.3), (0.03, 0.03, 0.08))


def chau_cay(p, x, y, z, r=0.16, cao=0.35, la="La"):
    rows = lathe(p.bm("ChauDat"), [(0.0, 0.0), (r * 0.75, 0.0), (r, cao * 0.55), (r * 1.08, cao * 0.6), (r * 1.08, cao * 0.66), (0.0, cao * 0.66)], seg=14, cap_top=True)
    _move(rows, (x, y, z))
    b = p.bm(la, sub=1)
    for k in range(R.randint(4, 7)):
        ell(b, (x + R.uniform(-r, r), y + R.uniform(-r, r), z + cao * 0.66 + R.uniform(0.05, 0.25)), (R.uniform(0.08, 0.16), R.uniform(0.08, 0.16), R.uniform(0.07, 0.13)), seg=8, rings=5)


def quan_ao(p, x, y, z, rong, dai, mau):
    q = p.bm(mau, solid=0.004)
    quad_uv(q, [(x - rong / 2, y, z - dai), (x + rong / 2, y, z - dai), (x + rong / 2, y, z), (x - rong / 2, y, z)])
    tb(p.bm("SatDen"), [(x - rong / 2 - 0.02, y, z + 0.02), (x, y, z + 0.08), (x + rong / 2 + 0.02, y, z + 0.02)], 0.004, seg=4)


def nha_chu_tro():
    p = Prop("nha_chu_tro")
    vv = p.bm("VuaVang")
    xm = p.bm("XiMang")
    kem = p.bm("VuaKem", bevel=0.01)

    # ---------------- thân nhà: hai tường hồi (xi măng, lộ ra khi nhà bên thấp hơn), tường sau, sàn mái
    box(xm, (-HW + 0.1, DEP / 2, F3 / 2), (0.2, DEP, F3))
    box(xm, (HW - 0.1, DEP / 2, F3 / 2), (0.2, DEP, F3))
    box(xm, (0, DEP - 0.1, F3 / 2), (W, 0.2, F3))
    box(xm, (0, DEP / 2, F3 + 0.08), (W, DEP, 0.16))

    # ---------------- hai trụ áp tường mặt tiền + chân trụ, đầu trụ
    for sd in (-1, 1):
        x = sd * (HW - TR / 2)
        box(vv, (x, 0.15, F3 / 2), (TR, 0.3, F3))
        box(kem, (x, 0.13, 0.25), (TR + 0.06, 0.36, 0.5))                  # chân trụ
        for zf in (F1, F2):
            box(kem, (x, 0.1, zf - 0.35), (TR + 0.08, 0.4, 0.12))           # mũ trụ mỗi tầng

    # ---------------- TẦNG TRỆT: lòng nhà nhìn qua cửa xếp
    IN = 4.4                                    # sâu phòng khách nhìn thấy
    tt = p.bm("TuongTrong")
    box(tt, (0, IN + 0.1, 1.7), (W - 0.4, 0.2, 3.4))                        # tường trong cùng
    box(tt, (-HW + 0.35, IN / 2 + 0.3, 1.7), (0.1, IN, 3.4))
    box(tt, (HW - 0.35, IN / 2 + 0.3, 1.7), (0.1, IN, 3.4))
    box(p.bm("XiMang"), (0, IN / 2 + 0.3, 3.35), (W - 0.4, IN, 0.1))         # trần
    gh = p.bm("GachHoa")
    quad_uv(gh, [(-HW + 0.3, 0.3, 0.01), (HW - 0.3, 0.3, 0.01), (HW - 0.3, IN + 0.3, 0.01), (-HW + 0.3, IN + 0.3, 0.01)],
            ((0, 0), ((W - 0.6) / 0.4, 0), ((W - 0.6) / 0.4, IN / 0.4), (0, IN / 0.4)))
    # bàn thờ treo tường trong cùng: kệ gỗ, hai bóng đèn đỏ, tranh chữ đỏ, bát hương
    go = p.bm("GoNau", bevel=0.006)
    box(go, (0, IN - 0.1, 1.95), (1.2, 0.4, 0.06))
    box(go, (-0.55, IN - 0.05, 1.8), (0.06, 0.3, 0.3))
    box(go, (0.55, IN - 0.05, 1.8), (0.06, 0.3, 0.3))
    quad_uv(p.bm("TranhDo"), [(-0.3, IN - 0.005, 2.05), (0.3, IN - 0.005, 2.05), (0.3, IN - 0.005, 2.95), (-0.3, IN - 0.005, 2.95)])
    for sx in (-0.4, 0.4):
        ell(p.bm("DenDo"), (sx, IN - 0.2, 2.12), (0.05, 0.05, 0.08), seg=10, rings=6)
    rows = lathe(p.bm("ChauDat"), [(0.0, 0.0), (0.06, 0.0), (0.09, 0.08), (0.09, 0.1), (0.0, 0.1)], seg=12)
    _move(rows, (0, IN - 0.15, 1.98))
    # bàn uống trà gỗ + ghế đẩu nhựa, tivi cũ trên kệ, đèn tuýp
    box(go, (0.4, 2.2, 0.42), (1.0, 0.6, 0.05))
    for sx in (-0.05, 0.85):
        for sy in (1.95, 2.45):
            box(go, (sx, sy, 0.2), (0.05, 0.05, 0.4))
    for (sx, sy, mm) in ((-0.3, 2.2, "NhuaDo"), (1.1, 2.0, "NhuaXanhDuong")):
        rows = lathe(p.bm(mm), [(0.0, 0.0), (0.15, 0.0), (0.12, 0.27), (0.14, 0.27), (0.14, 0.3), (0.0, 0.3)], seg=12)
        _move(rows, (sx, sy, 0))
    box(p.bm("NhuaTrang"), (0.4, 2.2, 0.48), (0.18, 0.12, 0.06))           # khay ấm chén
    box(go, (-1.3, 3.4, 0.35), (0.9, 0.45, 0.7))                            # kệ tivi
    box(p.bm("SatDen"), (-1.3, 3.45, 0.95), (0.7, 0.35, 0.5))               # tivi đời cũ
    box(p.bm("DenTuyp"), (0, 2.4, 3.27), (1.2, 0.04, 0.04))
    # bậc cửa
    box(kem, (0, 0.05, 0.06), (W - 2 * TR, 0.5, 0.12))
    # dầm trên cửa
    box(vv, (0, 0.15, 3.25), (W - 2 * TR, 0.3, 0.5))

    # ---------------- cửa xếp sắt sơn xanh, kéo mở một nửa (gom bên trái)
    sx_ = p.bm("SatXanh")
    xL, xR = -HW + TR, HW - TR
    box(sx_, (0, 0.33, 3.0), (xR - xL, 0.06, 0.05))                          # ray trên
    box(sx_, (0, 0.33, 0.13), (xR - xL, 0.06, 0.03))                          # ray dưới
    x_mo = -0.35                                                              # mép cửa xếp đang kéo tới
    nan = 12
    for k in range(nan + 1):
        x = xL + (x_mo - xL) * k / nan
        box(sx_, (x, 0.33, 1.56), (0.02, 0.04, 2.86))
        if k < nan:
            xn = xL + (x_mo - xL) * (k + 1) / nan
            for zz in (0.5, 1.3, 2.1):
                # thanh chéo hình thoi
                d = Vector((xn - x, 0, 0.7))
                L = d.length
                ang = math.atan2(d.z, d.x)
                box(sx_, ((x + xn) / 2, 0.33, zz + 0.35), (L, 0.015, 0.02), rot=(0, -ang, 0))
                box(sx_, ((x + xn) / 2, 0.33, zz + 0.35), (L, 0.015, 0.02), rot=(0, ang, 0))
    # tay nắm + ổ khoá treo
    box(p.bm("SatDen"), (x_mo + 0.05, 0.3, 1.1), (0.04, 0.05, 0.18))

    # ---------------- bạt sọc che nắng + khung sắt, diềm lượn sóng
    bat = p.bm("BatSoc", solid=0.01)
    zt, zb, yo = 2.98, 2.55, -1.25
    quad_uv(bat, [(xR - 0.05, yo, zb), (xL + 0.05, yo, zb), (xL + 0.05, -0.02, zt), (xR - 0.05, -0.02, zt)],
            ((0, 0), (3.5, 0), (3.5, 1), (0, 1)))
    n = 14
    for k in range(n):
        x0 = xL + 0.05 + (xR - xL - 0.1) * k / n
        x1 = xL + 0.05 + (xR - xL - 0.1) * (k + 1) / n
        quad_uv(bat, [(x0, yo, zb - 0.16), (x1, yo, zb - 0.16), (x1, yo, zb), (x0, yo, zb)],
                ((k / n * 3.5, 0), ((k + 1) / n * 3.5, 0), ((k + 1) / n * 3.5, 0.25), (k / n * 3.5, 0.25)))
        ell(bat, ((x0 + x1) / 2, yo, zb - 0.16), ((x1 - x0) / 2, 0.01, 0.05), seg=10, rings=4)
    sd_ = p.bm("SatDen")
    tb(sd_, [(xL + 0.08, yo, zb), (xR - 0.08, yo, zb)], 0.012)
    for x in (xL + 0.1, xR - 0.1):
        tb(sd_, [(x, -0.02, zt - 0.5), (x, yo + 0.05, zb)], 0.012)

    # ---------------- biển cho thuê trọ trên dầm cửa, số nhà, công tơ điện, dây điện
    quad_uv(p.bm("BienChoThue"), [(-0.85, -0.01, 3.04), (0.85, -0.01, 3.04), (0.85, -0.01, 3.47), (-0.85, -0.01, 3.47)])
    box(p.bm("SatDen"), (0, 0.0, 3.255), (1.74, 0.02, 0.47))
    box(p.bm("BangSo"), (HW - TR / 2, -0.01, 2.3), (0.22, 0.02, 0.16))
    box(p.bm("NhuaTrang", bevel=0.005), (-HW + TR / 2, -0.03, 1.9), (0.22, 0.1, 0.3))   # hộp công tơ
    dd = p.bm("DayDien")
    for k in range(3):
        tb(dd, [(-HW + TR / 2 + 0.06 * (k - 1), -0.03, 2.05), (-HW + TR / 2 + 0.06 * (k - 1), -0.05, 3.2), (-HW - 0.02, -0.25 - 0.05 * k, 4.6 + 0.08 * k)], 0.008, seg=5)
    # hai chậu cây hai bên cửa
    chau_cay(p, xL + 0.25, -0.35, 0.0, 0.2, 0.45)
    chau_cay(p, xR - 0.25, -0.35, 0.0, 0.18, 0.4, "LaVang")

    # ---------------- TẦNG 2 (F1): ban công đua, lan can con tiện, hai bộ cửa chớp
    phao(kem, F1, 0.0, 0.25)
    BC = -0.95                                                                # mép ngoài ban công
    box(vv, (0, (BC + 0.3) / 2, F1 + 0.075), (W - 0.1, 0.3 - BC, 0.15))     # sàn ban công
    box(kem, (0, BC - 0.03, F1 - 0.05), (W - 0.06, 0.1, 0.14))              # gờ dưới sàn ban công
    for sx in (-1.4, 0.0, 1.4):                                               # công-xôn đỡ
        box(kem, (sx, BC / 2 + 0.1, F1 - 0.2), (0.12, -BC, 0.25))
    ct = p.bm("VuaKem")
    for sd in (-1, 1):
        box(kem, (sd * (HW - 0.17), BC + 0.1, F1 + 0.6), (0.2, 0.2, 0.9))    # cột đầu lan can
    x = -HW + 0.36
    while x < HW - 0.3:
        con_tien(ct, x, BC + 0.1, F1 + 0.2, 0.7)
        x += 0.15
    box(kem, (0, BC + 0.1, F1 + 0.17), (W - 0.3, 0.16, 0.06))
    box(kem, (0, BC + 0.1, F1 + 0.95), (W - 0.2, 0.22, 0.08))               # tay vịn
    # mặt tường tầng 2 + hai bộ cửa chớp (trái đóng, phải mở hé)
    y2 = FW
    quad_xz(vv, -HW + TR, -1.55, F1 + 0.15, F2, y2, 2.0, 2.0)
    quad_xz(vv, -0.25, 0.25, F1 + 0.15, F2, y2, 2.0, 2.0)
    quad_xz(vv, 1.55, HW - TR, F1 + 0.15, F2, y2, 2.0, 2.0)
    quad_xz(vv, -1.55, -0.25, F1 + 2.95, F2, y2, 2.0, 2.0)
    quad_xz(vv, 0.25, 1.55, F1 + 2.95, F2, y2, 2.0, 2.0)
    cua_chop(p, -0.9, F1 + 0.15, 1.0, 2.35, y2, mo=0.0)
    cua_chop(p, 0.9, F1 + 0.15, 1.0, 2.35, y2, mo=75.0)
    # cây cảnh trên ban công, dây phơi đồ, cục nóng điều hòa
    chau_cay(p, -1.6, BC + 0.4, F1 + 0.15, 0.16, 0.35)
    chau_cay(p, -1.2, BC + 0.45, F1 + 0.15, 0.13, 0.3, "LaVang")
    chau_cay(p, 1.65, BC + 0.4, F1 + 0.15, 0.17, 0.4)
    tb(p.bm("SatDen"), [(-HW + 0.2, BC + 0.25, F1 + 2.35), (HW - 0.2, BC + 0.25, F1 + 2.35)], 0.006, seg=4)
    quan_ao(p, -1.0, BC + 0.25, F1 + 2.33, 0.5, 0.65, "QuanAoXanh")
    quan_ao(p, -0.35, BC + 0.25, F1 + 2.33, 0.45, 0.55, "QuanAoHoa")
    quan_ao(p, 0.3, BC + 0.25, F1 + 2.33, 0.35, 0.8, "QuanAoTrang")
    nt = p.bm("NhuaTrang", bevel=0.01)
    box(nt, (1.3, BC + 0.55, F1 + 0.42), (0.75, 0.28, 0.52))
    cyl(p.bm("SatDen"), (1.3, BC + 0.41, F1 + 0.42), 0.17, 0.02, seg=20, rot=(math.pi / 2, 0, 0))
    tb(p.bm("NhuaTrang"), [(1.65, BC + 0.6, F1 + 0.5), (1.85, 0.3, F1 + 0.5), (1.85, 0.3, F1 + 2.2)], 0.02, seg=6)

    # ---------------- TẦNG 3 (F2): cửa sổ chớp + chuồng cọp sắt
    phao(kem, F2, 0.0, 0.28)
    box(kem, (0, -0.1, F2 + 0.06), (W - 0.1, 0.4, 0.12))
    y3 = FW
    quad_xz(vv, -HW + TR, HW - TR, F2 + 0.12, F2 + 0.75, y3, 2.0, 2.0)
    quad_xz(vv, -HW + TR, HW - TR, F2 + 2.45, F3, y3, 2.0, 2.0)
    quad_xz(vv, -HW + TR, -1.45, F2 + 0.75, F2 + 2.45, y3, 2.0, 2.0)
    quad_xz(vv, -0.35, 0.35, F2 + 0.75, F2 + 2.45, y3, 2.0, 2.0)
    quad_xz(vv, 1.45, HW - TR, F2 + 0.75, F2 + 2.45, y3, 2.0, 2.0)
    cua_chop(p, -0.9, F2 + 0.75, 1.1, 1.3, y3, mo=110.0)
    cua_chop(p, 0.9, F2 + 0.75, 1.1, 1.3, y3, mo=20.0)
    # chuồng cọp: khung hộp sắt đua ra 0,65 m, song dọc, đáy tôn, bên trong cây cảnh + lồng chim
    sg = p.bm("SatGi")
    CY = -0.6
    z0, z1 = F2 + 0.35, F2 + 2.55
    for (xx, yy) in ((-1.85, CY), (1.85, CY), (-1.85, 0.25), (1.85, 0.25)):
        box(sg, (xx, yy, (z0 + z1) / 2), (0.035, 0.035, z1 - z0))
    for zz in (z0, z0 + 0.9, z1):
        box(sg, (0, CY, zz), (3.72, 0.03, 0.03))
        for sd in (-1, 1):
            box(sg, (sd * 1.85, (CY + 0.25) / 2, zz), (0.03, 0.85, 0.03))
    x = -1.85 + 0.12
    while x < 1.85:
        box(sg, (x, CY, (z0 + z1) / 2), (0.014, 0.014, z1 - z0))
        x += 0.12
    for sd in (-1, 1):
        y_ = CY + 0.12
        while y_ < 0.25:
            box(sg, (sd * 1.85, y_, (z0 + z1) / 2), (0.014, 0.014, z1 - z0))
            y_ += 0.12
    box(p.bm("TonGi"), (0, (CY + 0.25) / 2, z0 - 0.01), (3.72, 0.85, 0.02))
    box(p.bm("TonGi"), (0, (CY + 0.25) / 2 + 0.03, z1 + 0.06), (3.9, 1.0, 0.02), rot=(math.radians(-8), 0, 0))
    chau_cay(p, -1.4, CY + 0.35, z0, 0.15, 0.35)
    chau_cay(p, 1.3, CY + 0.3, z0, 0.18, 0.45, "LaVang")
    rows = lathe(p.bm("GoNau"), [(0.0, 0.0), (0.14, 0.0), (0.14, 0.3), (0.1, 0.38), (0.0, 0.42)], seg=12)
    _move(rows, (0.2, CY + 0.25, z1 - 0.65))
    tb(p.bm("SatDen"), [(0.2, CY + 0.25, z1 - 0.23), (0.2, CY + 0.25, z1)], 0.004, seg=4)

    # ---------------- MÁI: tường chắn mái có trụ trang trí + tầng cơi nới lùi vào trong
    phao(kem, F3, 0.0, 0.3)
    quad_xz(vv, -HW + TR, HW - TR, F3, F3 + 0.95, FW - 0.1, 2.0, 2.0)
    box(vv, (0, FW - 0.0, F3 + 0.475), (W - 2 * TR, 0.2, 0.95))
    box(kem, (0, FW - 0.05, F3 + 1.0), (W, 0.34, 0.1))
    for sd in (-1, 1):
        box(vv, (sd * (HW - TR / 2), 0.15, F3 + 0.65), (TR, 0.3, 1.3))
        cyl(kem, (sd * (HW - TR / 2), 0.15, F3 + 1.42), 0.12, 0.24, seg=12, r2=0.06)   # chóp trụ
    # ô trang trí giữa tường chắn mái (song tiện nhỏ)
    for k in range(7):
        con_tien(ct, -0.6 + k * 0.2, FW - 0.12, F3 + 0.18, 0.55)
    # tầng cơi nới: tường xi măng, cửa đi + cửa sổ nhôm kính, mái tôn đua ra sân thượng
    LUI = 2.4
    H4 = 2.7
    box(xm, (0, (LUI + DEP) / 2, F3 + H4 / 2 + 0.16), (W - 0.2, DEP - LUI, H4))
    quad_uv(p.bm("KinhToi"), [(0.4, LUI - 0.01, F3 + 0.2), (1.2, LUI - 0.01, F3 + 0.2), (1.2, LUI - 0.01, F3 + 2.2), (0.4, LUI - 0.01, F3 + 2.2)])
    box(p.bm("SatDen"), (0.8, LUI - 0.02, F3 + 1.2), (0.84, 0.03, 2.04))
    quad_uv(p.bm("KinhToi"), [(-1.6, LUI - 0.01, F3 + 1.0), (-0.4, LUI - 0.01, F3 + 1.0), (-0.4, LUI - 0.01, F3 + 2.0), (-1.6, LUI - 0.01, F3 + 2.0)])
    for zz in (1.0, 1.5, 2.0):
        box(p.bm("SatXanh"), (-1.0, LUI - 0.04, F3 + zz), (1.25, 0.02, 0.02))
    ton = p.bm("Ton", solid=0.006)
    # tôn sóng: dải lượn sin theo bề ngang
    n = 40
    for k in range(n):
        x0 = -HW + W * k / n
        x1 = -HW + W * (k + 1) / n
        z0_ = 0.025 * math.sin(k * math.pi / 2)
        z1_ = 0.025 * math.sin((k + 1) * math.pi / 2)
        quad_uv(ton, [(x0, 0.6, F3 + 2.45 + z0_), (x1, 0.6, F3 + 2.45 + z1_), (x1, LUI + 0.1, F3 + 2.95 + z1_), (x0, LUI + 0.1, F3 + 2.95 + z0_)])
    for sx in (-1.8, 1.8):
        box(p.bm("SatDen"), (sx, 0.75, F3 + 1.2), (0.06, 0.06, 2.3))
    box(p.bm("SatDen"), (0, 0.75, F3 + 2.42), (W - 0.3, 0.06, 0.06))
    # bồn nước inox nằm trên giá sắt, ăng-ten, sào phơi, chậu cây trên sân thượng
    inox = p.bm("Inox")
    cyl(inox, (-1.0, LUI + 1.6, F3 + H4 + 0.95), 0.5, 1.4, seg=24, rot=(0, math.pi / 2, 0))
    for sx in (-1.55, -0.45):
        box(p.bm("SatDen"), (sx, LUI + 1.6, F3 + H4 + 0.3), (0.06, 0.8, 0.06))
        for sy in (-0.35, 0.35):
            box(p.bm("SatDen"), (sx, LUI + 1.6 + sy, F3 + H4 + 0.3), (0.05, 0.05, 0.6))
    tb(p.bm("SatDen"), [(1.2, LUI + 2.0, F3 + H4 + 0.16), (1.2, LUI + 2.0, F3 + H4 + 2.4)], 0.02, seg=6)
    for k in range(4):
        tb(p.bm("SatDen"), [(1.2 - 0.35 + k * 0.05, LUI + 2.0, F3 + H4 + 2.0 + k * 0.1), (1.2 + 0.35 - k * 0.05, LUI + 2.0, F3 + H4 + 2.0 + k * 0.1)], 0.008, seg=4)
    chau_cay(p, -1.6, 1.4, F3 + 0.16, 0.2, 0.5)
    chau_cay(p, 1.5, 1.6, F3 + 0.16, 0.22, 0.55, "LaVang")
    chau_cay(p, -0.6, 1.2, F3 + 0.16, 0.15, 0.35)
    tb(p.bm("SatDen"), [(-1.9, 1.3, F3 + 1.7), (0.0, 1.3, F3 + 1.75)], 0.01, seg=4)
    quan_ao(p, -1.4, 1.3, F3 + 1.68, 0.5, 0.6, "QuanAoTrang")
    quan_ao(p, -0.8, 1.3, F3 + 1.7, 0.4, 0.5, "QuanAoXanh")

    done(p)


nha_chu_tro()
result = {"log": LOG}
