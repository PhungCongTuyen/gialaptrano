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
# Mặt tiền tầng 2, tầng 3 và mái dùng mô hình Tripo riêng (models/nha/mat_tien_ba_tripo.glb, Godot ghép vào);
# False thì dựng lại mặt tiền cũ bằng khối Blender bên dưới.
MAT_TIEN_TRIPO = globals().get("MAT_TIEN_TRIPO", True)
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
    "InoxBien": mat("InoxBien", (0.78, 0.79, 0.8), 0.25, 0.9),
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
    "NenToi": mat("NenToi", (0.03, 0.03, 0.03), 0.9),
    "DaMai": mat("DaMai", (0.62, 0.6, 0.56), 0.45),
    "TranVoi": mat("TranVoi", (0.82, 0.8, 0.74), 0.9),
    "VaiDem": mat("VaiDem", (0.55, 0.12, 0.12), 0.95),
    "SuTrang": mat("SuTrang", (0.9, 0.9, 0.86), 0.25),
    "ManHinhTV": mat("ManHinhTV", (0.05, 0.06, 0.07), 0.15),
    "AnhCu": mat("AnhCu", (0.55, 0.5, 0.42), 0.6),
    "CuaXepMo": mat("CuaXepMo", (0.1, 0.3, 0.24), 0.5, 0.6),
    "CuaXepDong": mat("CuaXepDong", (0.1, 0.3, 0.24), 0.5, 0.6),
    "LaLuoiHo": mat("LaLuoiHo", (0.12, 0.3, 0.12), 0.55),
    "LaVienVang": mat("LaVienVang", (0.55, 0.6, 0.2), 0.55),
    "LaKimTien": mat("LaKimTien", (0.1, 0.32, 0.08), 0.35),
    "Dat": mat("Dat", (0.2, 0.13, 0.08), 0.95),
    "ChauSu": mat("ChauSu", (0.85, 0.83, 0.78), 0.3),
    "LaBui": mat("LaBui", (0.18, 0.4, 0.15), 0.7),
    "CanhCay": mat("CanhCay", (0.25, 0.18, 0.12), 0.9),
    "GiayBao": mat("GiayBao", (0.82, 0.8, 0.72), 0.9),
    "SanGo": mat("SanGo", (0.42, 0.26, 0.14), 0.55),
    "NanLong": mat("NanLong", (0.85, 0.86, 0.84), 0.35, 0.5),
    "CanhQuat": mat("CanhQuat", (0.25, 0.5, 0.8), 0.3),
    "ChieuCoi": mat("ChieuCoi", (0.78, 0.68, 0.45), 0.85),
    "MungTuyn": mat("MungTuyn", (0.92, 0.93, 0.95), 0.9),
    # tranh ảnh trên tường (Godot gắn texture theo tên: textures/nha_chu_tro/anh_cu_1..3, lich_bloc, tranh_phong_canh)
    "AnhCu1": mat("AnhCu1", (0.6, 0.6, 0.58), 0.5),
    "AnhCu2": mat("AnhCu2", (0.62, 0.5, 0.36), 0.5),
    "AnhCu3": mat("AnhCu3", (0.55, 0.6, 0.5), 0.5),
    "LichBloc": mat("LichBloc", (0.9, 0.88, 0.84), 0.8),
    "TranhPhongCanh": mat("TranhPhongCanh", (0.4, 0.55, 0.55), 0.4),
    "KinhKhung": mat("KinhKhung", (0.8, 0.85, 0.85), 0.05),
    # bếp
    "GachDo": mat("GachDo", (0.6, 0.28, 0.18), 0.75),
    "GachOp": mat("GachOp", (0.92, 0.92, 0.9), 0.3),
    "VoiBep": mat("VoiBep", (0.62, 0.75, 0.72), 0.93),
    "GachMenBep": mat("GachMenBep", (0.92, 0.92, 0.9), 0.25),
    "DaBep": mat("DaBep", (0.16, 0.16, 0.17), 0.3),
    "RemHoa": mat("RemHoa", (0.65, 0.3, 0.3), 0.95),
    "LuaGa": mat("LuaGa", (0.25, 0.45, 1.0), 0.5),
    "NhuaXanhLa": mat("NhuaXanhLa", (0.2, 0.55, 0.25), 0.4),
    "Nhom": mat("Nhom", (0.7, 0.7, 0.72), 0.35, 0.8),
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
    box(b, (x, y0 - nho * 0.35, z - 0.12), (rong - 0.02, nho * 0.7, 0.1))
    box(b, (x, y0 - nho * 0.6, z - 0.04), (rong, nho * 1.2, 0.081))
    box(b, (x, y0 - nho * 0.85, z + 0.041), (rong + 0.02, nho * 1.7, 0.08))


def con_tien(b, x, y, z0, h):
    """một con tiện lan can (tiện tròn, phình giữa)"""
    rows = lathe(b, [(0.045, 0.0), (0.045, 0.05), (0.03, 0.08), (0.025, 0.16), (0.05, h * 0.5), (0.03, h - 0.12), (0.025, h - 0.08), (0.045, h - 0.04), (0.045, h)], seg=10)
    _move(rows, (x, y, z0))


def la_chop(b, frame, x0, x1, z0, z1, y, buoc=0.075):
    """cánh cửa chớp: khung + các lá sách nghiêng"""
    box(frame, ((x0 + x1) / 2, y, z1 - 0.04), (x1 - x0, 0.05, 0.08))
    box(frame, ((x0 + x1) / 2, y, z0 + 0.06), (x1 - x0, 0.05, 0.12))
    # khung đứng dày hơn 4 mm để mặt không trùng khung ngang ở góc (tránh nhấp nháy)
    box(frame, (x0 + 0.03, y, (z0 + z1) / 2), (0.06, 0.054, z1 - z0))
    box(frame, (x1 - 0.03, y, (z0 + z1) / 2), (0.06, 0.054, z1 - z0))
    box(frame, ((x0 + x1) / 2, y, (z0 + z1) / 2), (x1 - x0 - 0.12, 0.046, 0.06))   # đố ngang giữa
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


def _chau(p, x, y, z, r, cao, su=False):
    """chậu có miệng loe, vành dày, lớp đất trên mặt"""
    rows = lathe(p.bm("ChauSu" if su else "ChauDat"), [(0.0, 0.0), (r * 0.7, 0.0), (r * 0.72, 0.02), (r * 0.95, cao * 0.85), (r * 1.08, cao * 0.88),
                                                       (r * 1.08, cao), (r * 0.98, cao), (r * 0.93, cao * 0.92), (0.0, cao * 0.92)], seg=20)
    _move(rows, (x, y, z))
    cyl(p.bm("Dat"), (x, y, z + cao * 0.9), r * 0.93, 0.02, seg=18)


def cay_luoi_ho(p, x, y, z, r=0.15, cao_chau=0.3, n=9):
    """cây lưỡi hổ: các lá dài thẳng đứng, thon nhọn, hơi xoắn, viền vàng"""
    _chau(p, x, y, z, r, cao_chau)
    la = p.bm("LaLuoiHo", solid=0.006)
    vien = p.bm("LaVienVang", solid=0.004)
    z0 = z + cao_chau * 0.9
    for k in range(n):
        a = k * 2.4 + R.uniform(-0.3, 0.3)
        d = R.uniform(0.0, r * 0.6)
        bx, by = x + math.cos(a) * d, y + math.sin(a) * d
        h = R.uniform(0.45, 0.8)
        w = R.uniform(0.05, 0.075)
        nghieng = R.uniform(0.05, 0.25)
        xoay = a + R.uniform(-0.6, 0.6)
        seg = 6
        for i in range(seg):
            for j, (lst, ww) in enumerate(((la, w), (vien, w * 1.12))):
                t0, t1 = i / seg, (i + 1) / seg
                def P(t, s_):
                    wt = ww * (1 - t ** 1.6) * 0.5 * s_
                    ox = math.cos(xoay + t * 0.5) * wt
                    oy = math.sin(xoay + t * 0.5) * wt
                    return (bx + math.cos(a) * nghieng * t * h + ox, by + math.sin(a) * nghieng * t * h + oy, z0 + h * t)
                if j == 1:
                    # viền vàng lùi ra sau một chút
                    continue
                quad_uv(lst, [P(t0, -1), P(t0, 1), P(t1, 1), P(t1, -1)])
        # viền: dải mảnh hai mép
        for s_ in (-1, 1):
            pts = []
            for i in range(seg + 1):
                t = i / seg
                wt = w * (1 - t ** 1.6) * 0.5 * s_
                pts.append((bx + math.cos(a) * nghieng * t * h + math.cos(xoay + t * 0.5) * wt,
                            by + math.sin(a) * nghieng * t * h + math.sin(xoay + t * 0.5) * wt, z0 + h * t))
            tb(vien, pts, 0.004, seg=4, caps=False)


