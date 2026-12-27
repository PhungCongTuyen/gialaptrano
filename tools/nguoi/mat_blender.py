# -*- coding: utf-8 -*-
# Trong Blender: khuôn mặt MetaHuman -> lưới + hình biến dạng (nét mặt, khẩu hình) tính từ bộ cơ mặt gốc trong head.dna.
import sys, importlib, json, bmesh
exec(open("E:/gialaptrano/tools/nguoi/dang_blender.py", encoding="utf-8").read())
import numpy as np
sys.path.insert(0, R + "tools/nguoi"); import dna; importlib.reload(dna)

# ---- nét mặt: mỗi hình là một tổ hợp cơ. Tên không có L/R = cả hai bên. Hình "a+b" là phần sửa khi hai hình cùng bật (nhân hai trọng số).
def _hai(ten, **k): return {ten + s: {a + s: v for a, v in k.items()} for s in "LR"}
NET = {}
NET.update(_hai("nham", eyeBlink=1)); NET.update(_hai("nheo", eyeSquintInner=1, eyeCheekRaise=.8)); NET.update(_hai("trung", eyeWiden=1, eyeUpperLidUp=.5))
NET.update(_hai("may_xuong", browDown=1, browLateral=.6)); NET.update(_hai("may_trong", browRaiseIn=1)); NET.update(_hai("may_ngoai", browRaiseOuter=1))
NET.update({"nhin_len": {"eyeLookUp": 1}, "nhin_xuong": {"eyeLookDown": 1}, "nhin_trai": {"eyeLookLeft": 1}, "nhin_phai": {"eyeLookRight": 1}})
NET.update(_hai("cuoi", mouthCornerPull=1, noseNasolabialDeepen=.35)); NET.update(_hai("cuoi_mat", eyeCheekRaise=1, eyeSquintInner=.35)); NET.update(_hai("meu", mouthCornerDepress=1)); NET.update(_hai("cang", mouthStretch=1))
NET.update({"nhan_mui": {"noseWrinkle": 1}, "moi_tren": {"mouthUpperLipRaise": 1}, "moi_duoi": {"mouthLowerLipDepress": 1}, "bam_moi": {"mouthPressU": 1, "mouthPressD": 1, "mouthLipsPress": .6}, "cam_len": {"jawChinRaiseD": 1, "jawChinRaiseU": .6}, "ha": {"jawOpen": 1}, "ham_trai": {"jawLeft": 1}, "ham_phai": {"jawRight": 1}, "phong_ma": {"mouthCheekBlow": .8}, "nuot": {"neckSwallowPh2": 1, "neckThroatUp": .5}})
# khẩu hình tiếng Việt, tính thẳng từ cả tổ hợp cơ (đã gồm phần sửa của bộ gốc)
NET.update({
    "k_a": {"jawOpen": .62, "mouthLowerLipDepress": 0.06, "mouthUpperLipRaise": 0.34, "mouthStretch": .10, "tongueDown": 0.8, "tongueIn": 0.4},
    "k_o": {"jawOpen": .40, "mouthFunnelU": .55, "mouthFunnelD": .55, "mouthLipsPurseU": .55, "mouthLipsPurseD": .55, "mouthLipsPushU": .4, "mouthLipsPushD": .4, "tongueIn": .3},
    "k_u": {"jawOpen": .20, "mouthLipsPurseU": .95, "mouthLipsPurseD": .95, "mouthFunnelU": .30, "mouthFunnelD": .30, "mouthLipsTogetherU": .30, "mouthLipsTogetherD": .30, "mouthLipsPushU": .7, "mouthLipsPushD": .7, "tongueIn": .5},
    "k_e": {"jawOpen": .30, "mouthStretch": .34, "mouthLowerLipDepress": 0.04, "mouthUpperLipRaise": 0.36, "tongueUp": .25, "tongueIn": 0.3},
    "k_i": {"jawOpen": .10, "mouthStretch": .45, "mouthCornerPull": .28, "mouthLowerLipDepress": 0.02, "mouthUpperLipRaise": 0.32, "tongueUp": .5},
    "k_m": {"jawOpen": .06, "mouthLipsTogetherU": .75, "mouthLipsTogetherD": .75, "mouthPressU": .55, "mouthPressD": .55},
    "k_v": {"jawOpen": .12, "mouthLowerLipBite": .62, "mouthUpperLipRaise": 0.34},
    "k_l": {"jawOpen": .30, "mouthLowerLipDepress": 0.04, "mouthUpperLipRaise": 0.26, "tongueUp": .8, "tongueTipUp": .9},
    "k_s": {"jawOpen": .07, "mouthStretch": .30, "mouthLowerLipDepress": 0.1, "mouthUpperLipRaise": 0.3, "tongueUp": .4}})
SUA = [("ha", "cuoiL"), ("ha", "cuoiR"), ("nhamL", "cuoi_matL"), ("nhamR", "cuoi_matR"), ("nhamL", "nhin_xuong"), ("nhamR", "nhin_xuong"), ("nhamL", "nhin_len"), ("nhamR", "nhin_len")]


def nhap(f):
    cu = set(bpy.data.objects)
    with contextlib.redirect_stdout(io.StringIO()): bpy.ops.import_scene.fbx(filepath=f)
    bpy.context.view_layer.update(); return [o for o in bpy.data.objects if o not in cu]


