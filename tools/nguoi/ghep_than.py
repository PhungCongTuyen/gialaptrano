# -*- coding: utf-8 -*-
# Ghép đầu + thân + quần áo theo dáng đã tính (than_ngoi.py) thành một lưới có xương. xuat_mat.py gọi khi có `ngoi`.
# Tư thế ngồi là tư thế gốc của bộ xương; gốc toạ độ = khớp đầu.
from mathutils.bvhtree import BVHTree
GIU = ["pelvis", "spine_01", "spine_02", "spine_03", "spine_04", "spine_05", "neck_01", "neck_02", "head"] + [x + "_" + b for b in "lr" for x in ("clavicle", "upperarm", "lowerarm", "hand", "thigh", "calf", "foot")]


class Ghep:
    def __init__(s, ten, sc):
        z = np.load(R + "_tam/nguoi/ngoi/%s.npz" % ten); s.sc = sc; s.z = {k: z[k] for k in z.files}; s.so = {str(n): i for i, n in enumerate(z["ten"])}; s.cha = {str(n): str(c) for n, c in zip(z["ten"], z["cha"])}
        D = R + "_tam/nguoi/ra/%s/" % ten; s.goc = s.z["khop"][s.so["head"]].copy(); lod0 = lambda h: [x for x in h if x.type == "MESH" and re.search(r"LOD0(\.\d+)?$", x.name)][0]
        s.than = lod0(nhap(D + "MH_%s_Body.fbx" % ten)); s.do = lod0(nhap(D + "do.fbx"))
        d = s.do.data; doi = s.z["doi"]; n = doi.max() + 1; P = np.zeros((n, 3)); P[doi] = s.z["do"]; uv = s.uv(s.do); s.vai = {}; dau9 = np.zeros(n, int); dau9[doi[::-1]] = np.arange(len(doi))[::-1]; s.P = P; s.goc_do = dau9; co = set()
        for p in d.polygons:
            v = [int(doi[i]) for i in p.vertices]; k = tuple(sorted(v))
            if len(set(v)) == len(v) and k not in co: co.add(k); s.vai.setdefault(["", "Ao", "Quan", "Dep"][p.material_index], []).append((tuple(v), uv[list(p.loop_indices)], 0))
        s.dung_cay()
        PT, _, WT = s.lbs(s.than, toa_do(s.than)); s.PT, s.WT = PT, WT

    def uv(s, o): u = np.empty(len(o.data.loops) * 2); o.data.uv_layers[0].data.foreach_get("uv", u); return u.reshape(-1, 2)
    def dung_cay(s):
        d = {}
        for k in ("Ao", "Quan"):
            for f in s.vai[k]:
                for i in range(len(f[0])): a, b = f[0][i], f[0][(i + 1) % len(f[0])]; d[(min(a, b), max(a, b))] = d.get((min(a, b), max(a, b)), 0) + 1
        m = sorted({v for e, c in d.items() if c == 1 for v in e}); s.mep = KDTree(len(m)); [s.mep.insert(Vector(s.P[v]), v) for v in m]; s.mep.balance()
        s.cay = BVHTree.FromPolygons([tuple(x) for x in s.P], [f[0] for k in ("Ao", "Quan") for f in s.vai[k]])

    def bac(s, t, ds):          # tổ tiên gần nhất nằm trong ds
        while t and t not in ds: t = s.cha.get(t) or s.cha2.get(t, "")
        return t or "pelvis"

    def lbs(s, o, P):
        """-> điểm ở dáng ngồi, ma trận xoay từng điểm, trọng số theo xương giữ lại"""
        a = o.find_armature(); s.cha2 = {re.sub(r"\.\d+$", "", b.name): (b.parent.name if b.parent else "") for b in a.data.bones} if a else {}
        ten = [g.name for g in o.vertex_groups]; m1 = [s.so[s.bac(t, s.so)] for t in ten]; m2 = [GIU.index(s.bac(t, GIU)) for t in ten]; n = len(P); A = np.zeros((n, 4, 4)); W = np.zeros((n, len(GIU)))
        for i, v in enumerate(o.data.vertices):
            t = sum(g.weight for g in v.groups)
            for g in v.groups: A[i] += s.z["M"][m1[g.group]] * (g.weight / t); W[i, m2[g.group]] += g.weight / t
            if not v.groups: A[i] = s.z["M"][s.so["spine_05"]]; W[i, 5] = 1
        return np.einsum("nij,nj->ni", A[:, :3, :3], P) + A[:, :3, 3], A[:, :3, :3], W

    def lo(s, P, faces, no=2):
        """điểm nào nhìn thấy được từ ngoài quần áo (bắn tia ra xung quanh), nới thêm `no` vòng"""
        n = len(P); N = np.zeros((n, 3))
        for f in faces: q = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]]); N[list(f)] += q
        N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]; k = np.arange(48) + .5; z = 1 - 2 * k / 48; f9 = k * 2.399963; H = np.stack([np.sqrt(1 - z * z) * np.cos(f9), np.sqrt(1 - z * z) * np.sin(f9), z], 1); t = np.zeros(n, bool)
        for i in range(n):
            o = Vector(P[i] + N[i] * .0006)
            for h in H[(H @ N[i]) > .12]:
                if s.cay.ray_cast(o, Vector(h), .5)[0] is None: t[i] = True; break
        for _ in range(no):
            u = t.copy()
            for f in faces:
                if t[list(f)].any(): u[list(f)] = True
            t = u
        for i in range(n):          # da nằm sát dưới vải, cách mép vải hơn 3 cm: bỏ hẳn, không bao giờ lòi ra
            if t[i] and s.cay.find_nearest(Vector(P[i]), .020)[0] is not None and s.mep.find(Vector(P[i]))[2] > .016: t[i] = False
        return t

    def day_ao(s, P, faces, d=.0028):          # cổ áo không lún vào da cổ vai
        B = BVHTree.FromPolygons([tuple(x) for x in P], faces); ao = sorted({v for f in s.vai["Ao"] for v in f[0]}); k = 0; z0 = P[[v for f in faces for v in f]][:, 2].min() + .01
        for i in ao:
            if s.P[i][2] < z0 or abs(s.P[i][0]) > .105 or s.mep.find(Vector(s.P[i]))[2] > .07: continue          # chỉ quanh cổ
            h, m, _, _ = B.find_nearest(Vector(s.P[i]), .04)
            if h is not None and (Vector(s.P[i]) - h).dot(m) < d: s.P[i] = np.array(h + m * d); k += 1
        s.dung_cay(); return k

    def xuong(s):
        a = bpy.data.armatures.new("Khung"); o = bpy.data.objects.new("Khung", a); s.sc.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
        for t in GIU:
            b = a.edit_bones.new(t); p = Vector(s.z["khop"][s.so[t]] - s.goc); b.head = p; b.tail = p + Vector((0, 0, .05)); c = s.cha[t]
            if t != "pelvis": b.parent = a.edit_bones[s.bac(c, GIU)]
        bpy.ops.object.mode_set(mode="OBJECT"); s.khung = o; return o

    def gan(s, o, W):          # trọng số (tối đa 4) + gắn xương
        W = W.copy(); W[W < np.sort(W, 1)[:, -4:-3]] = 0; W /= W.sum(1)[:, None]
        for j, t in enumerate(GIU):
            i = np.where(W[:, j] > .004)[0]
            if len(i): g = o.vertex_groups.new(name=t); [g.add([int(k)], float(W[k, j]), "REPLACE") for k in i]
        o.parent = s.khung; o.modifiers.new("Khung", "ARMATURE").object = s.khung

    def toi(s, P, faces, xa=.16):          # độ tối ở nếp gấp, nách, dưới gấu: bắn tia tới vải + thân, 0 = hở, 1 = kín
        n = len(P); N = np.zeros((n, 3))
        for f in faces: q = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]]); N[list(f)] += q
        N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]; k = np.arange(96) + .5; z = 1 - 2 * k / 96; f9 = k * 2.399963; H = np.stack([np.sqrt(1 - z * z) * np.cos(f9), np.sqrt(1 - z * z) * np.sin(f9), z], 1); r = np.zeros(n)
        for i in {v for f in faces for v in f}:
            c = H @ N[i]; o = Vector(P[i] + N[i] * .0015); t = 0; w = 0
            for h, a in zip(H[c > .15], c[c > .15]):
                w += a; b = min((x for x in (s.cay.ray_cast(o, Vector(h), xa)[3], s.cay_than.ray_cast(o, Vector(h), xa)[3]) if x is not None), default=None)
                if b is not None: t += a * (1 - b / xa) ** .6
            r[i] = t / w
        return r

    def lam(s):          # thân lộ ra + quần áo
        uv = s.uv(s.than); F = [(tuple(p.vertices), uv[list(p.loop_indices)] - np.floor(uv[p.loop_indices[0]]), 0) for p in s.than.data.polygons]; t = s.lo(s.PT, [f[0] for f in F]); F = [f for f in F if t[list(f[0])].all()]; ra = []
        s.cay_than = BVHTree.FromPolygons([tuple(x) for x in s.PT], [f[0] for f in F]); cv = np.zeros((len(s.PT), 4)); cv[:, 3] = 1; cv[:, 2] = s.toi(s.PT, [f[0] for f in F]); o, ix = lam_luoi(s.sc, "Than", s.PT - s.goc, F, None, None, cv, ["DaThan"]); s.gan(o, s.WT[ix]); ra.append(o)
        _, _, WD = s.lbs(s.do, toa_do(s.do))
        for k in ("Ao", "Quan", "Dep"): t9 = s.toi(s.P, [f[0] for f in s.vai[k]]); o, ix = lam_luoi(s.sc, k, s.P - s.goc, s.vai[k], None, None, np.stack([t9, t9, t9, t9 * 0 + 1], 1), [k]); s.gan(o, WD[s.goc_do[ix]]); ra.append(o)
        return ra
