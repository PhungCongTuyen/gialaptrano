# -*- coding: utf-8 -*-
# Chạy nền: blender -b --factory-startup -P than_ngoi.py -- <Ten> <cao ghế m>
# Thân + bộ đồ UE -> dáng ngồi ghế thấp (tính tay chân chạm ghế, đất, đầu gối) -> mô phỏng vải rơi -> _tam/nguoi/ngoi/<Ten>.npz + ảnh xem thử
import sys, time
exec(open("E:/gialaptrano/tools/nguoi/dang_blender.py", encoding="utf-8").read())
import numpy as np
from mathutils import Quaternion
A = sys.argv[sys.argv.index("--") + 1:]; TEN = A[0]; GHE = float(A[1]); DANG = A[3] if len(A) > 3 else "ngoi"; TF = TEN if DANG == "ngoi" else TEN + "_" + DANG; D2 = R + "_tam/nguoi/ra/%s/" % TEN; RA = R + "_tam/nguoi/ngoi/"; os.makedirs(RA, exist_ok=True); t0 = time.time()
def ghi(*a): open(RA + TF + ".log", "a", encoding="utf-8").write("%.0f s " % (time.time() - t0) + " ".join(map(str, a)) + "\n")
open(RA + TF + ".log", "w").close(); sc = canh("Ngoi")
class NgoiN(Nguoi):
    def __init__(s, teps):
        s.xuong = []; s.luoi = []; s.goc = []
        for f in teps:
            cu = set(bpy.data.objects)
            with contextlib.redirect_stdout(io.StringIO()): bpy.ops.import_scene.fbx(filepath=f)
            for o in set(bpy.data.objects) - cu:
                (s.xuong if o.type == "ARMATURE" else s.luoi if o.type == "MESH" else s.goc).append(o)
                if o.type == "ARMATURE": o.animation_data_clear()
        for o in list(s.luoi):
            if "LOD" in o.name and not o.name.split(".")[0].endswith("LOD0"): s.luoi.remove(o); bpy.data.objects.remove(o)
        bpy.context.view_layer.update(); s.truoc = Vector((0, -1, 0)); s.trai = Vector((1, 0, 0))
n = NgoiN([D2 + "MH_%s_Body.fbx" % TEN, D2 + "do.fbx", D2 + "MH_%s_Head.fbx" % TEN]); vai0 = next(o for o in n.luoi if "Head" in o.name); ghi("xuong dau", [x for x in ("pelvis", "spine_04", "neck_01") if any(x in a.pose.bones for a in [vai0.find_armature()])])
import bmesh; _b = bmesh.new(); _b.from_mesh(vai0.data); _z = (vai0.matrix_world.inverted() @ Vector((0, 0, n.v("neck_01").z + .045))); _mw = vai0.matrix_world.copy(); bmesh.ops.delete(_b, geom=[f for f in _b.faces if f.material_index != 0 or (_mw @ f.calc_center_median()).z > n.v("neck_01").z + .045], context="FACES"); bmesh.ops.delete(_b, geom=[v for v in _b.verts if not v.link_faces], context="VERTS"); _b.to_mesh(vai0.data); _b.free()
n.luoi.remove(vai0); than = next(o for o in n.luoi if "Body" in o.name); do = next(o for o in n.luoi if "Outfit" in o.name)
for a in n.xuong:
    for b in a.pose.bones: b.rotation_mode = "QUATERNION"
def khoa(f):
    for a in n.xuong:
        for b in a.pose.bones:
            if b.name in DUNG: b.keyframe_insert("rotation_quaternion", frame=f); b.keyframe_insert("location", frame=f)
DUNG = {b.name for a in n.xuong for b in a.pose.bones if not any(k in b.name for k in ("correct", "_fwd", "_bck", "_in", "_out", "bulge"))}
khoa(1); V = n.v
def dich(v):
    M = Matrix.Translation(v)
    for a in n.xuong: b = a.pose.bones["pelvis"]; W = a.matrix_world; b.matrix = W.inverted() @ M @ W @ b.matrix
    bpy.context.view_layer.update()
