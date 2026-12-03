# -*- coding: utf-8 -*-
# Xe máy dựng trên vỉa hè phố "60 Ngày". Mẫu đang dùng: xe_co (xe ga cổ điển dáng Ý, vỏ thép bo tròn).
# Hai mẫu cũ (xe_so, xe_ga) vẫn giữ hàm để tham khảo nhưng không xuất nữa.
#   xe_so : xe số gầm (kiểu Wave): bánh căm 17", yếm trước, đầu đèn liền ghi đông, ống xả bên phải,
#           hộp xích bên trái, giảm xóc đôi, baga sau mạ crôm.
#   xe_ga : xe tay ga cỡ nhỏ (kiểu Vision): bánh mâm đúc 14", mặt nạ + yếm liền, sàn để chân phẳng,
#           thân sau tròn trịa, cụm động cơ CVT bên trái, ống xả bên phải.
# Cả hai: đang dựng chân chống nghiêng (ngả sang trái ~7°), ghi đông bẻ lái sang trái như xe đậu thật.
# Chạy trong Blender: exec(LIB); VP_NO_RUN = True; OUT = ".../models/xe_may"; exec(van_phong.py); exec(xe_may.py)
# Toạ độ Blender: Y = dọc xe (đầu xe về -Y), X = ngang (bên trái người lái = +X), Z lên; gốc = giữa hai bánh, mặt đất.
# Sang Godot: (x, z, -y) -> đầu xe về +Z.
# Vật liệu: SonXe (Godot đổi màu từng chiếc), BienSoXe (UV theo ô 2x2 của textures/xe_may/bien_so.png).
import bpy, bmesh, math
from mathutils import Vector, Matrix, Euler

M.update({
    "SonXe": mat("SonXe", (0.5, 0.04, 0.04), 0.25),
    "NhuaDenXe": mat("NhuaDenXe", (0.025, 0.025, 0.028), 0.55),
    "LopXe": mat("LopXe", (0.03, 0.03, 0.03), 0.85),
    "MamXe": mat("MamXe", (0.55, 0.56, 0.58), 0.3, 0.9),
    "CromXe": mat("CromXe", (0.85, 0.86, 0.88), 0.12, 1.0),
    "NanXe": mat("NanXe", (0.7, 0.7, 0.72), 0.25, 1.0),
    "DongCoXe": mat("DongCoXe", (0.32, 0.33, 0.34), 0.45, 0.6),
    "YenXe": mat("YenXe", (0.035, 0.03, 0.03), 0.6),
    "DenPhaXe": mat("DenPhaXe", (0.85, 0.87, 0.9), 0.05, 0.3),
    "DenHauXe": mat("DenHauXe", (0.5, 0.02, 0.02), 0.15),
    "XiNhanXe": mat("XiNhanXe", (0.9, 0.42, 0.05), 0.15),
    "KinhXe": mat("KinhXe", (0.35, 0.4, 0.45), 0.05, 1.0),
    "BienSoXe": mat("BienSoXe", (0.95, 0.95, 0.95), 0.4),
    "DongHoXe": mat("DongHoXe", (0.02, 0.03, 0.04), 0.1),
})

LECH = math.radians(7.0)      # nghiêng khi dựng chân chống
BE_LAI = math.radians(18.0)   # ghi đông bẻ sang trái


def que(b, a, c, r, seg=6, r2=None):
    """ống tròn thẳng từ a tới c"""
    a = Vector(a); c = Vector(c)
    d = c - a
    res = bmesh.ops.create_cone(b, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=(r if r2 is None else r2), depth=d.length)
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    bmesh.ops.transform(b, matrix=Matrix.Translation((a + c) / 2) @ q.to_matrix().to_4x4(), verts=res["verts"])


def vanh(b, c, R, rr, rx, seg=40, seg2=10, a0=0.0, a1=2 * math.pi, kin=True):
    """vòng xuyến quanh trục X (lốp, vành). rr: bán kính tiết diện theo hướng tâm, rx: theo trục X.
    a0..a1: cung (0 = phía trước -Y, tăng dần lên trên)."""
    c = Vector(c)
    full = kin and abs(a1 - a0 - 2 * math.pi) < 1e-6
    n = seg if full else seg + 1
    rows = []
    for i in range(n):
        a = a0 + (a1 - a0) * i / seg
        d = Vector((0, -math.cos(a), math.sin(a)))
        row = []
        for j in range(seg2):
            t = 2 * math.pi * j / seg2
            row.append(b.verts.new(c + d * (R + rr * math.cos(t)) + Vector((rx * math.sin(t), 0, 0))))
        rows.append(row)
    for i in range(n if full else n - 1):
        r0 = rows[i]; r1 = rows[(i + 1) % n]
        for j in range(seg2):
            b.faces.new([r0[j], r0[(j + 1) % seg2], r1[(j + 1) % seg2], r1[j]])
    if not full:
        b.faces.new(list(reversed(rows[0]))); b.faces.new(rows[-1])


def cung(c, R, a0, a1, n, x=0.0):
    """các điểm trên cung tròn trong mặt phẳng YZ quanh tâm c (0 = phía trước)"""
    c = Vector(c)
    return [c + Vector((x, -math.cos(a0 + (a1 - a0) * i / (n - 1)) * R, math.sin(a0 + (a1 - a0) * i / (n - 1)) * R)) for i in range(n)]


def lop(p, c, R, w):
    """lốp có gai: thân tròn + gờ gai"""
    vanh(p.bm("LopXe", ang=50), c, R - w * 0.55, w * 0.55, w * 0.5, seg=44, seg2=12)


