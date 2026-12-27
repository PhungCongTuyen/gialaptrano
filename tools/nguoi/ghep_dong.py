# -*- coding: utf-8 -*-
# Người CỬ ĐỘNG được: bộ xương gốc ở dáng A, quần áo có hình biến dạng cho từng dáng đã mô phỏng vải (than_ngoi.py: ngoi, dung, cui, buoc_l, buoc_r).
# Đặt xương đúng dáng + bật hình = đúng y vải mô phỏng; ở giữa hai dáng thì pha. Gốc toạ độ = mặt đất giữa hai chân.
_NG = ["index", "middle", "ring", "pinky"]
GIU2 = ["pelvis"] + ["spine_0%d" % i for i in range(1, 6)] + ["neck_01", "neck_02", "head"] + [x + "_" + b for b in "lr" for x in ["clavicle", "upperarm", "upperarm_twist_01", "upperarm_twist_02", "lowerarm", "lowerarm_twist_01", "lowerarm_twist_02", "hand"] + [n + "_metacarpal" for n in _NG] + ["%s_0%d" % (n, i) for n in _NG + ["thumb"] for i in (1, 2, 3)] + ["thigh", "thigh_twist_01", "thigh_twist_02", "calf", "calf_twist_01", "calf_twist_02", "foot", "ball"]]


