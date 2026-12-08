# -*- coding: utf-8 -*-
# Đưa nhân vật tạo bằng Tripo3D (GLB tĩnh, chưa có xương) vào game "60 Ngày".
#
# Cách làm:
#   1. Nhập GLB Tripo, gộp mesh, co giãn về chiều cao CAO (m), đặt chân chạm đất, mặt quay về -Y.
#   2. Dựng khung xương gốc MPFB "game_engine" (53 xương, cùng tên / hướng xoắn với mọi nhân vật trong game:
#      pelvis, spine_01..03, upperarm_l, hand_r, index_01_r ...), rồi dời từng khớp tới đúng chỗ trên thân Tripo:
#      đo mặt cắt ngang mesh để tìm vai, khuỷu, cổ tay, đầu ngón (tay buông xuôi), hông, gối, cổ chân, mũi giày.
#      Hướng xoắn của từng xương quay theo cùng phép quay với xương -> động tác (ngón tay nắm, quay đầu...) giữ đúng.
#   3. Gán da tự động (heat weighting); nếu thất bại thì gán qua một bản sao remesh kín rồi chuyển trọng số.
#   4. Tạo động tác bằng chính các hàm trong nguoi_mpfb.py (dung, dung_noi, di_bo ...), xuất GLB ra models/nguoi.
#
# Chạy trong Blender (Windows, có MPFB):
#   TRIPO = [("tripo_nam_1", "E:/gialaptrano/models/tripo/Nam_1.glb", 1.0, 1.70, "pho")]   # tên, file, gioi(1 nam/0 nữ), cao, kiểu
#   exec(open("E:/gialaptrano/tools/blender/tripo_nhan_vat.py", encoding="utf-8").read())
# Model đã auto-rig trên Tripo (khung UE5 hoặc Humanoid, có trọng số) thì dùng lam_rig, gọn và sạch hơn nhiều:
#   TRIPO_RIG = [("tripo_nam_1r", "E:/gialaptrano/models/tripo/Nam_1_rig.glb", 1.0, 1.70)]
#   Tay Tripo ngắn thì kéo dài (hệ số cánh tay, cẳng tay, bàn tay), ví dụ Vy:
#   lam_rig("tripo_nu_1", ".../Nu_1_rig.glb", 0.0, 1.60, "pho", 2048, (1.6, 1.35, 1.15))
import bpy
import numpy as np, bmesh, math, os, io, contextlib
from mathutils import Vector, Matrix, Quaternion

R = "E:/gialaptrano"
OUT_NV = R + "/models/nguoi"
_g = {"__name__": "__main__", "OUT": R + "/_tam", "CHI_TAO": ["__khong__"]}
with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
    exec(open(R + "/tools/blender/nguoi_mpfb.py", encoding="utf-8").read(), _g)
LOG_T = []


def _vw(ob):
    M = ob.matrix_world
    return [M @ v.co for v in ob.data.vertices]


def nhap_tripo(path, cao, sc, toi_da=0):
    truoc = set(sc.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    moi = [o for o in sc.objects if o not in truoc]
    ms = [o for o in moi if o.type == 'MESH']
    for o in sc.objects:
        o.select_set(o in ms)
    bpy.context.view_layer.objects.active = ms[0]
    if len(ms) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    for o in moi:
        if o != ob and o.name in bpy.data.objects:
            bpy.data.objects.remove(o, do_unlink=True)
    ob.parent = None
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    tam_giac = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    # hàn các đỉnh trùng (glTF tách đỉnh theo đường may UV): lưới liền thì gán da / giảm lưới không nứt khe giữa
    # các mảnh UV (UV giữ theo từng góc mặt nên không mất)
    bm_ = bmesh.new()
    bm_.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm_, verts=bm_.verts, dist=1e-5)
    bm_.to_mesh(ob.data)
    bm_.free()
    if toi_da and tam_giac > toi_da:
        # Tripo xuất tới 150k tam giác: gộp cạnh xuống mức game (giữ UV, đường may texture). Giảm mạnh quá
        # (150k -> 60k) là texture mặt bị rách ở khoé miệng, quai hàm: nhân vật cận cảnh nên để ~150k
        dm = ob.modifiers.new("giam", 'DECIMATE')
        dm.decimate_type = 'COLLAPSE'
        dm.ratio = toi_da / tam_giac
        dm.use_collapse_triangulate = True
        with bpy.context.temp_override(object=ob, active_object=ob):
            bpy.ops.object.modifier_apply(modifier="giam")
        LOG_T.append("giam luoi %d -> %d tam giac" % (tam_giac, sum(len(p.vertices) - 2 for p in ob.data.polygons)))
    V = _vw(ob)
    zmin = min(v.z for v in V)
    zmax = max(v.z for v in V)
    s = cao / (zmax - zmin)
    cx = (min(v.x for v in V) + max(v.x for v in V)) / 2
    # tâm trước / sau lấy theo phần thân (giữa chiều cao) để mũi giày không kéo lệch
    giua = [v for v in V if abs(v.z - (zmin + zmax) * 0.55) < (zmax - zmin) * 0.1]
    cy = (min(v.y for v in giua) + max(v.y for v in giua)) / 2
    for v in ob.data.vertices:
        p = ob.matrix_world @ v.co
        v.co = Vector(((p.x - cx) * s, (p.y - cy) * s, (p.z - zmin) * s))
    ob.matrix_world = Matrix.Identity(4)
    return ob


def _lat(V, z, d, dk=None):
    """các đỉnh trong lát cắt ngang |z - z0| < d (lọc thêm theo điều kiện dk)"""
    return [v for v in V if abs(v.z - z) < d and (dk is None or dk(v))]


def _tam_y(V, z, d=0.02, dk=None):
    L = _lat(V, z, d, dk)
    if not L:
        return 0.0
    return (min(v.y for v in L) + max(v.y for v in L)) / 2


def _cum_tay(V, z, d, s_):
    """lát cắt ở độ cao z phía bên s_ (1: +X trái, -1: -X phải): tách cụm tay khỏi thân theo khe hở lớn nhất theo X.
    Trả về các đỉnh thuộc tay (hoặc [] nếu không tách được)."""
    L = [v for v in V if abs(v.z - z) < d and v.x * s_ > 0.02]
    if len(L) < 8:
        return []
    xs = sorted(v.x * s_ for v in L)
    best, at = 0.0, None
    for a, b in zip(xs, xs[1:]):
        if b - a > best and 0.06 < a < 0.4:
            best, at = b - a, (a + b) / 2
    if at is None or best < 0.008:
        return []
    return [v for v in L if v.x * s_ > at]



def lay_mau(ob, n=150000, seed=7):
    """rải đều n điểm trên bề mặt mesh (theo diện tích tam giác)"""
    import random
    rnd = random.Random(seed)
    me = ob.data
    me.calc_loop_triangles()
    M = ob.matrix_world
    tris = [[M @ me.vertices[i].co for i in t.vertices] for t in me.loop_triangles]
    dt = [((b - a).cross(c - a)).length / 2 for a, b, c in tris]
    tong = sum(dt)
    out = []
    for (a, b, c), ar in zip(tris, dt):
        k = ar / tong * n
        m = int(k) + (1 if rnd.random() < k - int(k) else 0)
        for _ in range(m):
            u, v = rnd.random(), rnd.random()
            if u + v > 1:
                u, v = 1 - u, 1 - v
            out.append(a + (b - a) * u + (c - a) * v)
    return out


def _dai_x(P, z, s_, d=0.004, o=0.005):
    """hàng ngang ở độ cao z (một bên): các dải x liên tục [(x0, x1, [điểm])] từ trong ra ngoài"""
    if isinstance(P, dict):
        k0 = int(z / 0.004)
        L = [p for k in (k0 - 1, k0, k0 + 1) for p in P.get(k, ()) if abs(p.z - z) < d and p.x * s_ > 0.0]
    else:
        L = [p for p in P if abs(p.z - z) < d and p.x * s_ > 0.0]
    if not L:
        return []
    o_ = {}
    for p in L:
        o_.setdefault(int(p.x * s_ / o), []).append(p)
    ks = sorted(o_)
    runs = []
    cur = [ks[0]]
    for k in ks[1:]:
        if k - cur[-1] <= 1:
            cur.append(k)
        else:
            runs.append(cur)
            cur = [k]
    runs.append(cur)
    return [(r[0] * o, (r[-1] + 1) * o, [p for k in r for p in o_[k]]) for r in runs]


def xo_z(P):
    D = {}
    for p in P:
        D.setdefault(int(p.z / 0.004), []).append(p)
    return D


def tim_tay(P, s_, z_tren, z_duoi):
    """đường tâm cánh tay buông xuôi: dải ngoài cùng tách khỏi thân, đi từ trên xuống tới đầu ngón.
    Vài lát tay dính sát thân (tay áo, khuỷu) thì bỏ qua; hết hẳn dải tay (>= 4 lát liền) thì dừng."""
    tam = []
    mat = 0
    z = z_tren
    while z > z_duoi:
        rs = _dai_x(P, z, s_)
        if len(rs) >= 2 and rs[-1][0] > 0.08:
            pts = rs[-1][2]
            c = Vector((sum(p.x for p in pts) / len(pts), sum(p.y for p in pts) / len(pts), z))
            if tam and (c.xy - tam[-1].xy).length > 0.06:
                break
            tam.append(c)
            mat = 0
        elif tam:
            mat += 1
            if mat >= 4 and len(tam) >= 5:
                break
        z -= 0.01
    return tam


def nua_rong_than(P, z, s_):
    rs = _dai_x(P, z, s_)
    return rs[0][1] if rs else 0.15


def t_pose(ob):
    """tay dang ngang: bề ngang ở tầm vai lớn hơn ~35% chiều cao"""
    V = _vw(ob)
    H = max(v.z for v in V)
    L = [abs(v.x) for v in V if 0.7 * H < v.z < 0.88 * H]
    return bool(L) and max(L) > 0.3 * H


