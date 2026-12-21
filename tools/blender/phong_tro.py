# -*- coding: utf-8 -*-
# Phòng trọ cũ của nhân vật chính (chạy trong Blender, sau no60_lib.py và van_phong.py):
#   exec(LIB); VP_NO_RUN = True; OUT = ".../models/phong_tro"; exec(van_phong.py); exec(phong_tro.py)
# Phòng 6 x 5 x 2,8 m (Godot OLD_SIZE). Toạ độ Blender (x, y, z) -> Godot (x, z, -y).
#   Tường sau (Blender +Y, Godot -Z): giường (trái), bàn máy tính (phải)
#   Tường trước (Blender -Y): cửa ra vào ở giữa; góc bếp bên trái, bàn ăn gấp bên phải
#   Tường trái (-X): cửa sổ song sắt; tường phải (+X): tủ vải
# Mặt trước đồ vật quay về -Y (vào giữa phòng) trừ khi ghi khác.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler

R = random.Random(19)
M.update({
    "GachLat": mat("GachLat", (0.8, 0.76, 0.68), 0.35),
    "TuongVang": mat("TuongVang", (0.78, 0.7, 0.5), 0.92),
    "TranXiMang": mat("TranXiMang", (0.78, 0.77, 0.74), 0.95),
    "GachChan": mat("GachChan", (0.45, 0.33, 0.24), 0.3),
    "SatXanh": mat("SatXanh", (0.12, 0.28, 0.22), 0.45, 0.6),
    "SatDen": mat("SatDen", (0.04, 0.04, 0.04), 0.5, 0.7),
    "SatGi": mat("SatGi", (0.25, 0.12, 0.06), 0.8, 0.3),
    "KinhMo": mat("KinhMo", (0.7, 0.75, 0.72), 0.2, 0.0, 0.35),
    "Rem": mat("Rem", (0.6, 0.7, 0.72), 0.95),
    "GaHoa": mat("GaHoa", (0.85, 0.8, 0.75), 0.95),
    "Nem": mat("Nem", (0.75, 0.72, 0.66), 0.95),
    "ChanMen": mat("ChanMen", (0.5, 0.18, 0.2), 0.95),
    "GoiTrang": mat("GoiTrang", (0.82, 0.8, 0.76), 0.95),
    "VaiTu": mat("VaiTu", (0.15, 0.2, 0.3), 0.95),
    "MDF": mat("MDF", (0.55, 0.38, 0.22), 0.6),
    "MDFTrang": mat("MDFTrang", (0.78, 0.76, 0.72), 0.55),
    "NhuaDo": mat("NhuaDo", (0.55, 0.04, 0.03), 0.4),
    "NhuaXanhDuong": mat("NhuaXanhDuong", (0.04, 0.16, 0.5), 0.4),
    "NhuaTrangDuc": mat("NhuaTrangDuc", (0.75, 0.75, 0.72), 0.45),
    "NhuaKem": mat("NhuaKem", (0.7, 0.66, 0.56), 0.5),
    "ManHinhGame": mat("ManHinhGame", (0.3, 0.5, 0.3), 0.2),
    "Lich": mat("Lich", (0.9, 0.9, 0.88), 0.7),
    "ApPhich": mat("ApPhich", (0.3, 0.2, 0.4), 0.5),
    "DenTuyp": mat("DenTuyp", (0.95, 0.97, 1.0), 0.3),
    "DayDien": mat("DayDien", (0.8, 0.8, 0.78), 0.5),
    "DayDen": mat("DayDen", (0.02, 0.02, 0.02), 0.5),
    "Inox": mat("Inox", (0.75, 0.75, 0.77), 0.25, 1.0),
    "NoiNhom": mat("NoiNhom", (0.6, 0.6, 0.6), 0.35, 0.9),
    "NuocBinhXanh": mat("NuocBinhXanh", (0.3, 0.55, 0.8), 0.05, 0.0, 0.5),
    "QuanAoXam": mat("QuanAoXam", (0.3, 0.3, 0.32), 0.95),
    "QuanAoXanh": mat("QuanAoXanh", (0.1, 0.2, 0.4), 0.95),
    "QuanAoHong": mat("QuanAoHong", (0.7, 0.35, 0.4), 0.95),
    "MiLy": mat("MiLy", (0.75, 0.55, 0.15), 0.6),
    "DepTo": mat("DepTo", (0.1, 0.25, 0.5), 0.6),
    "Guong": mat("Guong", (0.8, 0.85, 0.85), 0.03, 1.0),
    "DenLed": mat("DenLed", (0.1, 0.9, 0.3), 0.3),
    "KinhTrong": mat("KinhTrong", (0.75, 0.85, 0.85), 0.05, 0.0, 0.18),
})
# Đồ làm bằng Tripo (tủ vải, bàn inox, thân bàn máy, thân tủ nhựa), quạt cây và quạt trần dùng chung với nhà bà Năm:
# main.gd đặt các mô hình đó; True thì không dựng lại phần tương ứng ở đây.
DO_TRIPO = globals().get("DO_TRIPO", True)
# đồ nhỏ (dàn máy tính hiện đại, đồ bếp, bình nước, mâm cơm) cũng làm bằng Tripo (tools/blender/tripo_nhap.py)
TRIPO_DO_NHO = globals().get("TRIPO_DO_NHO", True)

