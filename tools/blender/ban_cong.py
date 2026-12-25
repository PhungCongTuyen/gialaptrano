# ------------------------------------------------------------------ ban công, lan can, cửa tầng trên (ban_do.py nạp bằng exec, dùng chung biến)
# Mỗi nhà một "bộ" (kiểu lan can, màu sơn, kiểu cửa, bên đặt cửa) giữ nguyên cho mọi tầng.
XA = [False]          # True: dãy nhà cuối phố chỉ nhìn xa -> bản rút gọn
LC = ["lc0"]          # nhóm lưới lan can của từng dãy nhà (tách ra để khuất thì không vẽ, xa thì giảm lưới)
class nhom:
    def __init__(s, duoi=""): s.d = duoi
    def __enter__(s): s.k = KHU[0]; KHU[0] = LC[0] + s.d if s.k == "pho" or s.k in NHA_CO_BC else s.k + s.d
    def __exit__(s, *a): KHU[0] = s.k
NHA_CO_BC = {"quan_pho", "quan_com", "tiem_vang", "quan_photo", "bida", "nha_chu_no", "linh_kien", "sieu_thi", "nha_ba_nam", "nha_cho_thue", "phong_tro"}

class Doan:
    """một đoạn lan can thẳng A -> B (toạ độ x, z); s dọc đoạn, y cao, o lệch ra phía phố"""
    def __init__(s, A, B, ra):
        s.A = A; dx, dz = B[0] - A[0], B[1] - A[1]; s.L = math.hypot(dx, dz); s.e = (dx / s.L, dz / s.L); s.n = (-s.e[1], s.e[0])
        if s.n[0] * ra[0] + s.n[1] * ra[1] < 0: s.n = (-s.n[0], -s.n[1])
    def p(s, a, y, o=0.): return (s.A[0] + s.e[0] * a + s.n[0] * o, y, s.A[1] + s.e[1] * a + s.n[1] * o)
    def thanh(s, P, w, t, m, kin=False):
        """nan dẹt chạy theo P = [(s, y[, o])]: rộng w trong mặt lan can, dày t"""
        k = len(P); v, f = [], []; P = [tuple(q) + (0.,) * (3 - len(q)) for q in P]
        for i, q in enumerate(P):
            a, b = (P[(i - 1) % k], P[(i + 1) % k]) if kin else (P[max(i - 1, 0)], P[min(i + 1, k - 1)])
            tx, ty = b[0] - a[0], b[1] - a[1]; l = math.hypot(tx, ty) or 1; nx, ny = -ty / l * w / 2, tx / l * w / 2
            if 0 < i < k - 1 or kin:      # giữ bề rộng ở góc gãy
                ux, uy = q[0] - a[0], q[1] - a[1]; lu = math.hypot(ux, uy) or 1; c = abs((-uy * -ty + ux * tx) / lu / l); g = 1 / max(.6, c); nx *= g; ny *= g
            v += [s.p(q[0] + nx, q[1] + ny, q[2] + t / 2), s.p(q[0] - nx, q[1] - ny, q[2] + t / 2), s.p(q[0] - nx, q[1] - ny, q[2] - t / 2), s.p(q[0] + nx, q[1] + ny, q[2] - t / 2)]
        for i in range(k if kin else k - 1): j = (i + 1) % k; f += [(i * 4 + c, i * 4 + (c + 1) % 4, j * 4 + (c + 1) % 4, j * 4 + c) for c in range(4)]
        if not kin: f += [(0, 1, 2, 3), (4 * k - 4, 4 * k - 3, 4 * k - 2, 4 * k - 1)]
        _them(MESH, (KHU[0], m), v, f)
    def khoi(s, a, b, y0, y1, o0, o1, m): tam8([s.p(q, y, o) for q in (a, b) for y in (y0, y1) for o in (o0, o1)], m)
    def dung_(s, x, y0, y1, m, w=.012): s.thanh([(x, y0), (x, y1)], w, w, m)
    def tron_(s, x, y, r, m, w=.010, n=12): s.thanh([(x + r * math.cos(2 * math.pi * i / n), y + r * math.sin(2 * math.pi * i / n)) for i in range(n)], w, .010, m, True)
    def con_tien(s, x, y0, y1, m, r=.055, n=10):
        H = y1 - y0; v = []; X = [(.95, 0), (.95, .06), (.55, .10), (.50, .14), (.92, .26), (1.0, .34), (.80, .48), (.48, .66), (.42, .76), (.62, .80), (.45, .84), (.85, .92), (.95, .94), (.95, 1)]
        for a, b in X: v += [s.p(x + r * a * math.cos(2 * math.pi * i / n), y0 + H * b, r * a * math.sin(2 * math.pi * i / n)) for i in range(n)]
        _them(MESH, (KHU[0], m), v, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(X) - 1) for j in range(n)])

def chia_k(L_, d):
    """số khoang bằng nhau gần bằng d"""
    n = max(1, round(L_ / d)); return n, L_ / n
def ke_xoan(D, x0, x1, y0, y1, m):
    """một nan uốn chữ S, hai đầu cuộn tròn"""
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; r = abs(x1 - x0) * .36; dau = 1 if x1 > x0 else -1; Q = []; ox, oy = x0 + dau * (r + .006), y1 - r - .008
    for i in range(17):
        t = i / 16; g = math.radians(-60 + 510 * (1 - t)); q = r * (.22 + .78 * t); Q.append((ox + dau * -q * math.cos(g) * -1, oy + q * math.sin(g)))
    Q = Q[:]; Q = Q + [(cx, cy)] + [(2 * cx - a, 2 * cy - b) for a, b in reversed(Q)]; D.thanh(Q, .009, .014, m)

def _vong(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .118); r = w / 2; D.thanh([(a, y1 - 2 * r - .004), (b, y1 - 2 * r - .004)], .012, .02, m); D.thanh([(a, y0 + 2 * r + .004), (b, y0 + 2 * r + .004)], .012, .02, m)
    for i in range(n): x = a + w * (i + .5); D.tron_(x, y1 - r, r - .002, m); D.tron_(x, y0 + r, r - .002, m); i and D.dung_(a + w * i, y0 + 2 * r, y1 - 2 * r, m)