def banh_cam(p, c, R):
    """bánh căm (nan hoa) xe số"""
    lop(p, c, R, 0.072)
    c = Vector(c)
    rv = R - 0.072
    vanh(p.bm("MamXe", ang=40), c, rv, 0.012, 0.024, seg=40, seg2=8)
    # đùm (moay-ơ) + phanh đùm
    cyl(p.bm("DongCoXe", ang=40), c, 0.06, 0.13, seg=18, rot=(0, math.pi / 2, 0))
    cyl(p.bm("DongCoXe", ang=40), c + Vector((0.075, 0, 0)), 0.085, 0.03, seg=20, rot=(0, math.pi / 2, 0))
    # 36 nan, đan chéo hai bên
    nb = p.bm("NanXe", ang=60)
    for k in range(36):
        s = 1 if k % 2 == 0 else -1
        a_vanh = 2 * math.pi * k / 36
        a_dum = a_vanh + s * 0.55
        pv = c + Vector((s * 0.008, -math.cos(a_vanh) * (rv - 0.01), math.sin(a_vanh) * (rv - 0.01)))
        pd = c + Vector((s * 0.05, -math.cos(a_dum) * 0.05, math.sin(a_dum) * 0.05))
        que(nb, pd, pv, 0.0022, seg=4)


def banh_duc(p, c, R):
    """bánh mâm đúc 5 chấu kép (xe ga)"""
    lop(p, c, R, 0.09)
    c = Vector(c)
    rv = R - 0.09
    vanh(p.bm("MamXe", ang=40), c, rv, 0.014, 0.04, seg=40, seg2=8)
    cyl(p.bm("MamXe", ang=40), c, 0.055, 0.1, seg=18, rot=(0, math.pi / 2, 0))
    mb = p.bm("MamXe", ang=40)
    for k in range(5):
        for s in (-0.13, 0.13):
            a = 2 * math.pi * k / 5 + s
            d = Vector((0, -math.cos(a), math.sin(a)))
            tube(mb, [c + d * 0.05, c + d * (rv - 0.005)], [(0.012, 0.016), (0.008, 0.02)], ref=(1, 0, 0), seg=6)
    # đĩa phanh trước / đùm sau
    cyl(p.bm("CromXe", ang=40), c + Vector((-0.05, 0, 0)), 0.11, 0.005, seg=28, rot=(0, math.pi / 2, 0))


def guong(p, x, goc, ngon):
    """gương chiếu hậu: cần thép + mặt gương"""
    goc = Vector(goc); ngon = Vector(ngon)
    que(p.bm("CromXe", ang=60), goc, ngon, 0.006, seg=6)
    ell(p.bm("NhuaDenXe", ang=60), ngon + Vector((x * 0.03, 0.0, 0.015)), (0.07, 0.016, 0.034), seg=16, rings=8, rot=(0.1, 0, -x * 0.25))
    ell(p.bm("KinhXe", ang=60), ngon + Vector((x * 0.03, 0.016, 0.015)), (0.062, 0.004, 0.028), seg=16, rings=6, rot=(0.1, 0, -x * 0.25))


def bien_so(p, y, z, o=0):
    """biển số sau (19 x 14 cm), nghiêng nhẹ; o: ô trong atlas 2x2"""
    u0, v0 = (o % 2) * 0.5, (o // 2) * 0.5
    w, h = 0.095, 0.07
    b = p.bm("BienSoXe", ang=10)
    quad_uv(b, [(w, y, z - h), (-w, y, z - h), (-w, y + 0.02, z + h), (w, y + 0.02, z + h)],
            uvs=((u0, v0), (u0 + 0.5, v0), (u0 + 0.5, v0 + 0.5), (u0, v0 + 0.5)))
    box(p.bm("NhuaDenXe"), (0, y - 0.006, z), (2 * w + 0.016, 0.008, 2 * h + 0.016), rot=(-0.14, 0, 0))


def be_lai(front, truc_a, truc_b):
    """quay cụm đầu xe quanh trục cổ phốt"""
    a = Vector(truc_a); b2 = Vector(truc_b)
    R = Matrix.Rotation(BE_LAI, 3, (b2 - a).normalized())
    for key, bm in front.g.items():
        bmesh.ops.rotate(bm, verts=bm.verts, cent=a, matrix=R)


def gop(p, front):
    for key, bm in front.g.items():
        me = bpy.data.meshes.new("_tmp")
        bm.to_mesh(me); bm.free()
        if key not in p.g:
            p.g[key] = bmesh.new()
        p.g[key].from_mesh(me)
        bpy.data.meshes.remove(me)
    front.g = {}


def nghieng(p):
    R = Matrix.Rotation(LECH, 3, 'Y')
    for key, bm in p.g.items():
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=R)