# Phòng trọ nằm TRONG căn nhà trọ A14 ngoài phố (đi liền mạch, không chuyển cảnh): 3,7 x 6,0 m, trần 3,3 m.
# Toạ độ phòng: gốc tâm sàn, tường trước (mặt tiền) ở y = -D/2. x âm = bên trái khi nhìn TỪ PHỐ = bên phải khi đứng
# trong phòng nhìn ra; nhà bà Năm ở phía x âm. Cửa đi và cửa sổ khớp lỗ khoét trên mặt tiền Tripo
# (tools/blender/nha_tro_khoet_cua.py): sàn phòng cao 0,15 m so với vỉa hè.
W, D, H = 3.7, 6.0, 3.3
T = 0.15
TF = 0.2           # tường trước 0,2 m ngay sau lớp mặt tiền Tripo (y 0,34..0,54): má cửa mỏng như nhà thật
DOOR_X0, DOOR_X1, DOOR_H = -1.09, 0.0, 2.85
WIN_X0, WIN_X1, WIN_Z0, WIN_Z1 = 0.49, 1.44, 1.32, 2.69


def tb(b, pts, r, seg=8, caps=True):
    return tube(b, pts, [r] * len(pts), seg=seg, caps=caps)


def _move(rows, off):
    for row in rows:
        for v in row:
            v.co += Vector(off)