def do_khop(ob, ref_rig, ref_body):
    """tính vị trí khớp mới cho các xương dựa trên mesh Tripo. Trả về dict tên xương -> (head, tail)."""
    V = _vw(ob)
    Vr = _vw(ref_body)
    P0 = lay_mau(ob)
    P = xo_z(P0)
    Pr = xo_z(lay_mau(ref_body, 120000))
    rb = ref_rig.data.bones
    H = max(v.z for v in V)
    Hr = max(v.z for v in Vr)
    s = H / Hr
    pos = {}
    for b in rb:
        pos[b.name] = [b.head_local.copy(), b.tail_local.copy()]

    def dat(name, h=None, t=None):
        if h is not None:
            pos[name][0] = Vector(h)
        if t is not None:
            pos[name][1] = Vector(t)

    # ---- trục giữa: pelvis, spine, neck, head (giữ lệch trước/sau so với tâm thân như bản gốc)
    truc = ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head"]
    for n in truc:
        h, t = pos[n]
        hz, tz = h.z * s, t.z * s
        dh = h.y - _tam_y(Vr, h.z, 0.02, lambda v: abs(v.x) < 0.12)
        dt = t.y - _tam_y(Vr, t.z, 0.02, lambda v: abs(v.x) < 0.12)
        dat(n, (0, _tam_y(V, hz, 0.02, lambda v: abs(v.x) < 0.12) + dh, hz),
            (0, _tam_y(V, tz, 0.02, lambda v: abs(v.x) < 0.12) + dt, tz))
    dat("Root", (0, 0, 0), (0, 0.0266 * s, 0))
    for s_, sd in ((1, "l"), (-1, "r")):
        # ---- chân
        zk = rb["calf_" + sd].head_local.z * s
        zh = rb["thigh_" + sd].head_local.z * s
        goi = _lat(V, zk, 0.02, lambda v: v.x * s_ > 0.02)
        kx = sum(v.x for v in goi) / max(1, len(goi))
        ky = (min(v.y for v in goi) + max(v.y for v in goi)) / 2 if goi else 0.0
        hong_x = s_ * max(0.075, min(abs(kx) * 0.95, 0.12))
        hong = Vector((hong_x, pos["pelvis"][0].y + 0.01, zh))
        za = 0.075 * s
        co_chan = _lat(V, za + 0.02, 0.015, lambda v: v.x * s_ > 0.02)
        ax = sum(v.x for v in co_chan) / max(1, len(co_chan))
        ay = (min(v.y for v in co_chan) + max(v.y for v in co_chan)) / 2 if co_chan else 0.0
        goi_p = Vector((kx, ky - 0.01, zk))
        co_p = Vector((ax, ay + 0.02, za))
        ban = [v for v in V if v.z < 0.05 and v.x * s_ > 0.02]
        mui = min(ban, key=lambda v: v.y) if ban else Vector((ax, ay - 0.18, 0.01))
        ball = co_p.lerp(Vector((mui.x, mui.y, 0.0)), 0.68)
        ball.z = 0.012
        dat("thigh_" + sd, hong, goi_p)
        dat("calf_" + sd, goi_p, co_p)
        dat("foot_" + sd, co_p, ball)
        dat("ball_" + sd, ball, Vector((mui.x, mui.y + 0.01, 0.015)))
        zv = rb["upperarm_" + sd].head_local.z * s
        # khớp vai: ~1,05 lần nửa bề rộng thân ở eo (người 1,7 m: ~0,18 m)
        vai_x = min(0.21, max(0.15, 1.05 * (nua_rong_than(P, 0.62 * H, 1) + nua_rong_than(P, 0.62 * H, -1)) / 2))   # hai vai cân nhau
        if t_pose(ob):
            # ---- tay dang ngang (T-pose): đường tâm theo các lát cắt dọc trục X, từ vai ra đầu ngón
            xmax = max(v.x * s_ for v in V if v.z > 0.6 * H)
            tam = []
            x = vai_x + 0.03
            while x < xmax - 0.03:
                L = [v for v in V if abs(v.x * s_ - x) < 0.008 and v.z > 0.6 * H]
                if L:
                    tam.append(Vector((s_ * x, (min(v.y for v in L) + max(v.y for v in L)) / 2, (min(v.z for v in L) + max(v.z for v in L)) / 2)))
                x += 0.02
            if len(tam) < 5:
                LOG_T.append("khong tach duoc tay " + sd + " (T-pose, %d lat)" % len(tam))
                continue
            dau = max((v for v in V if v.x * s_ > xmax - 0.01), key=lambda v: v.x * s_)
            tip = Vector((s_ * xmax, tam[-1].y, tam[-1].z))
            zv = tam[0].z
        else:
            # ---- tay buông xuôi: đường tâm cánh tay từ vai xuống đầu ngón, dò trên hình bóng nhìn từ trước
            tam = tim_tay(P, s_, zv - 0.08 * s, 0.3 * H)
            if len(tam) < 5:
                LOG_T.append("khong tach duoc tay " + sd + " (%d lat)" % len(tam))
                continue
            # đầu ngón: ngay dưới lát tay cuối cùng còn tách khỏi đùi
            tip = Vector((tam[-1].x, tam[-1].y, tam[-1].z - 0.025))
        vai = Vector((s_ * vai_x, (tam[0].y + pos["spine_03"][1].y) / 2, zv))
        LOG_T.append("tay %s: %d lat, vai x=%.3f, tam dau %.3f z=%.2f, dau ngon z=%.2f" % (sd, len(tam), vai_x, tam[0].x, tam[0].z, tip.z))
        duong = [vai] + tam + [tip]
        dai = [0.0]
        for a, b in zip(duong, duong[1:]):
            dai.append(dai[-1] + (b - a).length)
        L = dai[-1]

        def diem(t):
            d = t * L
            for i in range(len(duong) - 1):
                if dai[i + 1] >= d:
                    k = (d - dai[i]) / max(1e-6, dai[i + 1] - dai[i])
                    return duong[i].lerp(duong[i + 1], k)
            return duong[-1]
        Lu = (rb["lowerarm_" + sd].head_local - rb["upperarm_" + sd].head_local).length
        Lf = (rb["hand_" + sd].head_local - rb["lowerarm_" + sd].head_local).length
        Lh = (rb["middle_03_" + sd].tail_local - rb["hand_" + sd].head_local).length
        tong = Lu + Lf + Lh
        khuyu = diem(Lu / tong)
        khuyu.y += 0.015          # khuỷu hơi lùi sau (gập về trước khi co tay)
        co_tay = diem((Lu + Lf) / tong)
        dat("clavicle_" + sd, None, vai)
        dat("upperarm_" + sd, vai, khuyu)
        dat("lowerarm_" + sd, khuyu, co_tay)
        # bàn tay + ngón: quay cả cụm bàn tay gốc theo hướng cổ tay -> đầu ngón, co giãn theo độ dài
        h0 = rb["hand_" + sd].head_local
        d0 = (rb["middle_03_" + sd].tail_local - h0)
        d1 = tip - co_tay
        Rq = d0.normalized().rotation_difference(d1.normalized())
        k = d1.length / d0.length
        for b in rb:
            if b.name == "hand_" + sd or (b.parent and b.parent.name == "hand_" + sd) or (b.parent and b.parent.parent and b.parent.parent.name == "hand_" + sd) \
                    or (b.parent and b.parent.parent and b.parent.parent.parent and b.parent.parent.parent.name == "hand_" + sd):
                hh = co_tay + Rq @ ((b.head_local - h0) * k)
                tt = co_tay + Rq @ ((b.tail_local - h0) * k)
                dat(b.name, hh, tt)
    return pos


def dung_khung(ref_rig, pos, ten, sc):
    """chép khung xương gốc rồi dời khớp; hướng xoắn (roll) quay theo phép quay của từng xương"""
    data = ref_rig.data.copy()
    data.name = ten + "_rig"
    rig = bpy.data.objects.new(ten + "_rig", data)
    sc.collection.objects.link(rig)
    rig.matrix_world = Matrix.Identity(4)
    goc = {b.name: (b.head_local.copy(), b.tail_local.copy(), b.z_axis.copy()) for b in ref_rig.data.bones}
    for o in sc.objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = data.edit_bones
    for b in eb:
        b.use_connect = False
    for b in eb:
        h0, t0, z0 = goc[b.name]
        h1, t1 = pos[b.name]
        if (t1 - h1).length < 1e-4:
            t1 = h1 + (t0 - h0)
        q = (t0 - h0).normalized().rotation_difference((t1 - h1).normalized())
        b.head = h1
        b.tail = t1
        b.align_roll(q @ z0)
    bpy.ops.object.mode_set(mode='OBJECT')
    return rig


def _dinh_mau_da(ob):
    """chỉ số đỉnh có màu texture giống da người (hồng/nâu sáng, đủ bão hoà)"""
    me = ob.data
    im = None
    for m in me.materials:
        for nd in m.node_tree.nodes:
            if nd.type == 'TEX_IMAGE' and nd.image and "basecolor" in nd.image.name.lower():
                im = nd.image
    if im is None or not me.uv_layers:
        return set()
    w, h = im.size
    px = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    uv = me.uv_layers.active.data
    kq = set()
    for li, lp in enumerate(me.loops):
        u, v = uv[li].uv
        r, g, b, _ = px[min(h - 1, max(0, int((v % 1.0) * h))), min(w - 1, max(0, int((u % 1.0) * w)))]
        if r > 0.25 and r > g * 1.12 and g > b * 1.02 and r - b > 0.12:
            kq.add(lp.vertex_index)
    return kq


