# -*- coding: utf-8 -*-
# Trong Blender: xuất đầu của một người ra models/nguoi/<ten_file>/dau.glb: Da (có nét mặt), MatL/MatR (nhãn cầu xoay rời), Toc, TocToi, May (bám theo da).
# Ảnh: textures/nguoi/<ten_file>/. TEN, TEP. xuat("BaTra", "ba_tra")
exec(open("E:/gialaptrano/tools/nguoi/mat_blender.py", encoding="utf-8").read())
from mathutils.kdtree import KDTree
import shutil, re
exec(open("E:/gialaptrano/tools/nguoi/ghep_than.py", encoding="utf-8").read())
exec(open("E:/gialaptrano/tools/nguoi/ghep_dong.py", encoding="utf-8").read())


def lam_luoi(sc, ten, P, mat, uv, vl, cv, tenvl):
    """P điểm, mat danh sách (điểm, uv, số vật liệu)"""
    dung = sorted({v for f in mat for v in f[0]}); doi = {v: i for i, v in enumerate(dung)}; e = bpy.data.meshes.new(ten); e.from_pydata(P[dung].tolist(), [], [[doi[v] for v in f[0]] for f in mat])
    for t in tenvl: e.materials.append(bpy.data.materials.get(t) or bpy.data.materials.new(t))
    e.polygons.foreach_set("material_index", [f[2] for f in mat]); e.polygons.foreach_set("use_smooth", [True] * len(mat)); l = e.uv_layers.new(name="UV"); l.data.foreach_set("uv", np.concatenate([np.array(f[1]).ravel() for f in mat]))
    if cv is not None: c = e.color_attributes.new("Col", "FLOAT_COLOR", "POINT"); c.data.foreach_set("color", cv[dung].ravel())
    o = bpy.data.objects.new(ten, e); sc.collection.objects.link(o); return o, np.array(dung)