def cay_kim_tien(p, x, y, z, r=0.17, cao_chau=0.32, n=7):
    """cây kim tiền: cành cong vươn ra, lá bầu dục bóng mọc đối"""
    _chau(p, x, y, z, r, cao_chau, su=True)
    canh = p.bm("LaKimTien")
    la = p.bm("LaKimTien", solid=0.004)
    z0 = z + cao_chau * 0.9
    for k in range(n):
        a = k * 2 * math.pi / n + R.uniform(-0.3, 0.3)
        h = R.uniform(0.4, 0.7)
        ra = R.uniform(0.12, 0.3)
        pts = [(x + math.cos(a) * ra * t ** 1.5, y + math.sin(a) * ra * t ** 1.5, z0 + h * t) for t in (0, 0.25, 0.5, 0.75, 1.0)]
        tube(canh, pts, [0.012, 0.011, 0.009, 0.007, 0.005], seg=6)
        for i in range(2, 9):
            t = i / 9
            px, py, pz = (x + math.cos(a) * ra * t ** 1.5, y + math.sin(a) * ra * t ** 1.5, z0 + h * t)
            for s_ in (-1, 1):
                b2 = a + s_ * math.pi / 2
                ll, lw = 0.09 * (1.1 - t * 0.4), 0.04 * (1.1 - t * 0.4)
                c = (px + math.cos(b2) * ll * 0.55, py + math.sin(b2) * ll * 0.55, pz + 0.01)
                ell(la, c, (ll * 0.55, lw * 0.5, 0.006), seg=10, rings=4, rot=(0, math.radians(-15), b2))


def chau_cay(p, x, y, z, r=0.16, cao=0.35, la="La"):
    if la == "LaVang":
        cay_kim_tien(p, x, y, z, r, cao * 0.8)
    else:
        cay_luoi_ho(p, x, y, z, r * 0.9, cao * 0.75)


def quan_ao(p, x, y, z, rong, dai, mau):
    q = p.bm(mau, solid=0.004)
    quad_uv(q, [(x - rong / 2, y, z - dai), (x + rong / 2, y, z - dai), (x + rong / 2, y, z), (x - rong / 2, y, z)])
    tb(p.bm("SatDen"), [(x - rong / 2 - 0.02, y, z + 0.02), (x, y, z + 0.08), (x + rong / 2 + 0.02, y, z + 0.02)], 0.004, seg=4)