def _xoan(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .46); yt = y1 - .13; D.thanh([(a, yt), (b, yt)], .012, .02, m); k, ww = chia_k(b - a, .13)
    for i in range(k): D.tron_(a + ww * (i + .5), (yt + y1) / 2, .052, m, .009, 10)
    for i in range(n):
        x = a + w * i; c = x + w / 2; i and D.dung_(x, y0, yt, m); D.dung_(c, y0, yt, m, .010)
        ke_xoan(D, c - .006, x + .01, y0 + .02, yt - .01, m); ke_xoan(D, c + .006, x + w - .01, y0 + .02, yt - .01, m)
def _thoi(D, a, b, y0, y1, m):
    H = y1 - y0; n, w = chia_k(b - a, .17); k = max(2, round(H / (w * 1.25))); q = H / k
    for d_ in (1, -1):
        for i in range(-k, n + k + 1):
            P = []       # đường chéo đi từ đáy lên, cắt theo khung
            x, y = a + i * w, y0; X = x + d_ * k * w
            t0, t1 = 0., 1.
            for lo_, hi in ((a, b),):
                e = X - x; ta, tb = sorted(((lo_ - x) / e, (hi - x) / e)); t0, t1 = max(t0, ta), min(t1, tb)
            if t1 - t0 > .02: D.thanh([(x + (X - x) * t0, y0 + H * t0, .004 * d_), (x + (X - x) * t1, y0 + H * t1, .004 * d_)], .010, .008, m)
    for i in range(n + 1):
        for j in range(1, k, 2): D.khoi(max(a, a + i * w - .016), min(b, a + i * w + .016), y0 + j * q - .016, y0 + j * q + .016, -.008, .012, m) if (j % 2) == 0 or True else None
def _vay(D, a, b, y0, y1, m):
    H = y1 - y0; n, w = chia_k(b - a, .28); k = max(3, round(H / (w * .5))); q = H / k; r = w / 2
    for j in range(k):
        for i in range(n + (j % 2)):
            c = a + w * (i + .5) - (r if j % 2 else 0); P = [(c + r * math.cos(math.pi * t / 8), y0 + q * j + q * math.sin(math.pi * t / 8)) for t in range(9)]; P = [p for p in P if a - .001 <= p[0] <= b + .001]
            len(P) > 1 and D.thanh(P, .010, .012, m)
        j and D.thanh([(a, y0 + q * j), (b, y0 + q * j)], .006, .008, m)
def _hoi(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .52); H = y1 - y0
    for i in range(n):
        x = a + w * i; i and D.dung_(x, y0, y1, m, .014); e, g = w * .17, H * .15; C = lambda u, v: [(x + u, y0 + v), (x + w - u, y0 + v), (x + w - u, y1 - v), (x + u, y1 - v)]
        D.thanh(C(e, g), .011, .012, m, True); D.thanh(C(e * 2, g * 2.1), .011, .012, m, True)
        for s_ in (0, 1): X = x + (w - 2 * e * 0 if s_ else 0); D.thanh([(X, (y0 + y1) / 2), (X + (e if not s_ else -e), (y0 + y1) / 2)], .011, .012, m); Y = y1 if s_ else y0; D.thanh([(x + w / 2, Y), (x + w / 2, Y + (-g * 2.1 if s_ else g * 2.1))], .011, .012, m)
def _chu_thap(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .62); cy = (y0 + y1) / 2
    for i in range(n):
        x = a + w * i; c = x + w / 2; r = .105; i and D.dung_(x, y0, y1, m, .016); D.tron_(c, cy, r, m, .011, 16); D.tron_(c, cy, r * .55, m, .009, 12)
        for sx in (-1, 1):
            for sy in (-1, 1): ux, uy = sx * w / 2, sy * (y1 - y0) / 2; l = math.hypot(ux, uy); D.thanh([(c + ux / l * r, cy + uy / l * r), (c + ux, cy + uy)], .011, .012, m)
            D.thanh([(c + sx * r, cy), (c + sx * w / 2, cy)], .010, .010, m)
def _tia(D, a, b, y0, y1, m):
    """mặt trời mọc: cung nửa vòng tròn và các tia, kiểu lan can thập niên 90"""
    n, w = chia_k(b - a, .92); H = y1 - y0
    for i in range(n):
        x = a + w * i; c = x + w / 2; i and D.dung_(x, y0, y1, m, .016)
        for r in (.10, .25): D.thanh([(c + r * math.cos(math.pi * t / 12), y0 + r * math.sin(math.pi * t / 12)) for t in range(13)], .011, .012, m)
        for t in range(1, 12): g = math.pi * t / 12; e = (math.cos(g), math.sin(g)); q = min(w / 2 / max(1e-6, abs(e[0])), H / max(1e-6, e[1])); D.thanh([(c + e[0] * .10, y0 + e[1] * .10), (c + e[0] * q, y0 + e[1] * q)], .010, .010, m)
def _bung(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .115); O = [(0, 0), (.06, .075), (.18, .125), (.34, .130), (.50, .085), (.64, .030), (.78, .004), (1, 0)]; H = y1 - y0
    for i in range(n + 1): x = min(b, a + w * i); D.thanh([(x + 1e-6 * k, y0 + H * t, o) for k, (t, o) in enumerate(O)], .012, .012, m)
    D.thanh([(a, y0 + H * .30, .137), (b, y0 + H * .30, .137)], .016, .006, m); D.thanh([(a, y0 + H * .72, .012), (b, y0 + H * .72, .012)], .016, .006, m)
def _song(D, a, b, y0, y1, m):
    n, w = chia_k(b - a, .11)
    for i in range(n + 1): D.dung_(min(b, a + w * i), y0, y1, m, .014)
    for t in (.33, .66): D.thanh([(a, y0 + (y1 - y0) * t), (b, y0 + (y1 - y0) * t)], .022, .005, m)
    for i in range(1, n, 2): x = a + w * i; y = y0 + (y1 - y0) * .5; D.thanh([(x, y - .045), (x + .022, y), (x, y + .045), (x - .022, y)], .010, .016, m, True)