def gan_da(ob, rig, ref, sc):
    """Trọng số da: đặt người MPFB gốc (đã có trọng số chuẩn cho đúng bộ xương) vào tư thế của nhân vật Tripo,
    rồi chép trọng số từ bề mặt gần nhất sang mesh Tripo. Không dùng heat weighting (mesh Tripo nhiều mảnh rời,
    hở -> heat weighting treo / hỏng)."""
    dg = bpy.context.evaluated_depsgraph_get()
    # tư thế: mỗi xương gốc nhận đúng ma trận nghỉ của xương mới (thứ tự cha trước con)
    ref.data.pose_position = 'POSE'
    def sau(b):
        yield b
        for c in b.children:
            yield from sau(c)
    goc = [b for b in ref.data.bones if b.parent is None]
    for r0 in goc:
        for b in sau(r0):
            pb = ref.pose.bones[b.name]
            pb.matrix = rig.data.bones[b.name].matrix_local.copy()
            bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    # gộp thân + quần áo MPFB đã tạo dáng thành một mesh nguồn (giữ nhóm đỉnh)
    nguon = []
    for o in [c for c in sc.objects if c.parent == ref and c.type == 'MESH']:
        if not any(t in o.name for t in ("eyebrow", "eyelash", "teeth", "tongue", "short0", "long0", "bob0", "ponytail")):
            nguon.append(o)
    bm = bmesh.new()
    ten_nhom = [b.name for b in rig.data.bones]
    lop = bm.verts.layers.deform.verify()
    for o in nguon:
        oe = o.evaluated_get(dg)
        me = oe.to_mesh()
        M = o.matrix_world
        idx = {vg.index: vg.name for vg in o.vertex_groups}
        base = len(bm.verts)
        vmap = []
        for v in me.vertices:
            nv = bm.verts.new(M @ v.co)
            dv = nv[lop]
            for gw in o.data.vertices[v.index].groups:
                nm = idx.get(gw.group)
                if nm in ten_nhom and gw.weight > 0.0:
                    dv[ten_nhom.index(nm)] = gw.weight
            vmap.append(nv)
        for f in me.polygons:
            try:
                bm.faces.new([vmap[i] for i in f.vertices])
            except ValueError:
                pass
        oe.to_mesh_clear()
    me_n = bpy.data.meshes.new("nguon_trong_so")
    bm.to_mesh(me_n)
    bm.free()
    src = bpy.data.objects.new("nguon_trong_so", me_n)
    sc.collection.objects.link(src)
    for n in ten_nhom:
        src.vertex_groups.new(name=n)
        if n not in ob.vertex_groups:
            ob.vertex_groups.new(name=n)
    # chép trọng số: đỉnh Tripo lấy nội suy trên mặt gần nhất của thân MPFB đã tạo dáng
    dt = ob.modifiers.new("dt", 'DATA_TRANSFER')
    dt.object = src
    dt.use_vert_data = True
    dt.data_types_verts = {'VGROUP_WEIGHTS'}
    dt.vert_mapping = 'POLYINTERP_NEAREST'
    dt.layers_vgroup_select_src = 'ALL'
    dt.layers_vgroup_select_dst = 'NAME'
    with bpy.context.temp_override(object=ob, active_object=ob):
        bpy.ops.object.modifier_apply(modifier="dt")
    bpy.data.objects.remove(src, do_unlink=True)
    bpy.data.meshes.remove(me_n)
    # bàn tay Tripo là một khối (ngón dính nhau, nắm sẵn): gộp trọng số ngón về xương bàn tay,
    # nếu không ngón co theo hoạt ảnh MPFB sẽ kéo méo khối tay thành tấm dẹt
    ngon = ("thumb_", "index_", "middle_", "ring_", "pinky_")
    vg = ob.vertex_groups
    for ben in ("l", "r"):
        tay = vg.get("hand_" + ben)
        ds = [g for g in vg if g.name.startswith(ngon) and g.name.endswith("_" + ben)]
        if tay is None or not ds:
            continue
        chi = {g.index for g in ds}
        for v in ob.data.vertices:
            w = sum(g.weight for g in v.groups if g.group in chi)
            if w > 0.0:
                cu = next((g.weight for g in v.groups if g.group == tay.index), 0.0)
                tay.add([v.index], cu + w, 'REPLACE')
        for g in ds:
            vg.remove(g)
    # tay buông sát đùi: mặt gần nhất có khi là đùi/hông MPFB -> nắm tay bị chân kéo dãn thành tấm khi bước.
    # phân vùng đỉnh theo khoảng cách (chuẩn hoá theo bán kính chi) tới đoạn xương tay / chân / thân
    B = rig.data.bones
    def _p(n, tail=False):
        return Vector((B[n].tail_local if tail else B[n].head_local))
    def _dseg(p, a, b):
        ab = b - a
        t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
        return (p - (a + ab * t)).length
    vung = []   # (tên vùng, [(a, b, bán kính)])
    for ben in ("l", "r"):
        vai, khuyu, co = _p("upperarm_" + ben), _p("lowerarm_" + ben), _p("hand_" + ben)
        ngon = co + (co - khuyu).normalized() * 0.17
        vung.append(("tay_" + ben, [(vai, khuyu, 0.065), (khuyu, co, 0.05), (co, ngon, 0.055)]))
        vung.append(("chan_" + ben, [(_p("thigh_" + ben), _p("calf_" + ben), 0.095), (_p("calf_" + ben), _p("foot_" + ben), 0.07)]))
    vung.append(("than", [(_p("pelvis"), _p("neck_01"), 0.16)]))
    def _loai(nm):
        for ben in ("l", "r"):
            if nm.endswith("_" + ben) and nm.startswith(("hand_", "lowerarm_", "upperarm_")):
                return "tay_" + ben
            if nm.endswith("_" + ben) and nm.startswith(("thigh_", "calf_", "foot_", "ball_")):
                return "chan_" + ben
        return "than"
    loai_g = {g.index: _loai(g.name) for g in vg}
    mw = rig.matrix_world.inverted() @ ob.matrix_world
    # màu da theo texture: dưới cổ, da chỉ có ở tay -> đỉnh màu da chắc chắn thuộc tay
    da = set() if t_pose(ob) else _dinh_mau_da(ob)
    z_co = _p("neck_01").z
    # model đứng tay buông sát sườn (tư thế chữ I): mặt trong ống tay áo dính liền sườn áo tới tận nách -> dưới
    # ngang nách (khớp vai - 8 cm) cắt hẳn tay khỏi thân, không thì đưa tay ra là sườn áo bị kéo thành tấm
    z_nach = (min(_p("upperarm_l").z, _p("upperarm_r").z) - 0.08) if not t_pose(ob) else z_co - 0.35
    sua = 0
    vung_dinh = {}
    for v in ob.data.vertices:
        p = mw @ v.co
        if v.index in da and p.z < z_co - 0.12 and abs(p.x) > 0.12:
            tot = "tay_l" if p.x > 0 else "tay_r"
        else:
            tot = min(((min(_dseg(p, a, b) / r for a, b, r in segs), ten) for ten, segs in vung))[1]
        vung_dinh[v.index] = (tot, p.z)
        if not tot.startswith("tay"):
            # đỉnh chân/thân: bỏ trọng số tay (nắm tay không được kéo vải quần)
            for g in v.groups:
                if loai_g.get(g.group, "").startswith("tay") and g.weight > 0.0 and not (
                        tot == "than" and vg[g.group].name.startswith("upperarm_") and p.z > z_nach):
                    g.weight = 0.0
                    sua += 1
            if not any(g.weight > 0.0 for g in v.groups):
                vg[("thigh_" + tot[-1]) if tot.startswith("chan") else "spine_01"].add([v.index], 1.0, 'REPLACE')
            continue
        ben = tot[-1]
        bo = [g for g in v.groups if g.weight > 0.0 and loai_g.get(g.group) != tot and not (
              loai_g.get(g.group) == "than" and vg[g.group].name.startswith(("clavicle_" + ben, "spine_03")))]
        for g in bo:
            g.weight = 0.0
            sua += 1
        if not any(g.weight > 0.0 for g in v.groups):
            vai, khuyu, co = _p("upperarm_" + ben), _p("lowerarm_" + ben), _p("hand_" + ben)
            ds = [(_dseg(p, vai, khuyu), "upperarm_"), (_dseg(p, khuyu, co), "lowerarm_"), (_dseg(p, co, co + (co - khuyu).normalized() * 0.17), "hand_")]
            vg[min(ds)[1] + ben].add([v.index], 1.0, 'REPLACE')
    LOG_T.append("phan vung tay/chan: %d dinh mau da, bo %d trong so lan" % (len(da), sua))
    # Tripo nặn tay dính liền đùi / vạt áo: tam giác nối tay với chân (hoặc thân dưới ngực) sẽ bị kéo
    # thành tấm khi vung tay -> xoá; lúc đứng yên chỗ đó bị nắm tay che nên không lộ lỗ
    # model đứng tay buông sát sườn (tư thế chữ I): mặt trong ống tay áo dính liền sườn áo tới tận nách -> cắt
    # tới ngang nách (dưới khớp vai 8 cm), không thì giơ / đưa tay ra trước là kéo thành tấm vải như cánh dơi
    xoa = []
    for f in ob.data.polygons:
        ls = [vung_dinh[i] for i in f.vertices]
        co_tay = {t for t, z in ls if t.startswith("tay")}
        khac = {t for t, z in ls if t.startswith("chan") or (t == "than" and z < z_nach)}
        if co_tay and khac:
            xoa.append(f.index)
    if xoa:
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        bm.faces.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[bm.faces[i] for i in xoa], context='FACES_ONLY')
        bm.to_mesh(ob.data)
        bm.free()
    LOG_T.append("xoa %d mat noi tay voi than/dui" % len(xoa))
    # đầu / cổ: trọng số nhiệt chia theo độ cao nên cằm, môi dưới (thấp hơn khớp đầu) bị gán cho cổ -> ngẩng
    # hay cúi đầu là hàm dưới bị kéo dài như thè lưỡi. Mặt (phía trước cột cổ, từ cằm trở lên) theo hẳn đầu;
    # cột cổ chuyển dần từ neck_01 sang head theo độ cao
    zn, zh = _p("neck_01").z, _p("head").z
    yc = (_p("neck_01").y + _p("head").y) * 0.5
    i_dau, i_co = vg["head"].index, vg["neck_01"].index
    so_mat = 0
    for v in ob.data.vertices:
        p = mw @ v.co
        if p.z < zn - 0.07 or abs(p.x) > 0.11 or vung_dinh[v.index][0] != "than":
            continue
        t = max(0.0, min(1.0, (p.z - zn + 0.02) / max(zh + 0.05 - zn, 0.02)))
        # mặt: trên đường quai hàm (từ cằm phía trước, thấp hơn khớp đầu ~10 cm, chếch lên tới góc hàm dưới tai)
        # theo hẳn đầu; da cổ dưới hàm chuyển dần. Mọi ranh giới đều mềm cả theo chiều cao lẫn trước / sau —
        # cắt cứng ở đâu thì cúi / ngoảnh đầu là rách ở đó
        # (mặt dưới cằm cũng theo đầu: ngẩng lên mà mặt dưới cằm nửa theo cổ là bị kéo lòi ra như thè lưỡi)
        z_ham = zh - 0.13 + max(0.0, p.y - (yc - 0.10)) * 0.6
        t_mat = max(0.0, min(1.0, (p.z - z_ham) / 0.06 + 0.5))
        f_y = max(0.0, min(1.0, (yc + 0.02 - p.y) / 0.05))
        t = max(t, t_mat * f_y)
        so_mat += t > 0.99
        t = t * t * (3 - 2 * t)
        # chân cổ: hoà dần từ trọng số nhiệt (ngực, xương đòn) sang trọng số cổ - đầu trong 8 cm, không cắt ngang
        k = max(0.0, min(1.0, (p.z - (zn - 0.07)) / 0.08))
        k = k * k * (3 - 2 * k)
        cu = {g.group: g.weight for g in v.groups if g.weight > 0.0}
        tong = sum(cu.values()) or 1.0
        moi = {i_dau: t, i_co: 1.0 - t}
        for gi in set(cu) | set(moi):
            w = (1.0 - k) * cu.get(gi, 0.0) / tong + k * moi.get(gi, 0.0)
            vg[gi].add([v.index], w, 'REPLACE')
    LOG_T.append("mat / cam theo dau: %d dinh" % so_mat)
    # chuẩn hoá, tối đa 4 xương / đỉnh (glTF)
    for v in ob.data.vertices:
        gs = sorted([g for g in v.groups if g.weight > 0.0], key=lambda g: -g.weight)
        for g in gs[4:]:
            g.weight = 0.0
        tong = sum(g.weight for g in gs[:4])
        if tong > 0:
            for g in gs[:4]:
                g.weight /= tong
    ob.parent = rig
    ob.matrix_parent_inverse = Matrix.Identity(4)
    m = ob.modifiers.new("Armature", 'ARMATURE')
    m.object = rig
    thieu = sum(1 for v in ob.data.vertices if not any(g.weight > 0.01 for g in v.groups))
    ref.data.pose_position = 'REST'
    LOG_T.append("%s: %d dinh, %d dinh chua co trong so" % (ob.name, len(ob.data.vertices), thieu))