def bep(p, IN, XI):
    """Bếp nhà bà sau tường phòng khách (y = IN + 0,2 .. 10,0): nền gạch đỏ, tường quét vôi xanh, ốp gạch men trắng
    sau bệ bếp; bệ xây dọc tường trái (bếp ga đôi, chậu rửa inox, nồi cơm điện, rèm hoa che gầm), chạn bát inox
    treo tường, giá treo muôi, quạt thông gió; bàn ăn gỗ hai ghế giữa bếp có lồng bàn; kệ gạo mắm dưới chiếu nghỉ;
    cửa nhà vệ sinh ở tường sau. Lửa ga (LuaGa) Godot bật khi bà nấu. Cánh cửa bếp xuất riêng (cua_bep)."""
    Y0, Y1, ZT = IN + 0.2, 10.0, 3.34
    LY = Y1 - Y0
    vx = p.bm("VoiBep")
    box(vx, (-XI - 0.05, (Y0 + Y1) / 2, ZT / 2), (0.1, LY, ZT))
    box(vx, (XI + 0.05, (Y0 + Y1) / 2, ZT / 2), (0.1, LY, ZT))
    # tường sau bếp: chừa cửa nhà vệ sinh x 0,95..1,6
    box(vx, (-0.4, Y1 + 0.1, ZT / 2), (2.7, 0.2, ZT))
    box(vx, (1.675, Y1 + 0.1, ZT / 2), (0.15, 0.2, ZT))
    box(vx, (1.275, Y1 + 0.1, (2.1 + ZT) / 2), (0.65, 0.2, ZT - 2.1))
    # mặt tường sau phòng khách nhìn từ trong bếp cũng quét vôi xanh (lớp mỏng 1 cm)
    box(vx, (-0.85, Y0 + 0.005, ZT / 2), (1.8, 0.01, ZT))
    box(vx, (1.3, Y0 + 0.005, ZT / 2), (0.9, 0.01, ZT))
    box(vx, (0.45, Y0 + 0.005, (2.3 + ZT) / 2), (0.8, 0.01, ZT - 2.3))
    box(p.bm("TranVoi"), (0, (Y0 + Y1) / 2, ZT + 0.05), (2 * XI + 0.2, LY + 0.2, 0.1))
    quad_uv(p.bm("GachDo"), [(-XI, Y0, 0.025), (XI, Y0, 0.025), (XI, Y1, 0.025), (-XI, Y1, 0.025)],
            ((0, 0), (2 * XI / 1.2, 0), (2 * XI / 1.2, LY / 1.2), (0, LY / 1.2)))
    # khung cửa bếp (ô cửa x 0,05..0,85 cao 2,3 m)
    kg = p.bm("GoNau", bevel=0.005)
    for xx in (0.075, 0.825):
        box(kg, (xx, IN + 0.1, 1.15), (0.05, 0.24, 2.3))
    box(kg, (0.45, IN + 0.1, 2.27), (0.8, 0.24, 0.06))
    # ---- bệ bếp xây dọc tường trái: thân ốp gạch men, mặt đá đen, rèm hoa che gầm
    BX = -XI + 0.3                                   # tâm bệ theo x (sâu 0,6)
    BY0, BY1 = Y0 + 0.25, Y1 - 0.02
    box(p.bm("GachMenBep"), (-XI + 0.006, (Y0 + Y1) / 2, 0.78), (0.012, LY, 1.56))       # ốp tường trái sau bệ
    box(p.bm("GachMenBep"), (-0.3, Y1 - 0.006, 0.78), (2.9, 0.012, 1.56))                 # ốp tường sau
    gm = p.bm("GachMenBep")
    box(gm, (BX, (BY0 + BY1) / 2, 0.06), (0.6, BY1 - BY0, 0.12))                     # chân bệ
    box(gm, (BX, BY0 + 0.04, 0.4), (0.6, 0.08, 0.8))                                  # vách đầu bệ
    box(gm, (BX, (BY0 + BY1) / 2, 0.4), (0.06, BY1 - BY0, 0.8))                       # vách giữa gầm
    box(p.bm("DaBep", bevel=0.006), (BX + 0.02, (BY0 + BY1) / 2, 0.82), (0.64, BY1 - BY0, 0.04))
    rm = p.bm("RemHoa", solid=0.003)
    for k in range(3):                                                                # rèm che gầm, ba khúc so le
        y0 = BY0 + 0.1 + k * (BY1 - BY0 - 0.1) / 3
        y1 = y0 + (BY1 - BY0 - 0.1) / 3 - 0.02
        quad_uv(rm, [(BX + 0.29 + (k % 2) * 0.01, y0, 0.12), (BX + 0.29 + (k % 2) * 0.01, y1, 0.12), (BX + 0.29 + (k % 2) * 0.01, y1, 0.78), (BX + 0.29 + (k % 2) * 0.01, y0, 0.78)])
    tb(p.bm("SatDen"), [(BX + 0.31, BY0 + 0.08, 0.79), (BX + 0.31, BY1, 0.79)], 0.006, seg=5)
    # bình ga đỏ thò ra mép rèm
    rows = lathe(p.bm("NhuaDo"), [(0, 0), (0.15, 0), (0.15, 0.48), (0.1, 0.56), (0.04, 0.58), (0, 0.58)], seg=16)
    _move(rows, (BX + 0.05, BY0 + 0.95, 0.12))
    # bếp ga đôi mặt kính đen, hai họng đốt, vòng kiềng; lửa xanh (LuaGa) Godot bật khi nấu
    GY = 8.0
    box(p.bm("DaBep", bevel=0.01), (BX + 0.02, GY, 0.885), (0.42, 0.72, 0.09))
    for k, dy in enumerate((-0.18, 0.18)):
        cyl(p.bm("SatDen"), (BX + 0.0, GY + dy, 0.935), 0.08, 0.02, seg=16)
        for a in range(4):
            box(p.bm("SatDen"), (BX + math.cos(a * math.pi / 2) * 0.09, GY + dy + math.sin(a * math.pi / 2) * 0.09, 0.955), (0.07, 0.015, 0.02), rot=(0, 0, a * math.pi / 2))
        for a in range(10):
            aa = a * 2 * math.pi / 10
            ell(p.bm("LuaGa"), (BX + math.cos(aa) * 0.055, GY + dy + math.sin(aa) * 0.055, 0.958), (0.012, 0.012, 0.022), seg=6, rings=3)
        cyl(p.bm("SatDen"), (BX + 0.2, GY + dy, 0.885), 0.022, 0.03, seg=10, rot=(0, math.pi / 2, 0))   # núm vặn
    # nồi nhôm có vung trên họng trái, chảo gang trên họng phải
    rows = lathe(p.bm("Nhom", bevel=0.0), [(0, 0), (0.12, 0), (0.125, 0.16), (0.13, 0.165), (0.0, 0.165)], seg=20)
    _move(rows, (BX, GY - 0.18, 0.965))
    rows = lathe(p.bm("Nhom"), [(0, 0), (0.125, 0), (0.09, 0.035), (0.02, 0.04), (0.02, 0.06), (0, 0.06)], seg=20)
    _move(rows, (BX, GY - 0.18, 1.13))
    rows = lathe(p.bm("SatDen"), [(0, 0), (0.11, 0), (0.15, 0.045), (0.145, 0.05), (0.105, 0.008), (0, 0.008)], seg=20)
    _move(rows, (BX, GY + 0.18, 0.965))
    tb(p.bm("GoNau"), [(BX + 0.14, GY + 0.18, 1.0), (BX + 0.36, GY + 0.18, 1.04)], 0.014, seg=6)
    # chậu rửa inox + vòi
    SY = 9.25
    box(p.bm("Inox"), (BX + 0.02, SY, 0.845), (0.5, 0.62, 0.01))
    box(p.bm("SatDen"), (BX + 0.02, SY, 0.75), (0.42, 0.52, 0.18))
    box(p.bm("Inox"), (BX + 0.02, SY, 0.67), (0.42, 0.52, 0.01))
    tb(p.bm("Inox"), [(-XI + 0.06, SY, 0.85), (-XI + 0.06, SY, 1.12), (BX - 0.05, SY, 1.16), (BX - 0.03, SY, 1.08)], 0.012, seg=8)
    # nồi cơm điện, ấm siêu tốc, rổ nhựa, chai nước mắm, lọ gia vị
    rows = lathe(p.bm("NhuaTrang"), [(0, 0), (0.13, 0), (0.14, 0.18), (0.12, 0.24), (0.04, 0.26), (0, 0.26)], seg=18)
    _move(rows, (BX, 7.15, 0.84))
    box(p.bm("NhuaDo"), (BX + 0.135, 7.15, 0.95), (0.02, 0.05, 0.04))
    rows = lathe(p.bm("Inox"), [(0, 0), (0.08, 0), (0.085, 0.16), (0.06, 0.2), (0, 0.2)], seg=14)
    _move(rows, (BX - 0.05, 7.55, 0.84))
    rows = lathe(p.bm("NhuaXanhLa"), [(0, 0), (0.1, 0), (0.16, 0.09), (0.155, 0.095), (0, 0.01)], seg=16)
    _move(rows, (BX, 8.7, 0.84))
    for k, (mm, dy) in enumerate((("NhuaDo", 0.0), ("NhuaXanhDuong", 0.08), ("SuTrang", 0.15))):
        rows = lathe(p.bm(mm), [(0, 0), (0.03, 0), (0.03, 0.18), (0.012, 0.24), (0, 0.24)], seg=10)
        _move(rows, (-XI + 0.1, 8.5 + dy, 0.84))
    # chạn bát inox treo trên chậu rửa: khung ống, hai tầng nan, bát đĩa úp
    cb = p.bm("Inox")
    for zz in (1.38, 1.7):
        for dx in (0.03, 0.3):
            tb(cb, [(-XI + dx, SY - 0.35, zz), (-XI + dx, SY + 0.35, zz)], 0.006, seg=5)
        for k in range(15):
            yy = SY - 0.33 + k * 0.047
            tb(cb, [(-XI + 0.03, yy, zz), (-XI + 0.3, yy, zz)], 0.003, seg=4, caps=False)
    for dy in (-0.35, 0.35):
        tb(cb, [(-XI + 0.3, SY + dy, 1.3), (-XI + 0.3, SY + dy, 1.95)], 0.007, seg=5)
    for k in range(6):
        rows = lathe(p.bm("SuTrang"), [(0, 0), (0.035, 0), (0.06, 0.05), (0, 0.05)], seg=12)
        _move(rows, (-XI + 0.16, SY - 0.25 + k * 0.1, 1.385))
    for k in range(5):
        cyl(p.bm("SuTrang"), (-XI + 0.17, SY - 0.2 + k * 0.08, 1.82), 0.1, 0.008, seg=18, rot=(0, math.pi / 2, 0))
    # giá treo muôi, vá, chảo trên tường cạnh bếp ga
    tb(p.bm("Inox"), [(-XI + 0.03, GY - 0.45, 1.45), (-XI + 0.03, GY + 0.45, 1.45)], 0.008, seg=6)
    for k in range(4):
        yy = GY - 0.35 + k * 0.22
        tb(p.bm("Inox"), [(-XI + 0.035, yy, 1.45), (-XI + 0.035, yy, 1.18)], 0.006, seg=5)
        ell(p.bm("Inox"), (-XI + 0.04, yy, 1.15), (0.02, 0.04, 0.035), seg=10, rings=5)
    # quạt thông gió trên tường sau, góc bếp
    cyl(p.bm("NhuaTrang"), (-1.1, Y1 - 0.02, 2.55), 0.16, 0.04, seg=20, rot=(math.pi / 2, 0, 0))
    for k in range(5):
        box(p.bm("SatDen"), (-1.1, Y1 - 0.045, 2.43 + k * 0.06), (0.26, 0.01, 0.025), rot=(0.5, 0, 0))
    # ---- bàn ăn gỗ giữa bếp, lồng bàn nhựa xanh, hai ghế gỗ (mặt ghế cao 0,44 như ghế bành phòng khách)
    TX, TY = 0.35, 8.65
    tg = p.bm("GoNau", bevel=0.008)
    box(tg, (TX, TY, 0.73), (0.75, 0.75, 0.04))
    for (dx, dy) in ((-0.32, -0.32), (0.32, -0.32), (-0.32, 0.32), (0.32, 0.32)):
        box(tg, (TX + dx, TY + dy, 0.36), (0.045, 0.045, 0.72))
    rows = lathe(p.bm("NhuaXanhLa"), [(math.cos(t * math.pi / 12) * 0.26, math.sin(t * math.pi / 12) * 0.15) for t in range(7)], seg=20, cap_bottom=False, cap_top=False)
    _move(rows, (TX, TY, 0.75))                                                       # lồng bàn úp
    ell(p.bm("NhuaXanhLa"), (TX, TY, 0.9), (0.03, 0.03, 0.025), seg=8, rings=4)
    rows = lathe(p.bm("Inox"), [(0, 0), (0.035, 0), (0.035, 0.18), (0, 0.18)], seg=10)       # ống đũa
    _move(rows, (TX + 0.27, TY + 0.25, 0.75))
    for (gy_, quay) in ((TY - 0.6, 1), (TY + 0.6, -1)):
        box(tg, (TX, gy_, 0.44), (0.42, 0.42, 0.04))
        for (dx, dy) in ((-0.18, -0.18), (0.18, -0.18), (-0.18, 0.18), (0.18, 0.18)):
            box(tg, (TX + dx, gy_ + dy, 0.22), (0.035, 0.035, 0.44))
        box(tg, (TX, gy_ - quay * 0.19, 0.72), (0.42, 0.035, 0.52))                 # tựa lưng (phía sau người ngồi)
    # ---- kệ gỗ dưới chiếu nghỉ: bao gạo, can nước mắm, rổ hành tỏi, chai dầu
    kx = 1.35
    for zz in (0.02, 0.5, 0.98):
        box(p.bm("GoNau", bevel=0.004), (kx, 7.15, zz + 0.02), (0.7, 0.8, 0.03))
    for (dx, dy) in ((-0.33, -0.38), (0.33, -0.38), (-0.33, 0.38), (0.33, 0.38)):
        box(p.bm("GoNau"), (kx + dx, 7.15 + dy, 0.6), (0.035, 0.035, 1.2))
    box(p.bm("QuanAoTrang", bevel=0.05), (kx, 7.0, 0.27), (0.4, 0.3, 0.45))           # bao gạo
    for k in range(3):
        rows = lathe(p.bm("NhuaXanhDuong" if k else "NhuaDo"), [(0, 0), (0.06, 0), (0.06, 0.25), (0.025, 0.32), (0, 0.32)], seg=10)
        _move(rows, (kx - 0.2 + k * 0.15, 7.35, 0.54))
    rows = lathe(p.bm("NhuaXanhLa"), [(0, 0), (0.1, 0), (0.15, 0.1), (0, 0.01)], seg=14)
    _move(rows, (kx + 0.1, 7.0, 1.02))
    # thùng rác đạp chân, chậu nhựa dưới gầm chậu rửa
    rows = lathe(p.bm("NhuaXanhDuong"), [(0, 0), (0.13, 0), (0.15, 0.42), (0.0, 0.42)], seg=14)
    _move(rows, (-0.75, Y1 - 0.25, 0.0))
    # đèn tuýp trần bếp
    box(p.bm("NhuaTrang"), (0.0, (Y0 + Y1) / 2, ZT - 0.02), (0.08, 1.25, 0.04))
    box(p.bm("DenTuyp"), (0.0, (Y0 + Y1) / 2, ZT - 0.055), (0.04, 1.2, 0.04))
    # cửa nhà vệ sinh (đóng) ở tường sau
    box(p.bm("GoNau", bevel=0.004), (1.275, Y1 + 0.01, 1.03), (0.63, 0.04, 2.06))
    box(p.bm("NhuaTrang"), (1.0, Y1 - 0.015, 1.0), (0.03, 0.03, 0.08))
    box(p.bm("KinhToi"), (1.275, Y1 - 0.012, 1.75), (0.35, 0.01, 0.35))