# ================================================================== VỎ PHÒNG
def pt_phong():
    p = Prop("pt_phong")
    # sàn gạch, trần xi măng sơn trắng ngả màu
    box(p.bm("GachLat"), (0, 0, -0.05), (W, D, 0.1))
    box(p.bm("TranXiMang"), (0, 0, H + 0.05), (W + 2 * T, D + 2 * T, 0.1))
    w = p.bm("TuongVang")
    box(w, (0, D / 2 + T / 2, H / 2), (W + 2 * T, T, H))                           # tường sau
    box(w, (-W / 2 - T / 2, 0, H / 2), (T, D, H))                                    # hai tường bên (tường chung)
    box(w, (W / 2 + T / 2, 0, H / 2), (T, D, H))
    # tường trước: lỗ cửa đi (x DOOR_X0..DOOR_X1) và lỗ cửa sổ (x WIN_X0..WIN_X1, z WIN_Z0..WIN_Z1)
    y = -D / 2 - TF / 2
    xl = -W / 2 - T
    for (a, b) in ((xl, DOOR_X0), (DOOR_X1, WIN_X0), (WIN_X1, W / 2 + T)):
        box(w, ((a + b) / 2, y, H / 2), (b - a, TF, H))
    box(w, ((DOOR_X0 + DOOR_X1) / 2, y, (DOOR_H + H) / 2), (DOOR_X1 - DOOR_X0, TF, H - DOOR_H))
    box(w, ((WIN_X0 + WIN_X1) / 2, y, WIN_Z0 / 2), (WIN_X1 - WIN_X0, TF, WIN_Z0))
    box(w, ((WIN_X0 + WIN_X1) / 2, y, (WIN_Z1 + H) / 2), (WIN_X1 - WIN_X0, TF, H - WIN_Z1))
    box(p.bm("GachLat"), ((DOOR_X0 + DOOR_X1) / 2, y, -0.05), (DOOR_X1 - DOOR_X0, TF, 0.1))      # nền lối đi qua tường
    # gạch ốp chân tường cao 10 cm (chừa cửa đi)
    g = p.bm("GachChan", bevel=0.003)
    box(g, (0, D / 2 - 0.006, 0.05), (W, 0.012, 0.1))
    box(g, (W / 2 - 0.006, 0, 0.05), (0.012, D, 0.1))
    box(g, (-W / 2 + 0.006, 0, 0.05), (0.012, D, 0.1))
    box(g, ((-W / 2 + DOOR_X0) / 2, -D / 2 + 0.006, 0.05), (DOOR_X0 + W / 2, 0.012, 0.1))
    box(g, ((DOOR_X1 + W / 2) / 2, -D / 2 + 0.006, 0.05), (W / 2 - DOOR_X1, 0.012, 0.1))
    # khung cửa đi (thép sơn xanh, mép trong lỗ cửa); cánh cửa là mảnh cắt từ mặt tiền Tripo (nha_tro_cua.glb)
    s = p.bm("SatXanh", bevel=0.003)
    for xx in (DOOR_X0 + 0.02, DOOR_X1 - 0.02):
        box(s, (xx, -D / 2 - 0.08, DOOR_H / 2), (0.04, 0.16, DOOR_H))
    box(s, ((DOOR_X0 + DOOR_X1) / 2, -D / 2 - 0.08, DOOR_H - 0.02), (DOOR_X1 - DOOR_X0, 0.16, 0.04))
    # cửa sổ mặt tiền: khung sắt xanh, hai cánh kính trong mở hé, song sắt hoa phía ngoài, bậu xi măng
    yo = -D / 2 - TF + 0.06                                                              # song sắt sát mặt ngoài tường
    for xx in (WIN_X0, WIN_X1):
        box(s, (xx, -D / 2 - 0.08, (WIN_Z0 + WIN_Z1) / 2), (0.05, 0.16, WIN_Z1 - WIN_Z0))
    for zz in (WIN_Z0, WIN_Z1):
        box(s, ((WIN_X0 + WIN_X1) / 2, -D / 2 - 0.08, zz), (WIN_X1 - WIN_X0, 0.16, 0.05))
    sd = p.bm("SatDen")      # song sắt hoa ở mặt tiền (tools/blender/nha_tro_mat_tien.py), trong phòng chỉ có khung + cánh kính
    kt = p.bm("KinhTrong")
    hw_ = (WIN_X1 - WIN_X0) / 2
    for (hx, sgn) in ((WIN_X0, 1), (WIN_X1, -1)):                                         # hai cánh mở hé vào trong
        a = math.radians(35)
        x0, y0 = hx + sgn * 0.02, -D / 2 + 0.02
        x1, y1 = x0 + sgn * math.cos(a) * hw_, y0 + math.sin(a) * hw_
        quad_uv(kt, [(x0, y0, WIN_Z0 + 0.04), (x1, y1, WIN_Z0 + 0.04), (x1, y1, WIN_Z1 - 0.04), (x0, y0, WIN_Z1 - 0.04)])
        box(s, ((x0 + x1) / 2, (y0 + y1) / 2, WIN_Z0 + 0.06), (hw_, 0.03, 0.04), rot=(0, 0, sgn * a))
        box(s, ((x0 + x1) / 2, (y0 + y1) / 2, WIN_Z1 - 0.06), (hw_, 0.03, 0.04), rot=(0, 0, sgn * a))
    box(p.bm("TranXiMang"), ((WIN_X0 + WIN_X1) / 2, -D / 2 + 0.05, WIN_Z0 - 0.02), (WIN_X1 - WIN_X0 + 0.1, 0.12, 0.04))
    # rèm vải trên thanh sắt, kéo gọn hai bên cửa sổ
    cyl(sd, ((WIN_X0 + WIN_X1) / 2, -D / 2 + 0.08, WIN_Z1 + 0.12), 0.01, WIN_X1 - WIN_X0 + 0.5, seg=8, rot=(0, math.pi / 2, 0))
    rm = p.bm("Rem", ang=60)
    for (x0, x1) in ((WIN_X0 - 0.25, WIN_X0 + 0.1), (WIN_X1 - 0.1, WIN_X1 + 0.25)):
        cols = 10
        vs = []
        for i in range(cols + 1):
            xx = x0 + (x1 - x0) * i / cols
            yy = -D / 2 + 0.09 + 0.03 * math.sin(i * math.pi)
            vs.append((rm.verts.new((xx, yy, WIN_Z1 + 0.1)), rm.verts.new((xx, yy + 0.01, WIN_Z0 - 0.15))))
        for i in range(cols):
            rm.faces.new([vs[i][0], vs[i + 1][0], vs[i + 1][1], vs[i][1]])
    # đèn tuýp trên tường sau, máng nhôm
    box(p.bm("Nhom", bevel=0.003), (0.0, D / 2 - 0.05, H - 0.32), (1.24, 0.07, 0.05))
    cyl(p.bm("DenTuyp"), (0.0, D / 2 - 0.09, H - 0.33), 0.014, 1.2, seg=12, rot=(0, math.pi / 2, 0))
    # dây điện đi nổi: công tắc cạnh cửa (bên tường x âm), lên trần, dọc trần tới đèn
    dd = p.bm("DayDien")
    sx_ = -1.4
    box(p.bm("NhuaTrangDuc", bevel=0.002), (sx_, -D / 2 + 0.02, 1.3), (0.08, 0.02, 0.12))
    box(dd, (sx_, -D / 2 + 0.012, (1.36 + H) / 2), (0.012, 0.012, H - 1.36))
    box(dd, (sx_, 0.0, H - 0.008), (0.012, D, 0.012))
    box(dd, ((sx_ + 0.0) / 2, D / 2 - 0.012, H - 0.12), (-sx_, 0.012, 0.012))
    box(p.bm("NhuaTrangDuc", bevel=0.002), (-1.0, D / 2 - 0.012, 0.3), (0.08, 0.02, 0.12))     # ổ cắm cạnh giường
    box(p.bm("NhuaTrangDuc", bevel=0.002), (W / 2 - 0.012, -0.9, 0.3), (0.02, 0.08, 0.12))    # ổ cắm sau bàn máy
    # lịch treo tường sau, áp phích trên bàn máy (tường x dương), gương nhỏ giữa cửa đi và cửa sổ
    quad_uv(p.bm("Lich"), [(0.75, D / 2 - 0.01, 1.35), (1.15, D / 2 - 0.01, 1.35), (1.15, D / 2 - 0.01, 1.95), (0.75, D / 2 - 0.01, 1.95)])
    quad_uv(p.bm("ApPhich"), [(W / 2 - 0.01, -0.1, 1.35), (W / 2 - 0.01, -0.7, 1.35), (W / 2 - 0.01, -0.7, 2.15), (W / 2 - 0.01, -0.1, 2.15)])
    box(p.bm("NhuaKem", bevel=0.004), (0.245, -D / 2 + 0.015, 1.5), (0.34, 0.02, 0.48))
    quad_uv(p.bm("Guong"), [(0.105, -D / 2 + 0.027, 1.3), (0.385, -D / 2 + 0.027, 1.3), (0.385, -D / 2 + 0.027, 1.7), (0.105, -D / 2 + 0.027, 1.7)])
    # móc treo quần áo trên tường x âm, sau tầm cánh cửa quét
    box(p.bm("NhuaKem", bevel=0.003), (-W / 2 + 0.02, -0.15, 1.75), (0.025, 0.7, 0.06))
    for k, (mn, ln) in enumerate((("QuanAoXam", 0.75), ("QuanAoXanh", 0.6), ("QuanAoHong", 0.7))):
        yy = -0.4 + k * 0.25
        box(p.bm(mn, bevel=0.01), (-W / 2 + 0.06, yy, 1.73 - ln / 2), (0.05, 0.32, ln), rot=(0, 0.05, R.uniform(-0.05, 0.05)))
    done(p)