CO = {b: V("foot_" + b).z for b in "lr"}; BAN = {b: (V("ball_" + b) - V("foot_" + b)).normalized() for b in "lr"}; goc_ban = {b: V("foot_" + b) for b in "lr"}
def day_mong():
    dg = bpy.context.evaluated_depsgraph_get(); e = than.evaluated_get(dg); m = e.to_mesh(); h = (V("thigh_l") + V("thigh_r")) / 2; q = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", q); q = q.reshape(-1, 3) @ np.array(than.matrix_world)[:3, :3].T + np.array(than.matrix_world)[:3, 3]; e.to_mesh_clear(); k = (abs(q[:, 1] - h.y + .01) < .07) & (abs(q[:, 0] - h.x) < .16) & (q[:, 2] < h.z); return np.percentile(q[k][:, 2], 2)
def chan_ngoi():
    for b in "lr":
        L1 = (V("calf_" + b) - V("thigh_" + b)).length; L2 = (V("foot_" + b) - V("calf_" + b)).length; H = V("thigh_" + b).z; g = CO[b] + L2 * .985; s = max(-.5, min(.75, (g - H) / L1)); ng = .30; f = math.sqrt(max(.01, 1 - s * s - ng * ng * .8))
        n.huong("thigh_" + b, "calf_" + b, (ng, f, s)); n.huong("calf_" + b, "foot_" + b, (.02, -.14, -1)); d = BAN[b]; n.quay("foot_" + b, (V("ball_" + b) - V("foot_" + b)).normalized().rotation_difference(d).to_matrix())
def ban_tay(b): return (V("index_01_" + b) - V("hand_" + b)).cross(V("pinky_01_" + b) - V("hand_" + b)).normalized() * (-1 if b == "l" else 1)          # hướng lòng bàn tay
def tay_toi(b, dich_, khuyu):
    S = V("upperarm_" + b); E = V("lowerarm_" + b); H = V("hand_" + b); a = (E - S).length; c = (H - E).length; d = dich_ - S; L = min(d.length, (a + c) * .995); u = d.normalized(); x = (a * a - c * c + L * L) / (2 * L); h = math.sqrt(max(0, a * a - x * x)); p = khuyu - u * khuyu.dot(u); P = S + u * x + p.normalized() * h
    n.quay("upperarm_" + b, (E - S).normalized().rotation_difference((P - S).normalized()).to_matrix()); n.quay("lowerarm_" + b, (V("hand_" + b) - V("lowerarm_" + b)).normalized().rotation_difference((S + u * L - V("lowerarm_" + b)).normalized()).to_matrix())