NHAM_MIN = 0.62   # độ nhám thấp nhất của da / vải nhân vật Tripo (dưới mức này trông như nhựa bóng)


def _xuat_game(ten, ob, rig, sc, tex=1024):
    """đổi texture sang PNG 1024 tên gọn rồi xuất GLB vào models/nguoi (chỉ khung xương + mesh con)"""
    # tên ảnh gọn, không đuôi ".jpg.003" (Godot bỏ sót ảnh màu khi tách texture nhúng có tên kiểu đó)
    for m in ob.data.materials:
        m.name = ten
        for nd in m.node_tree.nodes:
            if nd.type == 'TEX_IMAGE' and nd.image:
                nm = nd.image.name.lower()
                loai = "mau" if "basecolor" in nm or "albedo" in nm or "diffuse" in nm else ("phap" if "normal" in nm else "rm")
                # chép sang ảnh mới (không gắn file) 1024² để glTF ghi PNG: JPEG gốc của Tripo
                # làm bộ giải JPEG của Godot 4.7 báo lỗi, mất ảnh màu (nhân vật trắng toát)
                cu_im = nd.image
                cap = tex if loai == "mau" else min(tex, 1024)   # ảnh màu nét hơn, ảnh pháp tuyến / nhám 1024 là đủ
                if max(cu_im.size) > cap:
                    cu_im.scale(cap, cap)
                w, h = cu_im.size
                px = np.empty(w * h * 4, dtype=np.float32)
                cu_im.pixels.foreach_get(px)
                # Tripo nướng ảnh nhám / kim loại khá "bóng": da, vải lên game trông như nhựa. Người thật không
                # có chỗ nào là kim loại -> kim loại = 0; độ nhám nâng sàn lên NHAM_MIN (giữ chênh lệch giữa các vùng)
                # ảnh nối vào đâu: thẳng ô Roughness / Metallic, hay qua nút tách kênh (ảnh gộp kiểu glTF:
                # G = độ nhám, B = kim loại — nhập lại từ .glb thì luôn là kiểu gộp này)
                noi = {l.to_socket.name for l in nd.outputs[0].links}
                gop = any(l.to_node.type in ('SEPARATE_COLOR', 'SEPRGB', 'SEPARATE_RGB') for l in nd.outputs[0].links)
                q = px.reshape(-1, 4)
                if loai == "rm" and gop:
                    q[:, 1] = NHAM_MIN + (1.0 - NHAM_MIN) * q[:, 1]
                    q[:, 2] = 0.0
                elif loai == "rm" and "Metallic" in noi:
                    q[:, :3] = 0.0
                elif loai == "rm" and "Roughness" in noi:
                    q[:, :3] = NHAM_MIN + (1.0 - NHAM_MIN) * q[:, :3]
                moi = bpy.data.images.new("%s_%s" % (ten, loai), w, h, alpha=False)
                moi.colorspace_settings.name = cu_im.colorspace_settings.name
                moi.pixels.foreach_set(px)
                moi.file_format = 'PNG'
                moi.pack()
                nd.image = moi
    # bỏ chọn mọi thứ khác trong view layer (khối Cube mặc định từng lọt vào glb)
    for s2 in bpy.data.scenes:
        if s2 == sc:
            continue
        for vl in s2.view_layers:
            for o in vl.objects:
                o.select_set(False, view_layer=vl)
    _g["OUT"] = OUT_NV
    cu = bpy.context.window.scene
    bpy.context.window.scene = sc   # xuất từ đúng scene, không kéo theo vật thể của scene đang mở
    try:
        _g["xuat"](ten, rig, tex)
    finally:
        bpy.context.window.scene = cu


def _tay_ngoai_than(rig, ob):
    """góc dạng tay tối thiểu (tan) để bàn tay buông xuống vẫn nằm ngoài hông / váy áo Tripo"""
    B = rig.data.bones
    V = _vw(ob)
    H = max(v.z for v in V)
    kq = {}
    for ben, dau in (("l", 1.0), ("r", -1.0)):
        vai = B["upperarm_" + ben].head_local
        L = (B["lowerarm_" + ben].head_local - vai).length + (B["hand_" + ben].head_local - B["lowerarm_" + ben].head_local).length
        hong = max([v.x * dau for v in V if 0.42 * H < v.z < 0.56 * H and abs(v.x) < 0.3 * H] or [0.15])
        L = max(L, 0.27 * H)   # vai -> cổ tay ~0,27 chiều cao (khung Tripo có khi đặt đầu xương lệch khớp)
        sin_g = max(0.0, min(0.3, (hong + 0.02 - vai.x * dau) / L))
        t = math.tan(math.asin(sin_g))
        for n in ("upperarm_", "lowerarm_", "hand_"):
            kq[n + ben] = (dau, t, 0.35)   # động tác MPFB vốn dạng tay theo thân MPFB: khép bớt rồi mới chặn ở góc tối thiểu
    return kq


def _xoan(rig, bone, ang):
    """xoắn xương quanh chính trục của nó (đầu -> đuôi), giữ nguyên hướng xương"""
    bpy.context.view_layer.update()
    pb = rig.pose.bones[bone]
    M = pb.matrix.copy()
    R = (Matrix.Rotation(ang, 3, M.to_3x3().col[1].normalized()) @ M.to_3x3()).to_4x4()
    R.translation = M.translation
    pb.matrix = R


def _goc_xoan_tay(rig, ben, d):
    """góc cần xoắn quanh trục bàn tay để ngón cái chỉ về trước (-Y) khi tay buông, lên trên khi tay đưa ra trước:
    lòng bàn tay quay vào hông thay vì ngửa ra trước như tư thế chữ T của Tripo"""
    bpy.context.view_layer.update()
    P = rig.pose.bones
    if "thumb_02_" + ben not in P:
        return 0.0
    a = (P["hand_" + ben].tail - P["hand_" + ben].head).normalized()
    v = P["thumb_02_" + ben].head - P["hand_" + ben].head
    buong = max(0.0, min(1.0, -Vector(d).normalized().z))
    t = Vector((0.0, -buong, 1.0 - buong))
    v = v - a * v.dot(a)
    t = t - a * t.dot(a)
    if v.length < 1e-5 or t.length < 1e-3:
        return 0.0
    return math.atan2(a.dot(v.cross(t)), v.dot(t))


def _tay_dat_ho(rig):
    """hai tay đặt hờ trên mặt bàn trước người: khuỷu mở ra tự nhiên, cẳng tay duỗi về phía trước (không
    khép khuỷu vào sườn — trông như co quắp), hai bàn tay cách nhau gần bằng vai"""
    aim = _g["aim"]
    for s_, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s_ * 0.36, -0.32, -0.88))
        aim(rig, "lowerarm_" + side, (-s_ * 0.12, -0.98, -0.1))
        aim(rig, "hand_" + side, (-s_ * 0.04, -0.97, -0.2))


def _ik_tay(r, ben, T, cuc, ha_tay=0.35):
    """IK hai đốt cho tay: đặt điểm kẹp (giữa ngón cái và ngón trỏ) vào đúng điểm T (toạ độ khung xương,
    mét). cuc: hướng khuỷu tay chĩa về (ra ngoài, xuống dưới). Lặp vài lần để bù lệch do bàn tay."""
    g = _g
    aim = g["aim"]
    P = r.pose.bones
    T = Vector(T)
    bu = Vector((0, 0, 0))
    for _ in range(5):
        g["_upd"]()
        S = P["upperarm_" + ben].head.copy()
        L1 = (P["lowerarm_" + ben].head - S).length
        kep = sum(_diem_kep(P, ben), Vector()) * 0.5
        L2 = (kep - P["lowerarm_" + ben].head).length
        Tm = T + bu
        v = Tm - S
        d = max(abs(L1 - L2) + 1e-3, min(v.length, (L1 + L2) * 0.995))
        u = v.normalized()
        a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        h = math.sqrt(max(L1 * L1 - a * a, 0.0))
        n = Vector(cuc) - u * Vector(cuc).dot(u)
        n = n.normalized() if n.length > 1e-4 else Vector((0, 0, -1))
        E = S + u * a + n * h
        G = S + u * d
        aim(r, "upperarm_" + ben, E - S)
        aim(r, "lowerarm_" + ben, G - E)
        aim(r, "hand_" + ben, (G - E).normalized() + Vector((0, 0, -ha_tay)))
        g["_upd"]()
        kep = sum(_diem_kep(P, ben), Vector()) * 0.5
        bu += (T - kep)
    return (T - kep).length


# điểm nhón của tay phải giám đốc (giữa ngón cái và ngón trỏ) theo các pha, toạ độ khung xương: +x bên trái
# ông, -y trước mặt ông, z cao từ sàn. Tờ quyết định nằm trên bàn theo chiều ông đọc; ông nhón góc dưới-phải
# (gần tay phải) — khớp BOSS_PAPER_START + GIAY_GOC_CAM trong main.gd (bx = dx, by = -dz so với ghế ông).
# Kèm pháp tuyến mặt giấy ở mỗi pha: bàn tay xoắn cho ngón cái nằm trên mặt giấy, ngón trỏ đỡ dưới.
DG_GIAY = (-0.07, -0.40, 0.776)        # ngón chạm góc giấy trên mặt bàn
DG_TREN = (-0.07, -0.40, 0.85)         # tay lơ lửng trên góc giấy trước khi hạ xuống
DG_NHAC = (-0.07, -0.46, 0.86)         # nhấc góc giấy lên
DG_DUA = (-0.06, -0.58, 0.92)          # chìa tờ giấy về phía khách theo hướng cánh tay
PT_BAN = (0.0, 0.0, 1.0)               # giấy nằm phẳng
PT_CHIA = (-0.041, 0.194, 0.980)       # giấy gần như nằm ngang (chếch lên ~11 độ, GIAY_CHECH main.gd), đầu trang về phía khách
DG_CUC = (-0.75, 0.15, -0.65)          # khuỷu tay phải chĩa ra ngoài, xuống dưới
LOG_DG = []