class GhepDong(Ghep):
    def __init__(s, ten, sc, dang):
        s.sc = sc; s.D = {}; s.dang = list(dang); RA9 = R + "_tam/nguoi/ngoi/"
        for d in dang: z = np.load(RA9 + (ten if d == "ngoi" else ten + "_" + d) + ".npz"); s.D[d] = {k: z[k] for k in z.files}
        s.z = s.D[s.dang[0]]; s.so = {str(n): i for i, n in enumerate(s.z["ten"])}; s.cha = {str(n): str(c) for n, c in zip(s.z["ten"], s.z["cha"])}; s.cha2 = {}
        thieu = [g for g in GIU2 if g not in s.so]; assert not thieu, thieu
        D = R + "_tam/nguoi/ra/%s/" % ten; lod0 = lambda h: [x for x in h if x.type == "MESH" and re.search(r"LOD0(\.\d+)?$", x.name)][0]
        s.than = lod0(nhap(D + "MH_%s_Body.fbx" % ten)); s.do = lod0(nhap(D + "do.fbx")); d = s.do.data; doi = s.z["doi"]; n = doi.max() + 1
        for z in s.D.values(): assert (z["doi"] == doi).all(); P = np.zeros((n, 3)); P[doi] = z["do"]; z["P"] = P
        s.P0 = np.zeros((n, 3)); s.P0[doi] = s.z["nghi"]; uv = s.uv(s.do); s.vai = {}; s.goc_do = np.zeros(n, int); s.goc_do[doi[::-1]] = np.arange(len(doi))[::-1]; co = set()
        for p in d.polygons:
            v = [int(doi[i]) for i in p.vertices]; k = tuple(sorted(v))
            if len(set(v)) == len(v) and k not in co: co.add(k); s.vai.setdefault(["", "Ao", "Quan", "Dep"][p.material_index], []).append((tuple(v), uv[list(p.loop_indices)], 0))
        s.WV = s.ts(s.do)[s.goc_do]; s.PT = toa_do(s.than); s.WT = s.ts(s.than)

    def ts(s, o):          # trọng số theo xương giữ lại, tối đa 4
        a = o.find_armature(); s.cha2 = {re.sub(r"\.\d+$", "", b.name): (b.parent.name if b.parent else "") for b in a.data.bones} if a else {}
        m = [GIU2.index(s.bac(g.name, GIU2)) for g in o.vertex_groups]; W = np.zeros((len(o.data.vertices), len(GIU2)))
        for i, v in enumerate(o.data.vertices):
            for g in v.groups: W[i, m[g.group]] += g.weight
            if not v.groups: W[i, 5] = 1
        W[W < np.sort(W, 1)[:, -4:-3]] = 0; W[W < .004] = 0; return W / W.sum(1)[:, None]

    def ma(s, W, d): M = s.D[d]["M"][[s.so[g] for g in GIU2]]; return np.einsum("nj,jab->nab", W, M)
    def dat(s, P, W, d): A = s.ma(W, d); return np.einsum("nij,nj->ni", A[:, :3, :3], P) + A[:, :3, 3]

    def thay(s, P, W, faces, no):          # điểm da nào lộ ra ở ít nhất một dáng
        t = np.zeros(len(P), bool)
        for d in s.dang: s.P = s.D[d]["P"]; s.dung_cay(); t |= s.lo(s.dat(P, W, d), faces, no)
        return t

    def dau(s, o, F0, faces):
        s.WD = s.ts(o); dung9 = np.zeros(len(F0), bool); dung9[[v for f in faces for v in f]] = True
        for d in s.dang: s.P = s.D[d]["P"]; s.dung_cay(); print("day ao", d, s.day_ao(s.dat(F0, s.WD, d), faces)); s.D[d]["P"] = s.P
        return s.thay(F0, s.WD, faces, 3)

    def xuong(s):
        a = bpy.data.armatures.new("Khung"); o = bpy.data.objects.new("Khung", a); s.sc.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
        for t in GIU2:
            b = a.edit_bones.new(t); p = Vector(s.z["khop0"][s.so[t]]); b.head = p; b.tail = p + Vector((0, 0, .03))
            if t != "pelvis": b.parent = a.edit_bones[s.bac(s.cha[t], GIU2)]
        bpy.ops.object.mode_set(mode="OBJECT"); s.khung = o; return o

    def gan(s, o, W):
        for j, t in enumerate(GIU2):
            i = np.where(W[:, j] > 0)[0]
            if len(i): g = o.vertex_groups.new(name=t); [g.add([int(k)], float(W[k, j]), "REPLACE") for k in i]
        o.parent = s.khung; o.modifiers.new("Khung", "ARMATURE").object = s.khung

    def lam(s):
        uv = s.uv(s.than); F = [(tuple(p.vertices), uv[list(p.loop_indices)] - np.floor(uv[p.loop_indices[0]]), 0) for p in s.than.data.polygons]; t = s.thay(s.PT, s.WT, [f[0] for f in F], 2); F = [f for f in F if t[list(f[0])].all()]; ra = []
        d0 = "dung" if "dung" in s.D else s.dang[0]; Pd = s.dat(s.PT, s.WT, d0); s.P = s.D[d0]["P"]; s.dung_cay(); s.cay_than = BVHTree.FromPolygons([tuple(x) for x in Pd], [f[0] for f in F])
        cv = np.zeros((len(s.PT), 4)); cv[:, 3] = 1; cv[:, 2] = s.toi(Pd, [f[0] for f in F]); o, ix = lam_luoi(s.sc, "Than", s.PT, F, None, None, cv, ["DaThan"]); s.gan(o, s.WT[ix]); ra.append(o)
        for k in ("Ao", "Quan", "Dep"):
            t9 = s.toi(s.P, [f[0] for f in s.vai[k]]); o, ix = lam_luoi(s.sc, k, s.P0, s.vai[k], None, None, np.stack([t9, t9, t9, t9 * 0 + 1], 1), [k]); s.gan(o, s.WV[ix]); ra.append(o)
            if k == "Dep": continue
            o.shape_key_add(name="Goc")
            for d in s.dang:
                A = s.ma(s.WV[ix], d); q = np.linalg.solve(A[:, :3, :3], (s.D[d]["P"][ix] - A[:, :3, 3])[..., None])[..., 0]; dl = q - s.P0[ix]; mt = {b: s.WV[ix][:, [GIU2.index(g + "_" + b) for g in ("upperarm", "upperarm_twist_01", "upperarm_twist_02", "lowerarm", "lowerarm_twist_02")]].sum(1) for b in "lr"} if k == "Ao" else {}
                than9 = np.clip(1 - sum(mt.values()), 0, 1) if mt else np.ones(len(ix))          # tay áo tách riêng: chỉ bật khi cánh tay gần đúng dáng đã mô phỏng
                for t8, w8 in [("", than9)] + [("_t" + b, mt[b]) for b in mt]: h = o.shape_key_add(name=d + t8, from_mix=False); h.data.foreach_set("co", (s.P0[ix] + dl * w8[:, None]).ravel())
                e = np.linalg.norm(q - s.P0[ix], axis=1); print(k, d, "lech tb %.3f toi da %.3f" % (e.mean(), e.max()))
        return ra