if DANG == "ngoi":
    chan_ngoi()
    for _ in range(6): dich(Vector((0, 0, GHE - .012 - day_mong()))); chan_ngoi()
    ghi("hong", V("thigh_l"), "goi", V("calf_l"), "co chan", V("foot_l"), CO, "mong", day_mong())
    # lưng thẳng, hơi ngả về trước từ hông, ngực mở, đầu ngang
    for x, g in (("pelvis", -5), ("spine_01", 4), ("spine_02", 5), ("spine_03", 3), ("spine_05", -2), ("neck_01", -1), ("head", -4)):
        n.truc(x, "cui", g)
        if x == "pelvis": chan_ngoi()
    khoa(50)          # ngồi xong mới đưa tay xuống đùi, để vải nằm dưới bàn tay
    from mathutils.bvhtree import BVHTree
    NT = {t: {g.index for g in than.vertex_groups if g.name.startswith(t + "_") and "metacarpal" not in g.name and g.name.endswith(("_l", "_r"))} for t in ("index", "middle", "ring", "pinky", "thumb")}; HT = {g.index for g in than.vertex_groups if g.name.startswith(("hand_", "wrist_")) or "metacarpal" in g.name}; AT = {g.index for g in than.vertex_groups if "arm" in g.name or "clavicle" in g.name}
    def phan9(ds): return np.array([sum(w.weight for w in v.groups if w.group in ds) > .5 for v in than.data.vertices])
    VN = {t: np.where(phan9(d))[0] for t, d in NT.items()}; VH = np.where(phan9(HT))[0]; bo9 = phan9(HT | AT | set().union(*NT.values())); ch9 = phan9({g.index for g in than.vertex_groups if g.name.startswith(("thigh", "calf"))}); FC = [tuple(p.vertices) for p in than.data.polygons if all(ch9[i] for i in p.vertices)]
    def luoi9(): bpy.context.view_layer.update(); e = than.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = e.to_mesh(); q = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", q); M9 = np.array(than.matrix_world); e.to_mesh_clear(); return q.reshape(-1, 3) @ M9[:3, :3].T + M9[:3, 3]
    _P9 = luoi9(); CHAN9 = BVHTree.FromPolygons([tuple(x) for x in _P9], FC)          # chân đã ngồi yên
    def cach(P, ds, b):          # khoảng cách nhỏ nhất tới da đùi (âm = lún)
        kq = 9
        for i in ds:
            if (P[i][0] > 0) != (b == "l"): continue
            h, m, _, _ = CHAN9.find_nearest(Vector(P[i]), .12)
            if h is not None: kq = min(kq, (Vector(P[i]) - h).dot(m))
        return kq
    dau = ban_tay("l"); ghi("long ban tay luc dau (l)", dau, "r", ban_tay("r"))
    for b, lui, cao, ngoai in (("l", .165, .085, .004), ("r", .190, .087, -.004)):
        s = 1 if b == "l" else -1; K = V("calf_" + b); T = V("thigh_" + b); dd = (K - T).normalized(); tay_toi(b, K - dd * lui + Vector((s * ngoai, 0, cao)), Vector((s * .75, .55, -.35)))
        dh = (dd + Vector((-s * .10, 0, -.06))).normalized(); n.quay("hand_" + b, (V("middle_01_" + b) - V("hand_" + b)).normalized().rotation_difference(dh).to_matrix())
        # lòng bàn tay úp xuống đùi: xoay quanh trục cẳng tay, chia cho các xương vặn
        ax = (V("middle_01_" + b) - V("hand_" + b)).normalized(); w = ban_tay(b); m = Vector((-s * .12, 0, -1)); w2 = (w - ax * w.dot(ax)).normalized(); m2 = (m - ax * m.dot(ax)).normalized(); goc = math.atan2(ax.dot(w2.cross(m2)), w2.dot(m2)); ghi("van", b, round(math.degrees(goc)))
        fx = (V("hand_" + b) - V("lowerarm_" + b)).normalized()
        for x, k in (("lowerarm_twist_02_", .33), ("lowerarm_twist_01_", .66)):
            if any((x + b) in a.pose.bones for a in n.xuong): n.quay(x + b, Matrix.Rotation(goc * k, 3, fx))
        n.quay("hand_" + b, Matrix.Rotation(goc, 3, ax))
        ngon = ax.cross(ban_tay(b)).normalized()          # trục gập ngón: gập về phía lòng bàn tay
        for t, gg in (("index", (3, 6, 4)), ("middle", (3, 7, 4)), ("ring", (4, 7, 4)), ("pinky", (5, 8, 5))):
            for i, g in enumerate(gg): n.quay("%s_%02d_%s" % (t, i + 1, b), Matrix.Rotation(math.radians(g), 3, ngon))
        bt = ban_tay(b); n.quay("thumb_01_" + b, Matrix.Rotation(math.radians(-4), 3, ngon)); n.quay("thumb_02_" + b, Matrix.Rotation(math.radians(2), 3, ngon))
    DAY = .0075          # vải + kẽ hở dưới lòng bàn tay
    for b in "lr":
        for _ in range(5):          # hạ / nâng cả bàn tay cho lòng bàn tay vừa chạm vải
            P9 = luoi9(); k9 = min([cach(P9, VH, b)] + [cach(P9, VN[t], b) for t in ("index", "middle", "ring", "pinky")])
            if abs(k9 - DAY) < .0008: break
            R0 = {x: n.v(x + b) for x in ("hand_", "middle_01_", "index_01_", "pinky_01_")}; truc0 = (R0["middle_01_"] - R0["hand_"]).normalized(); ph0 = ban_tay(b); s = 1 if b == "l" else -1
            tay_toi(b, V("hand_" + b) + Vector((0, 0, DAY - k9)), Vector((s * .75, .55, -.35))); n.quay("hand_" + b, (V("middle_01_" + b) - V("hand_" + b)).normalized().rotation_difference(truc0).to_matrix()); w = ban_tay(b); w = (w - truc0 * w.dot(truc0)).normalized(); w2 = (ph0 - truc0 * ph0.dot(truc0)).normalized(); n.quay("hand_" + b, Matrix.Rotation(math.atan2(truc0.dot(w.cross(w2)), w.dot(w2)), 3, truc0))
        ngon = (V("middle_01_" + b) - V("hand_" + b)).cross(ban_tay(b)).normalized(); xong = set()
        for buoc9 in range(14):          # từng ngón gập dần đến khi chạm vải
            P9 = luoi9()
            for t in ("index", "middle", "ring", "pinky"):
                if t in xong or (t == "pinky" and buoc9 > 5): continue
                if cach(P9, VN[t], b) < DAY + .0012: xong.add(t); continue
                for i, g in enumerate((2.2, 3.4, 2.2)): n.quay("%s_%02d_%s" % (t, i + 1, b), Matrix.Rotation(math.radians(g), 3, ngon))
            if len(xong) == 4: break
        P9 = luoi9(); ghi("tay", b, "cach dui", round(cach(P9, VH, b), 4), {t: round(cach(P9, VN[t], b), 4) for t in VN}, "gap", buoc9)