SAT_KIEU = {"vong": _vong, "xoan": _xoan, "thoi": _thoi, "vay": _vay, "hoi": _hoi, "chu_thap": _chu_thap, "tia": _tia, "bung": _bung, "song": _song}
SAT_MAU = ["son_sat_den", "son_sat_den", "son_sat_xanh", "son_sat_xanh", "son_sat_trang", "son_sat_nau", "sat"]
def lan_can(D, h, kieu, m, mau, dau=(1, 1)):
    """dựng một đoạn lan can trên gờ; dau = có trụ ở đầu A, B"""
    y0, y1 = h + .10, h + .97; W = D.L
    if XA[0]:
        if kieu in ("dac", "con_tien", "gach_hoa"): D.khoi(0, W, h, h + .9, -.05, .05, mau); return
        n, w = chia_k(W, .19); [D.dung_(w * i, h + .05, h + .95, "sat", .018) for i in range(n + 1)]; D.khoi(0, W, h + .95, h + .99, -.02, .02, "sat"); return
    if kieu in SAT_KIEU:
        if W < .25: return
        k, w = chia_k(W, 2.1) if W > 2.6 else (1, W); D.khoi(0, W, y1, y1 + .028, -.024, .024, m); D.khoi(0, W, y1 - .035, y1 - .022, -.012, .012, m); D.khoi(0, W, y0, y0 + .016, -.012, .012, m)
        for i in range(k + 1):
            if (i == 0 and not dau[0]) or (i == k and not dau[1]): continue
            x = w * i; D.khoi(x - .017, x + .017, h, y1, -.017, .017, m); D.khoi(x - .04, x + .04, h + .075, h + .082, -.035, .035, m)
        for i in range(k): SAT_KIEU[kieu](D, w * i + .017, w * (i + 1) - .017, y0 + .016, y1 - .035, m)
    elif kieu in ("ngang", "kinh"):
        k, w = chia_k(W, 1.05); m = "inox"
        with nhom("m"):
            ong([D.p(-.02, y1), D.p(W + .02, y1)], .026, m, 12)
            for i in range(k + 1):
                if (i == 0 and not dau[0]) or (i == k and not dau[1]): continue
                a = D.p(w * i, 0); tru(a[0], a[2], h, y1, .021, m, 12); tru(a[0], a[2], h + .078, h + .09, .045, m, 14)
            if kieu == "ngang": [ong([D.p(0, y0 + .03 + j * .145), D.p(W, y0 + .03 + j * .145)], .009, m, 8) for j in range(6)]
        if kieu == "kinh": [D.khoi(w * i + .05, w * (i + 1) - .05, y0 + .02, y1 - .07, -.005, .005, "kinh") for i in range(k)]; [D.khoi(w * i + q0, w * i + q1, y0 + e - .02, y0 + e + .02, -.012, .012, m) for i in range(k) for e in (.12, .68) for q0, q1 in ((.02, .07), (w - .07, w - .02))]
    elif kieu == "con_tien":
        with nhom("m"): n, w = chia_k(W - .1, .185); [D.con_tien(.05 + w * (i + .5), h + .16, h + .80, "phao") for i in range(n)]
        D.khoi(-.07, W + .07, h + .08, h + .16, -.075, .075, "phao"); D.khoi(-.07, W + .07, h + .80, h + .85, -.075, .075, "phao"); D.khoi(-.10, W + .10, h + .85, h + .93, -.10, .10, "phao")
        for x, q in ((0, dau[0]), (W, dau[1])) + (((W / 2, 1),) if W > 3 else ()): q and (D.khoi(x - .085, x + .085, h, h + .97, -.085, .085, mau), D.khoi(x - .12, x + .12, h + .97, h + 1.01, -.12, .12, "phao"), D.khoi(x - .07, x + .07, h + 1.01, h + 1.05, -.07, .07, "phao"))
    elif kieu == "gach_hoa":
        k, w = chia_k(W, .215); r = 3; q = .215; D.khoi(0, W, h, h + .13, -.05, .05, mau); y = h + .13
        for i in range(k):
            for j in range(r):
                x, z = w * i, y + q * j; C = lambda e: [(x + e, z + e), (x + w - e, z + e), (x + w - e, z + q - e), (x + e, z + q - e)]; D.thanh(C(.012), .024, .085, "phao", True); c, d_ = x + w / 2, z + q / 2
                if W and (LC_HOA[0] == 0): D.thanh([(c - w * .42, d_), (c, d_ + q * .42), (c + w * .42, d_), (c, d_ - q * .42)], .022, .07, "phao", True)
                elif LC_HOA[0] == 1: [D.thanh([(x + sx * w + (-1 if sx else 1) * w * .46 * math.sin(math.pi / 2 * t / 5), z + sy * q + (-1 if sy else 1) * q * .46 * math.cos(math.pi / 2 * t / 5)) for t in range(6)], .020, .07, "phao") for sx in (0, 1) for sy in (0, 1)]
                else: D.thanh([(c, z + .02), (c, z + q - .02)], .020, .07, "phao"); D.thanh([(x + .02, d_), (x + w - .02, d_)], .020, .07, "phao")
        y += q * r; D.khoi(-.05, W + .05, y, y + .09, -.085, .085, "phao")
        for x, u in ((0, dau[0]), (W, dau[1])): u and D.khoi(x - .07, x + .07, h, y, -.07, .07, mau)
    elif kieu == "nua":
        D.khoi(-.05, W + .05, h, h + .42, -.05, .05, mau); D.khoi(-.08, W + .08, h + .42, h + .47, -.08, .08, "phao"); n, w = chia_k(W, .12); D.khoi(0, W, h + .96, h + .99, -.025, .025, m); D.khoi(0, W, h + .80, h + .815, -.01, .01, m)
        [D.dung_(w * i, h + .47, h + .96, m, .014) for i in range(n + 1)]; [D.tron_(w * (i + .5), h + .8875, .052, m, .009, 10) for i in range(n)]
    else:            # "dac": lan can xây đặc, có gờ chỉ và lỗ thoáng
        D.khoi(-.05, W + .05, h, h + .86, -.05, .05, mau); D.khoi(-.09, W + .09, h + .86, h + .93, -.09, .09, "phao"); D.khoi(-.065, W + .065, h + .80, h + .86, -.065, .065, "phao")
        k, w = chia_k(W, 1.0)
        for i in range(k if W > .9 else 0):
            a, b = w * i + .14, w * (i + 1) - .14; D.thanh([(a, h + .20, .055), (b, h + .20, .055), (b, h + .70, .055), (a, h + .70, .055)], .035, .03, "phao", True); D.khoi(a + .12, b - .12, h + .33, h + .57, .045, .062, "phao")