def _diem_kep(P, ben):
    """chỗ kẹp giấy: giữa đầu ngón cái và đốt cuối ngón trỏ (đầu ngón ước bằng đốt cuối kéo dài 0,9 lần —
    main.gd tính y hệt). Trả về (đầu ngón cái, đốt cuối ngón trỏ)."""
    c3, c2 = P["thumb_03_" + ben].head, P["thumb_02_" + ben].head
    return c3 + (c3 - c2) * 0.9, P["index_03_" + ben].head.copy()


def _chon_kep(r, ben):
    """dò độ co ngón (curl) và ngón cái (cai) để đầu ngón cái chạm đốt cuối ngón trỏ (khép kẹp tờ giấy)"""
    g = _g
    P = r.pose.bones
    tot = (1e9, 0.3, 0.5)
    for curl in (0.15, 0.25, 0.35, 0.45, 0.55, 0.7):
        for cai in (0.3, 0.5, 0.7, 0.9, 1.1, 1.3, 1.5):
            g["ngon_tay"](r, curl, cai)
            g["_upd"]()
            a, b = _diem_kep(P, ben)
            d = (a - b).length
            if d < tot[0]:
                tot = (d, curl, cai)
    LOG_DG.append(("kep", round(tot[0], 3), tot[1], tot[2]))
    return tot[1], tot[2]


def _kep_giay(r, ben, phap):
    """xoắn cẳng tay + bàn tay quanh trục của chúng để trục ngón cái -> ngón trỏ trùng chiều -pháp tuyến mặt giấy:
    ngón cái đè lên mặt trên tờ giấy, ngón trỏ đỡ bên dưới (như cầm giấy đưa người khác)"""
    g = _g
    P = r.pose.bones
    muon = -Vector(phap).normalized()

    def goc():
        g["_upd"]()
        a = (P["hand_" + ben].tail - P["hand_" + ben].head).normalized()
        dc, dt = _diem_kep(P, ben)
        v = dt - dc
        v = v - a * v.dot(a)
        t = muon - a * muon.dot(a)
        if v.length < 1e-5 or t.length < 1e-4:
            return 0.0
        return math.atan2(a.dot(v.cross(t)), v.dot(t))
    _xoan(r, "lowerarm_" + ben, goc() * 0.6)
    _xoan(r, "hand_" + ben, goc())
    # ngón cái đối diện ngón trỏ: co ngón chỉ gập ngón cái vào lòng bàn tay, không đưa ngang tới ngón trỏ ->
    # hướng hai đốt ngón cái vào đốt cuối ngón trỏ (lùi lại bằng bề dày ngón + tờ giấy) cho đầu ngón chạm
    for _ in range(3):
        g["_upd"]()
        dt = P["index_03_" + ben].head
        c2, c3 = P["thumb_02_" + ben].head, P["thumb_03_" + ben].head
        dau = c3 + (c3 - c2) * 0.9
        L = (dau - c2).length
        huong = (dt - c2)
        if huong.length < 1e-4:
            break
        dich = c2 + huong.normalized() * min(L, max(0.0, huong.length - 0.012))
        g["aim"](r, "thumb_02_" + ben, dich - c2)
        g["_upd"]()
        g["aim"](r, "thumb_03_" + ben, dich - P["thumb_03_" + ben].head)


def _anim_dua_giay(rig):
    """giám đốc với tay xuống bàn cầm tờ giấy (IK: điểm kẹp trúng mép giấy), nhấc lên, chìa tay đưa cho mình
    (dua_giay, 3 giây, một lần); rồi giữ tay chìa ra chờ mình cầm (giu_giay, lặp)"""
    g = _g
    act = g["new_action"](rig, "dua_giay")
    # khung, điểm kẹp (None = tay đặt hờ), đầu, độ ngả người, co ngón, ngón cái
    seq = [(0, None, None, (0, -0.05, 1), 0.06, 0.3, 0.2),
           (12, DG_TREN, PT_BAN, (0, -0.32, 0.95), 0.16, 0.12, 0.1),
           (20, DG_GIAY, PT_BAN, (0, -0.4, 0.92), 0.2, 0.1, 0.05),
           (25, DG_GIAY, PT_BAN, (0, -0.38, 0.92), 0.2, 0.3, 0.5),       # ngón cái - ngón trỏ khép vào góc giấy
           (30, DG_GIAY, PT_BAN, (0, -0.36, 0.92), 0.2, 0.3, 0.5),
           (42, DG_NHAC, ((PT_BAN[0] + PT_CHIA[0]) / 2, (PT_BAN[1] + PT_CHIA[1]) / 2, (PT_BAN[2] + PT_CHIA[2]) / 2), (0, -0.2, 0.98), 0.2, 0.3, 0.5),
           (54, DG_DUA, PT_CHIA, (0.05, -0.02, 1), 0.22, 0.3, 0.5),        # main.gd nghiêng giấy khung 30 -> 54
           (72, DG_DUA, PT_CHIA, (0.05, 0.0, 1), 0.22, 0.3, 0.5)]
    del LOG_DG[:]
    g["reset"](rig)
    g["tu_the_ngoi"](rig, g["SEAT_GD"], _tay_dat_ho, (0, -0.05, 1), 0.2)
    K_CURL, K_CAI = _chon_kep(rig, "r")       # ngón khép kẹp giấy (khung 25 trở đi)
    for f, T, phap, head, lean, curl, cai in seq:
        if f >= 25:
            curl, cai = K_CURL, K_CAI
        def arms(r, T=T):
            _tay_dat_ho(r)
        g["reset"](rig)
        g["tu_the_ngoi"](rig, g["SEAT_GD"], arms, head, lean)
        g["ngon_tay"](rig, curl, cai)
        if T is not None:
            _ik_tay(rig, "r", T, DG_CUC)
            _kep_giay(rig, "r", phap)
            LOG_DG.append((f, round(_ik_tay(rig, "r", T, DG_CUC), 3)))   # chỉnh lại vị trí sau khi xoắn
            _kep_giay(rig, "r", phap)
        g["key_all"](rig, f)
    g["push_nla"](rig, act, "dua_giay")
    act = g["new_action"](rig, "giu_giay")
    for f in (0, 48, 96):
        th = 0.012 * math.sin(2 * math.pi * f / 96)
        g["reset"](rig)
        g["tu_the_ngoi"](rig, g["SEAT_GD"], _tay_dat_ho, (0.05 + 0.02 * math.sin(f / 15.0), 0.0, 1), 0.2 + th)
        g["ngon_tay"](rig, K_CURL, K_CAI)
        _ik_tay(rig, "r", (DG_DUA[0], DG_DUA[1], DG_DUA[2] + 0.01 * math.sin(2 * math.pi * f / 96)), DG_CUC)
        _kep_giay(rig, "r", PT_CHIA)
        _ik_tay(rig, "r", (DG_DUA[0], DG_DUA[1], DG_DUA[2] + 0.01 * math.sin(2 * math.pi * f / 96)), DG_CUC)
        _kep_giay(rig, "r", PT_CHIA)
        g["key_all"](rig, f)
    g["push_nla"](rig, act, "giu_giay")


def _ngon_tripo(rig):
    """Hàm co ngón tay riêng cho khung Tripo (thay ngon_tay của MPFB, vốn xoay quanh trục X cục bộ — trục X
    của đốt ngón Tripo nằm lệch nên ngón bị bẻ ngang). Trục gập của từng đốt tính từ hình bàn tay lúc nghỉ:
    pháp tuyến lòng bàn tay = (ngón trỏ -> ngón út) x (hướng ngón giữa), lật dấu cho ngón cái nằm phía lòng tay;
    đốt ngón gập quanh (hướng đốt x lòng bàn tay) để đầu ngón cuộn vào lòng. Mỗi ngón co một chút khác nhau
    (út, áp út co hơn trỏ; đốt giữa gập nhiều nhất) như tay người thật. Trả về None nếu khung không có ngón."""
    B = rig.data.bones
    truc = {}
    for s in "lr":
        ten = ["index_01_", "pinky_01_", "middle_01_", "middle_02_", "thumb_02_", "hand_"]
        if any(t + s not in B for t in ten):
            return None
        fd = (B["middle_02_" + s].head_local - B["middle_01_" + s].head_local).normalized()
        ac = (B["pinky_01_" + s].head_local - B["index_01_" + s].head_local).normalized()
        long = ac.cross(fd).normalized()
        if (B["thumb_02_" + s].head_local - B["hand_" + s].head_local).dot(long) < 0:
            long = -long
        for b in B:
            n = b.name
            if not n.endswith("_" + s) or not any(n.startswith(f) for f in ("index_", "middle_", "ring_", "pinky_", "thumb_")):
                continue
            d = (b.tail_local - b.head_local).normalized()
            a = d.cross(long)
            if a.length < 1e-4:
                continue
            truc[n] = (b.matrix_local.to_3x3().inverted() @ a.normalized()).normalized()
    if not truc:
        return None
    # hệ số co theo ngón (trỏ ít, út nhiều) và theo đốt (đốt 2 gập nhiều nhất)
    K_NGON = {"index": 0.85, "middle": 1.0, "ring": 1.1, "pinky": 1.25}
    K_DOT = {"01": 0.75, "02": 1.15, "03": 0.8}

    def ngon(r, curl=0.35, cai=0.2):
        for n, a in truc.items():
            pb = r.pose.bones.get(n)
            if pb is None:
                continue
            loai, dot = n.split("_")[0], n.split("_")[1]
            if loai == "thumb":
                goc = cai * (0.6 if dot == "01" else 1.0)
            else:
                goc = curl * K_NGON.get(loai, 1.0) * K_DOT.get(dot, 1.0)
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = Quaternion(a, goc)
        if "_upd" in _g:
            _g["_upd"]()
    ngon.truc = truc
    return ngon


# ------------------------------------------------------------------ chuyển động phụ cho đỡ "rô bốt"
# Động tác của nguoi_mpfb chỉ dựng tay / đầu / độ ngả lưng; thân, vai, đầu gần như đứng yên nên trông cứng.
# Lớp này chồng thêm lên mỗi khung khoá: thân xoay & nghiêng nhẹ, vai nhô theo nhịp thở, đầu ngoảnh / gật.
# Mọi dao động là sin của bội số nguyên 2*pi*f/L (L = độ dài vòng động tác) nên vòng lặp nối liền không giật.
SONG_L = {"ngoi_go_phim": 144, "ngoi_chuot": 144, "ngoi_doc": 192, "ngoi_nghi": 144, "dung": 192, "dung_noi": 96}
SONG_BIEN = {"ngoi_go_phim": 0.8, "ngoi_chuot": 0.8, "ngoi_doc": 1.0, "ngoi_nghi": 0.9, "dung": 1.0, "dung_noi": 1.1}