# ================================================================== XE SỐ
def xe_so():
    p = Prop("xe_so")
    f = Prop("_dau")
    YT, YS, RB = -0.615, 0.615, 0.29
    tr = Vector((0, YT, RB)); sa = Vector((0, YS, RB))
    co_duoi = Vector((0, -0.405, 0.80)); co_tren = Vector((0, -0.36, 0.95))
    # ---------------- cụm đầu (bẻ lái): bánh trước, phuộc, chắn bùn, đầu đèn, ghi đông, gương
    banh_cam(f, tr, RB)
    truc = (co_tren - tr).normalized()
    for x in (-0.072, 0.072):
        a = tr + Vector((x, 0, 0)); bpt = a + truc * 0.36
        que(f.bm("CromXe", ang=60), a, bpt, 0.017, seg=12)
        que(f.bm("NhuaDenXe", ang=60), bpt - truc * 0.02, co_duoi + Vector((x, 0, 0)), 0.024, seg=12)
        que(f.bm("DongCoXe", ang=60), a + Vector((0, 0, -0.02)), a + Vector((0, 0, 0.03)), 0.022, seg=10)
    # chắn bùn trước (cùng màu sơn)
    pts = cung(tr, RB + 0.035, math.radians(-8), math.radians(128), 14)
    tube(f.bm("SonXe", ang=40), pts, [(0.058, 0.009)] * len(pts), ref=(1, 0, 0), seg=10)
    # đầu đèn liền ghi đông
    dd = co_tren + Vector((0, -0.04, 0.05))
    ell(f.bm("SonXe", ang=45), dd, (0.15, 0.1, 0.07), seg=22, rings=12)
    ell(f.bm("NhuaDenXe", ang=45), dd + Vector((0, 0.05, -0.015)), (0.13, 0.08, 0.055), seg=18, rings=10)
    ell(f.bm("DenPhaXe", ang=45), dd + Vector((0, -0.085, 0.0)), (0.075, 0.03, 0.04), seg=18, rings=10)
    ell(f.bm("DongHoXe", ang=45), dd + Vector((0, 0.035, 0.05)), (0.07, 0.045, 0.02), seg=16, rings=8)
    for x in (-0.13, 0.13):
        ell(f.bm("XiNhanXe", ang=45), dd + Vector((x, -0.06, -0.01)), (0.022, 0.025, 0.018), seg=10, rings=6)
    # tay nắm, tay phanh
    for s in (-1, 1):
        g0 = dd + Vector((s * 0.14, 0.02, 0.0)); g1 = g0 + Vector((s * 0.13, 0.025, -0.005))
        que(f.bm("NhuaDenXe", ang=60), g0, g1, 0.016, seg=10)
        que(f.bm("CromXe", ang=60), g0 + Vector((s * 0.01, -0.02, 0.01)), g0 + Vector((s * 0.12, -0.045, -0.005)), 0.005, seg=5)
        guong(f, s, dd + Vector((s * 0.11, 0.01, 0.06)), dd + Vector((s * 0.24, 0.09, 0.22)))
    be_lai(f, tr, co_tren)
    gop(p, f)
    # ---------------- thân (cố định)
    # mặt nạ trước có xi nhan + yếm che chân
    ell(p.bm("SonXe", ang=40), co_duoi + Vector((0, -0.045, -0.02)), (0.105, 0.085, 0.12), seg=18, rings=10)
    tube(p.bm("SonXe", ang=40), [co_duoi + Vector((0, 0.01, 0.06)), Vector((0, -0.33, 0.62)), Vector((0, -0.27, 0.42)), Vector((0, -0.2, 0.33))],
         [(0.11, 0.045), (0.18, 0.035), (0.205, 0.035), (0.17, 0.03)], ref=(1, 0, 0), seg=16)
    tube(p.bm("NhuaDenXe", ang=40), [co_duoi + Vector((0, 0.04, 0.02)), Vector((0, -0.3, 0.62)), Vector((0, -0.24, 0.42))],
         [(0.09, 0.03), (0.16, 0.03), (0.18, 0.03)], ref=(1, 0, 0), seg=14)
    # khung gầm (ống sống) phủ ốp đen
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0, -0.25, 0.5)), Vector((0, -0.1, 0.36)), Vector((0, 0.08, 0.42)), Vector((0, 0.2, 0.58))],
         [(0.08, 0.06), (0.075, 0.07), (0.08, 0.07), (0.1, 0.07)], ref=(1, 0, 0), seg=14)
    # thân sau dưới yên (ốp sườn) + đuôi
    tube(p.bm("SonXe", ang=40), [Vector((0, 0.12, 0.58)), Vector((0, 0.35, 0.66)), Vector((0, 0.7, 0.72)), Vector((0, 0.95, 0.74))],
         [(0.115, 0.1), (0.13, 0.11), (0.11, 0.085), (0.06, 0.05)], ref=(1, 0, 0), seg=18)
    # yên
    tube(p.bm("YenXe", ang=40), [Vector((0, -0.04, 0.73)), Vector((0, 0.2, 0.775)), Vector((0, 0.5, 0.79)), Vector((0, 0.74, 0.79))],
         [(0.11, 0.045), (0.125, 0.05), (0.12, 0.05), (0.09, 0.04)], ref=(1, 0, 0), seg=16)
    # đèn hậu, xi nhan sau, biển số
    ell(p.bm("DenHauXe", ang=45), Vector((0, 0.97, 0.73)), (0.07, 0.03, 0.035), seg=16, rings=8)
    for x in (-0.11, 0.11):
        que(p.bm("NhuaDenXe", ang=60), Vector((x * 0.5, 0.93, 0.7)), Vector((x, 0.98, 0.7)), 0.007, seg=6)
        ell(p.bm("XiNhanXe", ang=45), Vector((x, 0.99, 0.7)), (0.022, 0.025, 0.017), seg=10, rings=6)
    bien_so(p, 1.0, 0.55, 0)
    # chắn bùn sau (đen)
    pts = cung(sa, RB + 0.04, math.radians(45), math.radians(150), 10)
    tube(p.bm("NhuaDenXe", ang=40), pts, [(0.06, 0.008)] * len(pts), ref=(1, 0, 0), seg=10)
    # baga crôm
    cb = p.bm("CromXe", ang=60)
    for x in (-0.1, 0.1):
        que(cb, Vector((x, 0.55, 0.8)), Vector((x, 0.9, 0.81)), 0.011, seg=8)
        que(cb, Vector((x, 0.62, 0.8)), Vector((x * 1.2, 0.6, 0.65)), 0.009, seg=8)
    que(cb, Vector((-0.1, 0.9, 0.81)), Vector((0.1, 0.9, 0.81)), 0.011, seg=8)
    que(cb, Vector((-0.1, 0.72, 0.805)), Vector((0.1, 0.72, 0.805)), 0.008, seg=8)
    # động cơ nằm ngang: các-te + xi lanh có cánh tản nhiệt
    eb = p.bm("DongCoXe", ang=40)
    ell(eb, Vector((0, 0.08, 0.33)), (0.14, 0.16, 0.12), seg=18, rings=10)
    cyl(eb, Vector((0, -0.12, 0.34)), 0.065, 0.2, seg=16, rot=(math.pi / 2 - 0.15, 0, 0))
    for i in range(6):
        cyl(eb, Vector((0, -0.07 - i * 0.028, 0.345 - i * 0.004)), 0.085, 0.008, seg=16, rot=(math.pi / 2 - 0.15, 0, 0))
    ell(p.bm("DongCoXe", ang=40), Vector((0.1, 0.08, 0.33)), (0.06, 0.11, 0.09), seg=14, rings=8)
    # ống xả bên phải (-X): cổ pô đen vòng dưới gầm, bầu pô + ốp crôm
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0, -0.24, 0.3)), Vector((-0.03, -0.24, 0.17)), Vector((-0.1, -0.05, 0.16)), Vector((-0.13, 0.25, 0.25))],
         [0.02, 0.02, 0.02, 0.022], seg=10, caps=False)
    tube(p.bm("NhuaDenXe", ang=40), [Vector((-0.14, 0.22, 0.25)), Vector((-0.15, 0.5, 0.31)), Vector((-0.15, 0.82, 0.39))],
         [0.04, 0.05, 0.045], seg=14)
    tube(p.bm("CromXe", ang=40), [Vector((-0.175, 0.32, 0.29)), Vector((-0.185, 0.55, 0.335)), Vector((-0.18, 0.72, 0.37))],
         [(0.02, 0.035), (0.022, 0.04), (0.018, 0.032)], ref=(0, 0, 1), seg=10)
    que(p.bm("CromXe", ang=60), Vector((-0.15, 0.82, 0.39)), Vector((-0.15, 0.87, 0.4)), 0.018, seg=10)
    # gắp sau, hộp xích bên trái (+X), giảm xóc đôi
    for x in (-0.1, 0.1):
        que(p.bm("NhuaDenXe", ang=60), Vector((x, 0.18, 0.32)), Vector((x, YS, RB)), 0.018, seg=8)
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0.115, 0.12, 0.32)), Vector((0.115, 0.4, 0.31)), Vector((0.115, YS - 0.02, RB))],
         [(0.018, 0.06), (0.018, 0.05), (0.018, 0.045)], ref=(1, 0, 0), seg=10)
    for x in (-0.125, 0.125):
        a = Vector((x, YS - 0.06, RB + 0.02)); bt = Vector((x, 0.5, 0.74))
        que(p.bm("NhuaDenXe", ang=60), a, a + (bt - a) * 0.3, 0.016, seg=8)
        d = bt - a
        pts = [a + d * (0.3 + 0.6 * i / 40) + Vector((0.018 * math.cos(i * 1.1), 0, 0)) + d.cross(Vector((1, 0, 0))).normalized() * 0.018 * math.sin(i * 1.1) for i in range(41)]
        tube(p.bm("CromXe", ang=60), pts, [0.004] * len(pts), seg=5, caps=False)
        que(p.bm("NhuaDenXe", ang=60), a + d * 0.88, bt, 0.02, seg=8)
    banh_cam(p, sa, RB)
    # gác chân trước / sau, chân chống bên trái
    for s in (-1, 1):
        que(p.bm("NhuaDenXe", ang=60), Vector((s * 0.06, 0.02, 0.29)), Vector((s * 0.2, 0.02, 0.29)), 0.016, seg=8)
        que(p.bm("NhuaDenXe", ang=60), Vector((s * 0.12, 0.38, 0.38)), Vector((s * 0.2, 0.4, 0.38)), 0.013, seg=8)
    que(p.bm("NhuaDenXe", ang=60), Vector((0.08, 0.12, 0.27)), Vector((0.28, 0.05, 0.0)), 0.012, seg=6)
    nghieng(p)
    done(p)