else:
    def chan_buoc(b, hong, goi, rong=.07):          # góc hông (+ = đưa ra trước) và gối theo độ
        h = math.radians(hong); k = math.radians(hong - goi); n.huong("thigh_" + b, "calf_" + b, (rong, math.sin(h), -math.cos(h))); n.huong("calf_" + b, "foot_" + b, (rong * .5, math.sin(k), -math.cos(k)))
    def nam_ban_chan(b, g=0): d = BAN[b]; n.quay("foot_" + b, (V("ball_" + b) - V("foot_" + b)).normalized().rotation_difference(Matrix.Rotation(math.radians(-g), 3, "X") @ d).to_matrix())
    if DANG == "dung":
        for b in "lr": chan_buoc(b, 2, 4, .075); nam_ban_chan(b); tay_buong(n, b, .50, .03, .10)
    elif DANG in ("buoc_l", "buoc_r"):
        t, sau = ("l", "r") if DANG == "buoc_l" else ("r", "l"); chan_buoc(t, 24, 6, .05); nam_ban_chan(t, 14); chan_buoc(sau, -15, 14, .05); nam_ban_chan(sau, -28); n.truc("spine_03", "xoay", 5 if t == "l" else -5); tay_buong(n, t, .50, -.16, .02); tay_buong(n, sau, .50, .20, .35)
    elif DANG == "cui":
        for x, g in (("pelvis", 34), ("spine_01", 6), ("spine_02", 8), ("spine_03", 7), ("spine_04", 5), ("neck_01", -10), ("head", -18)): n.truc(x, "cui", g)
        for b in "lr":
            chan_buoc(b, 26, 42, .09); nam_ban_chan(b)
            s1 = 1 if b == "l" else -1; n.huong("upperarm_" + b, "lowerarm_" + b, (.16, .55, -.80)); n.huong("lowerarm_" + b, "hand_" + b, (-.05, .85, -.55))
    khoa(50)
khoa(84); ghi("tu the", n.do_thang(), "tay", V("hand_l"), V("hand_r"))
# ---------------- vải
from mathutils.kdtree import KDTree
goc_do = do; PT = np.array([do.matrix_world @ v.co for v in do.data.vertices])
def noi(P, l):          # may rộng, dài hơn: vạt áo +8 cm, ống quần +5 cm và rộng 14 %
    P = P.copy()
    if l == "ao":
        t = np.clip((1.10 - P[:, 2]) / .28, 0, 1); t = t * np.clip((.25 - np.abs(P[:, 0])) / .04, 0, 1); P[:, 2] -= .085 * t; P[:, 0] *= 1 + .07 * t; P[:, 1] += (P[:, 1] + .03) * .07 * t
    elif l == "quan":
        t = np.clip((.62 - P[:, 2]) / .5, 0, 1); cx = .115 + .045 * t; r = 1 + .16 * np.clip((.80 - P[:, 2]) / .3, 0, 1); P[:, 0] = np.sign(P[:, 0]) * np.maximum(cx + (np.abs(P[:, 0]) - cx) * r, 0); P[:, 1] = -.03 + (P[:, 1] + .03) * r; P[:, 2] -= .055 * t
    return P
# khâu theo vị trí GỐC: các mảnh rập trùng mép (< 1,2 mm) thành một, rồi mới nới từng món
K = KDTree(len(PT)); [K.insert(q, i) for i, q in enumerate(PT)]; K.balance(); ve = np.arange(len(PT))
for i, q in enumerate(PT):
    if ve[i] == i:
        for _, j, _ in K.find_range(q, .0012):
            if j > i and ve[j] == j: ve[j] = i
_c = list(range(len(PT)))
def _t(a):
    while _c[a] != a: _c[a] = _c[_c[a]]; a = _c[a]
    return a