# ================================================================== GIƯỜNG SẮT + NỆM
def pt_giuong():
    """giường sắt 2,0 x 1,4 m, đầu giường sát tường trái. Gốc = tâm giường trên sàn."""
    p = Prop("pt_giuong")
    L, Wd, Hm = 2.0, 1.4, 0.32
    s = p.bm("SatXanh", bevel=0.004)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(s, (sx * (L / 2 - 0.02), sy * (Wd / 2 - 0.02), 0.3 if sx > 0 else 0.42), (0.04, 0.04, 0.6 if sx > 0 else 0.84))
        box(s, (0, sy * (Wd / 2 - 0.02), Hm - 0.04), (L, 0.04, 0.06))
    for sx in (-1, 1):
        box(s, (sx * (L / 2 - 0.02), 0, Hm - 0.04), (0.04, Wd, 0.06))
    for zz in (0.62, 0.8):                                         # đầu giường: 2 thanh ngang + song
        box(s, (-L / 2 + 0.02, 0, zz), (0.035, Wd, 0.035))
    for i in range(6):
        cyl(s, (-L / 2 + 0.02, -Wd / 2 + 0.2 + i * (Wd - 0.4) / 5, 0.71), 0.01, 0.18, seg=8)
    box(s, (L / 2 - 0.02, 0, 0.52), (0.035, Wd, 0.035))
    for i in range(7):
        box(p.bm("MDF"), (-L / 2 + 0.15 + i * (L - 0.3) / 6, 0, Hm - 0.01), (0.09, Wd - 0.06, 0.015))
    # nệm bông ép + ga hoa phủ, gối, chăn gấp ở cuối giường
    box(p.bm("Nem", bevel=0.03), (0, 0, Hm + 0.07), (L - 0.06, Wd - 0.06, 0.14))
    box(p.bm("GaHoa", bevel=0.035), (0, 0, Hm + 0.075), (L - 0.04, Wd - 0.04, 0.145))
    for sy in (-0.33, 0.33):
        ell(p.bm("GoiTrang", sub=1), (-L / 2 + 0.3, sy, Hm + 0.2), (0.2, 0.3, 0.07), seg=16, rings=8)
    box(p.bm("ChanMen", bevel=0.04), (L / 2 - 0.38, 0.05, Hm + 0.2), (0.48, Wd - 0.25, 0.12), rot=(0, 0, 0.03))
    done(p)


