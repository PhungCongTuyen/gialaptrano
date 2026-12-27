# -*- coding: utf-8 -*-
# Đọc tệp .dna của MetaHuman (phần định nghĩa + hành vi) và tính độ dời khớp cho một nét mặt. Chỉ cần numpy.
import struct, numpy as np


class Doc:
    def __init__(s, b, p=0): s.b = b; s.p = p
    def u16(s): v = struct.unpack_from(">H", s.b, s.p)[0]; s.p += 2; return v
    def u32(s): v = struct.unpack_from(">I", s.b, s.p)[0]; s.p += 4; return v
    def vec(s, t): n = s.u32(); a = np.frombuffer(s.b, ">" + t, n, s.p); s.p += a.nbytes; return a.astype(t)
    def chu(s): n = s.u32(); v = s.b[s.p:s.p + n].decode("utf-8", "replace"); s.p += n; return v
    def ds_chu(s): return [s.chu() for _ in range(s.u32())]
    def mat(s, t): return [s.vec(t) for _ in range(s.u32())]


class DNA:
    def __init__(s, tep):
        b = open(tep, "rb").read(); assert b[:3] == b"DNA"; s.b = b; s.ver = struct.unpack_from(">HH", b, 3); n = struct.unpack_from(">I", b, 7)[0]; s.muc = {}
        for i in range(n):
            q = 11 + i * 16; s.muc[b[q:q + 4].decode()] = struct.unpack_from(">II", b, q + 8)
        d = Doc(b, s.muc["desc"][0]); s.ten = d.chu(); s.loai = (d.u16(), d.u16(), d.u16()); s.meta = [(d.chu(), d.chu()) for _ in range(d.u32())]; s.don_vi = (d.u16(), d.u16()); s.truc = (d.u16(), d.u16(), d.u16()); s.lod = d.u16()
        d = Doc(b, s.muc["defn"][0]); s.lodmap = [(d.vec("u2"), d.mat("u2")) for _ in range(4)]
        s.gui, s.raw, s.khop, s.bs, s.am, s.luoi = (d.ds_chu() for _ in range(6)); s.bsmap = (d.vec("u2"), d.vec("u2")); s.cha = d.vec("u2")
        s.t0 = np.stack([d.vec("f4") for _ in range(3)], 1); s.r0 = np.stack([d.vec("f4") for _ in range(3)], 1); s.het_defn = (d.p, sum(s.muc["defn"]))
        d = Doc(b, s.muc["bhvr"][0]); s.npsd = d.u16(); d.p += 0
        s.dk = dict(vao=d.vec("u2"), ra=d.vec("u2"), tu=d.vec("f4"), den=d.vec("f4"), doc=d.vec("f4"), cat=d.vec("f4")); s.psd = (d.vec("u2"), d.vec("u2"), d.vec("f4"))
        s.hang, s.cot = d.u16(), d.u16(); s.nhom = [dict(lod=d.vec("u2"), vao=d.vec("u2"), ra=d.vec("u2"), gt=d.vec("f4"), khop=d.vec("u2")) for _ in range(d.u32())]
        s.bsk = (d.vec("u2"), d.vec("u2"), d.vec("u2")); s.amk = dict(lod=d.vec("u2"), vao=d.vec("u2"), ra=d.vec("u2"), tu=d.vec("f4"), den=d.vec("f4"), doc=d.vec("f4"), cat=d.vec("f4")); s.het_bhvr = (d.p, sum(s.muc["bhvr"]))
        s.so = {n.split(".", 1)[1] if n.startswith("CTRL") else n: i for i, n in enumerate(s.raw)}
        for g in s.nhom: g["gt"] = g["gt"].reshape(len(g["ra"]), len(g["vao"]))

    def tin_hieu(s, **k):
        """trị số các cơ (0..1) -> véc tơ đầy đủ gồm cả tổ hợp sửa dáng (PSD)"""
        v = np.zeros(1024)          # sau cơ + PSD còn vài tín hiệu sửa cổ (RBF), để 0
        for x in ("neck_01.qw", "neck_02.qw", "head.qw"):
            if x in s.so: v[s.so[x]] = 1
        for a, b in k.items():
            for t in ([a + "L", a + "R"] if a not in s.so else [a]): v[s.so[t]] = b
        h, c, w = s.psd; o = np.ones(len(v)); co = np.zeros(len(v), bool)
        for a, b, x in zip(h, c, w): o[a] *= v[b] * x; co[a] = True
        v[co] = np.clip(o[co], 0, 1); return v

    def khop_dich(s, v):
        """-> (dời xyz cm, xoay xyz, co giãn xyz) của từng khớp"""
        r = np.zeros(s.hang)
        for g in s.nhom: r[g["ra"]] += g["gt"] @ v[g["vao"]]
        return r

    def nep(s, v):
        """trọng số các vùng nếp nhăn (ảnh động)"""
        a = s.amk; r = np.zeros(len(s.am))
        for i, o, f, t, d, c in zip(a["vao"], a["ra"], a["tu"], a["den"], a["doc"], a["cat"]):
            if f < v[i] <= t or (v[i] > t): r[o] += min(v[i], t) * d + c if v[i] > f else 0
        return np.clip(r, 0, 1)