def xuat(ten, tep, kt=2048, ngoi=False, dong=()):
    sc = canh("Mat"); D2 = R + "_tam/nguoi/ra/%s/" % ten; SP = next(x for x in json.load(open(R + "tools/nguoi/dang_nguoi.json", encoding="utf-8")) if x["ten"] == ten); nen = SP.get("nen", {})
    h = nhap(D2 + "MH_%s_Head.fbx" % ten); o = [x for x in h if x.name.endswith("LOD0")][0]; g = [x for x in nhap(R + "_tam/nguoi/khung/%s_gia.fbx" % ten) if x.type == "MESH"][0]
    m = Mat(D2 + "MH_%s/head.dna" % ten); m.gan(o); F, nh = pha_tuoi(o, g); F0 = m.tinh(F, nen); goc = np.array([0, m.vi_tri("head")[1], m.vi_tri("head")[2]])
    tv = [s.name.split("_shader")[0] for s in o.material_slots]; uv = np.empty(len(o.data.loops) * 2); o.data.uv_layers[0].data.foreach_get("uv", uv); uv = uv.reshape(-1, 2); M = {}
    for p in o.data.polygons: M.setdefault(tv[p.material_index], []).append((tuple(p.vertices), uv[list(p.loop_indices)]))
    # màu điểm: r = khe nhăn (để shader tối / đỏ trong khe), g = vùng môi trong + mí
    n0 = len(F0); e = np.empty(len(o.data.edges) * 2, int); o.data.edges.foreach_get("vertices", e); e = e.reshape(-1, 2); bac = np.maximum(np.bincount(e.ravel(), minlength=n0), 1); tb = np.zeros((n0, 3)); np.add.at(tb, e[:, 0], F0[e[:, 1]]); np.add.at(tb, e[:, 1], F0[e[:, 0]]); tb /= bac[:, None]
    fa = [f[0] for f in M["head"]]; N = np.zeros((n0, 3))
    for f in fa: q = np.cross(F0[f[1]] - F0[f[0]], F0[f[2]] - F0[f[0]]); N[list(f)] += q
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-12)[:, None]; khe = np.einsum("ij,ij->i", tb - F0, N); canh_tb = np.zeros(n0); np.add.at(canh_tb, e.ravel(), np.repeat(np.linalg.norm(F0[e[:, 0]] - F0[e[:, 1]], axis=1), 2)); canh_tb /= bac; khe = np.clip(khe / np.maximum(canh_tb, 1e-5) * 3.2, 0, 1); yr = F0[nh == "teeth"][:, 1].min(); sau = np.clip(1 - (F0[:, 1] - yr - .004) / .030, 0, 1); cv = np.stack([khe, 0 * khe, sau, 0 * khe + 1], 1)
    THU = [("head", "Da"), ("cartilage", "Khoe"), ("teeth", "Rang"), ("eyelashes", "Mi"), ("eyeEdge", "NuocMat")]; mat = [(f, u, i) for i, (t, _) in enumerate(THU) for f, u in M.get(t, [])]
    if dong:          # người cử động được: gốc là dáng A, hình vải theo từng dáng
        gd = GhepDong(ten, sc, dong); lo9 = gd.dau(o, F0, [f for f, _ in M["head"]]); mat = [f for f in mat if f[2] or lo9[list(f[0])].all()]
    if ngoi:          # đầu theo dáng ngồi, bỏ phần vai ngực đã nằm trong áo
        gh = Ghep(ten, sc); PN, AN, WN = gh.lbs(o, F0); fh9 = [f for f, _ in M["head"]]; print("day ao", gh.day_ao(PN, fh9)); lo9 = gh.lo(PN, fh9, 3); mat = [f for f in mat if f[2] or lo9[list(f[0])].all()]
    da, idx = lam_luoi(sc, "Da", F0 - goc, mat, None, None, cv, [t for _, t in THU]); ma = [("MatL", "eyeLeft", "FACIAL_L_Eye"), ("MatR", "eyeRight", "FACIAL_R_Eye")]
    for tn, t, x in ma: c = m.vi_tri(x); k, _ = lam_luoi(sc, tn, F0 - c, [(f, u, 0) for f, u in M[t]], None, None, None, ["NhanCau"]); k.location = c - goc
    # tóc, lông mày: bám theo da
    K = KDTree(n0); hd = np.where(nh == "head")[0]; [K.insert(F[i], i) for i in hd]; K.balance(); K0 = KDTree(n0); [K0.insert(toa_do(o)[i], i) for i in hd]; K0.balance(); PG = toa_do(o); theo = {}
    GOCTOC = {}
    def ha_bui(P, faces, uvd):
        """búi tóc trên đỉnh -> quay ra sau đầu `bui_quay` độ (cả cụm tấm tóc, không cắt)"""
        cha = list(range(len(P)))
        def tim(a):
            while cha[a] != a: cha[a] = cha[cha[a]]; a = cha[a]
            return a
        for f in faces:
            for v in f[1:]: cha[tim(v)] = tim(f[0])
        nhom = np.array([tim(i) for i in range(len(P))]); S = F0[hd]; dinh = S[:, 2].max(); C = np.array([0, (S[S[:, 2] > dinh - .06][:, 1].min() + S[S[:, 2] > dinh - .06][:, 1].max()) / 2, dinh - .085]); bui = np.zeros(len(P), bool)
        for g in set(nhom): q = nhom == g; bui[q] = P[q][:, 2].mean() > dinh + .012 or P[q][:, 2].max() > dinh + .019
        a = -math.radians(SP["bui_quay"]); Rx = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]); Q = P.copy(); Q[bui] = (P[bui] - C) @ Rx.T + C
        hg = Rx @ np.array([0, 0, 1.]); t = (S - C); t = t[(t @ hg) / np.linalg.norm(t, axis=1) > .985]; Q[bui] += hg * (np.linalg.norm(t, axis=1).mean() - .085); print("bui", bui.sum(), len(P))
        # kéo đường chân tóc trước trán xuống `keo_tran` độ, bám đúng mặt da đầu
        k = SP.get("keo_tran", 0)
        if k:
            C2 = np.array([0, C[1], dinh - .10]); S2 = S[S[:, 2] > dinh - .16] - C2; rS = np.linalg.norm(S2, axis=1); uS = S2 / rS[:, None]; T = KDTree(len(uS)); [T.insert(u, i) for i, u in enumerate(uS)]; T.balance()
            bk = lambda u: np.array([np.mean([rS[i] for _, i, _ in T.find_n(q, 5)]) for q in u]); j = np.where(~bui)[0]; V = Q[j] - C2; r = np.linalg.norm(V, axis=1); u = V / r[:, None]; du = r - bk(u)
            w = np.clip((-u[:, 1] + .25) / .75, 0, 1) * np.clip((u[:, 2] - .05) / .45, 0, 1); g = np.radians(k) * w; y, z = u[:, 1], u[:, 2]; u2 = np.stack([u[:, 0] * (1 + .10 * w), y * np.cos(g) - z * np.sin(g), y * np.sin(g) + z * np.cos(g)], 1); u2 /= np.linalg.norm(u2, axis=1)[:, None]; Q[j] = C2 + u2 * (bk(u2) + np.maximum(du, .0008))[:, None]
        # chân tóc mọc từ da: sát da ở gốc rồi dày dần theo chiều dài sợi (tóc vuốt), không phồng như mũ
        from mathutils.bvhtree import BVHTree
        B = BVHTree.FromPolygons([Vector(v) for v in F0], [f[0] for f in M["head"]]); s = np.zeros(len(P)); rd = np.random.default_rng(5); lan = np.zeros(len(P)); goc_h = []
        for g in set(nhom):
            q = np.where(nhom == g)[0]; v = uvd[q, 1]; a, b = v.max(), v.min(); lan[q] = rd.random()
            if bui[q[0]]: s[q] = 1; continue
            go = q[v > a - .02 * (a - b + 1e-6)]; ng = q[v < b + .02 * (a - b + 1e-6)]; L = np.linalg.norm(Q[go].mean(0) - Q[ng].mean(0)) + 1e-4; s[q] = (a - v) / (a - b + 1e-6) * L
            gan = q[np.argsort(-v)][: max(4, len(q) // 3)]; h = Q[gan[-1]] - Q[go].mean(0); goc_h.append((Q[go].mean(0), h / (np.linalg.norm(h) + 1e-6)))
        for i in np.where(~bui)[0]:
            c, n, _, d = B.find_nearest(Vector(Q[i])); kc = (Vector(Q[i]) - c).dot(n); Q[i] = np.array(c + n * min(max(kc, .0003), .0004 + .0005 * lan[i] + (min(.0035 + .0040 * lan[i], .13 * s[i]) if lan[i] < .86 else .30 * max(0, s[i] - .006))))
        GOCTOC.update(s=s, lan=lan, goc=goc_h, B=B); return Q
    def cam(tep_fbx, tn, vlieu):
        x = [q for q in nhap(tep_fbx) if q.type == "MESH" and not q.name.startswith("UCX")][0]; P = toa_do(x); uu = np.empty(len(x.data.loops) * 2); (x.data.uv_layers.get("UVmap_0") or x.data.uv_layers[0]).data.foreach_get("uv", uu); uu = uu.reshape(-1, 2); W = []
        for p in P: t = K0.find_n(p, 4); w = np.array([1 / (d + 1e-4) for _, _, d in t]); W.append(([i for _, i, _ in t], w / w.sum()))
        ii = np.array([a for a, _ in W]); ww = np.array([b for _, b in W])[..., None]; P0 = P + ((F0 - PG)[ii] * ww).sum(1)
        uvd = np.zeros((len(P), 2)); uvd[[l.vertex_index for l in x.data.loops]] = uu
        if tn == "Toc0" and SP.get("bui_quay"): P0 = ha_bui(P0, [tuple(p.vertices) for p in x.data.polygons], uvd)
        k, ix = lam_luoi(sc, tn, P0 - goc, [(tuple(p.vertices), uu[list(p.loop_indices)], 0) for p in x.data.polygons], None, None, None if tn != "Toc0" or not GOCTOC else np.stack([np.clip(GOCTOC["s"] / .05, 0, 1), GOCTOC["lan"], 0 * GOCTOC["s"], 0 * GOCTOC["s"] + 1], 1), [vlieu]); theo[tn] = (k, ii[ix], ww[ix]); return k
    tk, mk = SP["toc"].replace("WI_", ""), SP["may"].replace("WI_", ""); import glob
    for j, f in enumerate(sorted(glob.glob(D2 + "toc/%s_CardsMesh_Group*_LOD%d.fbx" % (tk, SP.get("toc_lod", 0))))):
        if j in SP.get("toc_nhom", [0, 1, 2]): cam(f, "Toc%d" % j, "Toc%d" % j)
    cam(D2 + "toc/%s_CardsMesh_Group0_LOD0.fbx" % mk, "LongMay", "LongMay")
    # chân tóc sẫm trên da đầu, theo đúng chỗ có tóc
    kt = [x for x in theo if x.startswith("Toc")]; VT = np.concatenate([np.array([v.co for v in theo[x][0].data.vertices]) for x in kt]); T = KDTree(len(VT)); [T.insert(v, i) for i, v in enumerate(VT)]; T.balance(); q = da.data.color_attributes["Col"]; cl = np.empty(len(idx) * 4); q.data.foreach_get("color", cl); cl = cl.reshape(-1, 4); P = (F0 - goc)[idx]
    kc = np.array([T.find(v)[2] for v in P]); cl[:, 1] = np.where(P[:, 2] > .045, (1 - np.clip((kc - .001) / .007, 0, 1)) * np.clip((P[:, 2] - .075) / .03 + np.clip((P[:, 1] - .01) / .03, 0, 1), 0, 1) * (np.abs(P[:, 0]) < .083), 0); q.data.foreach_set("color", cl.ravel())
    e = np.empty(len(da.data.edges) * 2, int); da.data.edges.foreach_get("vertices", e); e = e.reshape(-1, 2); bb = np.maximum(np.bincount(e.ravel(), minlength=len(P)), 1); g = cl[:, 1]
    for _ in range(14): t = np.zeros(len(P)); np.add.at(t, e[:, 0], g[e[:, 1]]); np.add.at(t, e[:, 1], g[e[:, 0]]); g = .4 * g + .6 * t / bb
    cl[:, 1] = g; q.data.foreach_set("color", cl.ravel())
    # tóc con mọc trên da đầu: ghi các nét (UV) theo hướng chải, anh_mat.py vẽ ra chan_toc.png
    if GOCTOC:
        B = GOCTOC["B"]; rd = np.random.default_rng(9); fh = M["head"]; net = []; GG = [(a, b) for a, b in GOCTOC["goc"] if a[2] > goc[2] + .02]
        def uv_tai(p):
            c, n, i, d = B.find_nearest(Vector(p))
            if c is None or d > .01: return None, None
            f, u = fh[i]; best = None
            for k2 in range(1, len(f) - 1):
                A9, B9, C9 = F0[f[0]], F0[f[k2]], F0[f[k2 + 1]]; v0, v1, v2 = B9 - A9, C9 - A9, np.array(c) - A9; d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1; dn = d00 * d11 - d01 * d01 + 1e-18; y1 = (d11 * d20 - d01 * d21) / dn; z1 = (d00 * d21 - d01 * d20) / dn; x1 = 1 - y1 - z1; e9 = min(x1, y1, z1)
                if best is None or e9 > best[0]: best = (e9, x1 * np.array(u[0]) + y1 * np.array(u[k2]) + z1 * np.array(u[k2 + 1]))
            return best[1], np.array(c)
        for a, h9 in GG:
            ngang = np.cross(h9, a - np.array([0, a[1] * .3, goc[2] + .05])); ngang /= np.linalg.norm(ngang) + 1e-9
            for _ in range(int(26 * SP.get("toc_con", 1))):
                lui = rd.normal(0, .0035) - rd.exponential(.0030) * (rd.random() < .45); p = a + ngang * rd.normal(0, .0045) + h9 * lui; hh = h9 + ngang * rd.normal(0, .16); L9 = rd.uniform(.006, .017) * (1 if lui > -.004 else .55); T9 = []
                for k3 in np.linspace(0, 1, 6):
                    u9, c9 = uv_tai(p + hh * L9 * k3)
                    if u9 is None: break
                    T9.append(u9.tolist())
                if len(T9) == 6 and max(np.linalg.norm(np.diff(np.array(T9), axis=0), axis=1)) < .02: net.append([T9, round(float(rd.random()), 3), round(float(lui * 1000), 2)])
        json.dump(net, open(D2 + "net_toc.json", "w")); print("net", len(net))
    # áo tạm: vỏ phồng quanh vai ngực, cổ tim (áo thật may ở bước quần áo)
    zc = m.vi_tri("neck_01")[2]; yc = m.vi_tri("neck_01")[1]
    def co_ao(p): return p[2] < zc + .030 - .060 * np.clip((yc + .005 - p[1]) / .10, 0, 1) - .018 * max(0, 1 - abs(p[0]) / .06) * (p[1] < yc - .02)
    vai = [f for f in M["head"] if all(co_ao(F0[v]) for v in f[0])]; NN = N.copy()
    for _ in range(12): t = np.zeros_like(NN); ee = np.array([(f[0][i], f[0][(i + 1) % len(f[0])]) for f in vai for i in range(len(f[0]))]); np.add.at(t, ee[:, 0], NN[ee[:, 1]]); np.add.at(t, ee[:, 1], NN[ee[:, 0]]); t += NN; NN = t / np.maximum(np.linalg.norm(t, axis=1), 1e-9)[:, None]
    PV = F0 + NN * .0075; dm = {}
    for f in vai:
        for i in range(len(f[0])): a, b2 = f[0][i], f[0][(i + 1) % len(f[0])]; dm[(min(a, b2), max(a, b2))] = dm.get((min(a, b2), max(a, b2)), 0) + 1
    bien = np.array([k2 for k2, v in dm.items() if v == 1])           # viền cổ: là phẳng cho hết răng cưa
    for _ in range(25): t = np.zeros_like(PV); z = np.zeros(n0); np.add.at(t, bien[:, 0], PV[bien[:, 1]]); np.add.at(t, bien[:, 1], PV[bien[:, 0]]); np.add.at(z, bien.ravel(), 1); q9 = z > 0; PV[q9] = .5 * PV[q9] + .5 * t[q9] / z[q9][:, None]
    UV3 = lambda v: (PV[v, 0] * 5 + .5, (PV[v, 2] - PV[v, 1] * .6) * 5); ao, ia = lam_luoi(sc, "AoTam", PV - goc, [(f[0], [UV3(v) for v in f[0]], 0) for f in vai], None, None, None, ["AoTam"])
    md = ao.modifiers.new("d", "SOLIDIFY"); md.thickness = .004; md.offset = -1; bpy.context.view_layer.objects.active = ao; ao.select_set(True); bpy.ops.object.modifier_apply(modifier="d")
    # nét mặt
    def them(k, tn, P): s = k.shape_key_add(name=tn, from_mix=False); s.data.foreach_set("co", P.ravel())
    cong = lambda *a: {q: min(1.5, sum(x.get(q, 0) for x in a)) for x in a for q in x}
    def chuan(c):
        r = {}
        for a, b in c.items():
            for t in ([a] if a in m.d.so else [a + "L", a + "R"]): r[t] = r.get(t, 0) + b
        return r
    nn = chuan(nen); khong = []; dich = {}
    for tn, c in NET.items(): dich[tn] = m.tinh(F, {q: min(1, v) for q, v in cong(nn, chuan(c)).items()}) - F0
    for a, b in SUA: dich[a + "+" + b] = m.tinh(F, {q: min(1, v) for q, v in cong(nn, chuan(NET[a]), chuan(NET[b])).items()}) - F0 - dich[a] - dich[b]
    da.shape_key_add(name="Goc"); theo["LongMay"][0].shape_key_add(name="Goc"); do = {}
    for tn, dd in dich.items():
        z = dd[idx]; z[np.linalg.norm(z, axis=1) < 2e-5] = 0; them(da, tn, (F0 - goc)[idx] + z); do[tn] = round(float(np.linalg.norm(z, axis=1).max() * 1000), 1)
        k, ii, ww = theo["LongMay"]
        if tn.split("+")[0].rstrip("LR") in ("may_xuong", "may_trong", "may_ngoai", "nheo", "nhan_mui", "trung"): q = np.empty(len(k.data.vertices) * 3); k.data.vertices.foreach_get("co", q); them(k, tn, q.reshape(-1, 3) + (dd[ii] * ww).sum(1))
    them9 = []
    if ngoi:
        gh.xuong(); them9 = [gh.khung] + gh.lam(); kb = da.data.shape_keys.key_blocks; n9 = len(idx); q = np.empty(n9 * 3); kb[0].data.foreach_get("co", q); g0 = q.reshape(-1, 3).copy(); g1 = PN[idx] - gh.goc
        for k9 in kb: k9.data.foreach_get("co", q); k9.data.foreach_set("co", (g1 + np.einsum("nij,nj->ni", AN[idx], q.reshape(-1, 3) - g0)).ravel())
        da.data.vertices.foreach_set("co", g1.ravel()); da.data.update(); gh.gan(da, WN[idx]); dg9 = bpy.data.objects.new("DauGan", None); sc.collection.objects.link(dg9); dg9.matrix_world = Matrix(gh.z["M"][gh.so["head"]][:3, :3].tolist()).to_4x4(); them9.append(dg9); bpy.data.objects.remove(ao)
        for x in sc.objects:
            if x.name in ("MatL", "MatR", "LongMay") or x.name.startswith("Toc") and x.type == "MESH" and x.name[3:].isdigit(): x.parent = dg9
    if dong:
        gd.xuong(); them9 = [gd.khung] + gd.lam(); kb = da.data.shape_keys.key_blocks; q = np.empty(len(idx) * 3)
        for k9 in kb: k9.data.foreach_get("co", q); k9.data.foreach_set("co", (q.reshape(-1, 3) + goc).ravel())
        kb[0].data.foreach_get("co", q); da.data.vertices.foreach_set("co", q); da.data.update(); gd.gan(da, gd.WD[idx]); dg9 = bpy.data.objects.new("DauGan", None); sc.collection.objects.link(dg9); dg9.location = goc; bpy.context.view_layer.update(); them9.append(dg9); bpy.data.objects.remove(ao)
        for x in sc.objects:
            if x.name in ("MatL", "MatR", "LongMay") or x.name.startswith("Toc") and x.type == "MESH" and x.name[3:].isdigit(): x.parent = dg9
    giu = them9 + [x for x in sc.objects if x not in them9 and x.name in ("Da", "MatL", "MatR", "LongMay", "AoTam") or x.name.startswith("Toc") and x.type == "MESH" and x.name[3:].isdigit()]
    for x in list(sc.objects):
        if x not in giu: bpy.data.objects.remove(x)
    for x in sc.objects: x.select_set(True)
    tg = "dong.glb" if dong else "nguoi.glb" if ngoi else "dau.glb"; ra = R + "models/nguoi/%s/" % tep; os.makedirs(ra, exist_ok=True); tx = R + "textures/nguoi/%s/" % tep; os.makedirs(tx, exist_ok=True); bpy.context.view_layer.objects.active = da
    with contextlib.redirect_stdout(io.StringIO()): bpy.ops.export_scene.gltf(filepath=ra + tg, export_format="GLB", use_selection=True, export_materials="EXPORT", export_morph=True, export_morph_normal=True, export_try_sparse_sk=True, export_animations=False, export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
    xoay = {x: {t: [round(float(v), 3) for v in m.d.khop_dich(m.d.tin_hieu(**{x: 1}))[m.d.khop.index("FACIAL_%s_Eye" % s) * 9 + 3:][:3]] for t, s in (("L", "L"), ("R", "R"))} for x in ("eyeLookLeft", "eyeLookRight", "eyeLookUp", "eyeLookDown")}
    return {"MB": round(os.path.getsize(ra + tg) / 1e6, 1), "do_mm": do, "goc": goc.tolist(), "xoay_mat": xoay, "luoi": {x.name: len(x.data.polygons) for x in giu if x.type == "MESH"}}