# ================================================================== XE GA
def xe_ga():
    p = Prop("xe_ga")
    f = Prop("_dau")
    YT, YS, RB = -0.63, 0.62, 0.27
    tr = Vector((0, YT, RB)); sa = Vector((0, YS, RB))
    co_duoi = Vector((0, -0.45, 0.72)); co_tren = Vector((0, -0.4, 0.98))
    # ---------------- cụm đầu
    banh_duc(f, tr, RB)
    truc = (co_tren - tr).normalized()
    for x in (-0.075, 0.075):
        a = tr + Vector((x, 0, 0)); bpt = a + truc * 0.3
        que(f.bm("CromXe", ang=60), a, bpt, 0.018, seg=12)
        que(f.bm("NhuaDenXe", ang=60), bpt - truc * 0.02, co_duoi + Vector((x, 0, 0)), 0.026, seg=12)
    pts = cung(tr, RB + 0.03, math.radians(-5), math.radians(120), 12)
    tube(f.bm("SonXe", ang=40), pts, [(0.07, 0.01)] * len(pts), ref=(1, 0, 0), seg=10)
    # ốp ghi đông liền đèn pha
    dd = co_tren + Vector((0, -0.03, 0.04))
    tube(f.bm("SonXe", ang=40), [dd + Vector((0.17, 0.02, 0)), dd + Vector((0, -0.04, 0.01)), dd + Vector((-0.17, 0.02, 0))],
         [(0.06, 0.05), (0.09, 0.065), (0.06, 0.05)], ref=(0, 1, 0), seg=16)
    ell(f.bm("DenPhaXe", ang=45), dd + Vector((0, -0.11, -0.005)), (0.09, 0.03, 0.035), seg=18, rings=8)
    ell(f.bm("DongHoXe", ang=45), dd + Vector((0, 0.03, 0.055)), (0.085, 0.05, 0.018), seg=16, rings=8)
    for s in (-1, 1):
        g0 = dd + Vector((s * 0.19, 0.03, 0.0)); g1 = g0 + Vector((s * 0.12, 0.02, -0.005))
        que(f.bm("NhuaDenXe", ang=60), g0, g1, 0.017, seg=10)
        que(f.bm("CromXe", ang=60), g0 + Vector((s * 0.01, -0.02, 0.01)), g0 + Vector((s * 0.12, -0.045, -0.005)), 0.005, seg=5)
        guong(f, s, dd + Vector((s * 0.13, 0.03, 0.04)), dd + Vector((s * 0.25, 0.1, 0.21)))
    be_lai(f, tr, co_tren)
    gop(p, f)
    # ---------------- thân
    # mặt nạ trước (yếm) + xi nhan
    tube(p.bm("SonXe", ang=40), [Vector((0, -0.5, 0.92)), Vector((0, -0.52, 0.72)), Vector((0, -0.47, 0.52)), Vector((0, -0.38, 0.36))],
         [(0.1, 0.06), (0.15, 0.08), (0.17, 0.08), (0.16, 0.06)], ref=(1, 0, 0), seg=18)
    for x in (-0.1, 0.1):
        ell(p.bm("XiNhanXe", ang=45), Vector((x, -0.57, 0.74)), (0.03, 0.02, 0.05), seg=10, rings=6)
    # ốp trong (đen) phía chân người lái
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0, -0.43, 0.9)), Vector((0, -0.42, 0.68)), Vector((0, -0.36, 0.45)), Vector((0, -0.3, 0.33))],
         [(0.09, 0.05), (0.14, 0.06), (0.16, 0.06), (0.15, 0.05)], ref=(1, 0, 0), seg=16)
    # sàn để chân
    box(p.bm("NhuaDenXe", bevel=0.01), (0, -0.07, 0.31), (0.33, 0.48, 0.05))
    box(p.bm("SonXe", bevel=0.01), (0, -0.07, 0.27), (0.35, 0.5, 0.05))
    # thân sau dưới yên: khối tròn trịa
    tube(p.bm("SonXe", ang=40), [Vector((0, 0.08, 0.5)), Vector((0, 0.3, 0.6)), Vector((0, 0.62, 0.66)), Vector((0, 0.92, 0.7)), Vector((0, 1.0, 0.69))],
         [(0.15, 0.16), (0.17, 0.17), (0.16, 0.14), (0.11, 0.09), (0.06, 0.05)], ref=(1, 0, 0), seg=20)
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0, 0.1, 0.36)), Vector((0, 0.4, 0.44)), Vector((0, 0.75, 0.52))],
         [(0.13, 0.06), (0.15, 0.07), (0.1, 0.05)], ref=(1, 0, 0), seg=14)
    # yên dài + tay dắt sau
    tube(p.bm("YenXe", ang=40), [Vector((0, 0.0, 0.76)), Vector((0, 0.25, 0.8)), Vector((0, 0.55, 0.81)), Vector((0, 0.78, 0.8))],
         [(0.13, 0.05), (0.15, 0.055), (0.14, 0.055), (0.1, 0.045)], ref=(1, 0, 0), seg=16)
    for x in (-0.13, 0.13):
        tube(p.bm("NhuaDenXe", ang=40), [Vector((x, 0.6, 0.79)), Vector((x * 1.05, 0.82, 0.8)), Vector((x * 0.5, 0.93, 0.79))],
             [0.013, 0.013, 0.013], seg=8)
    ell(p.bm("DenHauXe", ang=45), Vector((0, 1.0, 0.72)), (0.09, 0.03, 0.03), seg=16, rings=8)
    for x in (-0.09, 0.09):
        ell(p.bm("XiNhanXe", ang=45), Vector((x, 0.99, 0.66)), (0.025, 0.02, 0.015), seg=10, rings=6)
    pts = cung(sa, RB + 0.035, math.radians(70), math.radians(160), 8)
    tube(p.bm("NhuaDenXe", ang=40), pts, [(0.06, 0.008)] * len(pts), ref=(1, 0, 0), seg=10)
    bien_so(p, 1.04, 0.5, 1)
    # cụm động cơ CVT bên trái (+X), lọc gió phía trên
    tube(p.bm("DongCoXe", ang=40), [Vector((0.1, 0.05, 0.3)), Vector((0.12, 0.35, 0.29)), Vector((0.12, YS, RB))],
         [(0.05, 0.1), (0.05, 0.1), (0.05, 0.085)], ref=(1, 0, 0), seg=14)
    tube(p.bm("NhuaDenXe", ang=40), [Vector((0.14, 0.15, 0.44)), Vector((0.15, 0.4, 0.46))], [(0.04, 0.06), (0.04, 0.055)], ref=(1, 0, 0), seg=12)
    # ống xả bên phải
    tube(p.bm("NhuaDenXe", ang=40), [Vector((-0.05, 0.05, 0.2)), Vector((-0.13, 0.3, 0.26)), Vector((-0.14, 0.55, 0.33)), Vector((-0.13, 0.78, 0.38))],
         [0.02, 0.045, 0.055, 0.045], seg=14)
    tube(p.bm("CromXe", ang=40), [Vector((-0.185, 0.38, 0.3)), Vector((-0.195, 0.6, 0.35))], [(0.02, 0.04), (0.018, 0.035)], ref=(0, 0, 1), seg=10)
    que(p.bm("NhuaDenXe", ang=60), Vector((-0.12, YS - 0.04, RB + 0.03)), Vector((-0.12, 0.45, 0.62)), 0.022, seg=10)
    banh_duc(p, sa, RB)
    que(p.bm("NhuaDenXe", ang=60), Vector((0.1, 0.05, 0.25)), Vector((0.28, 0.0, 0.0)), 0.012, seg=6)
    nghieng(p)
    done(p)