# ================================================================== BÀN MÁY TÍNH + DÀN MÁY CŨ
def pt_ban_may():
    """bàn gỗ ép 1,2 x 0,6 cao 0,75 kê sát tường; gốc = tâm bàn trên sàn, mặt trước quay -Y.
    Trên bàn: màn hình 19 inch đời cũ, bàn phím, chuột, loa vi tính, tai nghe, webcam, mic kẹp,
    cốc, ly mì; cây máy tính để bên phải dưới sàn."""
    p = Prop("pt_ban_may")
    Lw, Dd, Hh = 1.2, 0.6, 0.75
    if not DO_TRIPO:      # thân bàn gỗ ép: dùng mô hình Tripo tp_ban_may (main.gd), ở đây chỉ còn đồ trên bàn
        g = p.bm("MDF", bevel=0.003)
        box(g, (0, 0, Hh - 0.0125), (Lw, Dd, 0.025))
        for sx in (-1, 1):
            box(g, (sx * (Lw / 2 - 0.015), 0, (Hh - 0.025) / 2), (0.025, Dd - 0.02, Hh - 0.025))
        box(g, (0, Dd / 2 - 0.02, 0.45), (Lw - 0.05, 0.015, 0.5))
        box(g, (0.2, -0.05, Hh - 0.12), (0.55, 0.45, 0.015))                    # khay bàn phím
    if not TRIPO_DO_NHO:      # đồ trên bàn, cây máy, ổ cắm: mô hình Tripo hiện đại (main.gd _do_phong_tro_tripo)
        # màn hình LCD 19" viền dày, chân đế tròn
        v = p.bm("VoMay", bevel=0.004)
        mw, mh = 0.43, 0.29
        cz = Hh + 0.08 + mh / 2
        box(v, (-0.05, 0.12, cz), (mw + 0.04, 0.05, mh + 0.05))
        box(v, (-0.05, 0.16, cz - 0.02), (0.22, 0.05, 0.16))
        cyl(v, (-0.05, 0.12, Hh + 0.04), 0.022, 0.08, seg=12)
        cyl(v, (-0.05, 0.1, Hh + 0.008), 0.11, 0.016, seg=24)
        quad_uv(p.bm("ManHinhGame"), [(-0.05 - mw / 2, 0.094, cz - mh / 2), (-0.05 + mw / 2, 0.094, cz - mh / 2), (-0.05 + mw / 2, 0.094, cz + mh / 2), (-0.05 - mw / 2, 0.094, cz + mh / 2)])
        box(p.bm("DenLed"), (0.16, 0.094, cz - mh / 2 - 0.012), (0.006, 0.004, 0.004))
        # webcam kẹp trên màn hình, mic để bàn
        box(p.bm("NhuaDen", bevel=0.004), (-0.05, 0.12, cz + mh / 2 + 0.045), (0.09, 0.03, 0.03))
        cyl(p.bm("KinhMat"), (-0.05, 0.103, cz + mh / 2 + 0.045), 0.009, 0.004, seg=12, rot=(math.pi / 2, 0, 0))
        cyl(p.bm("NhuaDen"), (0.33, 0.05, Hh + 0.005), 0.05, 0.01, seg=16)
        cyl(p.bm("Inox"), (0.33, 0.05, Hh + 0.09), 0.006, 0.17, seg=8)
        cyl(p.bm("NhuaDen", sub=1), (0.33, 0.03, Hh + 0.2), 0.022, 0.08, seg=14, rot=(0.4, 0, 0))
        # bàn phím, chuột + lót chuột, loa
        box(p.bm("NhuaDen", bevel=0.003), (-0.08, -0.15, Hh + 0.015), (0.44, 0.15, 0.02), rot=(0.05, 0, 0))
        kb = p.bm("NhuaXam")
        for r in range(5):
            for k in range(15):
                box(kb, (-0.08 - 0.2 + k * 0.0285, -0.205 + r * 0.028, Hh + 0.028 + r * 0.0014), (0.022, 0.022, 0.008))
        box(p.bm("NhuaDen"), (0.27, -0.16, Hh + 0.002), (0.22, 0.18, 0.003))
        ell(p.bm("NhuaDen", sub=1), (0.27, -0.16, Hh + 0.016), (0.032, 0.055, 0.016), seg=14, rings=8)
        for sx in (-1, 1):
            box(p.bm("NhuaDen", bevel=0.006), (-0.05 + sx * 0.36, 0.14, Hh + 0.09), (0.09, 0.09, 0.17))
            cyl(p.bm("NhuaXam"), (-0.05 + sx * 0.36, 0.093, Hh + 0.1), 0.03, 0.004, seg=16, rot=(math.pi / 2, 0, 0))
        # tai nghe trùm tai đặt trên bàn
        hp = p.bm("NhuaDen", sub=1)
        for sx in (-1, 1):
            cyl(hp, (-0.42 + sx * 0.08, -0.12, Hh + 0.025), 0.045, 0.035, seg=18)
        tb(hp, [(-0.5, -0.12, Hh + 0.04), (-0.48, -0.12, Hh + 0.1), (-0.42, -0.12, Hh + 0.13), (-0.36, -0.12, Hh + 0.1), (-0.34, -0.12, Hh + 0.04)], 0.008, seg=8)
        # cốc sứ, ly mì ăn dở
        rows = lathe(p.bm("CocSu"), [(0.0, 0.0), (0.04, 0.0), (0.042, 0.1), (0.038, 0.1), (0.036, 0.008), (0.0, 0.008)], seg=20)
        _move(rows, (-0.42, 0.12, Hh))
        rows = lathe(p.bm("MiLy"), [(0.0, 0.0), (0.035, 0.0), (0.05, 0.1), (0.047, 0.1), (0.033, 0.006), (0.0, 0.006)], seg=20)
        _move(rows, (0.45, 0.17, Hh))
    # dây cáp chạy xuống sau bàn
    dd = p.bm("DayDen")
    for xx in (-0.1, 0.0, 0.3):
        tb(dd, [(xx, 0.2, Hh), (xx + 0.05, 0.27, Hh - 0.05), (xx + 0.1, 0.28, 0.3), (xx + 0.3, 0.25, 0.02)], 0.005, seg=6)
    if not TRIPO_DO_NHO:
        # cây máy tính cũ (đứng cạnh chân bàn bên phải, dưới sàn)
        cx = Lw / 2 + 0.16
        box(p.bm("VoMay", bevel=0.006), (cx, 0.0, 0.215), (0.19, 0.44, 0.42))
        box(p.bm("NhuaDen", bevel=0.004), (cx, -0.225, 0.215), (0.19, 0.015, 0.42))
        for zz in (0.36, 0.33):
            box(p.bm("NhuaXam", bevel=0.002), (cx, -0.234, zz), (0.15, 0.006, 0.025))                  # khay ổ đĩa
        cyl(p.bm("Inox"), (cx, -0.236, 0.27), 0.013, 0.006, seg=16, rot=(math.pi / 2, 0, 0))         # nút nguồn
        box(p.bm("DenLed"), (cx + 0.05, -0.236, 0.27), (0.008, 0.004, 0.004))
        for i in range(6):
            box(p.bm("SatDen"), (cx, -0.234, 0.08 + i * 0.022), (0.14, 0.005, 0.008))                 # khe gió
        # ổ cắm nối dài trên sàn
        box(p.bm("NhuaTrangDuc", bevel=0.004), (0.15, 0.2, 0.02), (0.32, 0.06, 0.04))
    done(p)