def cua_bep():
    """Cánh cửa bếp gỗ sơn xanh cũ, gốc ở bản lề (Blender (0,8; 6,58)), cánh đóng nằm về phía -X;
    Godot xoay quanh trục Y: 0 = đóng, -90° = mở hẳn vào trong bếp."""
    p = Prop("cua_bep")
    cw, ch = 0.72, 2.22
    box(p.bm("SonXanhGo", bevel=0.004), (-cw / 2 - 0.01, -0.02, ch / 2 + 0.01), (cw, 0.04, ch))
    for zz in (0.55, 1.5):
        for sy in (-1, 1):
            box(p.bm("SonXanhGo", bevel=0.003), (-cw / 2 - 0.01, -0.02 + sy * 0.022, zz), (cw - 0.16, 0.006, 0.7 if zz < 1 else 0.85))
    for sy in (-1, 1):
        ell(p.bm("Inox"), (-cw + 0.06, -0.02 + sy * 0.04, 1.0), (0.022, 0.022, 0.022), seg=10, rings=6)
        tb(p.bm("Inox"), [(-cw + 0.06, -0.02 + sy * 0.025, 1.0), (-cw + 0.06, -0.02 + sy * 0.04, 1.0)], 0.008, seg=6)
    for zz in (0.2, 2.0):
        box(p.bm("SatDen"), (0.0, -0.02, zz), (0.02, 0.045, 0.1))
    done(p)