LC_HOA = [0]

def ban_cong(L, h, c, B, mau, r=.9, q=0, Ls=0., chuong=False, son=True, do=True, phoi=False):
    """sàn, gờ chỉ, con sơn, lan can, đồ lặt vặt. q = ±1: vòng sang mặt bên thêm Ls mét"""
    W = L.W; u0, u1 = (-r if q < 0 else .05), (W + r if q > 0 else W - .05); kieu, m = B["lan_can"], B["mau_sat"]; e = .06
    def san(d_, h0, h1, vl_="phao"):
        L.hop(u0 - d_ * (q < 0), u1 + d_ * (q > 0), -r - d_, 0, h0, h1, vl_, False)
        if q: L.hop(*((u0 - d_, 0) if q < 0 else (W, u1 + d_)), 0, Ls + d_, h0, h1, vl_, False)
    san(0, h - .12, h - .004); san(.035, h - .055, h - .012)
    if XA[0]:
        with nhom(): P = [L.p(u0 + .04, 0), L.p(u0 + .04, -r + .05), L.p(u1 - .04, -r + .05), L.p(u1 - .04, 0)]; [lan_can(Doan(P[i], P[i + 1], ra), h, kieu, m, mau) for i, ra in enumerate(((-L.U[0], -L.U[1]), (-L.V[0], -L.V[1]), L.U))]
        return
    san(-.05, h - .165, h - .12); L.hop(max(u0, 0) + .1, min(u1, W) - .1, -r + .1, 0, h - .004, h + .004, "gach_nen", False)
    if son:            # con sơn đỡ sàn
        n = 2 if W < 5 else 3; g = (W - .9) / (n - 1)
        for i in range(n):
            x = .45 + g * i; [L.hop(x - .07, x + .07, -v, 0, h - .165 - t1, h - .165 - t0, "phao", False) for v, t0, t1 in ((r * .74, 0, .07), (r * .52, .07, .15), (r * .30, .15, .25))]
    # gờ chân + lan can chạy theo mép
    P = [(u0 + e, 0), (u0 + e, -r + e), (u1 - e, -r + e), (u1 - e, 0)]; ra = [(-L.U[0], -L.U[1]), (-L.V[0], -L.V[1]), L.U]
    if q > 0: P = P[:3] + [(u1 - e, Ls - e), (W, Ls - e)]; ra = ra + [L.V]
    if q < 0: P = [(0, Ls - e), (u0 + e, Ls - e)] + P[1:]; ra = [L.V] + ra
    for i in range(len(P) - 1):
        (a, b), (c_, d_) = P[i], P[i + 1]; L.hop(min(a, c_) - .055, max(a, c_) + .055, min(b, d_) - .055, max(b, d_) + .055, h - .01, h + .075, "phao", False)
        with nhom(): lan_can(Doan(L.p(a, b), L.p(c_, d_), ra[i]), h, kieu, m, mau, (i > 0, True) if i < len(P) - 2 else (i == 0, False))
    # ống thoát nước mưa thò ra ngoài
    for x in ((W * .5,) if W < 5 else (W * .25, W * .75)): a, b = L.p(x, -r + .2), L.p(x, -r - .14); ong([(a[0], h - .10, a[1]), (b[0], h - .115, b[1])], .021, "nhua", 8)
    if chuong and kieu in SAT_KIEU:      # chuồng cọp: hàn song kín lên tới trần
        with nhom():
            for i in range(len(P) - 1):
                D = Doan(L.p(*P[i]), L.p(*P[i + 1]), ra[i]); n, w = chia_k(D.L, .125); [D.dung_(w * j, h + .99, h + c - .16, m, .012) for j in range(n + 1)]
                for y in (1.45, 2.0, 2.55): D.khoi(0, D.L, h + y, h + y + .022, -.008, .010, m)
                for y in (c - .18,): D.khoi(0, D.L, h + y, h + y + .03, -.018, .018, m)
    if not do: return
    trai = rng.random() < .5
    for i in range(rng.choice([0, 1, 2, 2, 3, 4])): x = (.32 + i * .36) if trai else (W - .32 - i * .36); .25 < x < W - .25 and cay_chau(*(lambda k: (k[0], h + .004, k[1]))(L.p(x + rng.uniform(-.05, .05), -r + .27)))
    if phoi: phoi_do(L, .35, W - .35, -r * .52, h + 2.12, c)
