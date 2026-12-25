# ------------------------------------------------------------------ ruột nhà dân (ban_do.py nạp bằng exec): vỏ rỗng, vách ngăn, cầu thang, nội thất, đèn, điểm sinh hoạt cho NPC
NHA, DEN_NHA, RN = [], [], [None]
TUONG_T = ["tt_kem", "tt_xanh", "tt_trang", "tt_hong"]; SAN = ["san_1", "san_2", "san_3", "san_4", "san_go"]
GO_NT = ["go_canh_gian", "go_soi", "go_dinh", "go_oc_cho"]; VAI_NT = ["vai_nt_1", "vai_nt_2", "vai_nt_3", "vai_nt_4"]
class ruot:
    """đổi nhóm lưới sang phần trong nhà của dãy (tách riêng để khuất thì không vẽ)"""
    def __enter__(s): s.k = KHU[0]; KHU[0] = "nt" + LC[0][2:]
    def __exit__(s, *a): KHU[0] = s.k
class Phong_:
    """hệ toạ độ trong nhà: x tính từ tường dài kê đồ, phía kia là cầu thang; tự soi gương"""
    def __init__(s, L, guong): s.L = L; s.g = guong; s.W = L.W
    def x(s, a): return s.W - a if s.g else a
    def hop(s, a, b, *k): s.L.hop(s.x(a), s.x(b), *k)
    def va(s, a, b, *k): s.L.va(*sorted((s.x(a), s.x(b))), *k)
    def vat(s, ten, a, v, h, goc=0., k=1.): s.L.vat(ten, s.x(a), v, h, -goc if s.g else goc, k)
    def ngang(s, a, b, v0, v1, h0, h1, m, lo=()): p, q = sorted((s.x(a), s.x(b))); s.L.ngang(p, q, v0, v1, h0, h1, m, [(*sorted((s.x(o_[0]), s.x(o_[1]))), *o_[2:]) for o_ in lo])
    def cua(s, a, b, h, v, vao=1):
        """cửa phòng mở sẵn, cánh luôn dạt về phía xa cầu thang; vao = -1: mở vào phía mặt tiền"""
        p, q = sorted((s.x(a), s.x(b))); L = s.L; L.khung(p, q, h, h + 2.1, v, "khung_cua", .04, .12); w = q - p - .1; u = (p + .04) if not s.g else (q - .08); v0, v1 = (v + .12, v + .12 + w) if vao > 0 else (v - w, v); L.hop(u, u + .04, v0, v1, h + .01, h + 2.05, "cua_go"); t = v1 - .08 if vao > 0 else v0 + .08; L.hop(u - .05, u + .09, t - .06, t + .06, h + 1.0, h + 1.03, "kim_loai", False)
    def p(s, a, v, h): q = s.L.p(s.x(a), v); return [round(q[0], 2), round(h, 2), round(q[1], 2)]
    def huong(s, dx, dv):
        """góc quay mặt (rad, quanh trục đứng) theo hướng dx, dv trong nhà"""
        dx = -dx if s.g else dx; a = s.L.U; b = s.L.V; return round(math.atan2(a[0] * dx + b[0] * dv, a[1] * dx + b[1] * dv), 3)
def den_phong(P, a, v, tran_, rn, ten="den_tran"):
    P.vat(ten, a, v, tran_, 0); DEN_NHA.append(P.p(a, v, tran_ - .22) + [round(rn, 4), 0 if ten == "den_tran" else 1])