def _xoay_tg(r, bone, truc, goc):
    """xoay xương quanh một trục cố định của khung xương (đi qua đầu xương)"""
    pb = r.pose.bones.get(bone)
    if pb is None or abs(goc) < 1e-6:
        return
    _g["_upd"]()
    M = pb.matrix.copy()
    R = (Matrix.Rotation(goc, 3, Vector(truc).normalized()) @ M.to_3x3()).to_4x4()
    R.translation = M.translation
    pb.matrix = R


def _song(r, f, ten):
    ten = ten.split(".")[0]
    L = SONG_L.get(ten)
    if not L:
        return
    b = SONG_BIEN.get(ten, 1.0)
    w = 2 * math.pi * f / L
    tho = max(1, round(L / 84))          # nhịp thở ~3,5 giây
    # thân: xoay quanh trục đứng + nghiêng sang bên, hai nhịp lệch pha
    _xoay_tg(r, "spine_02", (0, 0, 1), b * 0.035 * math.sin(w + 0.3))
    _xoay_tg(r, "spine_03", (0, 1, 0), b * 0.022 * math.sin(2 * w + 1.1))
    _xoay_tg(r, "spine_03", (1, 0, 0), 0.012 * math.sin(tho * w))       # ngực phồng xẹp
    # vai nhô lên khi hít vào, hai bên lệch nhau một chút (trái nhô = xoay âm quanh trục trước-sau)
    _xoay_tg(r, "clavicle_l", (0, 1, 0), -(0.025 * math.sin(tho * w) + b * 0.015 * math.sin(w + 2.0)))
    _xoay_tg(r, "clavicle_r", (0, 1, 0), 0.025 * math.sin(tho * w + 0.4) + b * 0.015 * math.sin(w + 0.5))
    # đầu: ngoảnh trái phải chậm, gật / nghiêng nhẹ
    _xoay_tg(r, "neck_01", (0, 0, 1), b * 0.04 * math.sin(w + 2.2))
    _xoay_tg(r, "head", (0, 0, 1), b * 0.05 * math.sin(2 * w + 0.7))
    _xoay_tg(r, "head", (1, 0, 0), b * 0.03 * math.sin(3 * w + 1.9))
    _xoay_tg(r, "head", (0, 1, 0), b * 0.03 * math.sin(w + 4.0))


# ngón tay cử động riêng từng ngón, chồng lên độ co của động tác: gõ phím -> các ngón nhấp lệch nhịp nhau như
# đang gõ; đứng / ngồi nghỉ -> chỉ khẽ co duỗi. Bội số nguyên của vòng động tác nên lặp liền.
NGON_SONG = {"ngoi_go_phim": (0.1, 9), "ngoi_chuot": (0.07, 6), "ngoi_doc": (0.05, 2), "ngoi_nghi": (0.05, 2),
             "dung": (0.06, 2), "dung_noi": (0.08, 3)}
_PHA_NGON = {"index": 0.0, "middle": 2.1, "ring": 4.0, "pinky": 5.3, "thumb": 1.2}


def _ngon_song(r, f, ten, truc):
    if not truc:
        return
    ten = ten.split(".")[0]
    L = SONG_L.get(ten)
    if not L or ten not in NGON_SONG:
        return
    bien, k = NGON_SONG[ten]
    w = 2 * math.pi * f / L
    P = r.pose.bones
    for n, a in truc.items():
        pb = P.get(n)
        if pb is None:
            continue
        loai, dot, ben = n.split("_")
        pha = _PHA_NGON.get(loai, 0.0) + (0.0 if ben == "l" else 2.7)
        # đốt 2, 3 gập theo đốt 1 (ngón cong tự nhiên chứ không bẻ một khớp); ngón cái cử động ít hơn
        he = {"01": 0.6, "02": 1.0, "03": 0.7}.get(dot, 0.8) * (0.5 if loai == "thumb" else 1.0)
        goc = bien * he * (0.5 + 0.5 * math.sin(k * w + pha))
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = pb.rotation_quaternion @ Quaternion(a, goc)
    _g["_upd"]()


# bàn phím trước người ngồi (toạ độ khung: hông ở gốc, -y trước mặt). Nhân viên Tripo ngồi cách tâm bàn 0,60 m
# (main.gd _vp_desk: ghế kéo sát bàn hơn 12 cm, chứ ngồi xa thì phải duỗi thẳng tay mới với tới phím), hàng phím
# giữa (van_phong.py: y -0,138 so với tâm bàn) cách hông ~0,46 m, mặt phím cao ~0,77 m. Điểm kẹp (giữa đầu ngón cái
# và đốt cuối ngón trỏ) nằm sau và cao hơn đầu ngón chạm phím một chút
KB_Y = -0.45
KB_Z = 0.80


def _dau_long(rig, ben):
    """dấu của pháp tuyến lòng bàn tay so với (ngón trỏ -> út) x (hướng ngón giữa), quyết định MỘT LẦN ở tư thế
    nghỉ (đúng như _ngon_tripo, để chiều co ngón và chiều 'lòng bàn tay' trùng nhau). Đừng thử lại bằng vị trí
    ngón cái ở tư thế đang dựng: ngón cái nằm gần như trên mặt phẳng bàn tay nên dấu đo được nhảy lung tung,
    lần trước làm bàn tay gõ phím bị lật ngửa 180 độ và cẳng tay xoắn như vắt khăn."""
    B = rig.data.bones
    fd = (B["middle_02_" + ben].head_local - B["middle_01_" + ben].head_local).normalized()
    ac = (B["pinky_01_" + ben].head_local - B["index_01_" + ben].head_local).normalized()
    return 1.0 if (B["thumb_02_" + ben].head_local - B["hand_" + ben].head_local).dot(ac.cross(fd)) >= 0 else -1.0


def _up_long(r, ben, huong):
    """xoắn cẳng tay + bàn tay để lòng bàn tay quay về hướng 'huong' (vd. úp xuống bàn phím)"""
    P = r.pose.bones
    if any(t + ben not in P for t in ("index_01_", "pinky_01_", "middle_01_", "middle_02_", "thumb_02_")):
        return
    muon = Vector(huong).normalized()
    dau = _dau_long(r, ben)

    def goc():
        _g["_upd"]()
        a = (P["hand_" + ben].tail - P["hand_" + ben].head).normalized()
        fd = (P["middle_02_" + ben].head - P["middle_01_" + ben].head).normalized()
        ac = (P["pinky_01_" + ben].head - P["index_01_" + ben].head).normalized()
        long = ac.cross(fd).normalized() * dau
        v = long - a * long.dot(a)
        t = muon - a * muon.dot(a)
        if v.length < 1e-4 or t.length < 1e-4:
            return 0.0
        return math.atan2(a.dot(v.cross(t)), v.dot(t))
    # chia độ xoắn: cẳng tay gánh phần lớn (sấp ngửa là việc của cẳng tay), cổ tay chỉ phần còn lại
    _xoan(r, "lowerarm_" + ben, goc() * 0.7)
    _xoan(r, "hand_" + ben, goc())


def _anim_go_phim_mem(rig):
    """gõ phím 6 giây, mềm hơn bản MPFB (bản đó khoá mỗi 6 khung, tay giật đều như máy): khoá mỗi 12 khung,
    tay nhấp nhẹ lệch nhịp, có quãng dừng tay đọc lại, liếc bàn phím, quay sang nhìn bên cạnh"""
    g = _g
    act = g["new_action"](rig, "ngoi_go_phim")
    import random as _r
    rr = _r.Random(sum(ord(c) for c in rig.name))
    for f in range(0, 145, 12):
        dung_tay = 48 <= f <= 72                     # dừng tay đọc lại
        a, b = (0.0, 0.0) if (f in (0, 144) or dung_tay) else (rr.uniform(-0.015, 0.035), rr.uniform(-0.015, 0.035))
        cui = 1.0 if 84 <= f <= 96 else 0.0          # liếc xuống bàn phím
        ngoanh = 0.22 if 108 <= f <= 120 else 0.0    # quay sang nhìn bên cạnh
        head = (ngoanh + 0.03 * math.sin(f / 23.0), -0.33 - 0.25 * cui, 0.94 - 0.12 * cui)
        g["_ngoi"](rig, g["tay_go_phim"](a, b), head, 0.13 - (0.04 if dung_tay else 0.0), f, 0.2)
        # đặt đầu ngón lên phím (IK) rồi úp lòng bàn tay xuống: tay MPFB đặt theo hướng nên với khung Tripo
        # bàn tay lơ lửng trên bàn phím, tay trái còn bị nghiêng dựng như chặt
        for side, x in (("l", 0.12), ("r", -0.12)):
            nhac = 0.0 if dung_tay else (a if side == "l" else b) * 0.5
            _ik_tay(rig, side, (x, KB_Y, KB_Z + nhac), (1.0 if side == "l" else -1.0, 0.3, -0.7), ha_tay=0.1)
            _up_long(rig, side, (0, 0, -1))
        g["key_all"](rig, f)
    g["push_nla"](rig, act, "ngoi_go_phim")


COT_SONG = ("spine_01", "spine_02", "spine_03", "spine_04", "spine_05")
CO_DAU = ("neck_01", "neck_02", "head")
SP0 = Vector((0.0, 0.0, 1.0))                     # thân thẳng đứng trong các hàm động tác MPFB
HEAD0 = Vector((0.0, 0.3, 1.0)).normalized()      # đầu MPFB nhìn thẳng (anim_dung: head = (0, 0.3, 1))
HONG_NGA = 0.18                                   # xương chậu ngả ra sau khi ngồi (rad)
DAU_K = 0.65                                      # cúi / ngẩng đầu MPFB khá mạnh (gõ phím cúi ~36 độ): giảm bớt