for i, j in enumerate(ve): _c[_t(i)] = _t(int(j))
for e in do.data.edges: _c[_t(e.vertices[0])] = _t(e.vertices[1])
_n = np.array([_t(i) for i in range(len(PT))]); PG = PT.copy()
for g in set(_n.tolist()):
    q = PT[_n == g]; l = "dep" if q[:, 2].max() < .16 else "ao" if q[:, 2].max() > 1.0 else "quan"; ghi("mon", l, len(q)); PG[_n == g] = noi(q, l)
_v = np.array(do.matrix_world.inverted()); do.data.vertices.foreach_set("co", (PG @ _v[:3, :3].T + _v[:3, 3]).ravel()); do.data.update()
giu9 = np.where(ve == np.arange(len(PG)))[0]; moi9 = {v: i for i, v in enumerate(giu9)}; doi9 = np.array([moi9[ve[i]] for i in range(len(PG))])
e9 = bpy.data.meshes.new("vai"); mt = set(); fs = []
for p in do.data.polygons:
    f = tuple(dict.fromkeys(doi9[list(p.vertices)].tolist())); k9 = tuple(sorted(f))
    if len(f) >= 3 and k9 not in mt: mt.add(k9); fs.append(f)
e9.from_pydata([do.data.vertices[int(v)].co for v in giu9], [], fs); e9.polygons.foreach_set("use_smooth", [True] * len(fs)); d9 = bpy.data.objects.new("vai", e9); sc.collection.objects.link(d9); d9.parent = do.parent; d9.matrix_world = do.matrix_world.copy()
tg = {x.index: d9.vertex_groups.new(name=x.name) for x in do.vertex_groups}
for i, v in enumerate(giu9):
    for w in do.data.vertices[int(v)].groups: tg[w.group].add([i], w.weight, "REPLACE")
m9 = d9.modifiers.new("Armature", "ARMATURE"); m9.object = do.find_armature(); do.hide_render = True; do = d9; ghi("khau", len(PG), "->", len(giu9))
g_xuong = {x.index: x.name for x in do.vertex_groups}; tenvl = ["Ao", "Quan", "Dep", "Dep2"]; nv = len(do.data.vertices); P0 = np.array([do.matrix_world @ v.co for v in do.data.vertices]); cha = list(range(nv))
def tim(a):
    while cha[a] != a: cha[a] = cha[cha[a]]; a = cha[a]
    return a
for e in do.data.edges: cha[tim(e.vertices[0])] = tim(e.vertices[1])
nhom = np.array([tim(i) for i in range(nv)]); ph = {}
for g in set(nhom): q = P0[nhom == g]; ph[g] = "dep" if q[:, 2].max() < .16 else ("ao" if q[:, 2].max() > 1.0 else "quan"); ghi("cum", g, len(q), ph[g], q.min(0).round(2), q.max(0).round(2))
loai = np.array([ph[g] for g in nhom]); zao = P0[loai == "ao"]; zq = P0[loai == "quan"]; ghim = np.ones(nv)
co = V("neck_01"); 
i = loai == "ao"; ghim[i] = np.clip((P0[i][:, 2] - (zao[:, 2].max() - .035)) / .03, 0, 1); i = loai == "quan"; ghim[i] = np.clip((P0[i][:, 2] - (zq[:, 2].max() - .035)) / .02, 0, 1)
vg = do.vertex_groups.new(name="ghim"); [vg.add([int(k)], float(w), "REPLACE") for k, w in enumerate(ghim)]
# thân va chạm: bản sao bỏ bàn tay (tay đặt lên vải sau, không đẩy vải)
va = than.copy(); va.data = than.data.copy(); sc.collection.objects.link(va); va.name = "ThanVa"
TAY = {g.index for g in than.vertex_groups if any(g.name.startswith(k) for k in ("hand_", "index_", "middle_", "ring_", "pinky_", "thumb_", "wrist_"))}
la_tay = np.array([sum(w.weight for w in v.groups if w.group in TAY) > .5 for v in than.data.vertices]); import bmesh
bm = bmesh.new(); bm.from_mesh(va.data); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[bm.verts[int(i)] for i in np.where(la_tay)[0]], context="VERTS"); bm.to_mesh(va.data); bm.free(); va.hide_render = True
vai0.modifiers.new("va", "COLLISION"); vai0.collision.thickness_outer = .003; vai0.collision.cloth_friction = 1.5; vai0.hide_render = True
md = va.modifiers.new("va", "COLLISION"); va.collision.thickness_outer = .003; va.collision.cloth_friction = 1.5; va.collision.damping = .6
def khoi(ten, r, z0, z1, y):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=z1 - z0, location=(0, y, (z0 + z1) / 2), vertices=48); o = bpy.context.object; o.name = ten; o.modifiers.new("va", "COLLISION"); o.collision.thickness_outer = .002; o.collision.cloth_friction = 4; return o
ym = (V("thigh_l").y + V("thigh_r").y) / 2; ghe = khoi("Ghe", .135, 0.0, GHE - .016, ym + .015); dat = khoi("Dat", 1.5, -.1, -.001, 0); ghe.location.z -= 1.2; ghe.keyframe_insert("location", frame=1); ghe.keyframe_insert("location", frame=40); ghe.location.z += 1.2; ghe.keyframe_insert("location", frame=55)
if DANG != "ngoi": ghe.animation_data_clear(); ghe.location.z = -3
c = do.modifiers.new("vai", "CLOTH"); s = c.settings; s.quality = 9; s.mass = .22; s.tension_stiffness = 18; s.compression_stiffness = 12; s.shear_stiffness = 6; s.bending_stiffness = 1.6; s.shrink_min = -.045; s.bending_model = "ANGULAR"; s.air_damping = 2; s.tension_damping = 8; s.vertex_group_mass = "ghim"; s.pin_stiffness = 1
k = c.collision_settings; k.collision_quality = 4; k.distance_min = .003; k.use_self_collision = True; k.self_distance_min = .0022; k.self_friction = 1.5
CUOI = 128 if DANG == "ngoi" else 92; c.point_cache.frame_start = 1; c.point_cache.frame_end = CUOI; sc.frame_start = 1; sc.frame_end = CUOI
LAI = len(A) > 2 and A[2] == "lai"          # dùng lại kết quả mô phỏng đã lưu, chỉ dọn lại
if LAI: do.modifiers.remove(c); sc.frame_set(CUOI)
for f in [] if LAI else range(1, CUOI + 1):
    sc.frame_set(f)
    if f % 15 == 0: ghi("khung", f)