# ================================================================== XE GA CỔ ĐIỂN (dáng xe tay ga Ý cổ điển)
def loft_se(b, secs, seg=28, n=2.6, cap=True):
    """loft theo trục Y; mỗi mặt cắt là siêu elip trong mặt phẳng XZ: (y, cx, cz, nửa_rộng, nửa_cao)"""
    rows = []
    for y, cx, cz, hw, hh in secs:
        row = []
        for k in range(seg):
            t = 2 * math.pi * k / seg
            c, s_ = math.cos(t), math.sin(t)
            x = cx + hw * math.copysign(abs(c) ** (2.0 / n), c)
            z = cz + hh * math.copysign(abs(s_) ** (2.0 / n), s_)
            row.append(b.verts.new((x, y, z)))
        rows.append(row)
    for i in range(len(rows) - 1):
        for k in range(seg):
            b.faces.new([rows[i][k], rows[i][(k + 1) % seg], rows[i + 1][(k + 1) % seg], rows[i + 1][k]])
    if cap:
        b.faces.new(list(reversed(rows[0]))); b.faces.new(rows[-1])
    return rows


def loft_z(b, secs, nx=14, day=0.025):
    """vỏ cong (yếm) dựng theo trục Z: mỗi mặt cắt (z, y_tâm, nửa_rộng, độ_cong) là cung lồi về phía trước (-Y), dày `day`"""
    rows = []
    for z, yc, hw, bow in secs:
        row = []
        pts = []
        for k in range(nx + 1):
            x = -hw + 2 * hw * k / nx
            u = x / hw
            pts.append((x, yc - bow * (1 - u * u)))
        for x, y in pts:                       # mặt trước
            row.append(b.verts.new((x, y, z)))
        for x, y in reversed(pts):             # mặt sau
            row.append(b.verts.new((x, y + day, z)))
        rows.append(row)
    m = len(rows[0])
    for i in range(len(rows) - 1):
        for k in range(m):
            b.faces.new([rows[i][k], rows[i][(k + 1) % m], rows[i + 1][(k + 1) % m], rows[i + 1][k]])
    b.faces.new(list(reversed(rows[0]))); b.faces.new(rows[-1])