def _dong_tac(rig, kieu, gioi, lech=None, dang=None, giu_ngon=False, up_tay=False, bo=()):
    """dựng các động tác game bằng hàm của nguoi_mpfb.py; lech: bù tư thế nghỉ thân/cổ/đầu, dang: góc dạng tay tối thiểu"""
    g = _g
    lech = lech or {}
    dang = dang or {}
    aim0 = g["aim"]

    # khung Tripo UE5 có 5 đốt sống + 2 đốt cổ (MPFB chỉ 3 + 1): aim từng đốt theo hướng tuyệt đối / bù lệch
    # của MPFB làm cột sống gãy khúc (lưng dưới ngả ra sau, ngực đổ tới -> ngồi như gập bụng; cổ ngửa ra sau
    # trong khi đầu cúi -> cổ méo). Với khung này lấy Ý ĐỊNH của động tác (thân nghiêng bao nhiêu, đầu nhìn đâu)
    # rồi chia đều cho cả chuỗi đốt, cột sống cong một đường liền
    bx = rig.data.bones
    chuoi5 = all(n in bx for n in ("spine_04", "spine_05", "neck_02"))
    huong_nghi = {n: (bx[n].tail_local - bx[n].head_local).normalized() for n in COT_SONG + CO_DAU if n in bx}
    y_dinh = {}

    def _chia_cot_song(r):
        q1 = SP0.rotation_difference(Vector(y_dinh.get("spine_01", SP0)).normalized())
        q3 = SP0.rotation_difference(Vector(y_dinh.get("spine_03", y_dinh.get("spine_02", SP0))).normalized())
        for n, t in zip(COT_SONG, (0.0, 0.35, 0.7, 1.0, 1.0)):
            aim0(r, n, q1.slerp(q3, t) @ huong_nghi[n])
        y_dinh["_q3"] = q3

    def _chia_co_dau(r):
        q3 = y_dinh.get("_q3", Quaternion())
        dh = Vector(y_dinh["head"]).normalized()
        qh = Quaternion().slerp(HEAD0.rotation_difference(dh), DAU_K)
        for n, t in zip(CO_DAU, (0.35, 0.7, 1.0)):
            aim0(r, n, q3.slerp(qh, t) @ huong_nghi[n])

    def aim_lech(r, bone, d):
        d = Vector(d)
        if chuoi5 and bone.startswith("thigh_") and d.y < -0.8 * d.length and "_hong" not in y_dinh:
            # ngồi: người thật ngả xương chậu ra sau ~10 độ chứ không dựng đứng, đùi - thân mở hơn 90 độ. Dựng
            # đứng thì lưới bụng / thắt lưng Tripo (gán một phần trọng số cho xương đùi) bị gập nếp nhăn nhúm
            y_dinh["_hong"] = True
            _xoay_tg(r, "pelvis", (1, 0, 0), -HONG_NGA)
        if chuoi5 and bone in ("spine_01", "spine_02", "spine_03", "neck_01", "head"):
            y_dinh[bone] = d
            if bone in ("spine_01", "spine_03"):
                _chia_cot_song(r)
            elif bone == "head":
                _chia_co_dau(r)
            return
        if bone in lech:
            d = lech[bone] @ d
        if bone in dang:
            dau, toi_thieu = dang[bone][0], dang[bone][1]
            if len(dang[bone]) > 2 and dau * d.x > 0:
                d.x *= dang[bone][2]
            ngang = math.hypot(d.y, d.z)
            if dau * d.x < toi_thieu * ngang:
                d.x = dau * toi_thieu * ngang
        aim0(r, bone, d)
        if up_tay and bone.startswith("hand_") and Vector(d).normalized().z < -0.3:
            # tay buông / vung khi đi: chia độ xoắn cho vai (xoay trong), cẳng tay (sấp ngửa), cổ tay phần còn lại
            # để không dồn hết vào một khớp (Tripo chỉ gán trọng số cho upperarm / lowerarm / hand, không có xương xoắn)
            ben = bone[-1]
            th = _goc_xoan_tay(r, ben, d)
            _xoan(r, "upperarm_" + ben, th * 0.2)
            _xoan(r, "lowerarm_" + ben, th * 0.55)
            aim0(r, bone, d)
            _xoan(r, bone, _goc_xoan_tay(r, ben, d))
    g["aim"] = aim_lech
    key0 = g["key_all"]

    def key_song(r, f):
        act = g["_ACT"].get(r.name)
        if act is not None and kieu != "giam_doc":
            _song(r, f, act.name)
            _ngon_song(r, f, act.name, getattr(g["ngon_tay"], "truc", None))
        key0(r, f)
        y_dinh.clear()
    g["key_all"] = key_song
    go0 = g["anim_ngoi_go_phim"]
    g["anim_ngoi_go_phim"] = _anim_go_phim_mem
    ngon0 = g["ngon_tay"]
    if giu_ngon:
        # khung Tripo: trục xoay riêng của xương ngón khác MPFB, co ngón theo trục X làm ngón xoè ngang;
        # ngón Tripo vốn nặn thả lỏng nên giữ nguyên. Riêng giám đốc (ngồi bàn, tay đan / ra hiệu / cầm giấy,
        # ngón ở ngay tầm mắt): co ngón bằng trục tính từ hình bàn tay (_ngon_tripo)
        # mọi khung Tripo có đủ đốt ngón: co ngón bằng trục tính từ hình bàn tay (_ngon_tripo); khung không có
        # ngón thì giữ nguyên ngón nặn sẵn
        ngon_t = _ngon_tripo(rig)
        g["ngon_tay"] = ngon_t or (lambda r, curl=0.35, cai=0.2: None)
    try:
        # chu_tu / gia: người già, lưng hơi còng khi đứng; bao_ve: đứng gác chắp tay sau lưng
        if kieu == "giam_doc":
            # ngồi bàn: cúi xem giấy / ngẩng nghe / nói / mời ngồi / đẩy giấy (tay đan, vươn qua bàn: chỉ chặn góc khép bắp tay)
            du = dict(dang)
            for k in list(dang):
                if not k.startswith("upperarm_"):
                    dang.pop(k)
            # tay đan của MPFB làm hai bàn tay Tripo (dày hơn) lún vào nhau: thay bằng hai tay đặt hờ trên bàn,
            # gần nhau nhưng tách rời (dùng chung cho cúi / nghe / nói / mời ngồi / đẩy giấy)
            tay_dan0 = g["tay_dan"]
            g["tay_dan"] = _tay_dat_ho
            try:
                g["anim_giam_doc"](rig)
                g["anim_giam_doc_noi"](rig)
                _anim_dua_giay(rig)
            finally:
                g["tay_dan"] = tay_dan0
            dang.update(du)
        if kieu == "ngoi":
            # nhân viên văn phòng ngồi bàn: gõ phím / cầm chuột / đọc / ngả lưng nghỉ / vươn vai. Tay đặt trên
            # bàn phím khép vào giữa: chỉ chặn góc khép bắp tay (như giám đốc)
            du = dict(dang)
            for k in list(dang):
                if not k.startswith("upperarm_"):
                    dang.pop(k)
            for f in ("anim_ngoi_go_phim", "anim_ngoi_chuot", "anim_ngoi_doc", "anim_ngoi_nghi", "anim_ngoi_vuon_vai"):
                if f[5:] not in bo:
                    g[f](rig)
            dang.update(du)
        if kieu == "bao_ve":
            du = dict(dang)
            for k in list(dang):
                if not k.startswith("upperarm_"):
                    dang.pop(k)   # cẳng tay, bàn tay vòng vào sau lưng: không chặn góc khép
            g["anim_dung"](rig, "sau_lung")
            dang.update(du)
        else:
            g["anim_dung"](rig, "buong", cui=0.18 if kieu in ("chu_tu", "gia") else 0.0)
        g["anim_dung_noi"](rig)
        g["anim_di_bo"](rig, gioi < 0.5)
        if kieu == "vo":
            g["anim_nam_ngu"](rig)   # ngủ trên giường ban đêm
    finally:
        g["aim"] = aim0
        g["ngon_tay"] = ngon0
        g["key_all"] = key0
        g["anim_ngoi_go_phim"] = go0