def ruot_nha(L, g, cao, mau, ben, hep, tret_):
    """tret_: có cả tầng trệt (nhà ở) hay chỉ các tầng trên cửa hàng"""
    W, D = L.W, L.D; top = g + sum(cao); q = ben or hep; P = Phong_(L, q > 0 if q else rng.random() < .5); A = "tt_kem"
    H = ([F] if tret_ else []) + [g + sum(cao[:i]) for i in range(len(cao))]; Ht = H[1:] + [top]; h0 = H[0] if H else g
    if not H: return
    mt = rng.randrange(4); A = TUONG_T[mt]; day0 = 0 if tret_ else g; xa = .30 if q else .12; xb = W - .12
    if W <= 6: su = xb - .86
    else: su = xb - 1.0
    T_ = D - .12; vs = min(5.4, T_ - 2.15 - .25 - 4.0); ve = vs + 4.0; vp = vs - 1.02; go = rng.choice(GO_NT); go2 = rng.choice(GO_NT); vi = rng.choice(VAI_NT)
    nha = {"ma": "nha_%02d" % len(NHA), "tret": tret_, "cua": P.p(W / 2, -.9, VH), "tang": [], "thang": []}
    with ruot():
        # tường biên hai lớp, tường hậu, nền
        for s_ in (0, 1):
            if (q < 0 and s_ == 0) or (q > 0 and s_ == 1): continue
            a, b, c = (0, .06, .12) if s_ == 0 else (W, W - .06, W - .12); L.hop(a, b, .2, D, day0, top, mau); L.hop(b, c, .2, T_, h0, top, A)
        L.hop(0, W, D - .06, D, day0, top, mau); L.hop(.06, W - .06, T_, D - .06, h0, top, A)
        if tret_: P.hop(xa - .1, xb, .3, T_, 0, F, SAN[mt])
        P.hop(xa - .1, xb, .2, T_, top - .16, top - .02, "tran")
        for i, h in enumerate(H):
            tr = Ht[i] - .16; c = Ht[i] - h; san = "san_go" if rng.random() < .3 and i else SAN[rng.randrange(4)]; cuoi = i == len(H) - 1; r = RN[0][i + (0 if tret_ else 1)]; tg = {"h": round(h, 2), "phong": []}
            if i:       # sàn có lỗ cầu thang
                for m, a_, b_ in ((san, h - .06, h), ("tran", h - .16, h - .06)): P.hop(xa - .1, su, .3, T_, a_, b_, m); P.hop(su, xb, .3, vs + 1.15, a_, b_, m); P.hop(su, xb, ve, T_, a_, b_, m)
                # lan can quanh lỗ thang
                P.va(su - .05, su, vs + 1.15, ve, h, h + .95); P.va(su, xb, vs + 1.10, vs + 1.15, h, h + .95); n = 15
                [P.hop(su - .035, su - .020, vs + 1.17 + (2.83) * k / n, vs + 1.185 + 2.83 * k / n, h, h + .90, "son_sat_den", False) for k in range(n + 1)]; P.hop(su - .055, su, vs + 1.12, ve, h + .90, h + .94, go, False); [P.hop(su + (xb - su) * k / 6, su + (xb - su) * k / 6 + .015, vs + 1.12, vs + 1.135, h, h + .90, "son_sat_den", False) for k in range(7)]; P.hop(su - .055, xb, vs + 1.10, vs + 1.155, h + .90, h + .94, go, False)
            if not cuoi:
                n = round(c / .185); u0, u1 = sorted((P.x(su), P.x(xb))); L.cau_thang(u0, u1, vs, h, Ht[i], 1 if P.g else -1, n, 4.0 / n); nha["thang"].append([P.p((su + xb) / 2, vs - .35, h), P.p((su + xb) / 2, ve + .30, Ht[i])])
            nau = i == 0 and tret_
            # ---- phòng trước
            if nau:
                kh = {"loai": "khach", "o": [P.p(xa, .3, h), P.p(xb, vs - .3, tr)], "diem": []}; vm = min(3.5, vs - 1.75); vg = 1.35 if vm > 3.1 else .80; so = rng.random() < .55
                P.vat("ke_tv__" + go, xa + .21, vm, h, math.pi / 2); P.va(xa, xa + .42, vm - .76, vm + .76, h, h + .5); P.vat("giay_khen__" + go, xb - .001, vm + .05, h + 1.75, -math.pi / 2)
                P.vat("sofa_ni__" + vi if so else "ghe_go", xb - (.42 if so else .42), vm, h, -math.pi / 2); P.va(xb - .84, xb, vm - .95, vm + .95, h, h + .6)
                if xb - xa > 3.0: P.vat("ban_nuoc__" + go, xb - 1.32, vm, h, math.pi / 2); P.va(xb - 1.57, xb - 1.07, vm - .5, vm + .5, h, h + .42)
                P.vat("ke_giay__" + go2, xb - .15, vg, h, -math.pi / 2); P.va(xb - .3, xb, vg - .4, vg + .4, h, h + .5); P.vat("wall_clock", xa, vm, h + 2.15, math.pi / 2); rng.random() < .6 and P.vat("cay_nho", xa + .30, 1.75 if vm > 2.9 else 1.05, h, rng.uniform(0, 6)); P.vat("quat_tran", (xa + xb) / 2, vm, tr, rng.uniform(0, 2)) if rng.random() < .6 else P.vat("quat_cay", xa + .3, min(vs - .5, vm + 1.05), h, 2.2)
                den_phong(P, (xa + xb) / 2 + (.0 if W > 9 else .55), vm - .6, tr, r[0], "den_tuyp"); kh["diem"] += [{"viec": "ngoi", "p": P.p(xb - .55, vm + e, h + .42), "huong": P.huong(-1, 0)} for e in (-.45, .45)] + [{"viec": "dung", "p": P.p((xa + xb) / 2 - .5, 1.2, h), "huong": P.huong(0, -1)}, {"viec": "xem_tv", "p": P.p(xb - .55, vm - .45, h + .42), "huong": P.huong(-1, 0)}]; tg["phong"].append(kh)
                # bếp dọc theo cầu thang
                bv = vs + 1.40; P.vat("tu_bep__" + rng.choice(["sc_kem", "sc_trang", "sc_ngoc", "go_soi"]), xa + .31, bv, h, math.pi / 2); P.va(xa, xa + .62, bv - 1.05, bv + 1.05, h, h + .9); P.vat("tu_lanh", xa + .33, bv + 1.42, h, math.pi / 2); P.va(xa, xa + .66, bv + 1.10, bv + 1.75, h, h + 1.5)
                den_phong(P, (xa + su) / 2, bv, tr, r[1]); tg["phong"].append({"loai": "bep", "o": [P.p(xa, vs, h), P.p(su, ve, tr)], "diem": [{"viec": "nau", "p": P.p(xa + .92, bv + .25, h), "huong": P.huong(-1, 0)}, {"viec": "rua_bat", "p": P.p(xa + .92, bv - .62, h), "huong": P.huong(-1, 0)}]})
                if xb - xa > 3.25: P.vat("ban_an__" + go2, su - .62, vs + .15, h, 0, .86) if False else None
            else:
                P.ngang(xa - .1, xb, vp, vp + .10, h, tr, A, [(xb - 1.80, xb - .98, h, h + 2.1)]); P.cua(xb - 1.80, xb - .98, h, vp - .01, -1); f2 = i == (1 if tret_ else 0); ngu = {"loai": "ngu", "o": [P.p(xa, .2, h), P.p(xb, vp, tr)], "diem": []}
                doi = vp > 3.0; P.vat("giuong_doi__" + rng.choice(["ga_1", "ga_2", "ga_3", "ga_4"]), xa + .82, vp - 1.06, h, 0); P.va(xa, xa + 1.63, vp - 2.1, vp, h, h + .5); P.vat("tu_ao__" + go, xb - .29, vp - 1.72 if vp > 3.35 else vp - 1.70, h, -math.pi / 2, .94); P.va(xb - .58, xb, vp - 2.3, vp - 1.12, h, h + 2.0)
                rng.random() < .5 and P.vat("quat_cay", xa + 1.9, vp - .35, h, math.pi + .6); rng.random() < .4 and P.vat("giay_khen__" + go2, xa + .001, vp - 1.0, h + 1.75, math.pi / 2)
                den_phong(P, (xa + xb) / 2, vp - 1.5, tr, r[0]); ngu["diem"] += [{"viec": "nam", "p": P.p(xa + .46 + e, vp - 1.0, h + .52), "huong": P.huong(0, -1)} for e in (0, .74)] + [{"viec": "dung_cua_so", "p": P.p((xa + xb) / 2, .75, h), "huong": P.huong(0, -1)}]; tg["phong"].append(ngu)
                # khoảng giữa cạnh cầu thang: góc thờ / góc học / phơi - ủi
                k = "tho" if cuoi else rng.choice(["hoc", "hoc", "choi"]); cv = vs + 2.1
                if k == "tho": P.vat("ban_tho__" + go, xa + .26, cv, h, math.pi / 2); P.va(xa, xa + .52, cv - .65, cv + .65, h, h + 1.1); dg = {"viec": "thap_huong", "p": P.p(xa + 1.0, cv, h), "huong": P.huong(-1, 0)}
                elif k == "hoc": P.vat("ban_hoc__" + go2, xa + .29, cv, h, math.pi / 2); P.va(xa, xa + .58, cv - .55, cv + .55, h, h + .75); P.va(xa + .60, xa + 1.02, cv - .22, cv + .20, h, h + .9); dg = {"viec": "hoc", "p": P.p(xa + .80, cv - .02, h + .45), "huong": P.huong(-1, 0)}
                else: P.vat("sofa_ni__" + rng.choice(VAI_NT), xa + .43, cv, h, math.pi / 2); P.va(xa, xa + .84, cv - .95, cv + .95, h, h + .6); dg = {"viec": "ngoi", "p": P.p(xa + .5, cv, h + .42), "huong": P.huong(1, 0)}
                den_phong(P, (xa + su) / 2, vs + 1.6, tr, r[1]); tg["phong"].append({"loai": {"tho": "phong_tho", "hoc": "goc_hoc", "choi": "sinh_hoat"}[k], "o": [P.p(xa, vp + .1, h), P.p(su, ve, tr)], "diem": [dg]})
            # ---- phòng sau
            P.ngang(xa - .1, xb, ve + .72, ve + .82, h, tr, A, [(su - .95, su - .13, h, h + 2.1)]) if T_ - ve > 2.9 else None
            vb = ve + .82 if T_ - ve > 2.9 else ve; db = T_ - vb
            if T_ - ve > 2.9: P.cua(su - .95, su - .13, h, ve + .72)
            else:       # hậu nông: ngăn buồng vệ sinh nửa bề ngang
                P.ngang(xa - .1, xa + 1.52, ve + .72, ve + .80, h, tr, A, [(xa + .64, xa + 1.40, h, h + 2.05)]); P.cua(xa + .64, xa + 1.40, h, ve + .72); a_, b_ = sorted((P.x(xa + 1.44), P.x(xa + 1.52))); L.doc_t(ve + .80, T_, a_, b_, h, tr, A)
            if T_ - ve <= 2.9 or nau:
                wv = T_ - .42; P.vat("bon_cau", xa + .45, wv - .05, h); P.va(xa + .25, xa + .65, wv - .4, wv + .3, h, h + .78); P.vat("lavabo", xa + 1.08, T_ - .30, h); sau = {"loai": "ve_sinh", "o": [P.p(xa, ve + .8, h), P.p(xa + 1.45, T_, tr)], "diem": [{"viec": "ve_sinh", "p": P.p(xa + .45, wv - .55, h), "huong": P.huong(0, 1)}]}
                P.vat("may_giat", xb - .32, T_ - .34, h, 0) if nau or rng.random() < .3 else (P.vat("tu_vai", xb - .42, T_ - .28, h, 0) if rng.random() < .6 else P.vat("cardboard_box_01", xb - .4, T_ - .4, h, .4)); P.va(xb - .62, xb, T_ - .62, T_, h, h + 1.0); den_phong(P, xa + .9, T_ - .7, tr, r[2]); tg["phong"].append(sau)
            else:
                P.vat("giuong", xa + 1.03, T_ - .80, h, math.pi / 2); P.va(xa, xa + 2.05, T_ - 1.55, T_, h, h + .55); P.vat("ban_hoc__" + go2, xb - .29, vb + .75, h, -math.pi / 2); P.va(xb - .58, xb, vb + .2, vb + 1.3, h, h + .75); den_phong(P, (xa + xb) / 2, (vb + T_) / 2, tr, r[2]); tg["phong"].append({"loai": "ngu", "o": [P.p(xa, vb, h), P.p(xb, T_, tr)], "diem": [{"viec": "nam", "p": P.p(xa + 1.0, T_ - .8, h + .5), "huong": P.huong(1, 0)}, {"viec": "hoc", "p": P.p(xb - .80, vb + .75, h + .45), "huong": P.huong(1, 0)}]})
            nha["tang"].append(tg)
    NHA.append(nha)
def tang_rn(n): return [[round(rng.random(), 4) for _ in range(3)] for _ in range(n)]