dg = bpy.context.evaluated_depsgraph_get()
def lay(o): e = o.evaluated_get(dg); m = e.to_mesh(); q = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", q); M = np.array(o.matrix_world); e.to_mesh_clear(); return q.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
PD = np.load(RA + TF + "_tho.npy") if LAI else lay(do); np.save(RA + TF + "_tho.npy", PD)
# ---------------- dọn xuyên: vải dưới bàn tay, cạp quần nằm trong áo, vuốt nếp vụn
from mathutils.bvhtree import BVHTree
def cay(P, F): return BVHTree.FromPolygons([tuple(x) for x in P], F)
PT2 = lay(than); FT = [tuple(p.vertices) for p in than.data.polygons]; FD = [tuple(p.vertices) for p in do.data.polygons]
E9 = np.array([e.vertices for e in do.data.edges]); bac = np.bincount(E9.ravel(), minlength=nv)[:, None].clip(1)
def tb(X): Y = np.zeros_like(X); np.add.at(Y, E9[:, 0], X[E9[:, 1]]); np.add.at(Y, E9[:, 1], X[E9[:, 0]]); return Y / bac
mo = np.ones(nv); u, dem = np.unique(np.sort(np.array([(f[i], f[(i + 1) % len(f)]) for f in FD for i in range(len(f))]), 1), axis=0, return_counts=True); mo[u[dem == 1].ravel()] = 0        # mép vải giữ nguyên
za = PD[loai == "ao"][:, 2].max(); mc = PD[(loai == "ao") & (mo == 0) & (PD[:, 2] > za - .15) & (abs(PD[:, 0]) < .14)]; duoi_co = np.where(loai == "ao", np.clip((np.array([np.sqrt(((mc - q) ** 2).sum(1).min()) for q in PD]) - .025) / .04, 0, 1), 1.0)          # cổ áo giữ nguyên bo cổ
qa = ((loai != "dep") * mo * duoi_co * .5)[:, None]
vai9 = np.where((loai == "ao") & (PD[:, 2] > za - .24) & (abs(PD[:, 0]) > .10), 1, 0)[:, None] * qa          # mũi vai: vuốt kỹ hơn
for _ in range(3): PD = PD + (tb(PD) - PD) * qa
for _ in range(8): PD = PD + (tb(PD) - PD) * vai9
PV9 = lay(vai0); EM9 = u[dem == 1]; nb9 = np.bincount(EM9.ravel(), minlength=nv)[:, None].clip(1); g9 = np.where(loai == "quan", np.clip((.27 - PD[:, 2]) / .08, 0, 1), 0)[:, None]
for _ in range(60 if DANG == "ngoi" else 0):          # gấu quần không hếch: vuốt dọc mép rồi vuốt lên trên
    Y = np.zeros_like(PD); np.add.at(Y, EM9[:, 0], PD[EM9[:, 1]]); np.add.at(Y, EM9[:, 1], PD[EM9[:, 0]]); m9 = (mo == 0)[:, None]; PD = np.where(m9 & (g9 > 0), PD * .5 + Y / nb9 * .5, PD + (tb(PD) - PD) * .5 * g9 * ~m9)