def lam(ten, path, gioi, cao, kieu="pho", toi_da=24000, tex=1024, bo=()):
    g = _g
    sc = bpy.data.scenes.get("TripoNV") or bpy.data.scenes.new("TripoNV")
    for o in list(sc.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    win = bpy.context.window_manager.windows[0]
    cu = win.scene
    win.scene = sc
    try:
        # khung xương gốc MPFB cùng giới tính
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            g["SC"] = sc
            bm, ref = g["tao_nguoi"]("ref_" + ten, g["macro"](gioi, 0.42, 0.45, 0.5 + g["DH"]), "young_asian_male" if gioi > 0.5 else "young_asian_female",
                                     "short02", ["male_casualsuit02" if gioi > 0.5 else "female_casualsuit01", "shoes05"], "eyebrow002", "eyelashes01", {}, seed=1, mat_day_du=False)
        ob = nhap_tripo(path, cao, sc, toi_da)
        ob.name = ten
        pos = do_khop(ob, ref, bm)
        rig = dung_khung(ref, pos, ten, sc)
        gan_da(ob, rig, ref, sc)
        # khung MPFB dời khớp theo thân Tripo: hướng nghỉ của thân / cổ / đầu khác MPFB (đầu nhất là: đứng nhìn
        # thẳng mà thành ngửa mặt) -> bù lệch như lam_rig
        lech = {n: (ref.data.bones[n].tail_local - ref.data.bones[n].head_local).normalized().rotation_difference(
                    (rig.data.bones[n].tail_local - rig.data.bones[n].head_local).normalized())
                for n in ("spine_01", "spine_02", "spine_03", "neck_01", "head")}
        LOG_T.append("lech nghi (do): " + ", ".join("%s %.0f" % (n, math.degrees(q.angle)) for n, q in lech.items()))
        for o in list(sc.objects):
            if o == ref or o.parent == ref:
                bpy.data.objects.remove(o, do_unlink=True)
        _dong_tac(rig, kieu, gioi, lech, dang=_tay_ngoai_than(rig, ob), bo=bo)
        _xuat_game(ten, ob, rig, sc, tex)
        LOG_T.extend(g["LOG"][-1:])
    finally:
        win.scene = cu
    return sc


for _t in globals().get("TRIPO", []):
    lam(*_t)
print("\n".join(LOG_T))


# ------------------------------------------------------------------ nhân vật Tripo đã auto-rig sẵn (khung xương kiểu UE5)
def _ten_ue(rig):
    """ánh xạ tên xương khung Humanoid của Tripo sang tên UE5; khung đã là UE5 thì trả về rỗng"""
    B = rig.data.bones
    if "pelvis" in B or "Hips" not in B:
        return {}
    m = {"Hips": "pelvis", "Spine": "spine_01", "Chest": "spine_02", "UpperChest": "spine_03", "Neck": "neck_01", "Head": "head"}
    for ben, b in (("Left", "l"), ("Right", "r")):
        m.update({ben + "_Shoulder": "clavicle_" + b, ben + "_UpperArm": "upperarm_" + b, ben + "_LowerArm": "lowerarm_" + b,
                  ben + "_Hand": "hand_" + b, ben + "_UpperLeg": "thigh_" + b, ben + "_LowerLeg": "calf_" + b,
                  ben + "_Foot": "foot_" + b, ben + "_Toes": "ball_" + b})
        for ngon, ue in (("Thumb", "thumb"), ("Index", "index"), ("Middle", "middle"), ("Ring", "ring"), ("Pinky", "pinky")):
            for dot, so in (("Proximal", 1), ("Intermediate", 2), ("Distal", 3)):
                m["%s_%s%s" % (ben, ngon, dot)] = "%s_%02d_%s" % (ue, so, b)
    return {k: v for k, v in m.items() if k in B}


def keo_dai_tay(rig, ob, he_so):
    """Tripo hay nặn tay ngắn (sải tay chỉ ~70% chiều cao). Kéo dài cánh tay / cẳng tay / bàn tay theo he_so = (k_canh, k_cang, k_ban):
    dời đỉnh dọc trục tay theo hàm tuyến tính từng đoạn, nhân với tổng trọng số xương tay của đỉnh (vai chuyển mượt sang thân),
    rồi dời đầu / đuôi xương tay theo đúng hàm đó. Mesh đang ở tư thế nghỉ của khung nên chỉ cần sửa cả hai cho khớp nhau."""
    k1, k2, k3 = he_so
    B = rig.data.bones
    vg = ob.vertex_groups
    TAY = ("upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")
    doi = {}
    doi_xuong = []
    for ben in ("l", "r"):
        S = B["upperarm_" + ben].head_local.copy()
        E = B["lowerarm_" + ben].head_local.copy()
        W = B["hand_" + ben].head_local.copy()
        a = (W - S).normalized()
        tE, tW = (E - S).dot(a), (W - S).dot(a)

        def f(t, tE=tE, tW=tW):
            if t <= 0:
                return t
            if t <= tE:
                return t * k1
            if t <= tW:
                return tE * k1 + (t - tE) * k2
            return tE * k1 + (tW - tE) * k2 + (t - tW) * k3
        nhom = {g.index for g in vg if g.name.startswith(TAY) and g.name.endswith("_" + ben)}
        for v in ob.data.vertices:
            w = sum(x.weight for x in v.groups if x.group in nhom)
            if w <= 0.0:
                continue
            t = (v.co - S).dot(a)
            if t > 0:
                doi[v.index] = doi.get(v.index, Vector()) + a * ((f(t) - t) * w)
        for b in B:
            if b.name.startswith(TAY) and b.name.endswith("_" + ben) or b.name.startswith(("upperarm_twist", "lowerarm_twist")) and b.name.endswith("_" + ben):
                doi_xuong.append((b.name, S, a, f))
    for i, d in doi.items():
        ob.data.vertices[i].co += d
    ob.data.update()
    sc = rig.users_scene[0]
    vl = sc.view_layers[0]
    vl.objects.active = rig
    ctx = dict(scene=sc, view_layer=vl, active_object=rig, object=rig, selected_objects=[rig])
    with bpy.context.temp_override(**ctx):
        bpy.ops.object.mode_set(mode='EDIT')
    eb = rig.data.edit_bones
    if len(eb) == 0:
        raise RuntimeError("khong vao duoc che do sua xuong")
    # tính hết vị trí mới từ vị trí gốc trước rồi mới gán (xương nối liền: đổi đầu con là đổi luôn đuôi cha)
    moi = []
    for ten_x, S, a, f in doi_xuong:
        e = eb[ten_x]
        for thuoc in ("head", "tail"):
            p = getattr(e, thuoc).copy()
            t = (p - S).dot(a)
            moi.append((ten_x, thuoc, p + a * (f(t) - t) if t > 0 else p))
    for ten_x, thuoc, p in moi:
        setattr(eb[ten_x], thuoc, p)
    with bpy.context.temp_override(**ctx):
        bpy.ops.object.mode_set(mode='OBJECT')
    LOG_T.append("keo dai tay x(%.2f, %.2f, %.2f): %d dinh" % (k1, k2, k3, len(doi)))


def lam_rig(ten, path, gioi, cao, kieu="pho", tex=1024, dai_tay=None):
    """GLB Tripo đã auto-rig (xương pelvis / spine_01..05 / upperarm_l ... giống UE5, trọng số có sẵn):
    không cần đo khớp hay chép trọng số, chỉ co về chiều cao CAO rồi dựng động tác bằng chính các hàm của
    nguoi_mpfb.py (aim theo hướng trong toạ độ khung xương nên dùng được với mọi khung cùng tên xương)."""
    g = _g
    sc = bpy.data.scenes.get("TripoNV") or bpy.data.scenes.new("TripoNV")
    for o in list(sc.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    win = bpy.context.window_manager.windows[0]
    cu = win.scene
    win.scene = sc
    try:
        # hướng tư thế nghỉ của khung MPFB (tạo trước: tao_nguoi dọn scene)
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            g["SC"] = sc
            _bm, ref = g["tao_nguoi"]("ref_" + ten, g["macro"](gioi, 0.42, 0.45, 0.5 + g["DH"]), "young_asian_male" if gioi > 0.5 else "young_asian_female",
                                      "short02", ["shoes05"], "eyebrow002", "eyelashes01", {}, seed=1, mat_day_du=False)
        huong_mpfb = {n: (ref.data.bones[n].tail_local - ref.data.bones[n].head_local).normalized()
                      for n in ("spine_01", "spine_02", "spine_03", "neck_01", "head")}
        for o in list(sc.objects):
            bpy.data.objects.remove(o, do_unlink=True)
        truoc = set(sc.objects)
        with contextlib.redirect_stdout(io.StringIO()):
            bpy.ops.import_scene.gltf(filepath=path)
        moi = [o for o in sc.objects if o not in truoc]
        rig = next(o for o in moi if o.type == 'ARMATURE')
        ms = [o for o in moi if o.type == 'MESH']
        ob = max(ms, key=lambda o: len(o.data.vertices) + (10 ** 7 if o.parent == rig else 0))
        for o in list(sc.objects):
            if o != rig and o != ob:
                bpy.data.objects.remove(o, do_unlink=True)
        rig.name = ten + "_rig"
        ob.name = ten
        if rig.animation_data:
            rig.animation_data_clear()
        # co về chiều cao thật, chân chạm đất, áp dụng phép co vào khung xương + mesh
        zs = [(ob.matrix_world @ v.co).z for v in ob.data.vertices]
        k = cao / (max(zs) - min(zs))
        rig.scale = rig.scale * k
        bpy.context.view_layer.update()
        zs = [(ob.matrix_world @ v.co).z for v in ob.data.vertices]
        rig.location.z -= min(zs)
        for o in sc.objects:
            o.select_set(o in (rig, ob))
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        # khung "Humanoid" (Unity/VRM: Hips, Left_UpperArm, Left_IndexProximal ...) -> tên UE5 mà các hàm động tác dùng;
        # đổi tên xương thì Blender tự đổi tên nhóm đỉnh của mesh theo
        for cu_ten, moi_ten in _ten_ue(rig).items():
            rig.data.bones[cu_ten].name = moi_ten
        # đưa hông về gốc toạ độ (x, y): model Tripo có khi nằm lệch chỗ trong scene lúc xuất
        # (bảo vệ từng lệch 1,4 m -> vùng bấm chuột và nhãn tên đứng một chỗ, người đứng chỗ khác)
        hong = rig.data.bones["pelvis"].head_local
        if abs(hong.x) > 0.01 or abs(hong.y) > 0.01:
            rig.location.x -= hong.x
            rig.location.y -= hong.y
            bpy.context.view_layer.update()
            for o in sc.objects:
                o.select_set(o in (rig, ob))
            bpy.context.view_layer.objects.active = rig
            bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
            LOG_T.append("%s: doi hong ve goc" % ten)
        if dai_tay:
            keo_dai_tay(rig, ob, dai_tay)
        for pb in rig.pose.bones:
            pb.rotation_mode = 'QUATERNION'
        g["reset"](rig)
        B = rig.data.bones
        thieu = [n for n in ("pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head", "upperarm_l", "lowerarm_l", "hand_l",
                             "thigh_l", "calf_l", "foot_l", "ball_l") if n not in B]
        if thieu:
            raise RuntimeError("khung xương thiếu: %s" % thieu)
        # Tripo đặt cổ / đầu nghiêng ra trước ~20° (MPFB gần thẳng đứng). Các hàm động tác aim() theo hướng
        # tuyệt đối nên với khung Tripo đầu sẽ bị ngửa ra sau: đổi hướng đích của thân / cổ / đầu theo độ lệch
        # tư thế nghỉ giữa hai khung (tay chân giữ nguyên vì đích của chúng là hướng thật: buông xuôi, bước...)
        lech = {n: dm.rotation_difference((B[n].tail_local - B[n].head_local).normalized()) for n, dm in huong_mpfb.items()}
        # Tripo nặn áo rộng hơn thân MPFB: tay khép sát theo động tác MPFB sẽ lút vào trong áo.
        # Giữ tay (cánh, cẳng, bàn) không khép vào trong hơn góc dạng của chính tư thế nghỉ Tripo
        dang = {}
        for ben, dau in (("l", 1.0), ("r", -1.0)):
            for n in ("upperarm_", "lowerarm_", "hand_"):
                v = (B[n + ben].tail_local - B[n + ben].head_local).normalized()
                dang[n + ben] = (dau, dau * v.x / max(math.hypot(v.y, v.z), 1e-6))
        if dang["upperarm_l"][1] > 1.0:
            # khung rig ở tư thế chữ T (tay dang > 45°): lấy góc dạng tối thiểu theo bề ngang hông thay vì tư thế nghỉ
            dang = _tay_ngoai_than(rig, ob)
        # Tripo nặn tư thế chữ T với lòng bàn tay ngửa ra trước: buông tay xuống thì mu bàn tay quay vào đùi,
        # lòng bàn tay chĩa ra ngoài. Xoắn cẳng tay + bàn tay để lòng bàn tay úp vào hông (ngón cái ra trước)
        # tắt biến dạng lưới khi dựng động tác: mỗi aim() cập nhật depsgraph, lưới ~100k đỉnh làm chậm gấp nhiều lần
        tat = [m for m in ob.modifiers if m.type == 'ARMATURE' and m.show_viewport]
        for m in tat:
            m.show_viewport = False
        try:
            _dong_tac(rig, kieu, gioi, lech, dang, giu_ngon=True, up_tay=True)
        finally:
            for m in tat:
                m.show_viewport = True
        LOG_T.append("lech nghi (do): " + ", ".join("%s %.0f" % (n, math.degrees(q.angle)) for n, q in lech.items()))
        LOG_T.append("%s: khung Tripo %d xuong, cao %.2f m, %d dinh" % (ten, len(B), cao, len(ob.data.vertices)))
        _xuat_game(ten, ob, rig, sc, tex)
    finally:
        win.scene = cu
    return sc


G = globals()
for _t in globals().get("TRIPO_RIG", []):
    lam_rig(*_t)