def nha_chu_tro():
    p = Prop("nha_chu_tro")
    vv = p.bm("VuaVang")
    xm = p.bm("XiMang")
    kem = p.bm("VuaKem", bevel=0.01)

    # ---------------- thân nhà: hai tường hồi (xi măng, lộ ra khi nhà bên thấp hơn), tường sau, sàn mái
    # tường hồi bắt đầu sau trụ áp tường (y = 0,3) để mặt ngoài không trùng mặt trụ (tránh nhấp nháy)
    box(xm, (-HW + 0.1, (0.3 + DEP) / 2, F3 / 2), (0.2, DEP - 0.3, F3))
    box(xm, (HW - 0.1, (0.3 + DEP) / 2, F3 / 2), (0.2, DEP - 0.3, F3))
    box(xm, (0, DEP - 0.1, F3 / 2), (W, 0.2, F3))
    box(xm, (0, DEP / 2, F3 + 0.08), (W, DEP, 0.16))

    # ---------------- hai trụ áp tường mặt tiền + chân trụ, đầu trụ (mặt tiền Tripo: trụ chỉ tới hết tầng trệt)
    ZTRU = F1 if MAT_TIEN_TRIPO else F3
    for sd in (-1, 1):
        x = sd * (HW - TR / 2)
        box(vv, (x, 0.15, ZTRU / 2), (TR, 0.3, ZTRU))
        box(kem, (x, 0.13, 0.25), (TR + 0.06, 0.36, 0.5))                  # chân trụ
        for zf in ((F1,) if MAT_TIEN_TRIPO else (F1, F2)):
            box(kem, (x, 0.1, zf - 0.35), (TR + 0.08, 0.4, 0.12))           # mũ trụ mỗi tầng

    # ---------------- TẦNG TRỆT: phòng khách nhìn qua cửa xếp (sâu 6 m), cầu thang lên tầng ở bên phải
    IN = 6.4
    XI = HW - 0.35                               # mặt trong tường hồi
    tt = p.bm("TuongTrong")
    box(tt, (-0.85, IN + 0.1, 1.75), (1.8, 0.2, 3.5))                       # tường sau (trái cửa bếp)
    box(tt, (1.3, IN + 0.1, 1.75), (0.9, 0.2, 3.5))
    box(tt, (0.45, IN + 0.1, 2.9), (0.8, 0.2, 1.2))                          # lanh tô cửa bếp (không chồng hai mảng tường)
    box(tt, (-XI - 0.05, IN / 2 + 0.3, 1.75), (0.1, IN, 3.5))
    box(tt, (XI + 0.05, IN / 2 + 0.3, 1.75), (0.1, IN, 3.5))
    # trần (chừa lỗ cầu thang bên phải phía sau)
    trn = p.bm("TranVoi")
    box(trn, (-0.45, IN / 2 + 0.3, 3.45), (2.6, IN, 0.1))
    box(trn, (1.3, 1.8, 3.45), (0.9, 3.0, 0.1))        # lỗ cầu thang từ y = 3,3: đủ cao đầu khi đi lên
    phao_trong = p.bm("VuaKem")
    box(phao_trong, (0, IN / 2 + 0.3, 3.36), (2 * XI, 0.06, 0.08))
    gh = p.bm("GachHoa")
    quad_uv(gh, [(-XI, 0.3, 0.025), (XI, 0.3, 0.025), (XI, IN + 0.3, 0.025), (-XI, IN + 0.3, 0.025)],
            ((0, 0), (2 * XI / 0.4, 0), (2 * XI / 0.4, IN / 0.4), (0, IN / 0.4)))
    box(p.bm("GoNau"), (-XI + 0.01, IN / 2 + 0.3, 0.06), (0.02, IN, 0.12))   # len chân tường gỗ
    box(p.bm("GoNau"), (XI - 0.01, 1.4, 0.06), (0.02, 2.2, 0.12))

    # cầu thang bê tông ốp gạch, bậc gỗ, tay vịn gỗ con tiện sắt (21 bậc lên tầng 2)
    X0, X1 = 0.85, XI
    n_bac = 20
    cao = F1 / (n_bac + 1)
    sau = (IN - 2.55) / n_bac
    ct_ = p.bm("DaMai")
    go = p.bm("GoNau", bevel=0.006)
    for k in range(n_bac):
        y0 = 2.55 + k * sau
        z = (k + 1) * cao
        box(ct_, ((X0 + X1) / 2, y0 + sau / 2, z / 2), (X1 - X0, sau, z))          # khối bê tông dưới bậc
        box(go, ((X0 + X1) / 2, y0 + sau / 2 - 0.01, z + 0.015), (X1 - X0 + 0.02, sau + 0.03, 0.03))   # mặt bậc gỗ
    tv = p.bm("GoNau", bevel=0.01)
    # tay vịn bắt đầu từ bậc thứ 3: chừa lối bước lên cầu thang từ phòng khách (giữa tủ tivi và trụ)
    YV = 2.55 + 2 * sau + 0.05                                                                 # trụ đầu cầu thang
    ZV = 3 * cao                                                                               # mặt bậc thứ 3
    tb(tv, [(X0 + 0.03, YV, ZV + 0.92), (X0 + 0.03, IN - 0.05, F1 + 0.9)], 0.03, seg=8)       # tay vịn
    box(tv, (X0 + 0.03, YV, ZV + 0.5), (0.09, 0.09, 1.0))
    cyl(tv, (X0 + 0.03, YV, ZV + 1.04), 0.06, 0.08, seg=12, r2=0.03)
    for k in range(4, n_bac, 2):
        y0 = 2.55 + k * sau + sau / 2
        z = (k + 1) * cao
        tb(p.bm("SatDen"), [(X0 + 0.03, y0, z + 0.03), (X0 + 0.03, y0, z + 0.9)], 0.009, seg=5)
    # ---------------- TẦNG 2 nhìn từ đỉnh cầu thang: giếng cầu thang có vách, chiếu nghỉ lát gạch hoa, cửa phòng ngủ
    # của bà hé mở (trong là giường gỗ, chăn hoa, tủ quần áo, đèn ngủ). Người chơi chỉ lên tới chiếu nghỉ là bà gọi xuống.
    ZS = F1                       # mặt sàn tầng 2
    ZC = F2 - 0.15                # trần tầng 2
    YC0, YC1 = 3.25, 7.85         # giếng cầu thang + chiếu nghỉ (theo Y)
    HC = ZC - ZS
    box(tt, (X0 - 0.05, (YC0 + YC1) / 2, ZS + HC / 2), (0.1, YC1 - YC0, HC))              # vách trái giếng
    box(tt, ((X0 + XI) / 2, YC0 - 0.05, ZS + HC / 2), (XI - X0 + 0.1, 0.1, HC))           # vách trước giếng
    box(tt, (XI + 0.05, (YC0 + YC1) / 2, ZS + HC / 2), (0.1, YC1 - YC0, HC))              # vách phải (trong tường hồi)
    box(trn, ((X0 + XI) / 2, (YC0 + YC1) / 2, ZC + 0.05), (XI - X0 + 0.2, YC1 - YC0, 0.1))  # trần giếng
    box(xm, ((X0 + XI) / 2, (IN + YC1) / 2, ZS - 0.06), (XI - X0, YC1 - IN, 0.12))          # sàn chiếu nghỉ
    quad_uv(gh, [(X0, IN, ZS + 0.002), (XI, IN, ZS + 0.002), (XI, YC1, ZS + 0.002), (X0, YC1, ZS + 0.002)],
            ((0, 0), ((XI - X0) / 0.4, 0), ((XI - X0) / 0.4, (YC1 - IN) / 0.4), (0, (YC1 - IN) / 0.4)))
    box(p.bm("GoNau"), (X0 + 0.01, (IN + YC1) / 2, ZS + 0.06), (0.02, YC1 - IN, 0.12))     # len chân tường
    # vách sau chiếu nghỉ có cửa phòng ngủ (rộng 0,75 m, cao 2,1 m), khung gỗ, cánh hé mở vào trong
    DX0, DX1, DH = 0.95, 1.7, 2.1
    box(tt, ((X0 + DX0) / 2 - 0.05, YC1 + 0.05, ZS + HC / 2), (DX0 - X0 + 0.1, 0.1, HC))
    box(tt, ((DX1 + XI) / 2 + 0.05, YC1 + 0.05, ZS + HC / 2), (XI - DX1 + 0.1, 0.1, HC))
    box(tt, ((DX0 + DX1) / 2, YC1 + 0.05, ZS + DH + (HC - DH) / 2), (DX1 - DX0, 0.1, HC - DH))
    kg = p.bm("GoNau", bevel=0.005)
    for xx in (DX0 + 0.02, DX1 - 0.02):
        box(kg, (xx, YC1 + 0.05, ZS + DH / 2), (0.05, 0.14, DH))                            # khung cửa
    box(kg, ((DX0 + DX1) / 2, YC1 + 0.05, ZS + DH - 0.02), (DX1 - DX0, 0.14, 0.05))
    canh = p.bm("GoNau", bevel=0.004)
    goc_mo = math.radians(38)
    cw = DX1 - DX0 - 0.06
    bl = (DX0 + 0.04, YC1 + 0.1)                                                            # bản lề bên trái
    cxm = bl[0] + math.cos(goc_mo) * cw / 2
    cym = bl[1] + math.sin(goc_mo) * cw / 2
    box(canh, (cxm, cym, ZS + DH / 2 - 0.02), (cw, 0.04, DH - 0.06), rot=(0, 0, goc_mo))
    for zz in (0.55, 1.45):                                                                 # pano cánh cửa
        # pano nổi trên mặt cánh phía chiếu nghỉ (pháp tuyến cánh: (sin, -cos))
        box(p.bm("GoNau"), (cxm + math.sin(goc_mo) * 0.022, cym - math.cos(goc_mo) * 0.022, ZS + zz), (cw - 0.16, 0.006, 0.6), rot=(0, 0, goc_mo))
    # tay nắm tròn sát mép cánh, nhô ra mặt phía chiếu nghỉ
    tx_ = bl[0] + math.cos(goc_mo) * (cw - 0.07) + math.sin(goc_mo) * 0.04
    ty_ = bl[1] + math.sin(goc_mo) * (cw - 0.07) - math.cos(goc_mo) * 0.04
    ell(p.bm("SatDen"), (tx_, ty_, ZS + 1.0), (0.022, 0.022, 0.022), seg=10, rings=6)
    # lịch treo + công tắc trên vách chiếu nghỉ, bóng đèn tròn trên trần
    box(p.bm("GoNau", bevel=0.006), (X0 + 0.015, 6.95, ZS + 1.6), (0.025, 0.86, 0.6))       # khung tranh phong cảnh
    quad_uv(p.bm("TranhPhongCanh"), [(X0 + 0.029, 6.57, ZS + 1.345), (X0 + 0.029, 7.33, ZS + 1.345), (X0 + 0.029, 7.33, ZS + 1.855), (X0 + 0.029, 6.57, ZS + 1.855)])
    box(p.bm("NhuaTrang"), (X0 + 0.01, 7.65, ZS + 1.25), (0.02, 0.08, 0.12))
    ell(p.bm("DenTuyp"), ((X0 + XI) / 2, 6.9, ZC - 0.08), (0.07, 0.07, 0.07), seg=12, rings=6)
    # phòng ngủ của bà phía sau cửa (nhìn hé qua khe cửa)
    PY0, PY1 = YC1 + 0.1, 10.6
    box(tt, (-XI - 0.05, (PY0 + PY1) / 2, ZS + HC / 2), (0.1, PY1 - PY0, HC))
    box(tt, (XI + 0.05, (PY0 + PY1) / 2, ZS + HC / 2), (0.1, PY1 - PY0, HC))
    box(tt, (0, PY1 + 0.05, ZS + HC / 2), (2 * XI + 0.2, 0.1, HC))
    box(tt, ((-XI + X0) / 2 - 0.05, YC1 + 0.05, ZS + HC / 2), (X0 + XI - 0.1, 0.1, HC))     # vách trước phòng (bên trái giếng)
    box(trn, (0, (PY0 + PY1) / 2, ZC + 0.05), (2 * XI + 0.2, PY1 - PY0, 0.1))
    box(xm, (0, (PY0 + PY1) / 2, ZS - 0.06), (2 * XI, PY1 - PY0, 0.12))
    quad_uv(p.bm("SanGo"), [(-XI, PY0, ZS + 0.002), (XI, PY0, ZS + 0.002), (XI, PY1, ZS + 0.002), (-XI, PY1, ZS + 0.002)],
            ((0, 0), (2 * XI / 0.6, 0), (2 * XI / 0.6, (PY1 - PY0) / 0.6), (0, (PY1 - PY0) / 0.6)))
    # giường gỗ kê sát tường phải, chiếu cói, chăn hoa gấp, gối, màn tuyn vén
    gx0, gy0 = 0.1, 9.32          # chân giường cách cửa ~0,7 m: cánh cửa mở vào không chạm giường
    gg = p.bm("GoNau", bevel=0.01)
    box(gg, (gx0 + 0.8, gy0 + 0.25, ZS + 0.3), (1.5, 1.95, 0.08))
    for (dx, dy) in ((0.1, -0.68), (1.5, -0.68), (0.1, 1.18), (1.5, 1.18)):
        box(gg, (gx0 + dx, gy0 + dy, ZS + 0.15), (0.07, 0.07, 0.3))
    box(gg, (gx0 + 0.8, gy0 + 1.2, ZS + 0.6), (1.5, 0.06, 0.65))                           # đầu giường
    box(p.bm("ChieuCoi"), (gx0 + 0.8, gy0 + 0.22, ZS + 0.35), (1.42, 1.85, 0.02))
    box(p.bm("QuanAoHoa", bevel=0.03), (gx0 + 0.8, gy0 - 0.45, ZS + 0.42), (1.3, 0.45, 0.13))   # chăn gấp
    for dx in (0.45, 1.15):
        box(p.bm("NhuaTrang", bevel=0.04), (gx0 + dx, gy0 + 1.0, ZS + 0.43), (0.5, 0.3, 0.12))  # gối
    tb(p.bm("SatDen"), [(gx0 + 0.05, gy0 + 1.2, ZS + 0.3), (gx0 + 0.05, gy0 + 1.2, ZS + 2.0)], 0.01, seg=5)   # cọc màn
    tb(p.bm("SatDen"), [(gx0 + 1.55, gy0 + 1.2, ZS + 0.3), (gx0 + 1.55, gy0 + 1.2, ZS + 2.0)], 0.01, seg=5)
    box(p.bm("MungTuyn"), (gx0 + 0.8, gy0 + 1.15, ZS + 1.6), (1.45, 0.1, 0.75))             # màn vén gọn lên đầu giường
    # tủ quần áo gỗ, bàn nhỏ có đèn ngủ, quạt
    box(p.bm("GoNau", bevel=0.01), (-XI + 0.3, 9.6, ZS + 0.95), (0.55, 1.2, 1.9))
    box(p.bm("SatDen"), (-XI + 0.58, 9.6, ZS + 1.0), (0.01, 0.02, 0.2))
    box(p.bm("GoNau", bevel=0.006), (-0.6, PY1 - 0.3, ZS + 0.35), (0.6, 0.4, 0.7))
    ell(p.bm("DenTuyp"), (-0.6, PY1 - 0.3, ZS + 0.85), (0.09, 0.09, 0.12), seg=12, rings=6)

    bep(p, IN, XI)

    # gầm cầu thang: kệ giày dép, thùng gạo, xe đạp mini dựng
    box(p.bm("GoNau", bevel=0.005), (1.3, 3.3, 0.35), (0.8, 0.32, 0.7))
    for k in range(4):
        box(p.bm("NhuaDo" if k % 2 else "NhuaXanhDuong"), (1.0 + k * 0.17, 3.12, 0.05), (0.1, 0.24, 0.04))   # dép tổ ong
    # bàn thờ thần tài - ông địa ở góc trái sát cửa (tủ nhỏ sơn đỏ, đèn đỏ)
    bt = p.bm("NhuaDo", bevel=0.006)
    box(bt, (-XI + 0.25, 0.75, 0.3), (0.45, 0.4, 0.6))
    box(bt, (-XI + 0.25, 0.75, 0.62), (0.5, 0.44, 0.04))
    for sx in (-0.12, 0.12):
        ell(p.bm("DenDo"), (-XI + 0.25 + sx, 0.62, 0.72), (0.035, 0.035, 0.06), seg=10, rings=6)
    rows = lathe(p.bm("ChauDat"), [(0.0, 0.0), (0.05, 0.0), (0.07, 0.06), (0.07, 0.08), (0.0, 0.08)], seg=12)
    _move(rows, (-XI + 0.25, 0.75, 0.64))

    # ghế bành gỗ tay vịn của bà (quay về tivi bên phải) - kiểu ghế gỗ trong ảnh tham khảo
    GHE = (-0.6, 1.55)
    gx, gy = GHE
    gw = p.bm("GoNau", bevel=0.008)
    box(gw, (gx, gy, 0.44), (0.5, 0.5, 0.05))                                  # mặt ngồi
    for (dx, dy) in ((-0.22, -0.22), (0.22, -0.22), (-0.22, 0.22), (0.22, 0.22)):
        box(gw, (gx + dx, gy + dy, 0.21), (0.05, 0.05, 0.42))
    box(gw, (gx - 0.25, gy, 0.75), (0.05, 0.5, 0.65))                          # tựa lưng (phía trái, ngồi nhìn sang phải)
    for dy in (-0.15, 0.0, 0.15):
        box(gw, (gx - 0.24, gy + dy, 0.75), (0.03, 0.06, 0.55))
    for dy in (-0.24, 0.24):
        tb(gw, [(gx - 0.25, gy + dy, 0.68), (gx + 0.05, gy + dy, 0.68), (gx + 0.22, gy + dy, 0.62), (gx + 0.24, gy + dy, 0.44)], 0.025, seg=6)
    # đệm ngồi
    box(p.bm("VaiDem", bevel=0.02), (gx, gy, 0.49), (0.44, 0.44, 0.05))
    # tủ tivi + tivi màn phẳng cũ (màn hình: vật liệu ManHinhTV, Godot bật / tắt)
    tvx = XI - 0.25
    TVY = 1.2                                    # tủ tivi sát cửa hơn: chừa lối bước lên cầu thang
    box(p.bm("GoNau", bevel=0.006), (tvx, TVY, 0.3), (0.45, 1.3, 0.6))
    for k in (-1, 1):
        box(p.bm("SatDen"), (tvx - 0.23, TVY + k * 0.32, 0.3), (0.01, 0.02, 0.18))
    # thân tivi CRT 29 inch là mô hình Tripo riêng (models/nha/tivi_tripo.glb, Godot đặt lên mặt tủ); ở đây chỉ còn
    # tấm màn hình mỏng sát mặt kính để Godot chiếu chương trình (vật liệu ManHinhTV)
    quad_uv(p.bm("ManHinhTV"), [(tvx - 0.252, TVY - 0.3, 0.8), (tvx - 0.252, TVY + 0.3, 0.8), (tvx - 0.252, TVY + 0.3, 1.21), (tvx - 0.252, TVY - 0.3, 1.21)])
    box(p.bm("NhuaTrang"), (tvx, TVY - 0.45, 0.64), (0.12, 0.05, 0.03))       # điều khiển
    # bộ trường kỷ gỗ dọc tường trái + bàn trà, ấm chén, phích nước
    tk = p.bm("GoNau", bevel=0.008)
    box(tk, (-XI + 0.3, 3.3, 0.44), (0.55, 1.8, 0.06))
    box(tk, (-XI + 0.06, 3.3, 0.78), (0.06, 1.8, 0.65))
    for dy in (-0.85, 0.85):
        box(tk, (-XI + 0.3, 3.3 + dy, 0.55), (0.55, 0.06, 0.3))
        for dx in (0.05, 0.52):
            box(tk, (-XI + dx, 3.3 + dy, 0.21), (0.05, 0.05, 0.42))
    box(p.bm("VaiDem", bevel=0.02), (-XI + 0.32, 3.3, 0.49), (0.48, 1.65, 0.05))
    box(tk, (-0.55, 3.3, 0.44), (0.65, 1.0, 0.04))                            # bàn trà
    for dx in (-0.28, 0.28):
        for dy in (-0.45, 0.45):
            box(tk, (-0.55 + dx, 3.3 + dy, 0.21), (0.04, 0.04, 0.42))
    box(tk, (-0.55, 3.3, 0.12), (0.6, 0.95, 0.02))                            # đợt dưới
    box(p.bm("NhuaDo", bevel=0.01), (-0.55, 3.2, 0.475), (0.34, 0.24, 0.03))    # khay
    rows = lathe(p.bm("SuTrang"), [(0.0, 0.0), (0.05, 0.0), (0.07, 0.04), (0.065, 0.08), (0.03, 0.1), (0.02, 0.12), (0.0, 0.12)], seg=14)
    _move(rows, (-0.6, 3.2, 0.49))
    for (dx, dy) in ((-0.48, 3.12), (-0.48, 3.28), (-0.68, 3.12), (-0.68, 3.28)):
        rows = lathe(p.bm("SuTrang"), [(0.0, 0.0), (0.02, 0.0), (0.03, 0.045), (0.0, 0.045)], seg=10)
        _move(rows, (dx + 0.15, dy, 0.49))
    rows = lathe(p.bm("NhuaXanhDuong"), [(0.0, 0.0), (0.07, 0.0), (0.07, 0.32), (0.04, 0.36), (0.04, 0.4), (0.0, 0.4)], seg=14)
    _move(rows, (-0.3, 3.55, 0.46))                                            # phích nước
    # tủ lạnh nhỏ cạnh cửa bếp, quạt cây, quạt trần, đồng hồ treo, lịch bloc, ảnh gia đình
    box(p.bm("NhuaTrang", bevel=0.02), (-XI + 0.32, 5.6, 0.75), (0.55, 0.6, 1.5))
    box(p.bm("SatDen"), (-XI + 0.6, 5.45, 1.0), (0.02, 0.03, 0.3))
    qc = p.bm("NhuaTrang", bevel=0.005)
    cyl(qc, (0.15, 2.0, 0.02), 0.16, 0.04, seg=16)
    tb(qc, [(0.15, 2.0, 0.04), (0.15, 2.0, 1.05)], 0.018, seg=8)
    # đầu quạt cây (lồng + motor) và cánh quạt trần xuất thành glb riêng (quat_cay_dau, quat_cay_canh, quat_tran_canh):
    # Godot cho cánh quay và đầu quạt cây lắc qua lại khi bà ở nhà
    tb(p.bm("SatDen"), [(-0.3, 3.0, 3.4), (-0.3, 3.0, 3.1)], 0.012, seg=6)       # cần quạt trần
    cyl(p.bm("NhuaTrang"), (-0.3, 3.0, 3.06), 0.1, 0.1, seg=16)                 # bầu motor quạt trần
    cyl(p.bm("GoNau"), (-XI + 0.02, 3.3, 2.15), 0.17, 0.04, seg=24, rot=(0, math.pi / 2, 0))   # đồng hồ treo
    cyl(p.bm("SuTrang"), (-XI + 0.045, 3.3, 2.15), 0.14, 0.01, seg=24, rot=(0, math.pi / 2, 0))
    # kim đồng hồ: Godot dựng riêng và quay theo giờ trong game (main.gd _tao_dong_ho_lich_ba)
    # lịch bloc treo đinh (bìa cứng dày 6 mm, hơi nghiêng ra khỏi tường) + tờ giấy đỏ chữ Phúc
    box(p.bm("NhuaTrang"), (-XI + 0.008, 4.45, 1.85), (0.006, 0.4, 0.6))
    quad_uv(p.bm("LichBloc"), [(-XI + 0.012, 4.25, 1.55), (-XI + 0.012, 4.65, 1.55), (-XI + 0.012, 4.65, 2.15), (-XI + 0.012, 4.25, 2.15)])
    ell(p.bm("SatDen"), (-XI + 0.02, 4.45, 2.2), (0.008, 0.008, 0.008), seg=6, rings=4)
    quad_uv(p.bm("TranhDo"), [(-XI + 0.006, 5.0, 1.45), (-XI + 0.006, 5.3, 1.45), (-XI + 0.006, 5.3, 2.05), (-XI + 0.006, 5.0, 2.05)])
    # ba khung ảnh gia đình: khung gỗ có gờ, kính phủ trước ảnh, ảnh hơi lệch nhau như treo tay
    for k, (yy, zz, nghieng) in enumerate(((2.5, 1.78, 0.02), (2.88, 1.84, -0.015), (2.55, 1.36, 0.0))):
        fw = p.bm("GoNau", bevel=0.006)
        rr = (nghieng, 0, 0)
        box(fw, (-XI + 0.018, yy, zz), (0.025, 0.28, 0.34), rot=rr)
        box(p.bm("VuaKem"), (-XI + 0.031, yy, zz), (0.002, 0.23, 0.29), rot=rr)        # bo giấy trắng quanh ảnh
        c_, s_ = math.cos(nghieng), math.sin(nghieng)
        pts = []
        for (dy, dz) in ((-0.1, -0.13), (0.1, -0.13), (0.1, 0.13), (-0.1, 0.13)):
            pts.append((-XI + 0.034, yy + dy * c_ - dz * s_, zz + dy * s_ + dz * c_))
        quad_uv(p.bm("AnhCu%d" % (k + 1)), pts)
    # đèn tuýp tường + bóng tròn trần
    box(p.bm("DenTuyp"), (-XI + 0.04, 2.2, 2.6), (0.04, 1.2, 0.04))
    box(p.bm("NhuaTrang"), (-XI + 0.02, 2.2, 2.6), (0.03, 1.25, 0.07))
    ell(p.bm("DenTuyp"), (0.3, 4.6, 3.32), (0.07, 0.07, 0.07), seg=12, rings=6)
    # bậc cửa
    box(kem, (0, 0.05, 0.06), (W - 2 * TR, 0.5, 0.12))
    # dầm trên cửa
    box(vv, (0, 0.15, 3.25), (W - 2 * TR, 0.3, 0.5))

    # ---------------- cửa xếp sắt sơn xanh: bản đang mở một nửa (CuaXepMo) và bản đóng kín (CuaXepDong);
    # Godot hiện một trong hai theo giờ (tối 20h bà đóng cửa đi ngủ)
    sx_ = p.bm("SatXanh")
    xL, xR = -HW + TR, HW - TR
    box(sx_, (0, 0.33, 3.0), (xR - xL, 0.06, 0.05))                          # ray trên
    box(sx_, (0, 0.33, 0.13), (xR - xL, 0.06, 0.03))                          # ray dưới
    for ten_mat, x_mo, nan in (("CuaXepMo", -0.35, 12), ("CuaXepDong", xR, 26)):
        cx_ = p.bm(ten_mat)
        for k in range(nan + 1):
            x = xL + (x_mo - xL) * k / nan
            box(cx_, (x, 0.33, 1.56), (0.02, 0.04, 2.86))
            if k < nan:
                xn = xL + (x_mo - xL) * (k + 1) / nan
                for zz in (0.5, 1.3, 2.1):
                    d = Vector((xn - x, 0, 0.7))
                    L = d.length
                    ang = math.atan2(d.z, d.x)
                    box(cx_, ((x + xn) / 2, 0.33, zz + 0.35), (L, 0.015, 0.02), rot=(0, -ang, 0))
                    box(cx_, ((x + xn) / 2, 0.33, zz + 0.35), (L, 0.015, 0.02), rot=(0, ang, 0))
        box(cx_, (x_mo - 0.04 if x_mo > 0 else x_mo + 0.05, 0.3, 1.1), (0.04, 0.05, 0.18))   # tay nắm
    box(p.bm("CuaXepDong"), (-0.2, 0.28, 1.1), (0.08, 0.04, 0.1))                           # ổ khoá treo khi đóng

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
    box(p.bm("BangSo"), (HW - TR / 2, -0.01, 2.3), (0.22, 0.02, 0.16))
    box(p.bm("NhuaTrang", bevel=0.005), (-HW + TR / 2, -0.03, 1.9), (0.22, 0.1, 0.3))   # hộp công tơ
    dd = p.bm("DayDien")
    for k in range(3):
        tb(dd, [(-HW + TR / 2 + 0.06 * (k - 1), -0.03, 2.05), (-HW + TR / 2 + 0.06 * (k - 1), -0.05, 3.2), (-HW - 0.02, -0.25 - 0.05 * k, 4.6 + 0.08 * k)], 0.008, seg=5)
    # ---------------- biển hộp đèn đứng trước cửa (vỉa hè, lệch phải): khung inox, hai mặt biển "CHO THUÊ TRỌ
    # GIÁ RẺ" quay dọc theo phố (người đi hai chiều đều thấy), chân chữ T bằng inox hộp, dây điện kéo vào nhà.
    # Mặt biển (quad) cách mặt hộp 4 mm: không trùng mặt phẳng; Godot bật phát sáng buổi tối.
    BX, BY, BZ = 1.32, -1.6, 0.44                   # tâm đáy hộp đèn
    BW, BH, BT = 0.64, 0.94, 0.12                   # rộng (theo Y), cao, dày (theo X)
    inox = p.bm("InoxBien", bevel=0.006)
    box(inox, (BX, BY, BZ + BH / 2), (BT, BW, BH))                                 # thân hộp
    for sy in (-1, 1):                                                             # nẹp đứng hai mép
        box(inox, (BX, BY + sy * (BW / 2 + 0.012), BZ + BH / 2), (BT + 0.012, 0.024, BH + 0.03))
    for z in (BZ - 0.006, BZ + BH + 0.006):                                         # nẹp trên / dưới
        box(inox, (BX, BY, z), (BT + 0.012, BW + 0.05, 0.024))
    for sx in (-1, 1):
        x = BX + sx * (BT / 2 + 0.004)
        a0, a1 = BY - BW / 2 + 0.02, BY + BW / 2 - 0.02
        z0, z1 = BZ + 0.02, BZ + BH - 0.02
        if sx > 0:      # mặt +X: người xem đứng phía +X nhìn về -X, bên trái là -Y
            quad_uv(p.bm("BienChoThue"), [(x, a0, z0), (x, a1, z0), (x, a1, z1), (x, a0, z1)])
        else:           # mặt -X: bên trái người xem là +Y
            quad_uv(p.bm("BienChoThue"), [(x, a1, z0), (x, a0, z0), (x, a0, z1), (x, a1, z1)])
    # chân: hai trụ inox hộp + hai thanh đế chữ T + thanh giằng
    for sy in (-1, 1):
        y = BY + sy * (BW / 2 - 0.06)
        box(inox, (BX, y, BZ / 2), (0.025, 0.025, BZ))
        box(inox, (BX, y, 0.0125), (0.55, 0.035, 0.025))
        for sx in (-1, 1):
            box(p.bm("SatDen"), (BX + sx * 0.27, y, 0.004), (0.03, 0.04, 0.008))   # nút cao su
    box(inox, (BX + 0.12, BY, 0.03), (0.022, BW - 0.12, 0.022))
    # ổ khoá nhỏ trên hông, dây điện từ đáy hộp xuống đất rồi chạy vào trong nhà
    cyl(p.bm("InoxBien"), (BX, BY - BW / 2 - 0.026, BZ + BH * 0.72), 0.012, 0.01, seg=10, rot=(math.pi / 2, 0, 0))
    tb(p.bm("SatDen"), [(BX - 0.03, BY + 0.2, BZ), (BX - 0.05, BY + 0.24, 0.2), (BX - 0.08, BY + 0.32, 0.012),
                         (BX - 0.2, BY + 0.7, 0.008), (BX - 0.15, BY + 1.15, 0.008), (BX - 0.3, -0.25, 0.1), (BX - 0.35, 0.1, 0.12)], 0.006, seg=5)
    # hai chậu cây hai bên cửa
    chau_cay(p, xL + 0.25, -0.35, 0.0, 0.2, 0.45)
    chau_cay(p, xR - 0.25, -0.35, 0.0, 0.18, 0.4, "LaVang")

    if MAT_TIEN_TRIPO:
        done(p)
        return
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
    box(xm, (0, (LUI + DEP) / 2, F3 + H4 / 2 + 0.16), (W - 0.4, DEP - LUI, H4))
    quad_uv(p.bm("KinhToi"), [(0.4, LUI - 0.025, F3 + 0.2), (1.2, LUI - 0.025, F3 + 0.2), (1.2, LUI - 0.025, F3 + 2.2), (0.4, LUI - 0.025, F3 + 2.2)])
    box(p.bm("SatDen"), (0.8, LUI - 0.04, F3 + 1.2), (0.84, 0.03, 2.04))
    quad_uv(p.bm("KinhToi"), [(-1.6, LUI - 0.025, F3 + 1.0), (-0.4, LUI - 0.025, F3 + 1.0), (-0.4, LUI - 0.025, F3 + 2.0), (-1.6, LUI - 0.025, F3 + 2.0)])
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