PHOI = {"ao_thun": ("do", "xanh", "den", "trang", "xam", "vang", "reu", "hong"), "ao_thun_in": ("den", "trang", "xanh", "do"), "ao_so_mi": ("ke", "caro", "caro2", "trang", "hoa"), "ao_ba_lo": ("",), "quan_dai": ("jean", "kaki", "den", "hoa"), "quan_dui": ("kaki", "den", "hoa", "caro"), "khan_tam": ("hong", "xanh", "vang")}
def phoi_do(L, u0, u1, v, y, c):
    """giàn phơi: sào inox treo cáp; áo treo móc xoay chéo (chiếm ít chỗ), quần và khăn kẹp dọc sào"""
    KG = {"ao_thun": .17, "ao_thun_in": .17, "ao_so_mi": .19, "ao_ba_lo": .16}; KN = {"quan_dai": .50, "quan_dui": .44, "khan_tam": .62}
    with nhom("m"):
        a, b = L.p(u0, v), L.p(u1, v); ong([(a[0], y, a[1]), (b[0], y, b[1])], .0115, "inox", 10)
        for u in (u0 + .15, u1 - .15): p = L.p(u, v); ong([(p[0], y, p[1]), (p[0], y + .85, p[1])], .0022, "inox", 5); q0, q1 = L.p(u - .012, v), L.p(u + .012, v); ong([(q0[0], y, q0[1]), (q1[0], y, q1[1])], .0165, "nhua", 10)
        for u in (u0, u1): q0, q1 = L.p(u - .012, v), L.p(u + .012, v); ong([(q0[0], y, q0[1]), (q1[0], y, q1[1])], .0145, "nhua", 10)
    x = u0 + rng.uniform(.22, .34); ds = ["ao_thun"] * 5 + ["ao_thun_in"] + ["ao_so_mi"] * 3 + ["ao_ba_lo"] * 2 + ["quan_dai"] * 2 + ["quan_dui"] * 2 + ["khan_tam"] * 2; truoc = None; nghieng = rng.choice((-1, 1)) * rng.uniform(.75, 1.05); tat = False
    while x < u1 - .20:
        k = rng.choice(ds); ds.remove(k); m = rng.choice(PHOI[k]); ten = k + ("_" + m if m else "")
        if k in KG:
            if truoc == "n": x += .20
            if x > u1 - .18: break
            g = nghieng + rng.uniform(-.16, .16); L.vat("moc_treo", x, v, y, math.pi / 2); L.vat(ten, x, v, y - .066, g + (math.pi if rng.random() < .25 else 0), 1 if rng.random() < .8 else .72); x += KG[k] * rng.uniform(.95, 1.5); truoc = "g"
        else:
            w = KN[k]; x += .16 if truoc == "g" else .04
            if x + w > u1 - .06: break
            L.vat(ten, x + w / 2, v, y - (.012 if k != "khan_tam" else 0), 0 if rng.random() < .7 else math.pi); x += w + .05; truoc = "n"
        if not tat and rng.random() < .12 and x + .4 < u1: L.vat("moc_treo", x + .18, v, y, math.pi / 2); L.vat("moc_tat", x + .18, v, y - .062, rng.uniform(0, 3)); x += .42; tat = True; truoc = "g"
        if rng.random() < .10 or not ds: break

# ---- cửa tầng trên
def canh_chop(L, a, b, c, d_, v, m):
    """cánh cửa chớp gỗ: khung + nan nghiêng"""
    w = .055; L.hop(a, a + w, v, v + .035, c, d_, m, False); L.hop(b - w, b, v, v + .035, c, d_, m, False)
    if XA[0]: L.hop(a + w, b - w, v + .008, v + .03, c, d_, m, False); return
    D3 = [c, c + (d_ - c) * .42, d_ - w] if d_ - c > 1.7 else [c, d_ - w]
    for y in D3: L.hop(a + w, b - w, v, v + .035, y, y + w * (1.6 if y == c else 1), m, False)
    L.hop(a + w, b - w, v + .026, v + .032, c + w, d_ - w, m, False)
    for y0, y1 in zip(D3[:-1], D3[1:]):
        y0 += w * (1.6 if y0 == c else 1); n = max(2, round((y1 - y0) / .058)); g = (y1 - y0) / n
        for i in range(n): L.doc(a + w, b - w, v + .003, v + .026, y0 + g * i + .012, y0 + g * (i + 1), .008, m)
CUA = []            # cánh cửa có bản lề -> map/cua_so.json (scripts/cua_so.gd đóng mở theo giờ)
KC = ["chop", "chop_kinh", "pano", "kinh3", "kinh_o", "kinh_cung", "kinh_thoi", "van", "nhom", "sat", "truot", "hat"]
SON_CUA = ["sc_la", "sc_ngoc", "sc_lam", "sc_nau", "sc_kem", "sc_trang", "sc_xam", "go_canh_gian", "go_soi", "go_dinh", "go_oc_cho"]; NHOM_CUA = ["nhom_trang", "nhom_xam", "nhom_nau"]
TUI_K, TUI_S = [], []
def rut(tui, ds):
    if not tui: tui.extend(ds); rng.shuffle(tui)
    return tui.pop()
def goc_mo(w, cho, chan=None):
    """góc mở ban ngày (rad) của một cánh rộng w; cho = chỗ trống dọc tường; chan = chỉ được thò ra ngoài chừng này mét"""
    xa = math.acos(-max(0., min(.985, cho / w))) if cho < w else math.radians(168); k = rng.random(); g = xa * rng.uniform(.93, 1) if k < .35 else rng.uniform(math.radians(62), max(math.radians(64), xa)) if k < .82 else math.radians(rng.uniform(42, 62))
    if chan and w * math.sin(g) > chan:
        n = math.asin(min(1, chan / w)); g = math.pi - n * rng.uniform(.4, 1) if xa > math.pi - n else n * rng.uniform(.85, 1)
    return g