def pt_ghe_nhua(name="pt_ghe_nhua", m="NhuaDo"):
    """ghế nhựa có tựa (ghế quán): gốc = tâm ghế trên sàn, người ngồi quay mặt -Y"""
    p = Prop(name)
    n = p.bm(m, bevel=0.006)
    Hs = 0.44
    box(n, (0, 0, Hs), (0.42, 0.4, 0.03))
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(n, (sx * 0.18, sy * 0.17, Hs / 2), (0.035, 0.035, Hs), rot=(sy * 0.08, -sx * 0.08, 0))
    for sx in (-1, 1):
        box(n, (sx * 0.18, 0.19, Hs + 0.22), (0.035, 0.03, 0.44), rot=(-0.12, 0, 0))
    box(n, (0, 0.22, Hs + 0.38), (0.42, 0.025, 0.18), rot=(-0.12, 0, 0))
    for k in range(4):
        box(n, (0, 0.2, Hs + 0.12 + k * 0.045), (0.36, 0.02, 0.02), rot=(-0.12, 0, 0))
    done(p)


def pt_ghe_dau(name="pt_ghe_dau", m="NhuaXanhDuong"):
    """ghế đẩu nhựa thấp"""
    p = Prop(name)
    rows = lathe(p.bm(m), [(0.0, 0.26), (0.15, 0.26), (0.15, 0.24), (0.17, 0.0), (0.15, 0.0), (0.13, 0.22), (0.0, 0.22)], seg=24)
    done(p)


# ================================================================== TỦ VẢI KHUNG SẮT
def pt_tu_vai():
    """tủ vải 0,9 x 0,45 x 1,7: khung ống sắt bọc vải, cửa khóa kéo; gốc = tâm đáy, mặt trước -Y"""
    p = Prop("pt_tu_vai")
    Wd, Dd, Hh = 0.9, 0.45, 1.7
    v = p.bm("VaiTu", bevel=0.03)
    box(v, (0, 0, Hh / 2 + 0.04), (Wd, Dd, Hh - 0.04))
    s = p.bm("Inox")
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(s, (sx * (Wd / 2 - 0.02), sy * (Dd / 2 - 0.02), 0.03), 0.012, 0.06, seg=8)
    dz = p.bm("NhuaKem")
    box(dz, (0, -Dd / 2 - 0.004, Hh / 2 + 0.05), (0.008, 0.006, Hh - 0.2))
    box(dz, (0, -Dd / 2 - 0.004, Hh - 0.1), (Wd - 0.1, 0.006, 0.008))
    box(p.bm("Inox"), (0.02, -Dd / 2 - 0.01, Hh - 0.4), (0.015, 0.012, 0.04))
    done(p)