def quat_cay():
    """Quạt cây (đặt tại x=0,15; y=2,0 trong nhà bà): đầu quạt gốc ở khớp cổ trên đỉnh cột (z=1,05), mặt quạt
    nhìn về -Y; cánh quạt gốc ở tâm trục quay (đầu quạt: (0; -0,05; 0,1)), quay quanh trục Y."""
    p = Prop("quat_cay_dau")
    tr = p.bm("NhuaTrang", bevel=0.004)
    tb(tr, [(0, 0.03, -0.01), (0, 0.06, 0.07)], 0.022, seg=8)                    # cổ quạt
    ell(tr, (0, 0.07, 0.1), (0.075, 0.09, 0.075), seg=16, rings=10)               # vỏ motor
    cyl(tr, (0, 0.0, 0.1), 0.03, 0.06, seg=12, rot=(math.pi / 2, 0, 0))           # trục
    ell(p.bm("NhuaXanhDuong"), (0, 0.14, 0.13), (0.02, 0.02, 0.02), seg=8, rings=5)   # núm lắc
    # lồng quạt bằng nan thép sơn trắng: vành trước, vành sau, các vòng tròn đồng tâm và nan hướng tâm
    ln = p.bm("NanLong")
    R0, YT, YS, Z = 0.2, -0.11, 0.02, 0.1
    def vong(r, y, seg=40):
        pts = [(math.cos(2 * math.pi * k / seg) * r, y, Z + math.sin(2 * math.pi * k / seg) * r) for k in range(seg + 1)]
        tb(ln, pts, 0.0035, seg=4, caps=False)
    vong(R0, YT + 0.03)
    vong(R0, YS)
    for (r, dy) in ((0.065, -0.012), (0.13, 0.0), (0.17, 0.012)):
        vong(r, YT + dy + 0.01, 32)
    vong(0.12, YS + 0.0, 32)
    for k in range(20):
        a = 2 * math.pi * k / 20
        c, s_ = math.cos(a), math.sin(a)
        tb(ln, [(c * 0.035, YT - 0.005, Z + s_ * 0.035), (c * 0.13, YT + 0.01, Z + s_ * 0.13), (c * R0, YT + 0.03, Z + s_ * R0)], 0.0025, seg=4, caps=False)
        tb(ln, [(c * 0.05, YS + 0.01, Z + s_ * 0.05), (c * R0, YS, Z + s_ * R0)], 0.0025, seg=4, caps=False)
    for k in range(12):
        a = 2 * math.pi * k / 12
        tb(ln, [(math.cos(a) * R0, YT + 0.03, Z + math.sin(a) * R0), (math.cos(a) * R0, YS, Z + math.sin(a) * R0)], 0.003, seg=4, caps=False)
    cyl(p.bm("NhuaXanhDuong"), (0, YT - 0.008, Z), 0.035, 0.012, seg=16, rot=(math.pi / 2, 0, 0))   # logo giữa lồng
    done(p)
    # thân quạt (đế tròn + cột), gốc ở tâm đế: dùng cho quạt cây phòng trọ (nhà bà thì thân nằm trong lưới nhà)
    p = Prop("quat_cay_than")
    qc = p.bm("NhuaTrang", bevel=0.005)
    cyl(qc, (0, 0, 0.02), 0.16, 0.04, seg=16)
    tb(qc, [(0, 0, 0.04), (0, 0, 1.05)], 0.018, seg=8)
    done(p)
    # cánh quạt: 3 cánh nhựa xanh hình bầu, xoắn nhẹ
    p = Prop("quat_cay_canh")
    cn = p.bm("CanhQuat", bevel=0.002)
    for k in range(3):
        a = 2 * math.pi * k / 3
        ell(cn, (math.cos(a) * 0.1, 0, math.sin(a) * 0.1), (0.085, 0.005, 0.055), seg=14, rings=6, rot=(0.35, -a, 0))
    cyl(p.bm("NhuaXanhDuong"), (0, 0, 0), 0.032, 0.04, seg=14, rot=(math.pi / 2, 0, 0))
    done(p)
    # thân quạt trần (cần treo + bầu motor), gốc ở điểm treo trên trần: dùng cho phòng trọ (nhà bà thì nằm trong lưới nhà)
    p = Prop("quat_tran_than")
    tb(p.bm("SatDen"), [(0, 0, 0.0), (0, 0, -0.3)], 0.012, seg=6)
    cyl(p.bm("NhuaTrang"), (0, 0, -0.34), 0.1, 0.1, seg=16)
    done(p)
    # cánh quạt trần gỗ (tâm bầu motor, quay quanh trục Z)
    p = Prop("quat_tran_canh")
    gn = p.bm("GoNau", bevel=0.003)
    for k in range(3):
        a = k * 2 * math.pi / 3 + 0.4
        box(gn, (math.cos(a) * 0.42, math.sin(a) * 0.42, 0), (0.6, 0.11, 0.012), rot=(0.08, 0, a))
        box(p.bm("SatDen"), (math.cos(a) * 0.13, math.sin(a) * 0.13, 0.01), (0.18, 0.03, 0.008), rot=(0, 0, a))
    cyl(p.bm("NhuaTrang"), (0, 0, 0.0), 0.06, 0.03, seg=16)
    done(p)