def xe_co():
    p = Prop("xe_co")
    f = Prop("_dau")
    YT, YS, RB = -0.66, 0.67, 0.235
    tr = Vector((0, YT, RB)); sa = Vector((0, YS, RB))
    cot_duoi = Vector((0, -0.6, 0.3)); cot_tren = Vector((0, -0.47, 1.0))
    # ---------------- cụm đầu (bẻ lái): bánh trước, càng một bên, chắn bùn, đầu xe, đèn pha tròn, ghi đông, gương tròn
    banh_duc(f, tr, RB)
    cang = f.bm("DongCoXe", ang=50)
    tube(cang, [tr + Vector((0.075, 0, 0)), Vector((0.08, -0.62, 0.42)), Vector((0.05, -0.59, 0.58)), cot_duoi + Vector((0, 0.02, 0.32))],
         [0.022, 0.026, 0.028, 0.03], seg=10)
    # giảm xóc trước (lò xo đỏ) cạnh càng
    a = Vector((0.1, -0.64, 0.3)); bt = Vector((0.09, -0.57, 0.56))
    d = bt - a
    pts = [a + d * (0.15 + 0.7 * i / 36) + Vector((0.018 * math.cos(i * 1.2), 0, 0)) + d.cross(Vector((1, 0, 0))).normalized() * 0.018 * math.sin(i * 1.2) for i in range(37)]
    tube(f.bm("DenHauXe", ang=60), pts, [0.0045] * len(pts), seg=5, caps=False)
    que(f.bm("NhuaDenXe", ang=60), a, bt, 0.011, seg=8)
    # chắn bùn trước (cùng màu sơn): ôm sát bánh, mũi nhọn nhẹ phía trước
    pts = cung(tr, RB + 0.04, math.radians(8), math.radians(128), 16)
    rr = [(0.1, 0.03 + 0.012 * math.sin(math.pi * i / 15)) for i in range(len(pts))]
    tube(f.bm("SonXe", ang=35), pts, rr, ref=(1, 0, 0), seg=16)
    pts2 = cung(tr, RB + 0.072, math.radians(12), math.radians(120), 14)
    tube(f.bm("SonXe", ang=35), pts2, [(0.018, 0.012)] * len(pts2), ref=(1, 0, 0), seg=8)   # gân giữa
    # đầu xe (ốp ghi đông) cùng màu sơn
    dd = cot_tren + Vector((0, -0.02, 0.0))
    ell(f.bm("SonXe", ang=40), dd, (0.12, 0.13, 0.075), seg=24, rings=12)
    tube(f.bm("SonXe", ang=40), [dd + Vector((0, 0.02, -0.05)), cot_duoi + Vector((0, 0.03, 0.5))], [(0.05, 0.05), (0.045, 0.045)], seg=12)
    # đèn pha tròn: viền crôm + chụp
    tam_den = dd + Vector((0, -0.13, 0.0))
    huong = Vector((0, -1, 0))
    cyl(f.bm("SonXe", ang=40), tam_den + Vector((0, 0.03, 0)), 0.085, 0.07, seg=28, rot=(math.pi / 2, 0, 0))
    vanh_den = f.bm("CromXe", ang=60)
    res = bmesh.ops.create_cone(vanh_den, cap_ends=False, segments=28, radius1=0.092, radius2=0.086, depth=0.025)
    bmesh.ops.transform(vanh_den, matrix=Matrix.Translation(tam_den - Vector((0, 0.01, 0))) @ Euler((math.pi / 2, 0, 0)).to_matrix().to_4x4(), verts=res["verts"])
    ell(f.bm("DenPhaXe", ang=50), tam_den - Vector((0, 0.008, 0)), (0.078, 0.02, 0.078), seg=24, rings=10)
    # đồng hồ tròn phía sau đầu xe
    cyl(f.bm("CromXe", ang=60), dd + Vector((0, 0.05, 0.07)), 0.055, 0.012, seg=24, rot=(-0.35, 0, 0))
    cyl(f.bm("DongHoXe", ang=60), dd + Vector((0, 0.05, 0.078)), 0.048, 0.01, seg=24, rot=(-0.35, 0, 0))
    for s in (-1, 1):
        g0 = dd + Vector((s * 0.115, 0.02, 0.0)); g1 = g0 + Vector((s * 0.13, 0.03, -0.005))
        que(f.bm("CromXe", ang=60), g0 - Vector((s * 0.02, 0, 0)), g0, 0.013, seg=10)
        que(f.bm("NhuaDenXe", ang=60), g0, g1, 0.018, seg=12)
        que(f.bm("CromXe", ang=60), g0 + Vector((s * 0.01, -0.025, 0.012)), g0 + Vector((s * 0.12, -0.05, -0.002)), 0.005, seg=5)
        # gương tròn crôm, cần cong
        c0 = dd + Vector((s * 0.1, 0.03, 0.05))
        pts = [c0, c0 + Vector((s * 0.05, 0.01, 0.07)), c0 + Vector((s * 0.1, 0.03, 0.12)), c0 + Vector((s * 0.15, 0.04, 0.14))]
        tube(f.bm("CromXe", ang=60), pts, [0.0065] * 4, seg=6)
        mg = pts[-1] + Vector((s * 0.03, 0.0, 0.03))
        ell(f.bm("CromXe", ang=60), mg, (0.055, 0.022, 0.055), seg=18, rings=10, rot=(0, 0, -s * 0.3))
        ell(f.bm("KinhXe", ang=60), mg + Vector((s * 0.006, 0.018, 0)), (0.049, 0.006, 0.049), seg=18, rings=8, rot=(0, 0, -s * 0.3))
    # đĩa phanh + cùm phanh bên càng
    cyl(f.bm("CromXe", ang=40), tr + Vector((0.055, 0, 0)), 0.1, 0.005, seg=28, rot=(0, math.pi / 2, 0))
    box(f.bm("NhuaDenXe", bevel=0.008), tr + Vector((0.065, 0.03, 0.08)), (0.035, 0.05, 0.07))
    be_lai(f, cot_duoi, cot_tren)
    gop(p, f)
    # ---------------- yếm cao (vỏ cong) + viền crôm + "cà vạt" giữa yếm
    yem = [(0.26, -0.39, 0.23, 0.07), (0.42, -0.44, 0.24, 0.085), (0.6, -0.48, 0.235, 0.09),
           (0.76, -0.5, 0.21, 0.08), (0.88, -0.5, 0.15, 0.06), (0.96, -0.49, 0.08, 0.035)]
    loft_z(p.bm("SonXe", ang=35), yem, nx=16, day=0.03)
    vien = [Vector((-hw, yc, z)) for z, yc, hw, bw in reversed(yem)] + [Vector((hw, yc, z)) for z, yc, hw, bw in yem]
    tube(p.bm("CromXe", ang=50), [v + Vector((0, 0.012, 0)) for v in vien], [0.008] * len(vien), seg=6)
    # mặt trong yếm (đen) + hộc nhỏ
    loft_z(p.bm("NhuaDenXe", ang=35), [(z, yc + 0.032, hw - 0.01, bw * 0.8) for z, yc, hw, bw in yem[:-1]], nx=12, day=0.012)
    # cà vạt: gờ dọc giữa yếm, có ba khe còi
    cv = [Vector((0, -0.46 - 0.006, 0.5)), Vector((0, -0.52, 0.68)), Vector((0, -0.56, 0.84))]
    tube(p.bm("SonXe", ang=35), cv, [(0.03, 0.016), (0.038, 0.02), (0.045, 0.022)], ref=(1, 0, 0), seg=12)
    for i in range(3):
        z = 0.74 + i * 0.03
        box(p.bm("NhuaDenXe"), (0, -0.565 - (z - 0.74) * 0.25, z), (0.06, 0.01, 0.008), rot=(-0.4, 0, 0))
    que(p.bm("CromXe", ang=60), Vector((0, -0.552, 0.86)), Vector((0, -0.572, 0.83)), 0.012, seg=8)
    # xi nhan trước trên yếm (hai bên)
    for s in (-1, 1):
        ell(p.bm("XiNhanXe", ang=50), Vector((s * 0.13, -0.545, 0.79)), (0.038, 0.015, 0.022), seg=12, rings=6, rot=(0, 0, s * 0.25))
    # ---------------- sàn để chân: viền nhôm + nẹp cao su, hầm giữa
    box(p.bm("SonXe", bevel=0.015), (0, -0.17, 0.24), (0.38, 0.5, 0.07))
    box(p.bm("NhuaDenXe", bevel=0.004), (0, -0.17, 0.277), (0.32, 0.46, 0.008))
    for k in range(-3, 4):
        box(p.bm("CromXe", bevel=0.002), (k * 0.042, -0.17, 0.284), (0.008, 0.44, 0.006))
    for s in (-1, 1):
        que(p.bm("CromXe", ang=50), Vector((s * 0.188, -0.41, 0.275)), Vector((s * 0.188, 0.07, 0.275)), 0.009, seg=8)
    loft_se(p.bm("SonXe", ang=40), [(-0.38, 0, 0.29, 0.03, 0.02), (-0.2, 0, 0.3, 0.05, 0.035), (0.04, 0, 0.32, 0.06, 0.05)], seg=16)
    # ---------------- thân sau vỏ thép phồng hai bên (che động cơ + bánh sau)
    # (y, đáy, đỉnh, nửa rộng): mép dưới vuốt từ sàn để chân lên đuôi, hông phồng che gần hết bánh sau
    tiet_dien = [(-0.07, 0.275, 0.6, 0.11), (0.02, 0.272, 0.67, 0.18), (0.14, 0.28, 0.71, 0.228), (0.29, 0.3, 0.73, 0.258),
                 (0.44, 0.33, 0.742, 0.275), (0.59, 0.37, 0.746, 0.278), (0.72, 0.41, 0.742, 0.262), (0.83, 0.45, 0.732, 0.222),
                 (0.91, 0.49, 0.715, 0.16), (0.96, 0.53, 0.69, 0.09), (0.985, 0.57, 0.655, 0.035)]
    than = [(y, 0, (zb + zt) / 2, hw, (zt - zb) / 2) for y, zb, zt, hw in tiet_dien]
    loft_se(p.bm("SonXe", ang=32), than, seg=36, n=2.25)
    # yên dài hai lớp + viền
    yen = [(-0.03, 0, 0.75, 0.12, 0.04), (0.1, 0, 0.785, 0.155, 0.05), (0.35, 0, 0.8, 0.168, 0.053), (0.58, 0, 0.795, 0.158, 0.05), (0.7, 0, 0.78, 0.12, 0.04)]
    loft_se(p.bm("YenXe", ang=40), yen, seg=28, n=2.8)
    loft_se(p.bm("NhuaDenXe", ang=40), [(y, cx, cz - hh * 0.9, hw * 1.01, 0.012) for y, cx, cz, hw, hh in yen], seg=24, n=3.0)
    # baga crôm sau yên
    cb = p.bm("CromXe", ang=60)
    pts = [Vector((0.14, 0.62, 0.79)), Vector((0.13, 0.78, 0.785)), Vector((0.08, 0.86, 0.78)), Vector((-0.08, 0.86, 0.78)), Vector((-0.13, 0.78, 0.785)), Vector((-0.14, 0.62, 0.79))]
    tube(cb, pts, [0.01] * len(pts), seg=8)
    for x in (-0.13, 0.13):
        que(cb, Vector((x, 0.8, 0.77)), Vector((x * 0.9, 0.78, 0.7)), 0.008, seg=6)
    # đèn hậu (viền crôm) + xi nhan sau + biển số
    cyl(p.bm("CromXe", ang=60), Vector((0, 0.945, 0.665)), 0.06, 0.02, seg=20, rot=(math.pi / 2 + 0.5, 0, 0))
    ell(p.bm("DenHauXe", ang=50), Vector((0, 0.955, 0.67)), (0.055, 0.02, 0.04), seg=18, rings=8, rot=(0.5, 0, 0))
    for s in (-1, 1):
        ell(p.bm("XiNhanXe", ang=50), Vector((s * 0.1, 0.92, 0.6)), (0.022, 0.025, 0.016), seg=10, rings=6)
    bien_so(p, 1.0, 0.47, 0)
    que(p.bm("NhuaDenXe", ang=60), Vector((0, 0.95, 0.56)), Vector((0, 0.99, 0.5)), 0.012, seg=6)
    # ---------------- gầm: cụm động cơ bên phải (-X), giảm xóc sau, ống xả, chân chống giữa
    tube(p.bm("DongCoXe", ang=40), [Vector((-0.06, 0.12, 0.3)), Vector((-0.1, 0.4, 0.27)), Vector((-0.1, YS, RB))],
         [(0.06, 0.11), (0.06, 0.1), (0.055, 0.085)], ref=(1, 0, 0), seg=14)
    a = Vector((-0.12, YS - 0.04, RB + 0.05)); bt = Vector((-0.12, 0.5, 0.48))
    d = bt - a
    pts = [a + d * (0.15 + 0.7 * i / 30) + Vector((0.016 * math.cos(i * 1.2), 0, 0)) + d.cross(Vector((1, 0, 0))).normalized() * 0.016 * math.sin(i * 1.2) for i in range(31)]
    tube(p.bm("DenHauXe", ang=60), pts, [0.004] * len(pts), seg=5, caps=False)
    que(p.bm("NhuaDenXe", ang=60), a, bt, 0.01, seg=8)
    tube(p.bm("NhuaDenXe", ang=40), [Vector((-0.02, 0.2, 0.16)), Vector((-0.14, 0.45, 0.17)), Vector((-0.19, 0.62, 0.2)), Vector((-0.19, 0.8, 0.25))],
         [0.02, 0.045, 0.055, 0.045], seg=14)
    tube(p.bm("CromXe", ang=40), [Vector((-0.24, 0.55, 0.19)), Vector((-0.245, 0.74, 0.23))], [(0.018, 0.04), (0.018, 0.036)], ref=(0, 0, 1), seg=10)
    banh_duc(p, sa, RB)
    for s in (-1, 1):
        que(p.bm("NhuaDenXe", ang=60), Vector((s * 0.1, 0.02, 0.21)), Vector((s * 0.16, 0.06, 0.005)), 0.012, seg=6)
    que(p.bm("NhuaDenXe", ang=60), Vector((-0.16, 0.06, 0.005)), Vector((0.16, 0.06, 0.005)), 0.012, seg=6)
    done(p)


xe_co()
if _WIN and _OLD_SC:
    _WIN.scene = _OLD_SC
print("\n".join(LOG))