# ================================================================== GÓC BẾP
def pt_bep():
    """kệ bếp gỗ ép 0,6 x 1,2 cao 0,9 sát tường trái; mặt trước quay +X (vào phòng).
    Trên kệ: bếp ga mini, nồi, nồi cơm điện, ấm siêu tốc, rổ bát; dưới: bình ga, chậu.
    Gốc = tâm kệ trên sàn."""
    p = Prop("pt_bep")
    Dd, Lw, Hh = 0.6, 1.2, 0.9
    g = p.bm("MDFTrang", bevel=0.003)
    box(g, (0, 0, Hh - 0.015), (Dd, Lw, 0.03))
    for sy in (-1, 1):
        box(g, (0, sy * (Lw / 2 - 0.015), Hh / 2), (Dd, 0.03, Hh - 0.03))
    box(g, (-Dd / 2 + 0.01, 0, Hh / 2), (0.02, Lw, Hh))
    box(g, (0, 0, 0.35), (Dd, Lw - 0.06, 0.02))
    box(g, (0, 0, 0.04), (Dd, Lw - 0.06, 0.02))
    if not TRIPO_DO_NHO:      # bếp ga, nồi cơm, ấm, rổ bát, bình ga: mô hình Tripo (main.gd)
        # bếp ga mini
        box(p.bm("SatDen", bevel=0.006), (0.02, -0.3, Hh + 0.05), (0.34, 0.28, 0.1))
        cyl(p.bm("SatDen"), (0.02, -0.3, Hh + 0.105), 0.07, 0.01, seg=16)
        rows = lathe(p.bm("NoiNhom"), [(0.0, 0.0), (0.11, 0.0), (0.12, 0.11), (0.115, 0.11), (0.105, 0.006), (0.0, 0.006)], seg=24)
        _move(rows, (0.02, -0.3, Hh + 0.11))
        cyl(p.bm("SatDen"), (0.15, -0.3, Hh + 0.17), 0.008, 0.12, seg=8, rot=(0, math.pi / 2, 0))
        # nồi cơm điện
        rows = lathe(p.bm("NhuaTrangDuc", sub=1), [(0.0, 0.0), (0.13, 0.0), (0.14, 0.12), (0.13, 0.2), (0.07, 0.24), (0.0, 0.245)], seg=24)
        _move(rows, (0.0, 0.1, Hh))
        box(p.bm("DenLed"), (0.13, 0.1, Hh + 0.1), (0.01, 0.02, 0.01))
        # ấm siêu tốc (chính là "bình nước" để uống)
        rows = lathe(p.bm("Inox"), [(0.0, 0.0), (0.085, 0.0), (0.09, 0.05), (0.08, 0.2), (0.05, 0.24), (0.0, 0.245)], seg=20)
        _move(rows, (0.05, 0.42, Hh + 0.02))
        cyl(p.bm("NhuaDen"), (0.05, 0.42, Hh + 0.01), 0.095, 0.02, seg=20)
        # rổ bát úp, đũa ống
        rows = lathe(p.bm("NhuaXanhDuong"), [(0.0, 0.0), (0.16, 0.0), (0.2, 0.1), (0.19, 0.1), (0.155, 0.01), (0.0, 0.01)], seg=24)
        _move(rows, (0.0, -0.3, 0.37))
        for k in range(3):
            ell(p.bm("SuTrang", sub=1), (0.0 + (k - 1) * 0.08, -0.3, 0.42), (0.06, 0.06, 0.03), seg=14, rings=6)
        # bình ga dưới kệ
        rows = lathe(p.bm("NhuaDo"), [(0.0, 0.0), (0.14, 0.0), (0.15, 0.05), (0.15, 0.4), (0.12, 0.46), (0.04, 0.48), (0.0, 0.48)], seg=20)
        _move(rows, (0.0, 0.3, 0.05))
    done(p)


# ================================================================== BÀN ĂN GẤP + BÌNH NƯỚC + QUẠT + KỆ NHỰA + DÉP
def pt_ban_an():
    """bàn inox gấp 0,9 x 0,6 cao 0,7 (gốc = tâm bàn trên sàn)"""
    p = Prop("pt_ban_an")
    box(p.bm("MDFTrang", bevel=0.005), (0, 0, 0.69), (0.9, 0.6, 0.02))
    s = p.bm("Inox")
    for sx in (-1, 1):
        box(s, (sx * 0.38, 0, 0.34), (0.02, 0.5, 0.02), rot=(0.75, 0, 0))
        box(s, (sx * 0.38, 0, 0.34), (0.02, 0.5, 0.02), rot=(-0.75, 0, 0))
    done(p)