def bui_cay():
    """bụi cây um tùm (khoảng trống cạnh nhà bà chủ trọ): 3 khối lá bằng các tấm lá trong suốt, cành, rác giấy"""
    p = Prop("bui_cay")
    la = p.bm("LaBui")
    for (cx, cy, cz, rx, ry, rz, n) in ((0.0, 0.0, 0.75, 0.75, 0.6, 0.7, 120), (-0.55, 0.15, 0.55, 0.5, 0.45, 0.5, 70),
                                         (0.5, -0.1, 0.6, 0.55, 0.5, 0.55, 80), (0.1, 0.25, 1.25, 0.45, 0.4, 0.4, 50)):
        for k in range(n):
            u = Vector((R.gauss(0, 1), R.gauss(0, 1), R.gauss(0, 1))).normalized() * (R.random() ** 0.4)
            c = Vector((cx + u.x * rx, cy + u.y * ry, cz + u.z * rz))
            sz = R.uniform(0.28, 0.45)
            rot = Euler((R.uniform(0, 3.14), R.uniform(0, 3.14), R.uniform(0, 3.14)))
            Mr = rot.to_matrix()
            pts = [c + Mr @ Vector(v) * sz for v in ((-0.5, 0, -0.5), (0.5, 0, -0.5), (0.5, 0, 0.5), (-0.5, 0, 0.5))]
            quad_uv(la, [tuple(v) for v in pts])
    cc = p.bm("CanhCay")
    for k in range(9):
        a = R.uniform(0, 6.28)
        tube(cc, [(R.uniform(-0.2, 0.2), R.uniform(-0.15, 0.15), 0.0), (math.cos(a) * 0.3, math.sin(a) * 0.25, 0.5), (math.cos(a) * 0.55, math.sin(a) * 0.45, 0.95)],
             [0.035, 0.022, 0.01], seg=6)
    gb = p.bm("GiayBao", solid=0.002)
    for k in range(3):
        x, y = R.uniform(-0.9, 0.9), R.uniform(-0.75, -0.4)
        a = R.uniform(0, 3)
        quad_uv(gb, [(x + math.cos(a) * 0.15 - math.sin(a) * 0.1, y + math.sin(a) * 0.15 + math.cos(a) * 0.1, 0.01),
                     (x - math.cos(a) * 0.15 - math.sin(a) * 0.1, y - math.sin(a) * 0.15 + math.cos(a) * 0.1, 0.01),
                     (x - math.cos(a) * 0.15 + math.sin(a) * 0.1, y - math.sin(a) * 0.15 - math.cos(a) * 0.1, 0.012),
                     (x + math.cos(a) * 0.15 + math.sin(a) * 0.1, y + math.sin(a) * 0.15 - math.cos(a) * 0.1, 0.012)])
        ell(gb, (x + 0.25, y + 0.1, 0.04), (0.05, 0.04, 0.035), seg=8, rings=5)    # giấy vo viên
    done(p)


nha_chu_tro()
cua_bep()
quat_cay()
bui_cay()
result = {"log": LOG}