def cua_tren(L, a, b, c, d_, B, di=False, cho=(.3, .3), chan=None, phong=True, be=None, lui=0., rn=None):
    """một ô cửa (đi / sổ): khung, hoa sắt, phòng giả phía sau, cánh có bản lề. cho = khoảng tường trống hai bên"""
    k = B["kieu_cua"]; k = {"truot": "nhom", "hat": "nhom", "van": "pano", "sat": "kinh3"}.get(k, k) if di else k; nh = k in ("nhom", "truot", "hat"); m = B["mau_nhom"] if nh else B["mau_cua"]
    if not di and phong: L.hop(a - .07, b + .07, -.07, .02, c - .06, c, "phao", False)
    if XA[0]:
        L.hop(a, b, .2, .22, c, d_, "kinh_toi", False); L.khung(a, b, c, d_, .04, m, .05, .12); g = (a + b) / 2; w = (b - a) / 2 - .03
        if nh or k.startswith("kinh"): L.hop(g - .03, g + .03, .07, .12, c, d_ - .05, m, False); L.hop(a, b, .07, .12, (c + d_) / 2, (c + d_) / 2 + .04, m, False)
        elif rng.random() < .3: L.hop(a + .05, b - .05, .06, .09, c, d_ - .05, m, False)
        else: [L.hop(x, x + w, -.05, -.015, c + .02, d_ - .04, m, False) for x in (a - w * .96, b - w * .04)]
        return
    if phong: L.khung(a, b, c, d_, .0, m, .05, .15); di or L.hop(a, b, .0, .15, c, c + .05, m, False)
    g0 = math.atan2(-L.V[0], -L.V[1]); y0 = c + (.012 if di else .05); H = d_ - .05 - y0; w = (b - a - .10) / 2; C = []; gm = rng.uniform(5.3, 7.6); gd = rng.uniform(17.6, 22.6) if rng.random() < .75 else rng.uniform(16.5, 18.5); dem = rng.random() < .45; mo_ngay = not di or rng.random() < .6
    P = lambda u, v, y: [round(q, 3) for q in (L.p(u, v + lui)[0], y, L.p(u, v + lui)[1])]
    def them_c(ten, p, sx, sy, ben, che, mo): C.append({"m": ten, "p": p, "sx": round(sx, 3), "sy": round(sy, 3), "ben": ben, "che": che, "mo": round(mo, 3), "dem": round(mo * rng.uniform(.25, 1) if dem else 0, 3)})
    if k == "truot":
        t = rng.choice((-1, 1)); q = w + .02; x0, x1 = (a + .05 + q / 2, b - .05 - q / 2) if t > 0 else (b - .05 - q / 2, a + .05 + q / 2); them_c("cs_truot", P(x1, .095, y0), q / .64, H / 1.30, 1, "truot", 0); them_c("cs_truot", P(x0, .062, y0), q / .64, H / 1.30, t, "truot", rng.uniform(.45, .97) * (q - .05))
    elif k == "hat":
        n = 2 if b - a > 1.15 else 1; q = (b - a - .10) / n; [them_c("cs_hat", P(a + .05 + q * (i + .5), .02, d_ - .05), q, H / 1.30, 1, "hat", math.radians(rng.uniform(16, 44))) for i in range(n)]; n == 2 and L.hop((a + b) / 2 - .02, (a + b) / 2 + .02, .03, .12, c, d_ - .05, m, False)
    else:
        W0, H0, tt = (.55, 2.18, "cd_") if di else (.60, 1.30, "cs_"); mot = rng.random() < .12      # đôi khi chỉ mở một cánh
        for i, (t, x, s) in enumerate((("t", a + .05, 1), ("p", b - .05, -1))): them_c(tt + k + "_" + t, P(x, -.014, y0), w / W0 * .996, H / H0, s, "canh", goc_mo(w, cho[i], chan) if mo_ngay and not (mot and i == 1) else 0)
    CUA.append({"p": P((a + b) / 2, .198, c), "g": round(g0, 4), "w": round(b - a, 3), "h": round(d_ - c, 3), "phong": phong, "rn": round(rng.random() if rn is None else rn, 4), "xa": rn is None, "hat": round(rng.random(), 4), "be": 0 if di else (.85 if be is None else be), "rem": round(rng.uniform(0, .12) if rng.random() < .4 else rng.uniform(.16, .62), 3), "mau": m, "gm": round(gm, 2), "gd": round(gd, 2), "canh": C})
    if not di and phong and B["song"]:       # hoa sắt nằm sau cánh cửa
        with nhom():
            D = Doan(L.p(a + .05, .165), L.p(b - .05, .165), (-L.V[0], -L.V[1])); W_ = b - a - .10; ms = B["mau_sat"]; c0, d0 = c + .055, d_ - .055; q = B["song"]
            D.thanh([(0, c0), (W_, c0), (W_, d0), (0, d0)], .014, .014, ms, True); n, g = chia_k(W_, .125)
            if q == "song": [D.dung_(g * i, c0, d0, ms, .012) for i in range(1, n)]; [D.thanh([(0, y), (W_, y)], .018, .006, ms) for y in (c0 + (d0 - c0) * .33, c0 + (d0 - c0) * .67)]
            elif q == "ngang": n, g = chia_k(d0 - c0, .14); [D.thanh([(0, c0 + g * i), (W_, c0 + g * i)], .012, .012, ms) for i in range(1, n)]; D.dung_(W_ / 2, c0, d0, ms, .014)
            elif q == "o_vuong": [D.dung_(W_ * i / 5, c0, d0, ms, .010) for i in range(1, 5)]; n, g = chia_k(d0 - c0, W_ / 5); [D.thanh([(0, c0 + g * i), (W_, c0 + g * i)], .010, .010, ms) for i in range(1, n)]
            elif q == "tim":      # song đứng + hàng hoa xoắn ở giữa
                y0_, y1_ = c0 + (d0 - c0) * .34, c0 + (d0 - c0) * .66; [D.dung_(g * i, c0, y0_, ms, .012) or D.dung_(g * i, y1_, d0, ms, .012) for i in range(1, n)]; [D.thanh([(0, y), (W_, y)], .016, .010, ms) for y in (y0_, y1_)]; k_, u = chia_k(W_, .30); [ke_xoan(D, u * i + (.008 if t else u - .008), u * i + u / 2, y0_ + .01, y1_ - .01, ms) for i in range(k_) for t in (0, 1)]
            elif q == "tia2": _tia(D, 0, W_, c0, d0, ms)
            else: SAT_KIEU[q](D, 0, W_, c0, d0, ms)
SONG = ["song", "ngang", "o_vuong", "tim", "thoi", "vay", "hoi", "chu_thap", "tia", "vong", None]; TUI_H = []
def cho_trong(lo, W, le=.02):
    """khoảng tường trống mỗi bên của từng ô cửa: lo = [(a, b)]"""
    q = sorted(lo); R_ = {}
    for i, (a, b) in enumerate(q): R_[(a, b)] = ((a - q[i - 1][1]) / 2 - .03 if i else a - le, (q[i + 1][0] - b) / 2 - .03 if i < len(q) - 1 else W - b - le)
    return R_