B_than = cay(np.concatenate([PT2, PV9]), [f for f in FT if not all(la_tay[i] for i in f)] + [tuple(i + len(PT2) for i in p.vertices) for p in vai0.data.polygons]); B_tay = cay(PT2, [f for f in FT if any(la_tay[i] for i in f)])
CT = {g.index for g in than.vertex_groups if any(k in g.name for k in ("arm", "clavicle"))}; la_ct = la_tay | np.array([sum(w.weight for w in v.groups if w.group in CT) > .5 for v in than.data.vertices])
B_chan = cay(PT2, [f for f in FT if not any(la_ct[i] for i in f)])
EM = u[dem == 1]; bm9 = np.bincount(EM.ravel(), minlength=nv)[:, None].clip(1)
for _ in range(3):          # vuốt mép gấu dọc theo mép
    Y = np.zeros_like(PD); np.add.at(Y, EM[:, 0], PD[EM[:, 1]]); np.add.at(Y, EM[:, 1], PD[EM[:, 0]]); PD = np.where(((mo == 0) & (loai != "dep") & (duoi_co > .9))[:, None], PD * .5 + Y / bm9 * .5, PD)
def ngoai_than(P, i, d=.0025, B=None):
    for k in i:
        h, m, _, _ = (B or B_than).find_nearest(Vector(P[k]), .05)
        if h is not None and (Vector(P[k]) - h).dot(m) < d: P[k] = np.array(h + m * d)
iq = np.where(loai == "quan")[0]; ia = np.where(loai == "ao")[0]
for lan in range(3 if DANG == "ngoi" else 0):          # tay
    ds = np.zeros_like(PD); lk = np.zeros(nv)
    for b in "lr":
        hx = -np.array(ban_tay(b)); hx = np.array((ban_tay(b) if ban_tay(b).z < 0 else -ban_tay(b)).normalized()); hv = Vector(hx)
        for k in iq:
            if np.linalg.norm(PD[k] - np.array(V("middle_01_" + b))) > .17: continue
            o = Vector(PD[k]) - hv * .06; xa = None; t = 0.0
            while True:
                h, m, _, l = B_tay.ray_cast(o + hv * t, hv, .16 - t)
                if h is None: break
                t += l + .0004; xa = t
            if xa is None: continue
            h2, _, _, l2 = B_chan.ray_cast(o, hv, .25)
            if h2 is not None: xa = min(xa, l2 - .005)          # không lún vào đùi
            if xa - .06 + .0025 > 0: ds[k] = hx * (xa - .06 + .0025); lk[k] = 1
    for _ in range(4): ds = np.where(lk[:, None] > 0, ds, tb(ds) * .8)
    ds[loai != "quan"] = 0; PD = PD + ds; ghi("vai duoi tay", int(lk.sum()), "lun toi da", np.linalg.norm(ds, axis=1).max().round(3))
for _ in range(3):
    ngoai_than(PD, iq, .003, B_chan)
    Fq = [f for f in FD if loai[f[0]] == "quan"]; Bq = cay(PD, Fq); dx = np.zeros(nv); hx = np.zeros_like(PD)          # đỉnh da vẫn lòi ra ngoài mặt quần: đẩy mặt vải gần đó
    for i in np.where(~la_ct)[0]:
        if not .16 < PT2[i][2] < .55: continue
        h, m, j, l = Bq.find_nearest(Vector(PT2[i]), .02)
        if h is None: continue
        x = (Vector(PT2[i]) - h).dot(m)
        if -.002 < x < .02:
            for v in Fq[j]:
                if x + .002 > dx[v]: dx[v] = x + .002; hx[v] = m
    PD = PD + hx * dx[:, None]; ghi("da loi qua quan", int((dx > 0).sum()), dx.max().round(4))