def pt_quat():
    """quạt cây: đế tròn, thân ống, lồng quạt (gốc = đáy), mặt quạt quay -Y"""
    p = Prop("pt_quat")
    n = p.bm("NhuaTrangDuc", bevel=0.003)
    cyl(n, (0, 0, 0.02), 0.17, 0.04, seg=24)
    cyl(n, (0, 0, 0.55), 0.016, 1.0, seg=10)
    ell(p.bm("NhuaTrangDuc", sub=1), (0, 0.06, 1.1), (0.08, 0.12, 0.08), seg=14, rings=8)
    lg = p.bm("Inox")
    for k in range(16):
        a = k * 2 * math.pi / 16
        tb(lg, [(0, -0.12, 1.1), (math.cos(a) * 0.18, -0.08, 1.1 + math.sin(a) * 0.18), (math.cos(a) * 0.2, 0.0, 1.1 + math.sin(a) * 0.2)], 0.0025, seg=4, caps=False)
    for k in range(3):
        a = k * 2 * math.pi / 3 + 0.3
        box(p.bm("NhuaXanhDuong"), (math.cos(a) * 0.09, -0.04, 1.1 + math.sin(a) * 0.09), (0.15, 0.004, 0.08), rot=(0, -a, 0))
    done(p)


def pt_ke_nhua():
    """tủ nhựa 4 ngăn kéo 0,45 x 0,4 x 0,9 (đặt đầu giường), trên có đèn bàn, sạc điện thoại"""
    p = Prop("pt_ke_nhua")
    if not DO_TRIPO:      # thân tủ nhựa: dùng mô hình Tripo tp_tu_nhua, ở đây chỉ còn đèn bàn
        n = p.bm("NhuaTrangDuc", bevel=0.004)
        box(n, (0, 0, 0.45), (0.45, 0.4, 0.9))
        for k in range(4):
            box(p.bm("NhuaKem", bevel=0.004), (0, -0.204, 0.13 + k * 0.215), (0.4, 0.01, 0.19))
            box(p.bm("NhuaXam", bevel=0.002), (0, -0.212, 0.18 + k * 0.215), (0.1, 0.012, 0.02))
    cyl(p.bm("NhuaDen"), (0.1, 0.05, 0.91), 0.06, 0.02, seg=16)
    cyl(p.bm("NhuaDen"), (0.1, 0.05, 1.05), 0.008, 0.28, seg=8, rot=(0.25, 0, 0))
    rows = lathe(p.bm("NhuaTrangDuc"), [(0.0, 0.0), (0.06, 0.0), (0.1, 0.09), (0.0, 0.09)], seg=16, cap_bottom=False)
    _move(rows, (0.1, 0.0, 1.13))
    done(p)


def pt_binh_nuoc():
    """bình nước 20 lít úp trên giá sắt (gốc = đáy)"""
    p = Prop("pt_binh_nuoc")
    s = p.bm("SatDen")
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(s, (sx * 0.12, sy * 0.12, 0.25), (0.02, 0.02, 0.5))
    box(s, (0, 0, 0.5), (0.28, 0.28, 0.02))
    rows = lathe(p.bm("NuocBinhXanh", sub=0), [(0.0, 0.83), (0.135, 0.83), (0.14, 0.76), (0.14, 0.6), (0.1, 0.54), (0.03, 0.52), (0.0, 0.52)], seg=24)
    box(p.bm("Inox"), (0.0, -0.14, 0.45), (0.03, 0.04, 0.05))
    done(p)


def pt_do_san():
    """đồ dưới sàn: dép tổ ong, xô nhựa, thảm chùi chân trước cửa"""
    p = Prop("pt_do_san")
    for k, xx in enumerate((-0.1, 0.06)):
        box(p.bm("DepTo", bevel=0.01), (xx, 0.0, 0.015), (0.1, 0.26, 0.03), rot=(0, 0, 0.1 * k))
    rows = lathe(p.bm("NhuaXanhDuong"), [(0.0, 0.0), (0.12, 0.0), (0.15, 0.3), (0.14, 0.3), (0.11, 0.01), (0.0, 0.01)], seg=20)
    _move(rows, (0.6, 0.0, 0.0))
    done(p)


pt_phong(); pt_giuong(); pt_ban_may(); pt_ghe_nhua(); pt_ghe_dau(); pt_bep(); pt_ke_nhua(); pt_do_san()
if not TRIPO_DO_NHO:
    pt_binh_nuoc()
if not DO_TRIPO:
    pt_tu_vai(); pt_ban_an(); pt_quat()
result = {"log": LOG}