def bo_nha(ben, W):
    """chọn bộ kiểu dáng cho một căn"""
    k = "bc" if ben else rng.choice(["bc"] * 7 + ["cs"]) if W < 10 else "cs"; ds = ["vong", "xoan", "thoi", "vay", "hoi", "chu_thap", "tia", "bung", "song", "ngang", "con_tien", "gach_hoa", "nua", "kinh", "dac", "con_tien", "gach_hoa"]
    if XA[0]: lc = rng.choice(ds)
    else:                                          # nhà gần: rút lần lượt để không trùng hàng xóm
        if not TUI: TUI.extend(ds); rng.shuffle(TUI)
        lc = TUI.pop() if k == "bc" else "song"
    kc = rut(TUI_K, KC); kc = "nhom" if lc in ("kinh", "ngang") and rng.random() < .5 else kc
    return {"kieu": k, "lan_can": lc, "mau_sat": rng.choice(SAT_MAU), "kieu_cua": kc, "mau_cua": rut(TUI_S, SON_CUA), "mau_nhom": rng.choice(NHOM_CUA), "song": rut(TUI_H, SONG), "trai": rng.random() < .5, "hoa": rng.randrange(3)}
TUI = []

RONG = [False]
def mat_tien(L, tang, g, mau, chuong=False, vao=0, ben=0, hep=0, tret_ben=True, B=None):
    """các tầng trên: ban công / cửa sổ, mái, tum, téc nước"""
    W, D = L.W, L.D; cao = []; B = B or bo_nha(ben, W)
    for t in range(tang - 1): cao.append(rng.choice([3.2, 3.3, 3.4]))
    top = g + sum(cao)
    RN[0] = tang_rn(tang); rong = not XA[0] and W < 9
    if top > g and not rong: L.hop(.3 if ben < 0 or hep < 0 else 0, W - .3 if ben > 0 or hep > 0 else W, .3 + vao, D, g, top, mau)
    if rong: ruot_nha(L, g, cao, mau, ben, hep, KHU[0] == "pho")
    RONG[0] = rong
    vong_ = ben if B["kieu"] == "bc" and tret_ben and rng.random() < .75 else 0; tang_tren(L, cao, g, mau, B, chuong, vao, vong_, 2.7)
    for q, hp in ((ben, False), (hep, True)):
        if q: mat_ben(L, q, cao, g, mau, B, hp, tret_ben)
    mai_nha(L, top, mau, vao); return top
def ben_nha(L, q):
    """khung của mặt bên: q = -1 phía u=0, +1 phía u=W"""
    V = L.U if q < 0 else (-L.U[0], -L.U[1]); side = next(k for k, v in Lo.HUONG.items() if v[1] == V); U = Lo.HUONG[side][0]; u = 0 if q < 0 else L.W
    a, b = L.p(u, 0), L.p(u, L.D); o = a if (b[0] - a[0]) * U[0] + (b[1] - a[1]) * U[1] > 0 else b
    return Lo(o, side, L.D, L.W)