gau = np.percentile(PD[ia][:, 2], 1)
for lan in range(2):          # cạp quần ép sát người ở chỗ áo che
    Ba = cay(PD, [f for f in FD if loai[f[0]] == "ao"]); w = np.zeros(nv); dc = np.zeros_like(PD)
    for k in iq:
        h, m, _, l = Ba.find_nearest(Vector(PD[k]), .04)
        if h is None or PD[k][2] < gau + .012: continue
        g, m2, _, l2 = B_chan.find_nearest(Vector(PD[k]), .12)
        if g is not None and l2 > .003: w[k] = 1; dc[k] = np.array(g + m2 * .003) - PD[k]
    for _ in range(3): w = np.maximum(w * .9, tb(w[:, None])[:, 0]); dc = np.where(np.abs(dc).sum(1)[:, None] > 0, dc, tb(dc))
    PD = PD + dc * w[:, None] * .85
    Bq = cay(PD, [f for f in FD if loai[f[0]] == "quan"]); so = 0
    for _ in range(3):
        dd9 = np.zeros_like(PD)
        for k in ia:
            h, m, _, l = Bq.find_nearest(Vector(PD[k]), .03)
            if h is None: continue
            x = (Vector(PD[k]) - h).dot(m)
            if x < .004: dd9[k] = np.array(m) * (.004 - x); so += 1
        PD = PD + np.maximum(np.abs(dd9), np.abs(tb(dd9))) * np.sign(dd9 + tb(dd9)) * .8
    ghi("ao day khoi quan", so)
iv = list(ia)
for lan in range(5): ngoai_than(PD, iv, .0035); PD = PD + (tb(PD) - PD) * qa * (loai == "ao")[:, None]
ngoai_than(PD, iv, .0018)
bd = bpy.data.objects.new("BoDo", do.data.copy()); bd.data.vertices.foreach_set("co", PD.ravel()); bd.data.update(); sc.collection.objects.link(bd)
a = next(x for x in n.xuong if x.name in (than.parent.name, than.find_armature().name)); W = np.array(a.matrix_world); B = {b.name: (W @ np.array(b.matrix) @ np.linalg.inv(np.array(b.bone.matrix_local)) @ np.linalg.inv(W)) for b in a.pose.bones}
np.savez(RA + TF + ".npz", do=PD[doi9], nghi=P0[doi9], loai=loai[doi9], doi=doi9, ten=np.array(list(B)), M=np.stack(list(B.values())), khop=np.array([V(x) for x in B]), khop0=np.array([W[:3, :3] @ np.array(b.bone.head_local) + W[:3, 3] for b in a.pose.bones]), cha=np.array([b.parent.name if b.parent else "" for b in a.pose.bones])); ghi("luu")
# ---------------- ảnh xem thử
for o in sc.objects: o.hide_render = o not in (bd, than, ghe)
def mau(o, c): m = bpy.data.materials.new("m"); m.diffuse_color = c; o.data.materials.clear(); o.data.materials.append(m)
mau(than, (.72, .52, .42, 1)); mau(ghe, (.6, .1, .1, 1)); mau(bd, (.55, .50, .62, 1)); sc.render.engine = "BLENDER_WORKBENCH"; h = sc.display.shading; h.light = "STUDIO"; h.color_type = "MATERIAL"; h.show_cavity = True; h.background_type = "VIEWPORT"; h.background_color = (.12, .12, .13)
cm = bpy.data.objects.new("MayX", bpy.data.cameras.new("MayX")); sc.collection.objects.link(cm); sc.camera = cm; cm.data.type = "ORTHO"; cm.data.ortho_scale = 1.15; sc.render.resolution_x = sc.render.resolution_y = 800
for i, g in enumerate((0, 45, 90, 180)): r = math.radians(g); cm.location = (5 * math.sin(r), -5 * math.cos(r) - .1, .50); cm.rotation_euler = (math.pi / 2, 0, r); sc.render.filepath = RA + "%s_%d.png" % (TF, i); bpy.ops.render.render(write_still=True)
cm.data.ortho_scale = .42; cm.location = (2.5, -2.6, 3.6); cm.rotation_euler = (Vector((.12, -.24, .45)) - cm.location).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = RA + TF + "_tay.png"; bpy.ops.render.render(write_still=True)
ghi("XONG")