def toa_do(o):
    a = np.empty(len(o.data.vertices) * 3); o.data.vertices.foreach_get("co", a); M = np.array(o.matrix_world); return a.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]


def phan(o):
    """nhãn vật liệu của từng điểm: tên nhóm"""
    ten = [s.name.split("_shader")[0] for s in o.material_slots]; r = np.zeros(len(o.data.vertices), int)
    for p in o.data.polygons:
        for v in p.vertices: r[v] = p.material_index
    return np.array(ten)[r]


def _e(d):
    x, y, z = np.radians(d).T; cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z); o = np.zeros_like(x); i = np.ones_like(x)
    X = np.stack([i, o, o, o, cx, -sx, o, sx, cx], -1).reshape(-1, 3, 3); Y = np.stack([cy, o, sy, o, i, o, -sy, o, cy], -1).reshape(-1, 3, 3); Z = np.stack([cz, -sz, o, sz, cz, o, o, o, i], -1).reshape(-1, 3, 3)
    return Z @ Y @ X


class Mat:
    """bộ cơ mặt: tính vị trí điểm cho một tổ hợp cơ"""
    def __init__(s, tep):
        s.d = dna.DNA(tep); n = len(s.d.khop); s.R0 = _e(s.d.r0); s.W0 = s.the(np.zeros(n * 9)); s.I0 = np.linalg.inv(s.W0); s.C = np.array([[.01, 0, 0], [0, 0, -.01], [0, .01, 0]]); s.Ci = np.linalg.inv(s.C)
    def the(s, r):
        r = r.reshape(-1, 9); n = len(r); L = np.zeros((n, 4, 4)); L[:, :3, :3] = s.R0 @ _e(r[:, 3:6]) * (1 + r[:, None, 6:9]); L[:, :3, 3] = s.d.t0 + r[:, :3]; L[:, 3, 3] = 1; W = L.copy()
        for i in range(n):
            p = s.d.cha[i]
            if p != i: W[i] = W[p] @ L[i]
        return W
    def vi_tri(s, ten): return s.C @ s.W0[s.d.khop.index(ten)][:3, 3]
    def gan(s, o):
        """trọng số xương của lưới"""
        so = {n: i for i, n in enumerate(s.d.khop)}; g = {x.index: so.get(x.name, -1) for x in o.vertex_groups}; I, J, V = [], [], []
        for v in o.data.vertices:
            for w in v.groups:
                j = g[w.group]
                if j >= 0 and w.weight > 1e-5: I.append(v.index); J.append(j); V.append(w.weight)
        s.I, s.J, s.V = np.array(I), np.array(J), np.array(V); t = np.zeros(len(o.data.vertices)); np.add.at(t, s.I, s.V); s.V = s.V / t[s.I]; s.n = len(t); s.thieu = int((t < 1e-4).sum())
    def tinh(s, P, co):
        """P: điểm gốc (Blender, mét) -> điểm sau khi dùng tổ hợp cơ `co`"""
        M = s.the(s.d.khop_dich(s.d.tin_hieu(**co))) @ s.I0; Q = np.c_[P @ s.Ci.T, np.ones(len(P))]; r = np.zeros((s.n, 3)); np.add.at(r, s.I, s.V[:, None] * np.einsum("nij,nj->ni", M[s.J][:, :3, :], Q[s.I])); return r @ s.C.T


def pha_tuoi(o, o_gia, k=.14, nhan=.50, lap=14):
    """lưới trẻ + phần hình khối của lưới già (k) + phần nếp nhăn nhỏ (nhan); quanh nhãn cầu và mép môi giữ nhẹ để không hở mắt"""
    A = toa_do(o); B = toa_do(o_gia); D = B - A; e = np.empty(len(o.data.edges) * 2, int); o.data.edges.foreach_get("vertices", e); e = e.reshape(-1, 2); n = len(A); bac = np.bincount(e.ravel(), minlength=n).astype(float); L = D.copy()
    for _ in range(lap):
        t = np.zeros_like(L); np.add.at(t, e[:, 0], L[e[:, 1]]); np.add.at(t, e[:, 1], L[e[:, 0]]); L = .4 * L + .6 * t / np.maximum(bac, 1)[:, None]
    nh = phan(o); mat = np.isin(nh, ["eyeLeft", "eyeRight"]); da = nh == "head"; w = np.ones(n)
    for t in ("eyeLeft", "eyeRight"):
        q = A[nh == t]; c = q.mean(0); r = np.linalg.norm(q - c, axis=1).max(); w *= np.clip((np.linalg.norm(A - c, axis=1) - r - .003) / .012, .15, 1)
    # nếp dọc giữa hai mày làm mặt lúc nào cũng cau có: chỉ giữ một phần ba
    c = (A[nh == "eyeLeft"].mean(0) + A[nh == "eyeRight"].mean(0)) / 2; q = (A - c) / np.array([.016, 1, .020]) - np.array([0, 0, .9]); w *= 1 - .88 * np.exp(-(q[:, 0] ** 2 + q[:, 2] ** 2)) * (A[:, 1] < c[1] + .02)
    ham = A[nh == "teeth"][:, 2].min() - .035; w *= np.clip((A[:, 2] - ham + .012) / .03, .22, 1)          # gân cổ: giữ nhẹ, không thì thành rãnh gắt
    return A + k * D + np.where(da, (nhan - k) * w, 0)[:, None] * (D - L), nh