def mat_ben(L, q, cao, g, mau, B, hep, tret_):
    """mặt bên nhà góc: chủ yếu là tường, ít cửa. x đo từ góc phố đi vào sâu"""
    S = ben_nha(L, q); W = S.W; a = L.p(0 if q < 0 else L.W, 0); dau = abs(S.o[0] - a[0]) + abs(S.o[1] - a[1]) < .01
    X = lambda a, b: (a, b) if dau else (W - b, W - a); O = lambda a, b, c, d_: X(a, b) + (c, d_); x1 = lambda a: a if dau else W - a
    vung = lambda a, t: RN[0][t][0 if x1(a) < 4.0 else 1 if x1(a) < L.D - 2.6 else 2] if RONG[0] else None      # cửa này nhìn vào phòng nào
    # tầng trệt: một cửa là cùng, còn lại tường, cửa sổ, ô thoáng
    if tret_:
        S.hop(0, W, 0, .3, 0, F, "da"); T = F + 2.45; k = 2 if hep else rng.randrange(2)
        if k == 0: lo = [O(1.3, 2.9, F + .95, T), O(W - 2.2, W - 1.25, F, F + 2.2), O(5.6, 6.1, F + 1.75, T)]     # cửa sổ + cửa phụ cuối nhà + ô thoáng
        elif k == 1: lo = [O(.7, 3.4, F, F + 2.7), O(W - 3.6, W - 2.4, F + .95, T)]                                # một cửa cuốn sát góc phố
        else: lo = [O(W - 2.4, W - 1.5, F, F + 2.15), O(3.0, 3.6, F + 1.6, T)]
        S.ngang(0, W, 0, .3, F, g, mau, lo)
        for o_ in lo:
            a, b, c, d_ = o_
            if c == F and b - a > 2: S.hop(a, b, .12, .15, F, d_ - .15, "cua_cuon"); S.hop(a, b, .02, .28, d_ - .25, d_, "kim_loai", False); [S.hop(x, x + .06, .08, .17, F, d_, "kim_loai", False) for x in (a, b - .06)]; S.doc(a - .15, b + .15, 0, -1.0, d_ + .42, d_ + .16, .03, "bat"); S.hop(a - .15, b + .15, -1.01, -.99, d_ - .06, d_ + .16, "bat", False)
            elif c == F: S.khung(a, b, c, d_, .1); S.hop(a + .05, b - .05, .15, .19, F, d_ - .05, "cua_sat"); [S.hop(a + .13, b - .13, .135, .15, y0, y1, "cua_sat", False) for y0, y1 in ((F + .15, F + .9), (F + 1.05, d_ - .2))]; S.hop(b - .14, b - .09, .10, .15, F + 1.0, F + 1.14, "kim_loai", False); S.hop(a - .2, b + .2, -.55, 0, d_ + .12, d_ + .19, "phao", False); S.hop(a - .1, b + .1, -.32, 0, VH, VH + .08, "be_tong")
            elif b - a > 1: cua_tren(S, a, b, c, d_, dict(B, song=B["song"] or "song"), chan=.40, cho=(.7, .7), be=.95, rn=vung(a, 0)); S.hop(a - .15, b + .15, -.45, 0, d_ + .10, d_ + .16, "phao", False)
            else: S.hop(a, b, .2, .22, c, d_, "kinh_toi", False); [S.doc(a, b, .04, .12, c + .07 * i, c + .07 * i + .06, .008, "phao") for i in range(int((d_ - c) / .07))]
        x = x1(W * .62); S.tru(x, -.055, VH + .1, g + sum(cao), .045, "nhua", 10); [S.hop(x - .065, x + .065, -.11, 0, y, y + .03, "kim_loai", False) for y in [1.2 + 1.9 * i for i in range(int((g + sum(cao) - 1.2) / 1.9))]]
        x = x1(4.5); S.hop(x - .16, x + .16, -.13, 0, 1.55, 2.0, "nhua", False); S.hop(x - .012, x + .012, -.03, -.005, 2.0, g, "nhua", False)
        if not hep: S.dan(rng.choice(["chu_khoan", "chu_phot"]), x1(7.6 if k == 0 else 5.9), 0, 1.45, 1.5, .55)
        rng.random() < .3 and S.dan("vet_chay", x1(W * .62 + .35), 0, g - .7, .9, 1.8)
    # tầng trên: vài cột cửa sổ thẳng hàng từ dưới lên
    cot = [(3.6, 4.6, .85)] if hep else [(.95, 2.15, .85), (4.7, 5.9, .85), (W - 2.6, W - 1.4, .85)]
    cot.append((W * .66 - .25, W * .66 + .25, 1.55)); h = g
    if not hep and rng.random() < .45: cot.pop(1)
    may = rng.randrange(len(cao)) if cao else 0
    for t, c in enumerate(cao):
        S.hop(0, W, -.05, .3, h - .14, h, "phao"); BB = dict(B, kieu_cua=rut(TUI_K, KC)) if rng.random() < .22 else B; lo = [O(a, b, h + s, h + (2.25 if s < 1.4 else 2.1)) for a, b, s in cot]; S.ngang(0, W, 0, .2, h, h + c - .14, mau, lo)
        for a, b, y0, y1 in lo:
            if b - a > .7: cua_tren(S, a, b, y0, y1, BB, cho=(.55, .55), rn=vung(a, t + 1))
            else: cua_tren(S, a, b, y0, y1, dict(B, kieu_cua="hat", song=None), be=1.55, rn=vung(a, t + 1))
            if b - a > .7: S.hop(a - .16, b + .16, -.42, 0, y1 + .10, y1 + .16, "phao", False); S.hop(a - .16, b + .16, -.42, -.38, y1 + .16, y1 + .19, "phao", False)
        if t == may and not hep: x = x1(7.0 if W > 9 else 3.4); S.vat("cuc_nong_1", x, 0, h + 1.35); rng.random() < .35 and S.dan("vet_chay", x, 0, h + .55, .7, 1.4)
        h += c

def tang_tren(L, cao, g, mau, B, chuong=False, vao=0, vong_=0, Ls=0.):
    W = L.W; h = g; LC_HOA[0] = B["hoa"]; bc = B["kieu"] == "bc"
    for t, c in enumerate(cao):
        L.hop(0, W, -.05, .3 + vao, h - .14, h, "phao"); lo = []; w = 1.20 if W > 3.3 else 1.05; tran_ = h + 2.25; BB = dict(B, kieu_cua=rut(TUI_K, KC)) if rng.random() < .22 else B; kc = BB["kieu_cua"]; mo_canh = kc not in ("truot", "hat", "nhom"); phoi = bc and rng.random() < .46 and W < 7
        if bc:
            a = .55 if mo_canh else .4; di = (a, a + w); kh = .85 if mo_canh else .40; c0, c1 = a + w + kh, W - (.55 if mo_canh else .4)
            if c1 - c0 > .75: n = max(1, math.ceil((c1 - c0) / 2.5)); q = (c1 - c0 + kh) / n; so = [(c0 + q * i, c0 + q * (i + 1) - kh) for i in range(n)]; so = [((x + y) / 2 - min(y - x, 1.6) / 2, (x + y) / 2 + min(y - x, 1.6) / 2) for x, y in so]
            else: so = []; di = (W / 2 - w / 2, W / 2 + w / 2)
            if not B["trai"]: di = (W - di[1], W - di[0]); so = [(W - y, W - x) for x, y in so]
            lo = [(*di, h, tran_, True)] + [(x, y, h + .85, tran_, False) for x, y in so if y - x > .6]
        else:
            n = max(2, round(W / 2.1)); q = W / n; lo = [(q * i + (q - 1.2) / 2, q * i + (q + 1.2) / 2, h + .85, tran_, False) for i in range(n)]; 
        L.ngang(0, W, 0, .2, h, h + c - .14, mau, [o_[:4] for o_ in lo])
        TR = cho_trong([o_[:2] for o_ in lo], W, .20 if bc else .02)
        for a, b, y0, y1, di in lo:
            cua_tren(L, a, b, y0, y1, BB, di, TR[(a, b)], .40 if phoi else None, rn=RN[0][t + 1][0] if RONG[0] else None)
            if not bc: L.hop(a - .16, b + .16, -.45, 0, y1 + .10, y1 + .17, "phao", False)
        if bc: ban_cong(L, h, c, B, mau, .9, vong_, Ls, chuong and t < 2, not (t == 0 and vao == 0 and B.get("bien")), phoi=phoi)
        if rng.random() < .5:
            x = .15 if B["trai"] is False else W - 1.0; y = h + 2.42; L.vat(rng.choice(["cuc_nong_1", "cuc_nong_2"]), x + .41, 0, y + .02); rng.random() < .3 and L.dan("vet_chay", x + .4, 0, y - .75, .7, 1.4)
        h += c
