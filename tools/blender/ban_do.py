# 60 NGÀY - khung bản đồ kích thước thật. Toạ độ viết theo Godot (x đông, y cao, z nam), 1 đơn vị = 1 m.
# blender -b --factory-startup -P tools/blender/ban_do.py -- <thư mục dự án>
import bpy, bmesh, json, math, random, sys, os
from mathutils import Matrix, Vector
R = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "E:/gialaptrano/"
rng = random.Random(60)
def mx(px): return (px - 451.5) * .1
def mz(py): return (py - 367.5) * .1
VH = .15      # mặt vỉa hè cao hơn đường
F = .30       # nền nhà
MESH, COL, CHU, KV, PHANG = {}, {}, [], [], []
KHU = ["pho"]; DO, DAN = [], []
def vat(ten, x, y, z, goc=0., s=1.): DO.append([ten, round(x, 3), round(y, 3), round(z, 3), round(goc, 3), round(s, 3)] + ([1] if KHU[0].startswith("nt") else []))      # TRONG_: số 1 cuối = nằm trong nhà dân
def dan(ten, x, y, z, n, w, h, xoay=0.): DAN.append([ten, round(x, 3), round(y, 3), round(z, 3), [round(q, 3) for q in n], w, h, round(xoay, 3)])   # n = pháp tuyến mặt được dán
def cay_chau(x, y, z): vat(rng.choice(["chau_1", "chau_1", "chau_3", "chau_3", "chau_2"]), x, y, z, rng.uniform(0, 6.28), rng.uniform(.6, .85))
HOP = [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
def _them(d, k, v, f):
    a, b = d.setdefault(k, ([], [])); n = len(a); a += v; b += [tuple(i + n for i in q) for q in f]
def hop(x0, x1, y0, y1, z0, z1, m, col=True, thay=True):
    x0, x1 = sorted((x0, x1)); y0, y1 = sorted((y0, y1)); z0, z1 = sorted((z0, z1))
    if min(x1 - x0, y1 - y0, z1 - z0) < 1e-4: return
    v = [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
    if thay: _them(MESH, (KHU[0], m), v, HOP); y0 < 1.55 and PHANG.append(["h", m, round(x0, 2), round(z0, 2), round(x1, 2), round(z1, 2), round(y0, 2), round(y1, 2)])
    if col: _them(COL, KHU[0], v, HOP)
def tam8(v, m, col=False, thay=True):
    if thay: _them(MESH, (KHU[0], m), v, HOP)
    if col: _them(COL, KHU[0], v, HOP)
def tru(x, z, y0, y1, r, m, n=12, r2=None, col=False):
    r2 = r if r2 is None else r2; v = []
    for y, q in ((y0, r), (y1, r2)): v += [(x + q * math.cos(2 * math.pi * i / n), y, z + q * math.sin(2 * math.pi * i / n)) for i in range(n)]
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n)), tuple(range(n, 2 * n))]
    _them(MESH, (KHU[0], m), v, f); y0 < 1.55 and PHANG.append(["t", m, round(x, 2), round(z, 2), r, 0, round(y0, 2), round(y1, 2)])
    if col: hop(x - r * .8, x + r * .8, y0, y1, z - r * .8, z + r * .8, m, True, False)
def ong(P, r, m, n=4):
    v, f = [], []
    for i, p in enumerate(P):
        a = Vector(P[min(i + 1, len(P) - 1)]) - Vector(P[max(i - 1, 0)]); a.normalize()
        s = a.cross(Vector((0, 1, 0))); s = s.normalized() if s.length > 1e-3 else Vector((1, 0, 0)); t = s.cross(a)
        v += [tuple(Vector(p) + s * r * math.cos(2 * math.pi * k / n) + t * r * math.sin(2 * math.pi * k / n)) for k in range(n)]
        if i: f += [((i - 1) * n + k, (i - 1) * n + (k + 1) % n, i * n + (k + 1) % n, i * n + k) for k in range(n)]
    f += [tuple(range(n)), tuple(range(len(v) - n, len(v)))]
    _them(MESH, (KHU[0], m), v, f)
def day(a, b, vong, r=.012, m="day_dien", n=12):
    ong([(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n - vong * 4 * (i / n) * (1 - i / n), a[2] + (b[2] - a[2]) * i / n) for i in range(n + 1)], r, m)

class Lo:
    """Khung riêng của một căn: u = trái -> phải nhìn từ phố, v = từ mặt tiền vào trong, h = cao."""
    HUONG = {"e": ((0, -1), (-1, 0)), "w": ((0, 1), (1, 0)), "s": ((1, 0), (0, -1)), "n": ((-1, 0), (0, 1))}
    def __init__(s, o, side, W, D): s.o = o; s.side = side; s.U, s.V = s.HUONG[side]; s.W, s.D = W, D
    def p(s, u, v): return s.o[0] + s.U[0] * u + s.V[0] * v, s.o[1] + s.U[1] * u + s.V[1] * v
    def vat(s, ten, u, v, h, goc=0., k=1.):
        """goc = 0: mặt trước quay ra phố"""
        a = s.p(u, v); vat(ten, a[0], h, a[1], math.atan2(-s.V[0], -s.V[1]) + goc, k)
    def dan(s, ten, u, v, h, w, c, ra=1, xoay=0.): a = s.p(u, v); dan(ten, a[0], h, a[1], (-s.V[0] * ra, 0, -s.V[1] * ra), w, c, xoay)
    def con(s, u, W): return Lo(s.p(u, 0), s.side, W, s.D)
    def hop(s, u0, u1, v0, v1, h0, h1, m, col=True, thay=True):
        a, b = s.p(u0, v0), s.p(u1, v1); hop(a[0], b[0], h0, h1, a[1], b[1], m, col, thay)
    def va(s, u0, u1, v0, v1, h0, h1): s.hop(u0, u1, v0, v1, h0, h1, "", True, False)
    def tru(s, u, v, h0, h1, r, m, n=12, r2=None, col=False): a = s.p(u, v); tru(a[0], a[1], h0, h1, r, m, n, r2, col)
    def doc(s, u0, u1, v0, v1, h0, h1, day_, m, col=False, thay=True):
        """tấm nghiêng: mép trên cao h0 tại v0, h1 tại v1"""
        q = []
        for u in (u0, u1):
            for t in (0, 1):
                for v, h in ((v0, h0), (v1, h1)): a = s.p(u, v); q.append((a[0], h - day_ * (1 - t), a[1]))
        tam8(q, m, col, thay)
    def _lo(s, a0, a1, h0, h1, lo, ve):
        X = sorted({a0, a1} | {min(max(q, a0), a1) for l in lo for q in l[:2]})
        for i in range(len(X) - 1):
            c = (X[i] + X[i + 1]) / 2; y = h0
            for l in sorted([l for l in lo if l[0] < c < l[1]], key=lambda l: l[2]):
                if l[2] > y: ve(X[i], X[i + 1], y, l[2])
                y = max(y, l[3])
            if y < h1: ve(X[i], X[i + 1], y, h1)
    def ngang(s, u0, u1, v0, v1, h0, h1, m, lo=()): s._lo(u0, u1, h0, h1, lo, lambda a, b, c, d: s.hop(a, b, v0, v1, c, d, m))
    def doc_t(s, v0, v1, u0, u1, h0, h1, m, lo=()): s._lo(v0, v1, h0, h1, lo, lambda a, b, c, d: s.hop(u0, u1, a, b, c, d, m))
    def chu(s, t, u, v, h, cao, m="chu_bien", rong=None): CHU.append((KHU[0], m, t, s.p(u, v), s.U, h, cao, rong))
    # ---- cửa, cửa sổ
    def khung(s, a, b, c, d, v, m="khung_cua", w=.05, day_=.1):
        s.hop(a, a + w, v, v + day_, c, d, m, False); s.hop(b - w, b, v, v + day_, c, d, m, False); s.hop(a + w, b - w, v, v + day_, d - w, d, m, False)
    def cua(s, a, b, h, v, mo=1, cao=2.15, m="cua_go", vao=1):
        """cửa đi trong tường ngang, cánh mở 85 độ sát tường"""
        s.khung(a, b, h, h + cao, v, "khung_cua", .04, .12); w = b - a - .1
        if mo: s.hop(a + .04, a + .08, v + .12 if vao > 0 else v - w, v + .12 + w if vao > 0 else v, h + .01, h + cao - .05, m)
        else: s.hop(a + .04, b - .04, v + .04, v + .08, h + .01, h + cao - .04, m)
        t = v + .12 + w - .08 if vao > 0 else v - w + .08
        if mo: s.hop(a + .08, a + .14, t - .06, t + .06, h + 1.0, h + 1.03, "kim_loai", False)
    def cua_doc(s, a, b, h, u, cao=2.15, m="cua_go", vao=1):
        w = b - a - .1; s.hop(u, u + .12, a, a + .04, h, h + cao, "khung_cua", False); s.hop(u, u + .12, b - .04, b, h, h + cao, "khung_cua", False)
        s.hop(u + .12 if vao > 0 else u - w, u + .12 + w if vao > 0 else u, a + .04, a + .08, h + .01, h + cao - .05, m)
    def cua_so(s, a, b, c, d, v, song=True, canh=2):
        s.khung(a, b, c, d, v); s.hop(a, b, v, v + .1, c, c + .05, "khung_cua", False)
        s.hop(a + .05, b - .05, v + .05, v + .06, c + .05, d - .05, "kinh")
        for i in range(1, canh): x = a + (b - a) * i / canh; s.hop(x - .025, x + .025, v + .02, v + .08, c + .05, d - .05, "khung_cua", False)
        if song:
            n = int((b - a) / .13)
            for i in range(1, n): x = a + (b - a) * i / n; s.hop(x - .007, x + .007, v - .03, v - .016, c, d, "kim_loai", False)
    # ---- đồ khối
    def ban(s, u0, u1, v0, v1, h, cao=.75, m="go", chan="kim_loai", t=.03):
        s.hop(u0, u1, v0, v1, h + cao - t, h + cao, m, False); q = .04
        for u in (u0 + .03, u1 - .03 - q):
            for v in (v0 + .03, v1 - .03 - q): s.hop(u, u + q, v, v + q, h, h + cao - t, chan, False)
        s.va(u0, u1, v0, v1, h, h + cao)
    def dau(s, u, v, h, cao=.45, r=.15, m="nhua_do"):
        u += rng.uniform(-.03, .03); v += rng.uniform(-.03, .03)
        if m in ("nhua_do", "nhua_xanh"): s.vat("ghe_dau_do" if m == "nhua_do" else "ghe_dau_xanh", u, v, h, rng.uniform(-.25, .25) + rng.randrange(4) * math.pi / 2, cao / .45 * (1 if cao > .4 else 1.12)); s.va(u - r, u + r, v - r, v + r, h, h + cao); return
        s.hop(u - r, u + r, v - r, v + r, h + cao - .03, h + cao, m, False)
        for a in (-1, 1):
            for b in (-1, 1): s.hop(u + a * r - .02 * (a > 0) - .01, u + a * r + .02 * (a < 0) + .01, v + b * r - .02 * (b > 0) - .01, v + b * r + .02 * (b < 0) + .01, h, h + cao - .03, m, False)
        s.va(u - r, u + r, v - r, v + r, h, h + cao)
    def ghe(s, u, v, h, q=1, m="go", w=.42):
        """ghế tựa, q = +1: lưng ở phía v lớn; 2: lưng phía u lớn; -2: lưng phía u nhỏ"""
        if m == "go": s.vat("ghe_go_nan", u, v, h, {1: 0, -1: math.pi, 2: -math.pi / 2, -2: math.pi / 2}[q] + rng.uniform(-.12, .12)); s.va(u - w / 2, u + w / 2, v - w / 2, v + w / 2, h, h + .9); return
        s.ban(u - w / 2, u + w / 2, v - w / 2, v + w / 2, h, .45, m, m)
        a = {1: (u - w / 2, u + w / 2, v + w / 2 - .03, v + w / 2), -1: (u - w / 2, u + w / 2, v - w / 2, v - w / 2 + .03), 2: (u + w / 2 - .03, u + w / 2, v - w / 2, v + w / 2), -2: (u - w / 2, u - w / 2 + .03, v - w / 2, v + w / 2)}[q]
        s.hop(*a, h + .45, h + .9, m)
    def ke(s, u0, u1, v0, v1, h, cao, tang=4, m="kim_loai", hang=None, dac=.7):
        for u in (u0, u1 - .03):
            for v in (v0, v1 - .03): s.hop(u, u + .03, v, v + .03, h, h + cao, m, False)
        for i in range(tang):
            y = h + .1 + (cao - .15) * i / max(1, tang - 1); s.hop(u0, u1, v0, v1, y, y + .025, m, False)
            if hang and i < tang - 1:
                doc = (v1 - v0) > (u1 - u0); a, b = (v0, v1) if doc else (u0, u1); x = a + .04; g = (cao - .15) / max(1, tang - 1)
                while x < b - .15:
                    w = rng.uniform(.12, .42); w = min(w, b - .03 - x); c = rng.uniform(.35, .85) * g; q = rng.uniform(0, .05)
                    if rng.random() < dac:
                        if doc: s.hop(u0 + .02 + q, u1 - .02 - q, x, x + w - .02, y + .025, y + .025 + c, rng.choice(hang), False)
                        else: s.hop(x, x + w - .02, v0 + .02 + q, v1 - .02 - q, y + .025, y + .025 + c, rng.choice(hang), False)
                    x += w
        s.va(u0, u1, v0, v1, h, h + cao)
    def tu(s, u0, u1, v0, v1, h, cao, m="go"): s.hop(u0, u1, v0, v1, h, h + cao, m)
    def quay_kinh(s, u0, u1, v0, v1, h, cao=.95):
        s.hop(u0, u1, v0, v1, h, h + .35, "go"); s.hop(u0 + .01, u1 - .01, v0 + .01, v1 - .01, h + .35, h + cao - .02, "kinh"); s.hop(u0, u1, v0, v1, h + cao - .02, h + cao, "kinh", False)
        s.hop(u0 + .03, u1 - .03, v0 + .05, v1 - .05, h + .62, h + .63, "kinh", False)
        for u in (u0, u1 - .02):
            for v in (v0, v1 - .02): s.hop(u, u + .02, v, v + .02, h + .35, h + cao, "kim_loai", False)
    def bep(s, u0, u1, v0, v1, h):
        s.hop(u0, u1, v0, v1, h, h + .78, "gach_men"); s.hop(u0 - .01, u1 + .01, v0 - .01, v1 + .01, h + .78, h + .82, "da")
    def wc(s, u, v, h, q=1):
        s.vat("bon_cau", u, v - .05, h); s.va(u - .2, u + .2, v - .4, v + .3, h, h + .78)
    def lavabo(s, u, v, h): s.vat("lavabo", u, v, h); s.va(u - .24, u + .24, v - .2, v + .2, h, h + .85)
    def hang_ke(s, ten, rong, n, u, v, h, huong, sau, cao=2.0):
        """n kệ nối nhau. huong: +1 lưng tường trái (nhìn sang phải), -1 lưng tường phải, 0 lưng vào trong nhà. (u, v) = góc đầu hàng"""
        for i in range(n):
            t = (i + .5) * rong
            if huong: s.vat(ten, u + sau / 2, v + t, h, huong * math.pi / 2)
            else: s.vat(ten, u + t, v + sau / 2, h)
        s.va(*((u, u + sau, v, v + n * rong) if huong else (u, u + n * rong, v, v + sau)), h, h + cao)
    def giuong(s, u0, u1, v0, v1, h, dau=1):
        s.hop(u0, u1, v0, v1, h, h + .3, "go", True); s.hop(u0 + .03, u1 - .03, v0 + .03, v1 - .03, h + .3, h + .5, "vai"); s.hop(u0, u1, v1 - .05 if dau > 0 else v0, v1 if dau > 0 else v0 + .05, h, h + .95, "go")
        vv = v1 - .5 if dau > 0 else v0 + .1; m = (u0 + u1) / 2
        for a, b in ((u0 + .1, m - .05), (m + .05, u1 - .1)): s.hop(a, b, vv, vv + .38, h + .5, h + .61, "vai_dam", False)
    def den(s, u, v, h, doc=True, L=1.2):
        w = .06; a = (u - w, u + w, v - L / 2, v + L / 2) if doc else (u - L / 2, u + L / 2, v - w, v + w)
        s.hop(*a, h - .05, h - .02, "den", False); s.hop(*a, h - .02, h, "kim_loai", False); x, z = s.p(u, v); KV[-1]["den"].append([round(x, 2), round(h - .15, 2), round(z, 2)])
    def quat_tran(s, u, v, h):
        s.vat("quat_tran", u, v, h, rng.uniform(0, 2))
    def dieu_hoa(s, u0, u1, v0, v1, h): s.hop(u0, u1, v0, v1, h, h + .28, "nhua", False)
    def cau_thang(s, u0, u1, v0, h0, h1, tay=0, n=19, t=.25):
        """cầu thang thẳng đi vào trong, có dốc va chạm vô hình"""
        c = (h1 - h0) / n
        for i in range(n): s.hop(u0, u1, v0 + i * t, v0 + (i + 1) * t + .02, h0 + i * c - (.1 if i else 0), h0 + (i + 1) * c, "da", False)
        s.doc(u0, u1, v0 - t * .9, v0 + (n - 1) * t, h0 + .01, h1, .12, "", True, False); s.hop(u0, u1, v0 + (n - 1) * t, v0 + n * t + .02, h1 - .12, h1, "", True, False)
        if tay:
            u = u0 if tay < 0 else u1 - .04
            for i in range(0, n, 1): s.hop(u + .01, u + .03, v0 + i * t + .1, v0 + i * t + .12, h0 + (i + 1) * c, h0 + (i + 1) * c + .85, "kim_loai", False)
            s.doc(u, u + .04, v0, v0 + n * t, h0 + c + .87, h1 + .87, .05, "go", False)
            s.doc(u, u + .04, v0, v0 + n * t, h0 + c + .9, h1 + .9, .8, "", True, False)
        return v0 + n * t

def khu(ma, ten, loai, L=None, r=None, tran=None, ngay="1-3"):
    KV.append({"ma": ma, "ten": ten, "loai": loai, "tran": tran, "ngay": ngay, "o": [], "diem": [], "den": []}); KHU[0] = ma
def o(L, u0, u1, v0, v1, h0=0, h1=4):
    a, b = L.p(u0, v0), L.p(u1, v1); KV[-1]["o"].append([round(min(a[0], b[0]), 2), round(h0, 2), round(min(a[1], b[1]), 2), round(max(a[0], b[0]), 2), round(h1, 2), round(max(a[1], b[1]), 2)])
def d(L, ten, u, v, h=F, nhin=None):
    a = L.p(u, v); q = L.p(*nhin) if nhin else L.p(u, v + 1); KV[-1]["diem"].append({"ten": ten, "p": [round(a[0], 2), round(h, 2), round(a[1], 2)], "nhin": [round(q[0], 2), round(h, 2), round(q[1], 2)]})

# ------------------------------------------------------------------ vỏ nhà ống
TUONG = ["tuong_vang", "tuong_kem", "tuong_trang", "tuong_xanh", "tuong_hong", "tuong_xam", "tuong_la", "tuong_dao", "tuong_lam", "tuong_be"] * 4 + ["tuong_vang_cu", "tuong_kem_cu", "tuong_xanh_cu"]      # khoảng 1/10 số nhà còn tường cũ
TUONG_CU = []
def mau_tuong():
    """màu tường ngẫu nhiên; cả khu chỉ giữ tối đa 2 nhà tường cũ, dãy nhìn xa thì không có"""
    m = rng.choice(TUONG)
    if m.endswith("_cu"):
        if XA[0] or len(TUONG_CU) >= 2: return m[:-3]
        TUONG_CU.append(m)
    return m
for _t in ("ban_cong", "nha_dan"): exec(compile(open(R + "/tools/blender/%s.py" % _t, encoding="utf-8").read(), _t + ".py", "exec"))
def mai_nha(L, top, mau, vao=0):
    W, D = L.W, L.D
    L.hop(-.0, W, -.08, .3 + vao, top - .12, top, "phao"); m = .75
    L.hop(0, W, 0, .12, top, top + m, mau); L.hop(0, W, D - .12, D, top, top + m, mau); L.hop(0, .1, .12, D - .12, top, top + m, mau); L.hop(W - .1, W, .12, D - .12, top, top + m, mau)
    L.hop(.1, W - .1, .12, D - .12, top - .01, top + .02, "be_tong")
    q = rng.random()
    if q < .5: v = D * .45; L.hop(.1, W * .62, v, v + 2.8, top, top + 2.4, mau); L.hop(0, W * .68, v - .2, v + 3.0, top + 2.4, top + 2.5, "phao"); L.hop(.5, 1.35, v - .02, v, top, top + 2.05, "cua_go", False)
    else:
        L.doc(.0, W, 1.2, D * .75, top + 2.7, top + 2.2, .04, "mai_ton")
        for u in (.12, W - .17):
            for v in (1.4, D * .4, D * .72): L.hop(u, u + .05, v, v + .05, top, top + 2.45, "sat", False)
    v = D * .85; L.tru(W * .5, v, top + .75, top + 1.95, .5, "inox", 18)
    for a in (-.4, .35):
        for b in (-.4, .35): L.hop(W * .5 + a, W * .5 + a + .05, v + b, v + b + .05, top, top + .76, "sat", False)
def mai_hien(L, kieu, h=2.95):
    W = L.W
    if kieu == 0: L.doc(.05, W - .05, 0, -1.35, h + .25, h - .1, .03, "bat"); [L.hop(u, u + .02, -1.33, -1.31, h - .35, h - .1, "bat", False) for u in (.05, W - .07)]; L.hop(.05, W - .05, -1.36, -1.34, h - .32, h - .1, "bat", False)
    elif kieu == 1: L.doc(0, W, 0, -1.2, h + .3, h, .03, "mai_ton"); [L.doc(u, u + .03, 0, -1.15, h - .35, h - .03, .03, "sat") for u in (.2, W / 2, W - .23)]
    elif kieu == 2: L.hop(0, W, -1.0, 0, h - .02, h + .1, "phao", False)
def tret(L, g, mau, loai=None):
    """mặt tiền tầng trệt của nhà không vào được, dày 0,3"""
    W = L.W; a, b, c = .3, W - .3, VH + 2.75; L.hop(0, W, 0, .3, 0, F, "da"); k = rng.random()
    if loai == "hep":
        lo = [(.5, 1.4, F, F + 2.15), (2.0, min(3.2, W - .4), F + .95, F + 2.15)] if k < .45 else [(.7, 1.9, F + .95, F + 2.15), (W - 1.7, W - .7, F + .95, F + 2.15)]
        L.ngang(0, W, 0, .3, F, g, mau, lo)
        for q in lo:
            if q[2] == F: L.khung(*q, .1); L.hop(q[0] + .05, q[1] - .05, .15, .19, F, q[3] - .05, "cua_sat")
            else: L.cua_so(*q, .08); L.hop(q[0], q[1], .26, .3, q[2], q[3], "kinh_toi", False)
        x = W * .5; L.tru(x, -.06, VH, g, .045, "nhua", 8); return
    if k < .42:   # cửa cuốn
        mc = rng.choice(["cua_cuon", "cuon_xanh", "cuon_kem", "cuon_nau", "cuon_ghi"]); L.ngang(0, W, 0, .3, F, g, mau, [(a, b, F, c + .1)]); L.hop(a, b, .12, .15, F, c - .15, mc); L.hop(a, b, .02, .28, c - .2, c + .1, "kim_loai", False)
        for x in (a, b - .06): L.hop(x, x + .06, .08, .17, F, c, "kim_loai", False)
    elif k < .58:  # cửa xếp sắt
        ms = rng.choice(["son_sat_den", "son_sat_xanh", "son_sat_nau", "sc_xam", "sc_lam"]); L.ngang(0, W, 0, .3, F, g, mau, [(a, b, F, c)]); XA[0] and L.hop(a, b, .24, .26, F, c, "kinh_toi"); L.va(a, b, .08, .13, F, c); n = int((b - a) / .11)
        for i in range(n + 1): x = a + (b - a - .02) * i / n; L.hop(x, x + .02, .1, .125, F, c, ms, False)
        for y in (.05, 1.1, 2.2): L.hop(a, b, .09, .13, F + y, F + y + .03, ms, False)
    else:         # cửa chính hai cánh + cửa sổ
        ck = rut(TUI_C, ["cc_pano", "cc_kinh", "cc_phang", "cc_nhom", "cc_cnc", "cc_sat"]); mc = {"cc_nhom": ["nhom_xam", "nhom_trang", "nhom_nau"], "cc_sat": ["sc_lam", "sc_la", "sc_xam", "sc_ngoc"], "cc_cnc": ["sc_xam", "go_oc_cho", "sc_nau"]}.get(ck, ["go_canh_gian", "go_soi", "go_dinh", "go_oc_cho", "sc_trang" if ck != "cc_phang" else "go_dinh"]); mc = rng.choice(mc)
        trai = rng.random() < .5; X = lambda p, q: (p, q) if trai else (W - q, W - p); lo = [(*X(.4, 1.6), F, F + 2.3)]; x1 = min(W - .45, 3.75); x1 - 2.25 > .6 and lo.append((*X(2.25, x1), F + .85, F + 2.25)); L.ngang(0, W, 0, .3, F, g, mau, lo); p, q = lo[0][:2]
        if XA[0]: L.hop(p + .05, q - .05, .12, .16, F, F + 2.25, mc); L.khung(*lo[0], .06, mc)
        else: L.khung(*lo[0], .03, mc, .05, .15); L.vat(ck + "__" + mc, (p + q) / 2, .13, F); L.va(p, q, .09, .14, F, F + 2.3)
        L.hop(p - .12, q + .12, -.30, 0, VH, F - .015, "da", False); B = dict(bo_nha(0, W)); B["song"] = B["song"] or "song"
        for o_ in lo[1:]: cua_tren(L, *o_, B, False, (.45, .45), .52, be=.85, rn=.5); XA[0] or CUA[-1].update(tret_=1)
TUI_C = []; TRN = [.5]
def nha_kin(L, tang=None, ben=0, hep=0):
    """nhà không vào được; ben = phía có mặt tiền thứ hai, hep = phía giáp ngõ hẹp (chỉ cửa sổ, cửa phụ)"""
    W = L.W; g = rng.choice([3.6, 3.7, 3.9]) + VH; mau = mau_tuong(); tang = tang or (rng.choice([3, 4, 4]) if ben else rng.choice([2, 3, 3, 3, 4, 4, 5]))
    if XA[0]: L.hop(.3 if ben < 0 or hep < 0 else 0, W - .3 if ben > 0 or hep > 0 else W, .3, L.D, 0, g, mau)
    tret(L, g, mau)
    mai_hien(L, rng.randrange(4)); L.hop(W - .35, W - .1, -.12, 0, 1.75, 2.1, "nhua", False)
    top_ = mat_tien(L, tang, g, mau, rng.random() < .3, 0, ben, hep)
    for c_ in CUA:
        if c_.pop("tret_", None): c_["rn"] = RN[0][0][0]
    return top_
def goc(ben=0, hep=0): return lambda L: nha_kin(L, None, ben, hep)
def nha_mo(L, ma, ten, loai, bien=None, tang=3, g=3.6, mau="tuong_kem", nen="gach_nen", kinh=False, ngay="1-3", tran_day=.15, ben=0, lo_ben=(), op=0):
    """nhà vào được: vỏ rỗng tầng trệt + mặt tiền mở"""
    W, D = L.W, L.D; khu(ma, ten, loai, tran=round(g - tran_day - F, 2), ngay=ngay)
    L.hop(0, W, 0, D, 0, F, nen); [L.doc_t(.3, D, x, x + .05, F, g, mau if q == ben and i == (0 if q < 0 else 1) else "tuong_trong", lo_ben if q == ben else ()) for q, x0 in ((-1, 0), (1, W - .1)) for i, x in enumerate((x0, x0 + .05))]; L.hop(.1, W - .1, D - .15, D, F, g, "tuong_trong")
    L.hop(.1, W - .1, .3, D - .15, g - tran_day, g, "tran"); o(L, 0, W, 0, D, 0, g)
    T = g - tran_day
    for x0, x1 in ((.1, .112), (W - .112, W - .1)):
        ho = [(q[0], q[1]) for q in lo_ben] if (x0 < 1) == (ben < 0) else []; k = [(.3, D - .15)] if not ho else [(.3, ho[0][0]), (ho[0][1], D - .15)]
        for v0, v1 in k: L.hop(x0, x1, v0, v1, F, F + (op or .11), "gach_men" if op else "da", False)
    L.hop(.112, W - .112, D - .162, D - .15, F, F + (op or .11), "gach_men" if op else "da", False)
    if not ho: L.hop(.1, .118, .35, D - .2, T - .22, T - .19, "nhua", False); L.hop(.1, .118, .62, .65, F + 1.35, T - .19, "nhua", False); L.hop(.1, .125, .56, .71, F + 1.25, F + 1.37, "nhua", False)
    L.hop(W - .118, W - .1, .35, D - .2, T - .22, T - .19, "nhua", False)
    for v in (2.2, 5.4, D - 1.6): L.hop(W - .118, W - .1, v, v + .025, F + 1.52, T - .19, "nhua", False); L.hop(W - .13, W - .1, v - .06, v + .085, F + 1.42, F + 1.52, "nhua", False)
    a, b, c = .3, W - .3, F + 2.7; L.ngang(0, W, 0, .3, F, g, mau, [(a, b, F, c)])
    if not kinh: L.hop(a, b, .02, .28, c - .28, c, "cua_cuon", False); [L.hop(x, x + .06, .1, .18, F, c, "kim_loai", False) for x in (a, b - .06)]
    B = bo_nha(ben, W); B["bien"] = bool(bien)
    if bien and B["kieu"] == "bc":      # có ban công: biển treo trước mép sàn
        L.hop(.12, W - .12, -1.05, -.94, g - .42, g + .28, "bien_hieu", False); L.chu(bien, W / 2, -1.055, g - .07, .38, rong=W - .6); [L.hop(x, x + .03, -.94, -.80, g - .36, g - .33, "sat", False) for x in (.4, W / 2, W - .43)]
    elif bien:
        L.hop(.08, W - .08, -.16, 0, c + .1, c + .95, "bien_hieu"); L.chu(bien, W / 2, -.165, c + .52, .42, rong=W - .5)
    mai_hien(L, 0 if bien else 1, c - .02 if bien else 2.95)
    d(L, ten + " - ngoài cửa", W / 2, -1.6, VH, (W / 2, 2)); return mat_tien(L, tang, g, mau, False, 0, ben, 0, False, B)
def ngan(L, v, lo=(), u0=.1, u1=None, h=F, g=None): L.ngang(u0, u1 or L.W - .1, v, v + .12, h, g or KV[-1]["tran"] + F, "tuong_trong", lo)

def cay_bui(x, y, z, r, m="la_cay"):
    v, f = [], []; n, k = 7, 4
    for i in range(k + 1):
        a = math.pi * i / k
        for j in range(n): q = r * rng.uniform(.75, 1.15); b = 2 * math.pi * j / n; v.append((x + q * math.sin(a) * math.cos(b), y + q * math.cos(a), z + q * math.sin(a) * math.sin(b)))
    for i in range(k):
        for j in range(n): f.append((i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j))
    _them(MESH, (KHU[0], m), v, f)

# ------------------------------------------------------------------ từng địa điểm
def quan_pho(L):
    nha_mo(L, "quan_pho", "Quán phở", "quán ăn", "PHỞ BÒ GIA TRUYỀN", 3, 3.7, "tuong_vang", op=1.35); W = L.W; T = KV[-1]["tran"] + F
    L.vat("noi_pho", .68, 1.65, F, math.pi / 2); L.va(.35, 1.0, .7, 2.6, F, F + 1.2)
    for v in (3.3, 5.0, 6.7):
        L.ban(.1, 1.3, v - .35, v + .35, F, .75, "inox"); [L.dau(u, v + q, F, .45) for u in (.45, .95) for q in (-.55, .55)]
    for v in (1.6, 3.3, 5.0, 6.7):
        L.ban(W - 1.3, W - .1, v - .35, v + .35, F, .75, "inox"); [L.dau(u, v + q, F, .45) for u in (W - .95, W - .45) for q in (-.55, .55)]
    ngan(L, 8.1, [(1.85, 2.75, F, F + 2.15)]); L.bep(.1, .75, 8.4, 11.2, F); L.hang_ke("ke_chen", .82, 2, 4.13, 8.55, F, -1, .36, 1.75); L.vat("bep_ga", .42, 9.1, F + .82, math.pi / 2); L.vat("bep_ga", .42, 10.3, F + .82, math.pi / 2); L.bep(1.2, 2.6, 11.4, 11.95, F)
    ngan(L, 10.4, u0=3.0); L.doc_t(10.4, L.D - .15, 3.0, 3.1, F, T, "tuong_trong", [(10.7, 11.5, F, F + 2.1)]); L.cua_doc(10.7, 11.5, F, 3.0, 2.1, "cua_nhom", -1); L.wc(3.95, 11.4, F); L.lavabo(3.4, 10.85, F)
    [L.den(W / 2, v, T) for v in (2, 5.5, 9.6)]; [L.quat_tran(W / 2, v, T) for v in (3.8, 7.0)]; d(L, "Quán phở - phòng ăn", W / 2, 1.2); d(L, "Quán phở - bếp", 2.2, 9.3); L.vat("small_lpg_tank", 1.2, 8.45, F, .4, .95); L.vat("small_lpg_tank", 1.65, 8.4, F, 2, .95); L.vat("plastic_crate_02", 4.2, 7.75, F, 1.5); L.vat("plastic_crate_02", 4.2, 7.72, F + .25, 1.6); L.vat("wall_clock", W - .1, 4.2, F + 2.2, -math.pi / 2); L.vat("plastic_broom", .22, 8.33, F, 1.57)
def quan_com(L):
    nha_mo(L, "quan_com", "Quán cơm bình dân", "quán ăn", "CƠM BÌNH DÂN", 2, 3.6, "tuong_xanh", op=1.35); W = L.W; T = KV[-1]["tran"] + F
    L.vat("quay_com", .72, 1.75, F, math.pi / 2); L.va(.35, 1.08, .62, 2.88, F, F + 1.3)
    for v in (3.9, 5.5, 7.1): L.ban(.1, 1.3, v - .35, v + .35, F, .75, "inox"); [L.dau(u, v + q, F, .45, m="nhua_xanh") for u in (.45, .95) for q in (-.55, .55)]
    for v in (1.5, 3.1, 4.7, 6.3): L.ban(W - 1.3, W - .1, v - .35, v + .35, F, .75, "inox"); [L.dau(u, v + q, F, .45, m="nhua_xanh") for u in (W - .95, W - .45) for q in (-.55, .55)]
    ngan(L, 8.2, [(1.85, 2.75, F, F + 2.15), (.4, 1.5, F + .9, F + 1.9)]); L.bep(.1, .75, 8.5, 11.4, F); L.bep(3.85, 4.5, 8.5, 9.9, F); L.hang_ke("ke_chen", .82, 2, 1.2, 11.75, F, 0, .36, 1.75); L.vat("bep_ga", .42, 9.2, F + .82, math.pi / 2); L.vat("bep_ga", .42, 10.4, F + .82, math.pi / 2)
    ngan(L, 10.4, u0=3.0); L.doc_t(10.4, L.D - .15, 3.0, 3.1, F, T, "tuong_trong", [(10.7, 11.5, F, F + 2.1)]); L.cua_doc(10.7, 11.5, F, 3.0, 2.1, "cua_nhom", -1); L.wc(3.95, 11.5, F); L.lavabo(3.4, 10.85, F)
    [L.den(W / 2, v, T) for v in (2, 5.5, 9.6)]; [L.quat_tran(W / 2, v, T) for v in (3.8, 6.9)]; d(L, "Quán cơm - phòng ăn", W / 2, 1.2); d(L, "Quán cơm - bếp", 2.2, 9.4); L.vat("small_lpg_tank", 1.15, 8.6, F, .4, .95); L.vat("plastic_crate_01", 1.3, 7.95, F, .2); L.vat("plastic_crate_01", 1.3, 7.95, F + .26, .1); L.vat("wall_clock", W - .1, 4.6, F + 2.2, -math.pi / 2); L.vat("plastic_container", 3.2, 8.7, F, .1, .8)
def tiem_vang(L):
    nha_mo(L, "tiem_vang", "Tiệm vàng Kim Hoa", "cửa hàng", "TIỆM VÀNG KIM HOA", 4, 3.8, "tuong_trang", "da", kinh=True); W = L.W; T = KV[-1]["tran"] + F
    for a, b in ((.3, 1.45), (W - 1.45, W - .3)): L.hop(a, b, .14, .16, F, F + 2.7, "kinh"); L.khung(a, b, F, F + 2.7, .1)
    L.hop(1.45, W - 1.45, .14, .16, F + 2.2, F + 2.7, "kinh"); [L.hop(a, a + .02, .16, 1.0, F + .02, F + 2.18, "kinh") for a in (1.47, W - 1.49)]
    L.quay_kinh(.1, .7, 1.4, 3.6, F); L.quay_kinh(W - .7, W - .1, 1.2, 2.8, F); L.quay_kinh(.1, W - 1.1, 3.9, 4.5, F); [L.dau(u, 3.45, F, .6, .17, "vai_do") for u in (1.3, 2.1, 2.9)]
    for v in (1.65, 2.1, 2.55, 3.0, 3.35): L.vat("khay_vang" if v != 2.55 else "co_vang", .4, v, F + .632, math.pi / 2)
    for v in (1.45, 1.9, 2.4): L.vat("khay_vang", W - .4, v, F + .632, -math.pi / 2)
    for i in range(8): L.vat("co_vang" if i % 3 == 1 else "khay_vang", .4 + i * .43, 4.2, F + .632)
    for i in range(9): L.vat("khay_vang", .3 + i * .39, 4.2, F + .352)
    L.ke(.1, .5, 5.0, 7.4, F, 2.1, 5, "go", ["vai_do", "vang"], .6); L.hop(1.2, 3.4, 7.6, 7.68, F + .9, F + 2.1, "go_do", False); L.ban(1.3, 2.7, 5.7, 6.3, F, .75); L.ghe(2.0, 6.7, F)
    ngan(L, 7.7, [(3.6, 4.5, F, F + 2.15)]); L.hop(3.64, 4.46, 7.74, 7.78, F, F + 2.1, "cua_sat", False, False); L.cua(3.6, 4.5, F, 7.7, m="cua_sat")
    L.vat("ket_sat", .62, 12.2, F); L.va(.25, 1.0, 11.8, 12.6, F, F + 1.2); L.ban(1.6, 3.0, 9.2, 9.9, F); L.ghe(2.3, 10.2, F); L.hang_ke("ke_kho", 1.22, 2, .1, 8.3, F, 1, .5)
    [L.den(W / 2, v, T) for v in (1.8, 4.4, 6.6, 10)]; L.dieu_hoa(1.6, 2.5, 7.45, 7.7, F + 2.5); d(L, "Tiệm vàng - quầy", W / 2, 2.2); d(L, "Tiệm vàng - phòng trong", 3.3, 8.8)
def quan_photo(L):
    nha_mo(L, "quan_photo", "Quán photocopy anh Thắng", "chỗ làm", "PHOTOCOPY • IN ẤN", 3, 3.7, "tuong_trang"); W = L.W; T = KV[-1]["tran"] + F
    L.quay_kinh(.1, 2.5, 1.9, 2.5, F)
    for v in (3.3, 4.7):   # máy photocopy
        L.vat("may_photo", .48, v + .5, F, math.pi / 2); L.va(.15, .85, v + .15, v + .85, F, F + 1.15)
    L.ban(.1, .8, 6.1, 7.0, F, .8); L.ban(W - .75, W - .1, 1.0, 2.6, F, .75); L.vat("man_hinh", W - .4, 1.68, F + .75, -math.pi / 2); L.vat("may_tinh", W - .4, 2.3, F + .75, -math.pi / 2); L.vat("ghe_xoay", W - .98, 1.7, F, math.pi / 2); L.va(W - .98 - .22, W - .98 + .22, 1.7 - .22, 1.7 + .22, F, F + .9)
    L.ban(W - .8, W - .1, 3.2, 5.0, F, .85); L.hop(W - .7, W - .2, 3.5, 4.1, F + .85, F + .95, "kim_loai", False); L.hang_ke("ke_kho", 1.22, 1, W - .6, 5.6, F, -1, .5)
    ngan(L, 7.2, [(1.85, 2.75, F, F + 2.15)]); L.cua(1.85, 2.75, F, 7.2, m="cua_go")
    L.hang_ke("ke_kho", 1.22, 4, .1, 7.7, F, 1, .5); L.hang_ke("ke_kho", 1.22, 4, W - .6, 7.7, F, -1, .5); L.hang_ke("ke_kho", 1.1, 2, 1.95, 9.0, F, 1, .5)
    for i in range(5): L.hop(1.0 + i * .5, 1.42 + i * .5, 12.25 - (i % 2) * .08, 12.6, F, F + rng.uniform(.3, .75), "bia")
    [L.den(W / 2, v, T) for v in (1.8, 4.8, 8.4, 11.4)]; L.quat_tran(W / 2, 3.5, T); d(L, "Quán photo - quầy, máy photo", 2.2, 3.0); d(L, "Quán photo - bàn cắt giấy", 2.4, 5.6); d(L, "Quán photo - kho", 1.4, 8.4); L.vat("hand_truck", 2.95, 7.75, F, 2.6); [L.vat("cardboard_box_01", 1.2 + rng.uniform(-.1, 2.0), 11.75 + rng.uniform(-.1, .15), F, rng.uniform(-.4, .4), rng.uniform(.9, 1.2)) for _ in range(4)]; L.vat("wall_clock", 2.3, 7.2, F + 2.55); L.vat("plastic_bottle_gallon", .4, 6.4, F + .8, .4)
def nha_tro(L):
    W = L.W; g = 3.75; khu("phong_tro", "Phòng trọ (nhà mình)", "nhà ở", tran=3.3); T = F + 3.3; m = "tuong_vang"
    L.hop(0, W, 0, L.D, 0, F, "gach_bong"); L.hop(0, .15, .2, 8.4, F, T, "tuong_trong"); L.hop(W - .15, W, .2, 8.4, F, T, "tuong_trong"); L.hop(.15, W - .15, .2, 8.4, T, T + .1, "tran"); o(L, 0, W, 0, 8.4, 0, T)
    q = VH + 1.47; L.ngang(0, W, 0, .2, F, T + .3, m, [(.91, 2.0, F, F + 2.25), (2.49, 3.44, q, q + 1.37)]); L.cua_so(2.49, 3.44, q, q + 1.37, .05); L.cua(.91, 2.0, F, .05, cao=2.25, m="cua_sat")
    L.hop(.8, 2.1, -.35, 0, 0, VH + .08, "da"); ngan(L, 6.2, [(1.15, 2.0, F, F + 2.1)], .15, W - .15); L.cua(1.15, 2.0, F, 6.2, cao=2.1, m="cua_nhom")
    L.hop(.15, W - .15, 8.25, 8.4, F, T, "tuong_trong"); L.doc_t(6.32, 8.25, 2.3, 2.4, F, T, "tuong_trong"); L.wc(1.7, 7.9, F); L.lavabo(.45, 6.75, F); L.hop(2.4, W - .15, 6.32, 8.25, F, T, "tuong_trong")
    L.ban(2.35, 3.55, .3, .85, F, .75, "inox"); L.dau(2.6, 1.05, F, .45); L.dau(3.25, 1.05, F, .45, m="nhua_xanh")
    L.bep(.15, .65, 1.35, 2.35, F); L.vat("bep_ga", .42, 1.72, F + .82, math.pi / 2, .85); L.hop(.15, .45, 1.35, 2.35, F + 1.5, F + 2.0, "go", False); L.hop(.2, .55, 2.45, 2.8, F, F + .95, "nhua"); L.tru(.375, 2.62, F + .95, F + 1.3, .13, "kinh", 14)
    L.ban(3.25, 3.85, 2.3, 3.5, F, .74); L.vat("man_hinh", 3.62, 2.82, F + .74, -math.pi / 2); L.vat("may_tinh", 3.62, 3.32, F + .74, -math.pi / 2); L.hop(3.3, 3.45, 2.65, 3.1, F + .74, F + .76, "nhua_den", False); L.vat("ghe_xoay", 2.92, 2.9, F, math.pi / 2); L.va(2.92 - .22, 2.92 + .22, 2.9 - .22, 2.9 + .22, F, F + .9)
    L.vat("giuong", 3.08, 5.14, F); L.va(2.33, 3.85, 4.15, 6.15, F, F + .6); L.vat("tu_vai", .43, 5.77, F, math.pi / 2); L.va(.15, .7, 5.42, 6.15, F, F + 1.6); L.vat("tu_nhua", .37, 5.05, F, math.pi / 2); L.va(.15, .6, 4.77, 5.33, F, F + 1.05); L.vat("quat_cay", .45, 4.32, F, math.pi / 2 + .35); L.va(.25, .65, 4.12, 4.52, F, F + 1.0)
    L.quat_tran(2.0, 3.2, T); L.den(3.8, 1.6, F + 2.6); L.den(2.0, 4.9, T, False); L.den(1.2, 7.3, T, L=.6)
    L.hop(0, W, 8.4, L.D, F, 3.3, m); L.doc(-.02, W + .02, -.55, 4.4, T + .45, T + 1.35, .04, "mai_ton"); L.doc(-.02, W + .02, 4.4, 9.0, T + 1.35, T + .5, .04, "mai_ton")
    for u in (0, W - .1): L.doc(u, u + .1, .0, 4.4, T + .45, T + 1.3, .5, m); L.doc(u, u + .1, 4.4, 8.4, T + 1.3, T + .6, .5, m); L.hop(u, u + .1, 0, 8.4, T, T + .3, m, False)
    d(L, "Trước nhà trọ", 1.5, -1.6, VH, (1.5, 2)); d(L, "Phòng trọ - giữa phòng", 1.6, 1.6, F, (2.6, 5)); d(L, "Phòng trọ - bàn máy tính", 2.0, 3.6, F, (3.6, 2.6)); d(L, "Phòng trọ - WC", 1.55, 6.9, F, (1.2, 8)); L.vat("small_lpg_tank", .42, 1.1, F, .3, .85); L.vat("plastic_broom", .3, 2.98, F, 1.57); L.vat("wall_clock", 3.0, 6.2, F + 2.3); L.vat("cardboard_box_01", 2.75, 3.95, F, .3, .9); L.vat("plastic_container", .5, 3.55, F, 1.57, .75); L.vat("plastic_bottle_gallon", .95, 1.15, F, 1.2); L.vat("chau_1", .35, -.45, VH, 1, .75); L.vat("chau_3", 2.4, -.25, VH, 2, .9); L.hop(3.84, 3.85, 1.5, 6.1, F, F + .11, "da", False); L.hop(3.835, 3.85, 1.9, 1.925, F + 1.0, F + 2.55, "nhua", False); L.hop(3.825, 3.85, 1.84, 1.98, F + .95, F + 1.05, "nhua", False); L.hop(2.02, 2.1, .2, .22, F + 1.25, F + 1.37, "nhua", False)
def nha_ba_nam(L):
    W = L.W; g = 3.5; m = "tuong_kem"; h2 = 3.6; khu("nha_ba_nam", "Nhà bà Năm (chủ trọ)", "nhà ở", tran=3.1); T = 3.4
    L.hop(0, W, 0, L.D, 0, F, "gach_nen"); su, sv = W - 1.0, 5.3
    for a, b in ((F, T), (h2, 6.6)): L.hop(0, .12, .2, L.D, a, b, "tuong_trong"); L.hop(W - .12, W, .2, L.D, a, b, "tuong_trong"); L.hop(.12, W - .12, L.D - .15, L.D, a, b, "tuong_trong")
    L.hop(0, su, .2, L.D, T, h2, "tran"); L.hop(su, W, .2, 6.6, T, h2, "tran"); L.hop(su, W, sv + 4.75, L.D, T, h2, "tran"); L.hop(0, W, 0, .2, T, h2, m); o(L, 0, W, 0, L.D, 0, 6.7)
    L.ngang(0, W, 0, .2, F, T, m, [(.4, W - .4, F, F + 2.6)]); n = 9
    for i in range(n): x = W - .45 - i * .045; L.hop(x, x + .025, -.02, .1, F, F + 2.55, "sat", False)   # cửa xếp kéo gọn
    L.hop(W - .9, W - .4, -.02, .1, F, F + 2.55, "", True, False); mai_hien(L, 0)
    L.ban(.9, 2.0, 2.0, 2.6, F, .45, "go_do"); L.vat("ghe_go", .45, 2.3, F, math.pi / 2); L.va(.12, .78, 1.35, 3.25, F, F + .9); L.hop(3.55, 4.05, 1.5, 3.1, F, F + .55, "go_do"); L.vat("man_hinh", 3.8, 2.3, F + .55, -math.pi / 2, 1.9); L.hop(.12, .55, 3.9, 5.3, F, F + 1.05, "go_do"); L.hop(.12, .5, 4.1, 5.1, F + 1.7, F + 1.75, "go_do", False)
    ngan(L, 6.4, [(1.9, 2.8, F, F + 2.15)], .12, su, g=T); L.cau_thang(su, W - .12, sv, F, h2, -1); L.hop(su - .1, su, 8.0, 10.05, F, T, "tuong_trong")
    L.bep(.12, .72, 6.9, 9.4, F); L.vat("bep_ga", .42, 8.0, F + .82, math.pi / 2); L.hop(.12, .48, 6.9, 9.4, F + 1.5, F + 2.15, "go", False); L.vat("tu_lanh", .45, 9.9, F, math.pi / 2); L.va(.12, .75, 9.58, 10.22, F, F + 1.4); L.ban(1.7, 2.6, 8.2, 9.4, F); [L.dau(u, v, F) for u in (1.5, 2.8) for v in (8.5, 9.1)]
    ngan(L, 10.4, [(.5, 1.35, F, F + 2.1)], .12, W - .12, g=T); L.cua(.5, 1.35, F, 10.4, cao=2.1, m="cua_nhom"); L.wc(2.6, 12.3, F); L.lavabo(3.6, 11.0, F)
    L.den(2.0, 3.0, T); L.den(1.6, 8.0, T); L.den(2.1, 11.6, T, False, .6); L.quat_tran(2.1, 4.2, T)
    # tầng 2
    lo = [(.5, 1.4, h2, h2 + 2.2), (1.8, W - .5, h2 + .85, h2 + 2.2)]; L.ngang(0, W, 0, .2, h2, 6.6, m, lo); L.cua_so(*lo[1], .06); L.hop(0, W, .0, L.D, 6.6, 6.75, "tran"); L.cua(.5, 1.4, h2, .05, 0, 2.2)
    ban_cong(L, h2, 3.0, {"lan_can": "hoi", "mau_sat": "son_sat_xanh"}, m)
    ngan(L, 6.35, [(2.2, 3.1, h2, h2 + 2.15)], .12, W - .12, h2, 6.6); L.doc_t(6.47, L.D - .15, 2.05, 2.15, h2, 6.6, "tuong_trong", [(10.6, 11.5, h2, h2 + 2.15)])
    L.hop(su - .05, su, 6.6, 10.05, h2, h2 + .95, "sat", True, False); [L.hop(su - .04, su - .02, 6.6 + i * .15, 6.62 + i * .15, h2, h2 + .92, "sat", False) for i in range(23)]; L.hop(su - .06, su, 6.6, 10.05, h2 + .92, h2 + .96, "go", False); L.hop(su, W - .12, 6.5, 6.6, h2, h2 + .95, "sat", True, True)
    L.vat("giuong", .9, 8.0, h2, math.pi); L.va(.15, 1.65, 7.0, 9.0, h2, h2 + .6); L.tu(.12, .72, 9.6, 11.2, h2, 2.0, "go"); L.vat("giuong", 3.3, 2.2, h2); L.va(2.55, 4.05, 1.2, 3.2, h2, h2 + .6); L.tu(.12, .7, 3.4, 5.2, h2, 2.0, "go"); L.den(2.0, 3.4, 6.6); L.den(1.1, 9.0, 6.6); L.den(2.7, 11.2, 6.6)
    s = Lo(L.o, L.side, W, L.D); L.hop(0, W, .3, L.D, 6.75, 9.9, m); L.cua_so(.5, 1.7, 7.6, 9.0, .24); L.cua_so(2.3, W - .5, 7.6, 9.0, .24); BN = {"kieu_cua": "chop", "mau_cua": "sc_la", "mau_nhom": "nhom_trang", "song": None, "mau_sat": "sat"}; [cua_tren(L, *q, BN, cho=c_, phong=False, lui=v_) for q, c_, v_ in (((.5, 1.7, 7.6, 9.0), (.5, .27), .20), ((2.3, W - .5, 7.6, 9.0), (.27, .5), .20), (lo[1], (.2, .5), -.06))]; L.hop(0, W, 0, .3, 6.75, 7.5, m); L.doc(0, W, -.6, 8.0, 12.2, 12.6, .04, "mai_ton"); [L.hop(u, u + .05, v, v + .05, 9.9, 12.3, "sat", False) for u in (.1, W - .15) for v in (.3, 4, 7.8)]; L.tru(2.1, 10.5, 10.6, 11.8, .5, "inox", 18)
    d(L, "Nhà bà Năm - phòng khách", 2.6, 1.0); d(L, "Nhà bà Năm - bếp", 1.4, 7.6); L.vat("wall_clock", .12, 2.3, F + 2.1, math.pi / 2); L.vat("small_lpg_tank", 1.0, 6.75, F, .3, .9); L.vat("chau_2", .55, -.5, VH, 0, .8); L.vat("cay_nho", 3.65, 3.9, F, 0, 1.0); L.vat("plastic_monobloc_chair_01", 2.9, 3.2, F, .9); d(L, "Nhà bà Năm - tầng 2", 2.65, 8.0, h2, (2.65, 2)); d(L, "Nhà bà Năm - phòng ngủ tầng 2", 1.9, 4.2, h2, (3, 1))
def bida(L):
    nha_mo(L, "bida", "CLB bida • phòng đỏ đen", "giải trí", "CLB BIDA • GIẢI TRÍ", 3, 3.9, "tuong_xam", "gach_nen", ben=-1, lo_ben=[(.9, 4.0, F, F + 2.7)]); B = ben_nha(L, -1).con(L.D - 4.4, 4.0); B.hop(.4, 3.5, .02, .1, F + 2.42, F + 2.7, "cua_cuon", False); B.hop(.1, 3.9, -.16, 0, F + 2.8, F + 3.45, "bien_hieu"); B.chu("CLB BIDA", 2.0, -.165, F + 3.12, .36, rong=3.2); mai_hien(B, 0, F + 2.68); W = L.W; T = KV[-1]["tran"] + F
    for u in (1.4, 4.25):
        L.vat("ban_bida", u + .78, 3.82, F, math.pi / 2); L.va(u, u + 1.55, 2.4, 5.24, F, F + .85); L.den(u + .78, 3.8, F + 2.1, L=1.8)
    L.hop(.1, .75, 6.2, 8.0, F, F + 1.05, "go"); L.ke(.1, .4, 5.0, 6.0, F, 1.9, 5, "go", ["kinh", "nhua_do"]); L.hop(W - .2, W - .1, 3.0, 4.6, F + .8, F + 2.0, "go", False)
    for v in (1.2, 6.4): L.ban(W - .85, W - .2, v - .3, v + .3, F, .5, "nhua"); [L.dau(W - 1.1, v + q, F, .3, .14) for q in (-.4, .3)]
    ngan(L, 8.2, [(3.3, 4.2, F, F + 2.15)]); L.cua(3.3, 4.2, F, 8.2); c = (3.0, 10.4); L.tru(*c, F + .7, F + .74, .75, "ni_do", 24); L.tru(*c, F, F + .7, .08, "go", 8); L.va(c[0] - .6, c[0] + .6, c[1] - .6, c[1] + .6, F, F + .74)
    for i in range(6): a = i * math.pi / 3 + .3; L.dau(c[0] + 1.05 * math.cos(a), c[1] + 1.05 * math.sin(a), F, .45)
    L.hop(.1, 2.0, 11.9, 12.5, F, F + .42, "vai_dam"); L.tu(5.9, 7.0, 12.0, 12.5, F, 1.2, "go"); L.den(3.0, 10.4, T - .6); [L.den(W / 2, v, T) for v in (1.4, 6.8)]; d(L, "Bida - bàn chơi", W / 2, 1.2); [L.vat("plastic_crate_01", .55 + (i % 2) * .36, 8.6, F + (i // 2) * .26, rng.uniform(-.1, .1)) for i in range(5)]; L.vat("plastic_monobloc_chair_01", 6.6, 5.6, F, -1.4); L.vat("plastic_monobloc_chair_01", 6.6, 7.4, F, -1.7); L.vat("wall_clock", 5.2, 8.2, F + 2.6); d(L, "Phòng đỏ đen", 4.6, 9.4, F, (2.6, 10.8))
def cam_do(L):
    nha_mo(L, "nha_chu_no", "Cầm đồ • nhà chủ nợ", "nhân vật", "CẦM ĐỒ • CHO VAY", 4, 3.8, "tuong_xam"); W = L.W; T = KV[-1]["tran"] + F
    L.quay_kinh(.1, 3.9, 3.0, 3.65, F, 1.05); [L.hop(.1 + i * .12, .112 + i * .12, 3.3, 3.312, F + 1.05, F + 2.2, "sat", False) for i in range(32)]; L.hop(.1, 3.9, 3.29, 3.33, F + 2.2, F + 2.24, "sat"); L.va(.1, 3.9, 3.28, 3.34, F + 1.05, F + 2.2)
    L.vat("ghe_go", .43, 1.65, F, math.pi / 2); L.va(.1, .76, .7, 2.6, F, F + .9); L.ke(.1, .6, 4.6, 7.0, F, 2.1, 5, hang=["nhua_den", "bia", "man_hinh"]); L.ban(1.5, 2.9, 4.5, 5.2, F); L.ghe(2.2, 5.6, F)
    for v in (5.5,): xe_may(*L.p(W - .55, v), L.V, nho=True)
    ngan(L, 7.4, [(3.9, 4.8, F, F + 2.15)]); L.cua(3.9, 4.8, F, 7.4); L.hop(1.2, 3.2, 10.9, 11.7, F, F + .76, "go_do"); L.ghe(2.2, 12.05, F, 1, "vai_dam", .6); L.vat("sofa", .53, 9.0, F, math.pi / 2); L.va(.1, .95, 8.0, 10.0, F, F + .8); L.ban(1.3, 1.9, 8.4, 9.6, F, .42, "kinh"); L.vat("ket_sat", 4.65, 12.15, F); L.va(4.28, 5.02, 11.75, 12.55, F, F + 1.2)
    [L.den(W / 2, v, T) for v in (1.8, 5.5, 9.8)]; d(L, "Cầm đồ - quầy", 2.4, 1.6); d(L, "Phòng chủ nợ", 3.2, 9.0, F, (2.2, 12)); L.vat("television_02", .4, 4.2, F, 1.2); L.vat("wall_clock", 2.4, 7.4, F + 2.5); L.vat("cay_nho", 4.6, 8.3, F, .5, 1.0)
def linh_kien(L):
    nha_mo(L, "linh_kien", "Cửa hàng linh kiện máy tính (2 gian)", "cửa hàng", "LINH KIỆN MÁY TÍNH", 3, 3.7, "tuong_trang", kinh=True); W = L.W; T = KV[-1]["tran"] + F; H = ["bia", "nhua_den", "bia", "nhua"]; m = W / 2
    L.hop(m - .15, m + .15, 0, .3, F, F + 2.7, "tuong_trang"); L.hop(m - .12, m + .12, 5.0, 5.24, F, T, "tuong_trong")
    for a, b in ((.3, 1.4), (2.95, m - .15), (m + .15, 6.2), (6.2, W - .3)): L.hop(a, b, .14, .16, F, F + 2.7, "kinh"); L.khung(a, b, F, F + 2.7, .1)
    L.hop(1.4, 2.95, .14, .16, F + 2.2, F + 2.7, "kinh"); [L.hop(a, a + .02, .16, .9, F + .02, F + 2.18, "kinh") for a in (1.42, 2.91)]
    L.quay_kinh(.1, .7, 1.2, 5.2, F); L.quay_kinh(.7, 3.3, 5.2, 5.8, F); L.ke(.1, .45, 6.0, 7.2, F, 2.2, 6, hang=H); L.vat("man_hinh", 2.45, 5.5, F + .95, math.pi); L.dau(1.8, 6.4, F, .6, .17, "nhua_den")
    for v in (1.4, 2.3, 3.2, 4.1): L.vat("may_tinh", .4, v + .11, F + .95, math.pi / 2)
    L.ban(5.1, 6.3, 1.5, 4.6, F, .78)                                         # bàn trưng bày máy bộ
    for v in (1.85, 2.9, 3.95): L.vat("man_hinh", 5.74, v, F + .78, -math.pi / 2); L.hop(5.25, 5.4, v - .22, v + .22, F + .78, F + .8, "nhua_den", False); L.vat("may_tinh", 6.02, v + .42, F + .78, -math.pi / 2)
    L.hang_ke("ke_linh_kien", 2.0, 3, W - .48, 1.0, F, -1, .38, 1.8); L.ke(5.0, 5.9, 6.75, 7.25, F, 2.0, 5, hang=H)
    ngan(L, 7.3, [(1.85, 2.75, F, F + 2.15), (6.3, 7.2, F, F + 2.15)]); L.cua(1.85, 2.75, F, 7.3); L.cua(6.3, 7.2, F, 7.3); L.doc_t(7.42, L.D - .15, m - .06, m + .06, F, T, "tuong_trong")
    L.ban(.1, .85, 7.9, 10.4, F, .8); L.vat("may_tinh", .48, 8.42, F + .8, math.pi / 2 + .3); L.vat("man_hinh", .32, 9.55, F + .8, math.pi / 2); L.dau(1.2, 8.8, F); L.hang_ke("ke_kho", 1.22, 1, m - .57, 8.9, F, -1, .5)
    L.hang_ke("ke_kho", 1.22, 2, m + .1, 7.8, F, 1, .5); L.hang_ke("ke_kho", 1.22, 2, W - .6, 7.8, F, -1, .5); [L.hop(5.1 + i * .55, 5.55 + i * .55, 10.2, 10.65, F, F + rng.uniform(.3, .8), "bia") for i in range(3)]
    [L.den(u, v, T) for u in (m / 2, m * 1.5) for v in (1.8, 5.2, 9)]; d(L, "Linh kiện - quầy", 2.4, 2.4); d(L, "Linh kiện - khu máy bộ", 4.5, 1.5, F, (6, 5)); d(L, "Linh kiện - bàn sửa máy", 2.0, 9.0, F, (.4, 8.8)); d(L, "Linh kiện - kho", 6.6, 8.6, F, (6, 10.6)); [L.vat("cardboard_box_01", 7.3 + rng.uniform(-.3, .2), 9.0 + i * .4, F, rng.uniform(-.4, .4)) for i in range(2)]; L.vat("wall_clock", 3.6, 7.3, F + 2.5)

def nha_moi(L):
    W = L.W; g = 3.6; m = "tuong_trang"; h2 = 3.6; khu("nha_cho_thue", "Nhà cho thuê (nhà mới)", "nhà ở", tran=3.1, ngay="sau"); T = 3.4; su, sv = W - 1.05, 4.2
    L.hop(0, W, 0, L.D, 0, F, "gach_nen")
    for a, b in ((F, T), (h2, 6.7)): L.hop(0, .12, .2, L.D, a, b, "tuong_trong"); L.hop(W - .12, W, .2, L.D, a, b, "tuong_trong"); L.hop(.12, W - .12, L.D - .15, L.D, a, b, "tuong_trong")
    L.hop(0, su, .2, L.D, T, h2, "tran"); L.hop(su, W, .2, sv + 1.25, T, h2, "tran"); L.hop(su, W, sv + 4.75, L.D, T, h2, "tran"); L.hop(0, W, 0, .2, T, h2, m); o(L, 0, W, 0, L.D, 0, 6.8)
    lo = [(.5, 1.5, F, F + 2.2), (2.0, W - .5, F + .6, F + 2.2)]; L.ngang(0, W, 0, .2, F, T, m, lo); L.cua(.5, 1.5, F, .05, cao=2.2); L.cua_so(*lo[1], .06, True, 3)
    L.vat("sofa", .55, 3.0, F, math.pi / 2); L.va(.12, .97, 2.0, 4.0, F, F + .8); L.ban(1.4, 2.0, 2.4, 3.6, F, .42); L.hop(4.85, 5.28, 1.3, 2.9, F, F + .5, "go"); L.vat("man_hinh", 5.05, 2.1, F + .5, -math.pi / 2, 2.2)
    L.cau_thang(su, W - .12, sv, F, h2, -1); L.bep(.12, .72, 5.2, 8.0, F); L.vat("bep_ga", .42, 6.6, F + .82, math.pi / 2); L.hop(.12, .48, 5.2, 8.0, F + 1.5, F + 2.2, "go", False); L.vat("tu_lanh", .46, 8.42, F, math.pi / 2); L.va(.12, .8, 8.1, 8.75, F, F + 1.4); L.ban(1.9, 2.8, 5.8, 7.2, F); [L.ghe(u, v, F, q) for u, q in ((1.6, -2), (3.1, 2)) for v in (6.15, 6.85)]
    ngan(L, 9.0, [(1.6, 2.5, F, F + 2.1)], .12, su, g=T); L.cua(1.6, 2.5, F, 9.0, cao=2.1, m="cua_nhom"); L.wc(.6, 10.6, F); L.lavabo(.5, 9.45, F); L.hop(su - .1, su, 7.2, 8.95, F, T, "tuong_trong")
    ngan(L, 4.1, [(3.0, 3.9, h2, h2 + 2.15)], .12, W - .12, h2, 6.7); L.doc_t(4.22, L.D - .15, 2.7, 2.8, h2, 6.7, "tuong_trong", [(9.6, 10.5, h2, h2 + 2.15)]); L.ngang(0, W, 0, .2, h2, 6.7, m, [(.6, 2.2, h2 + .8, h2 + 2.2), (3.0, W - .6, h2 + .8, h2 + 2.2)]); L.cua_so(.6, 2.2, h2 + .8, h2 + 2.2, .06); L.cua_so(3.0, W - .6, h2 + .8, h2 + 2.2, .06)
    L.hop(su - .06, su, sv + 1.35, sv + 4.75, h2, h2 + .95, "", True, False); [L.hop(su - .04, su - .02, sv + 1.35 + i * .15, sv + 1.37 + i * .15, h2, h2 + .92, "sat", False) for i in range(23)]; L.hop(su - .06, su, sv + 1.35, sv + 4.75, h2 + .92, h2 + .96, "go", False); L.hop(su, W - .12, sv + 1.2, sv + 1.25, h2, h2 + .95, "sat")
    L.vat("giuong", .9, 6.0, h2, math.pi); L.va(.15, 1.65, 5.0, 7.0, h2, h2 + .6); L.tu(.12, .72, 8.0, 9.6, h2, 2.1); L.ban(.6, 2.2, .3, .95, h2); L.vat("man_hinh", 1.4, .5, h2 + .75, math.pi); L.vat("may_tinh", 2.0, .58, h2 + .75, math.pi); L.vat("ghe_xoay", 1.4, 1.32, h2, 0); L.va(1.4 - .22, 1.4 + .22, 1.32 - .22, 1.32 + .22, h2, h2 + .9); L.ke(4.9, 5.28, 1.0, 3.2, h2, 2.0, 5, "go", ["giay", "bia"])
    L.hop(0, W, 0, L.D, 6.7, 6.85, "tran"); L.hop(0, W, 0, .12, 6.85, 7.6, m); L.hop(0, .1, 0, L.D, 6.85, 7.6, m); L.hop(W - .1, W, 0, L.D, 6.85, 7.6, m); L.hop(0, W, L.D - .1, L.D, 6.85, 7.6, m); L.hop(0, W, -.9, 0, h2 - .14, h2 - .02, "phao", False); L.tru(3.5, 9.4, 7.6, 8.8, .5, "inox", 18); L.hop(.5, 2.8, 7.0, 10, 6.85, 9.2, m)
    L.hop(3.2, 5.0, -.03, 0, F + 2.35, F + 2.95, "bien_hieu"); L.chu("CHO THUÊ NHÀ", 4.1, -.035, F + 2.65, .2, rong=1.6)
    L.den(2.6, 2.6, T); L.den(2.2, 6.6, T); L.den(1.6, 10, T, False, .6); L.den(2.7, 2.2, 6.7); L.den(1.4, 7.2, 6.7); L.den(3.5, 9.8, 6.7)
    d(L, "Nhà cho thuê - ngoài cửa", 1.0, -1.6, VH, (1, 2)); d(L, "Nhà cho thuê - phòng khách", 2.6, 1.2); d(L, "Nhà cho thuê - bếp", 1.3, 7.6, F, (2.5, 5)); d(L, "Nhà cho thuê - phòng stream tầng 2", 3.4, 2.6, h2, (1.2, .6)); d(L, "Nhà cho thuê - phòng ngủ tầng 2", 1.9, 9.0, h2, (1, 5))
def sieu_thi(L):
    nha_mo(L, "sieu_thi", "Siêu thị mini", "cửa hàng", "SIÊU THỊ MINI", 2, 4.6, "tuong_trang", "gach_nen", kinh=True, ngay="sau"); W = L.W; T = KV[-1]["tran"] + F; H = ["bia", "nhua_do", "nhua_xanh", "nhua", "vang", "giay"]
    n = 8
    for i in range(n):
        a = .3 + (W - .6) * i / n; b = .3 + (W - .6) * (i + 1) / n
        if i == 3: L.hop(a - .9, a, .22, .24, F + .02, F + 2.68, "kinh"); continue
        L.hop(a, b, .14, .16, F, F + 2.7, "kinh"); L.khung(a, b, F, F + 2.7, .1)
    for u in (9.4, 11.6): L.hop(u, u + .7, 1.4, 3.2, F, F + .85, "nhua"); L.hop(u + .2, u + .5, 1.6, 1.65, F + .95, F + 1.2, "man_hinh", False)
    for u in (1.6, 4.0, 6.4, 8.8, 11.2, 13.6): [L.vat("ke_tap_hoa", u + .45 + q * .23, 5.2 + i * 1.2, F, q * math.pi / 2) for i in range(4) for q in (-1, 1)]; L.va(u, u + .9, 4.6, 9.4, F, F + 1.75)
    for i in range(6): u = .3 + i * 2.2; L.vat("tu_mat", u + 1.05, 10.86, F); L.va(u, u + 2.1, 10.5, 11.2, F, F + 2.1)
    [L.vat("ke_tap_hoa", .34, 1.8 + i * 1.2, F, math.pi / 2) for i in range(7)]; L.va(.1, .57, 1.2, 9.6, F, F + 1.75); [L.vat("ke_tap_hoa", W - .34, 4.0 + i * 1.2, F, -math.pi / 2) for i in range(5)]; L.va(W - .57, W - .1, 3.4, 9.4, F, F + 1.75); ngan(L, 11.25, [(15.1 - .35, 15.65, F, F + 2.15)] if W > 15.8 else [(W - 1.2, W - .3, F, F + 2.15)])
    L.hang_ke("ke_kho", 1.22, 7, .2, 12.82, F, 0, .5); [L.den(u, v, T, False, 1.5) for u in (3, 8, 13) for v in (2.5, 7)]; L.den(8, 12.3, T); d(L, "Siêu thị - lối vào", 6.5, 2.2, F, (8, 8)); d(L, "Siêu thị - giữa các kệ", 5.7, 7, F, (5.7, 12)); d(L, "Siêu thị - kho", 12, 12.2, F, (4, 12.2))

def xe_may(x, z, h, nho=False, y=None):
    """khối xe máy 1,9 m, hướng h=(dx,dz)"""
    y = F if nho else VH if y is None else y; a = Vector((h[0], 0, h[1])).normalized(); b = Vector((-a.z, 0, a.x))
    vat(rng.choice(["xe_so_do", "xe_so_xanh", "xe_so_den", "xe_ga_xanh", "xe_ga_trang", "xe_ga_do"]), x, y, z, math.atan2(a.x, a.z))
    e = a * .8; f = b * .3; hop(x - abs(e.x) - abs(f.x), x + abs(e.x) + abs(f.x), y, y + 1.0, z - abs(e.z) - abs(f.z), z + abs(e.z) + abs(f.z), "", True, False)

# ------------------------------------------------------------------ mặt đất
ROADS = [[171,0,221,735],[171,173,693,223],[171,537,693,587],[643,0,693,735]]
SW = [[129,0,171,173],[129,223,171,537],[129,587,171,735],[221,0,275,173],[275,127,643,173],[221,223,643,264],[221,264,268,537],[268,493,643,537],[221,587,643,624],[603,0,643,127],[603,264,643,493],[589,624,643,735],[693,0,733,735],[221,624,265,735],[129,173,171,223],[129,537,171,587]]
khu("pho", "Đường phố, vỉa hè", "ngoài trời"); KV[-1]["o"] = [[mx(0), 0, mz(0), mx(868), 12, mz(735)]]
EX = 280
DUONG_R = [(mx(171), mx(221), mz(-EX), mz(735 + EX)), (mx(643), mx(693), mz(-EX), mz(735 + EX)), (mx(221), mx(643), mz(173), mz(223)), (mx(221), mx(643), mz(537), mz(587))]; LO = []
for x0, x1, z0, z1 in DUONG_R: hop(x0, x1, -.3, 0, z0, z1, "duong", True, False)
RG, WB = 25, 2.8      # bán kính bo góc ngã tư (2,5 m), bề rộng bó vỉa vát (28 cm)
GOC = {(221, 173): (1, -1), (643, 173): (-1, -1), (221, 223): (1, 1), (643, 223): (-1, 1), (221, 537): (1, -1), (643, 537): (-1, -1), (221, 587): (1, 1), (643, 587): (-1, 1)}      # góc -> hướng vào trong vỉa hè
for (x, z), (a, b) in GOC.items(): hop(mx(x), mx(x + a * RG), -.3, 0, mz(z), mz(z + b * RG), "duong")
def khoi(P, y0, y1, m, col=True):
    """khối đùn từ đa giác lồi P (x, z)"""
    n = len(P); v = [(x, y0, z) for x, z in P] + [(x, y1, z) for x, z in P]; f = [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]; _them(MESH, (KHU[0], m), v, f); PHANG.append(["p", m, [[round(q, 2) for q in p] for p in P], 0, 0, 0, round(y0, 2), round(y1, 2)])
    if col: _them(COL, KHU[0], v, f)
def lui(r):
    """chữ nhật (px) lùi vào khỏi mép đường đúng bề rộng bó vỉa, bo tròn ở góc ngã tư -> đa giác (m)"""
    x0, z0, x1, z1 = r; giua = x0 >= 221 and x1 <= 643; X0 = x0 + (WB if x0 in (221, 693) else 0); X1 = x1 - (WB if x1 in (171, 643) else 0); Z0 = z0 + (WB if giua and z0 in (223, 587) else 0); Z1 = z1 - (WB if giua and z1 in (173, 537) else 0); P = []
    for x, z, X, Z, g0 in ((x0, z0, X0, Z0, 180), (x1, z0, X1, Z0, 270), (x1, z1, X1, Z1, 0), (x0, z1, X0, Z1, 90)):
        if (x, z) in GOC and giua: a, b = GOC[(x, z)]; P += [(mx(x + a * RG + (RG - WB) * math.cos(math.radians(g0 + 90 * i / 14))), mz(z + b * RG + (RG - WB) * math.sin(math.radians(g0 + 90 * i / 14)))) for i in range(15)]
        else: P.append((mx(X), mz(Z)))
    return P
for r in ([-160,-EX,171,735+EX],[221,-EX,643,173],[221,223,643,537],[221,587,643,735+EX],[693,-EX,1040,735+EX]): khoi(lui(r), -.3, VH - .012, "be_tong")
for r in SW: khoi(lui(r), VH - .012, VH, "via_he", False)
for a, b in ((129, 171), (221, 263), (601, 643), (693, 735)):
    for z0, z1 in ((-EX, 0), (735, 735 + EX)): khoi(lui([a, z0, b, z1]), VH - .012, VH, "via_he", False)
# bó vỉa vát: dốc từ mép đường lên bằng mặt vỉa hè; rãnh đan bê tông chạy dọc chân
CAT = [(0, -.05), (0, .018), (.012, .028), (.232, VH - .004), (.250, VH + .003), (WB * .1, VH + .003), (WB * .1, -.05)]
def vien(P, cat, m, col=False, ve=True):
    """kéo mặt cắt cat [(s, y)] dọc P = [(x, z, nx, nz)]; n hướng vào vỉa hè"""
    k = len(cat); v = [(x + nx * s, y, z + nz * s) for x, z, nx, nz in P for s, y in cat]; f = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(len(P) - 1) for j in range(k)] + [tuple(range(k)), tuple(range((len(P) - 1) * k, len(P) * k))]
    if ve: _them(MESH, (KHU[0], m), v, f)
    if col: _them(COL, KHU[0], v, f)
def canh(x0, z0, x1, z1, nx, nz): L = math.hypot(x1 - x0, z1 - z0) * .1; return L, lambda t: (mx(x0 + (x1 - x0) * t), mz(z0 + (z1 - z0) * t), nx, nz)
def cung(x, z, g0, g1):
    a, b = GOC[(x, z)]; cx, cz = mx(x + a * RG), mz(z + b * RG); R_ = RG * .1
    def f(t): g = math.radians(g0 + (g1 - g0) * t); return cx + R_ * math.cos(g), cz + R_ * math.sin(g), -math.cos(g), -math.sin(g)
    return R_ * math.pi / 2, f
A_, B_ = -EX, 735 + EX; G = RG
DUONG = [canh(171, A_, 171, B_, -1, 0), canh(693, A_, 693, B_, 1, 0),
    canh(221, A_, 221, 173 - G, 1, 0), cung(221, 173, 180, 90), canh(221 + G, 173, 643 - G, 173, 0, -1), cung(643, 173, 90, 0), canh(643, 173 - G, 643, A_, -1, 0),
    canh(221, 223 + G, 221, 537 - G, 1, 0), cung(221, 537, 180, 90), canh(221 + G, 537, 643 - G, 537, 0, -1), cung(643, 537, 90, 0), canh(643, 537 - G, 643, 223 + G, -1, 0), cung(643, 223, 0, -90), canh(643 - G, 223, 221 + G, 223, 0, 1), cung(221, 223, 270, 180),
    canh(221, B_, 221, 587 + G, 1, 0), cung(221, 587, 180, 270), canh(221 + G, 587, 643 - G, 587, 0, 1), cung(643, 587, 270, 360), canh(643, 587 + G, 643, B_, -1, 0)]
GA = ((171, 90), (221, 280), (171, 430), (221, 650), (330, 223), (480, 173), (540, 223), (330, 587), (560, 537), (643, 110), (693, 300), (643, 460), (693, 640))   # hố thu nước sát bó vỉa
BO = {}
for x, z in GA:
    for k, (L_, f) in enumerate(DUONG):
        if L_ < 4: continue
        (ax, az, nx, nz), (bx, bz, _, _) = f(0), f(1); X, Z = mx(x), mz(z); t = ((X - ax) * (bx - ax) + (Z - az) * (bz - az)) / L_ ** 2
        if 0 < t < 1 and math.hypot(ax + (bx - ax) * t - X, az + (bz - az) * t - Z) < .06:
            m = max(1, round(L_ / .5)); i = int(t * m); BO.setdefault(k, set()).update((i, i + 1)); q = f((i + 1) / m); e = L_ / m
            vat("song_chan_rac", q[0], 0, q[1], math.atan2(-nx, -nz)); h = (abs(nx) * .29 + abs(nz) * .505, abs(nz) * .29 + abs(nx) * .505); c = (q[0] - nx * .29, q[1] - nz * .29); LO.append((c[0] - h[0], c[0] + h[0], c[1] - h[1], c[1] + h[1])); break
    else: print("Error hố ga", x, z)
for k, (x, z) in enumerate(((196, 120), (196, 380), (300, 198), (520, 198), (668, 140), (668, 420), (400, 562), (196, 610), (668, 620))): vat("nap_cong_%d" % (1 + k % 2), mx(x), 0, mz(z), (k % 4) * math.pi / 2); LO.append((mx(x) - .44, mx(x) + .44, mz(z) - .44, mz(z) + .44))
for x0, x1, z0, z1 in DUONG_R:
    lo = [q for q in LO if q[1] > x0 and q[0] < x1 and q[3] > z0 and q[2] < z1]; Zs = sorted({z0, z1} | {min(max(v, z0), z1) for q in lo for v in q[2:]})
    for a, b in zip(Zs[:-1], Zs[1:]):
        x = x0
        for q in sorted(q for q in lo if q[2] < (a + b) / 2 < q[3]): hop(x, max(x, q[0]), -.3, 0, a, b, "duong", False); x = max(x, q[1])
        hop(x, x1, -.3, 0, a, b, "duong", False)
for kd, (L_, f) in enumerate(DUONG):
    cong = L_ < 4; n = max(1, round(L_ / (.5 if cong else 1.0))); h = .004 / (L_ / n); chia = 3 if cong else 1
    P = [f(i / (n * chia)) for i in range(n * chia + 1)]; vien(P, [(s + (.006 if 0 < i < 5 else 0), y - .007) for i, (s, y) in enumerate(CAT)], "be_tong", True)
    for i in range(n): e = rng.uniform(-.0025, .0025); vien([f((i + h + (1 - 2 * h) * j / chia) / n) for j in range(chia + 1)], [(s, y + (e if y > 0 else 0)) for s, y in CAT], "bo_via")
    m = max(1, round(L_ / .5)); bo = BO.get(kd, ())
    if not bo: vien(P, [(-.30, -.03), (-.30, .002), (.001, .001), (.001, -.03)], "be_tong")
    else:
        i = 0
        while i < m:
            j = i
            while j < m and j not in bo: j += 1
            if j > i: vien([f(i / m), f(j / m)], [(-.30, -.03), (-.30, .002), (.001, .001), (.001, -.03)], "be_tong")
            i = j + 1
    for i in [q for q in range(m) if q not in bo]: e = rng.uniform(-.001, .001); vien([f((i + .008 + .984 * j / 2) / m) for j in range(3 if cong else 1)] + ([f((i + .992) / m)] if not cong else []), [(-.295, -.03), (-.295, .007 + e), (-.004, .004 + e), (-.004, -.03)], "bo_via")

# ------------------------------------------------------------------ dãy nhà
BL = {"pho": ([0,0,122,130], "e"), "com": ([0,147,123,268], "e"), "vang": ([0,289,128,425], "e"), "photo": ([0,447,128,577], "e"), "tro": ([0,597,129,720], "e"), "bida": ([275,0,422,127], "s"), "no": ([458,0,603,127], "s"), "thue": ([268,266,430,379], "n"), "thue2": ([268,380,430,493], "s"), "lk": ([265,624,589,733], "n"), "d1": ([733,0,868,158], "w"), "d2": ([733,178,868,338], "w"), "d3": ([733,358,868,518], "w"), "d4": ([733,538,868,735], "w")}
DAY = []
def khung_day(r, side):
    x0, z0, x1, z1 = mx(r[0]), mz(r[1]), mx(r[2]), mz(r[3])
    if side == "e": return Lo((x1, z1), "e", z1 - z0, x1 - x0)
    if side == "w": return Lo((x0, z0), "w", z1 - z0, x1 - x0)
    if side == "s": return Lo((x0, z1), "s", x1 - x0, z1 - z0)
    return Lo((x1, z0), "n", x1 - x0, z1 - z0)
def day_nha(r, side, ds, ten="pho"):
    LC[0] = "lcx" if XA[0] else "lc%d" % len(DAY); DAY.append(r); TUI.clear()
    B = khung_day(r, side); co = sum(q[0] for q in ds if q[1]); con = sum(q[0] for q in ds if not q[1]); k = (B.W - co) / con if con else 1; u = 0
    for w, f in ds:
        w = w if f else w * k; L = B.con(u, w); KHU[0] = "pho"
        if f: f(L)
        else: nha_kin(L)
        u += w
    KHU[0] = "pho"
def hang_xom(L): nha_kin(L, 3)
D = lambda *a: [(w, None) for w in a]
day_nha(*BL["pho"], D(4.2) + [(4.6, quan_pho)] + D(4.2)); day_nha(*BL["com"], D(3.7) + [(4.6, quan_com)] + D(3.8)); day_nha(*BL["vang"], D(4.5) + [(4.8, tiem_vang)] + D(4.3)); day_nha(*BL["photo"], D(4.2) + [(4.6, quan_photo)] + D(4.2))
day_nha(*BL["tro"], [(4.2, nha_ba_nam), (4.0, nha_tro)] + D(4.1)); day_nha(*BL["bida"], [(7.2, bida)] + D(3.7) + [(3.8, goc(hep=1))]); day_nha(*BL["no"], [(4.6, goc(hep=-1)), (5.2, cam_do), (4.7, goc(1))])
day_nha(*BL["thue"], [(3.6, goc(hep=-1))] + D(3.6) + [(5.4, nha_moi), (3.6, goc(1))]); day_nha(*BL["thue2"], [(4, goc(-1))] + D(4.1, 4.1) + [(4, goc(hep=1))]); day_nha(*BL["lk"], [(4, goc(-1))] + D(4) + [(8.4, linh_kien)] + D(4, 4) + [(4, goc(1))])
day_nha(*BL["d1"], D(4, 3.9, 4, 3.9)); day_nha(*BL["d2"], D(4, 4.1, 3.9, 4)); day_nha(*BL["d3"], [(16.0, sieu_thi)]); day_nha(*BL["d4"], D(3.9, 4, 4, 3.9, 3.9))
# phố kéo dài hai đầu (chỉ nhìn), bịt cuối tầm mắt
XA[0] = True
for z0, z1 in ((-EX, -6), (741, 735 + EX)):
    n = (z1 - z0) * .1
    for r, s in (([5, z0, 129, z1], "e"), ([263, z0, 385, z1], "w"), ([480, z0, 601, z1], "e"), ([735, z0, 860, z1], "w")): day_nha(r, s, D(*[rng.uniform(.9, 1.1) for _ in range(int(n / 4.2))]))
for a, b in ((120, 275), (592, 745)): day_nha([a, -EX - 120, b, -EX], "s", D(1, 1.1, .9, 1)); day_nha([a, 735 + EX, b, 855 + EX], "n", D(1, 1.1, .9, 1))
XA[0] = False
# khối nhà nền phía sau
def nen_nha(x0, x1, z0, z1):
    x = x0
    while x < x1 - 2:
        w = min(rng.uniform(4, 7), x1 - x); z = z0
        while z < z1 - 2:
            q = min(rng.uniform(7, 12), z1 - z); c = rng.uniform(7, 19); m = mau_tuong(); hop(x, x + w, 0, c, z, z + q, m, False); hop(x + .5, x + w * .6, c, c + 2.3, z + 1, z + 4, m, False); tru(x + w * .7, z + q * .7, c + .6, c + 1.7, .5, "inox", 12); z += q
        x += w
nen_nha(mx(-155), mx(-3), mz(-60), mz(795)); nen_nha(mx(871), mx(1030), mz(-60), mz(795)); nen_nha(mx(390), mx(476), mz(-260), mz(-4)); nen_nha(mx(390), mx(476), mz(739), mz(995)); nen_nha(mx(268), mx(600), mz(738), mz(741))
# ngõ hẹp giữa các dãy: bịt cuối bằng tường gạch
for x0, x1, z0, z1 in ((0, 6, 130, 147), (0, 6, 268, 289), (0, 6, 425, 447), (0, 6, 577, 597), (0, 6, 720, 735), (422, 458, 0, 3), (862, 868, 158, 178), (862, 868, 338, 358), (862, 868, 518, 538)): hop(mx(x0), mx(x1), 0, 2.8, mz(z0), mz(z1), "gach_do")
khu("ngo_giua", "Ngõ hẹp cạnh công trường", "ngoài trời"); KV[-1]["o"] = [[mx(430), 0, mz(266), mx(451), 6, mz(493)]]; KV[-1]["diem"] = [{"ten": "Ngõ hẹp cạnh công trường", "p": [mx(440.5), VH, mz(300)], "nhin": [mx(440.5), VH, mz(480)]}]
KV.append({"ma": "ngo_bida", "ten": "Ngõ cụt cạnh cầm đồ", "loai": "ngoài trời", "tran": None, "ngay": "1-3", "o": [[mx(422), 0, mz(3), mx(458), 6, mz(127)]], "diem": [{"ten": "Ngõ cụt cạnh cầm đồ", "p": [mx(440), VH, mz(110)], "nhin": [mx(440), VH, 0 + mz(5)]}], "den": []})
KHU[0] = "ngo_giua"
KHU[0] = "ngo_bida"
for x, z in ((428, 20), (436, 14), (431, 34)): tru(mx(x), mz(z), VH, VH + .85, .3, "kim_loai", 16, .33, True)

# ------------------------------------------------------------------ công trường
def cong_truong():
    khu("cong_truong", "Công trường bỏ hoang", "ngoài trời", ngay="sau"); x0, x1, z0, z1 = mx(451), mx(603), mz(264), mz(493); KV[-1]["o"] = [[x0, 0, z0, x1, 10, z1]]; xc = (x0 + x1) / 2
    hop(x0, x1, VH - .01, VH + .03, z0, z1, "dat"); H = VH + 2.2
    def rao(a, b, c, e): hop(a, b, VH, H, c, e, "ton_rao")
    rao(x0, x0 + .04, z0, z1); rao(x1 - .04, x1, z0, z1); rao(x0, x1, z1 - .04, z1); rao(x0, xc - 1.6, z0, z0 + .04); rao(xc + 1.6, x1, z0, z0 + .04)
    for x in (xc - 1.6, xc + 1.55): hop(x, x + .08, VH, H + .2, z0 - .02, z0 + .08, "sat")
    a = Vector((xc - 1.55, 0, z0 + .04))                                   # cánh cổng hé
    hop(xc - 1.55, xc - 1.51, VH + .05, H, z0 + .1, z0 + 1.6, "ton_rao"); hop(xc + 1.5, xc + 1.54, VH + .05, H, z0 + .1, z0 + 1.6, "ton_rao")
    L = Lo((x1 - 1.6, z0 + 5.0), "n", 12, 13); CX = (0, 4.0, 8.0, 11.6); CV = (0, 4.2, 8.4, 12.6)
    for i, u in enumerate(CX):
        for j, v in enumerate(CV):
            t = 7.2 if j < 3 else rng.uniform(4.2, 6.2); L.hop(u, u + .35, v, v + .35, 0, t, "be_tong"); [L.hop(u + a, u + a + .016, v + b, v + b + .016, t, t + rng.uniform(.5, .9), "sat_gi", False) for a in (.04, .29) for b in (.04, .29)]
    L.hop(-.2, 8.0, -.2, 12.95, 3.5, 3.65, "be_tong"); L.hop(8.0, 11.95, -.2, 4.4, 3.5, 3.65, "be_tong"); L.hop(8.0, 11.95, 9.5, 12.95, 3.5, 3.65, "be_tong"); L.hop(-.2, 11.95, -.2, 8.75, 6.9, 7.05, "be_tong")
    L.cau_thang(8.4, 9.4, 4.7, VH + .03, 3.65, 0, 19, .25); L.ngang(.35, 4.0, 12.7, 12.85, VH, 3.5, "gach_do", [(1.2, 2.4, 1.1, 2.4)]); L.doc_t(4.55, 8.4, .05, .2, VH, 3.5, "gach_do"); L.hop(4.35, 8, 8.45, 8.6, VH, 1.6, "gach_do")
    for u in (12.4, 13.0):
        for v in (0, 1.8, 3.6, 5.4): L.tru(u - .15, v, VH, 6.4, .025, "sat", 6)
    for y in (1.9, 3.8, 5.7): L.hop(12.2, 12.95, -.1, 5.5, y, y + .04, "go", False)
    rg = random.Random(5)
    for k, (u, v) in enumerate(((2.5, 15.6), (6.2, 15.9), (10.2, 15.2), (1.0, -2.6), (10.8, -2.9))):
        if k % 2 == 0:
            for i in range(5):
                for j in range(5 - (i > 2)): L.hop(u - .6 + j * .24, u - .6 + j * .24 + .22, v - .5, v + .5, VH + .03 + i * .11, VH + .13 + i * .11, "gach_do", False)
            L.va(u - .6, u + .6, v - .5, v + .5, VH, VH + .55)
        else:
            for i in range(4):
                for j in range(3): L.hop(u - .7 + j * .47, u - .25 + j * .47, v - .32 + rg.uniform(-.04, .04), v + .32, VH + .03 + i * .14, VH + .16 + i * .14, "vai", False)
            L.va(u - .7, u + .7, v - .35, v + .35, VH, VH + .6)
    KV[-1]["diem"] = [{"ten": "Công trường - cổng", "p": [xc, VH, z0 + 2.2], "nhin": [xc, VH, z0 + 9]}]; d(L, "Công trường - tầng 1", 6, 6, VH, (2, 11)); d(L, "Công trường - tầng 2", 6, 11, 3.65, (6, 2)); d(L, "Công trường - góc trong", 6, 14.4, VH, (1, 16)); L.vat("ladder_sectioned_01", 4.7, 8.3, VH, 0); [L.vat("cement_bag", 9.6 + (i % 2) * .5, 1.2 + rng.uniform(-.05, .05), VH + .03 + (i // 2) * .16, 1.57 + rng.uniform(-.12, .12)) for i in range(7)]; L.vat("old_tyre", 1.0, 14.8, VH + .33, 1.2)
    for i in range(26): vat(rng.choice(["co_1", "co_2", "co_3", "co_4", "fern_02"]) if i % 4 else "fern_02", rng.uniform(x0 + .3, x1 - .3), VH + .03, rng.choice([rng.uniform(z1 - 2.4, z1 - .3), rng.uniform(z0 + .3, z0 + 2.4)]), rng.uniform(0, 6), rng.uniform(1.2, 2.4) if i % 4 else rng.uniform(.6, .9))
    dan("chu_congtruong", xc - 4.4, 1.35, z0, (0, 0, -1), 2.6, .9); dan("chu_khoan", x1, 1.2, z0 + 6, (1, 0, 0), 2.0, .62); dan("chu_phot", x1, 1.3, z0 + 14.5, (1, 0, 0), 1.8, .85); dan("chu_cam", x1 - 5, 1.2, z1, (0, 0, 1), 1.9, .4)
cong_truong()
# ------------------------------------------------------------------ bãi ve chai chú Tư + quán trà đá
def ve_chai():
    khu("ve_chai", "Bãi ve chai chú Tư", "nhân vật"); x0, x1, z0, z1 = mx(229), mx(275), mz(0), mz(80); KV[-1]["o"] = [[x0, 0, z0, x1, 4, z1]]
    hop(x0, x1, VH, VH + 2.1, z0, z0 + .05, "ton_gi"); hop(x0, x0 + .04, VH, VH + 1.7, z0, z1 - 3, "ton_gi"); L = Lo((x0, z1), "s", x1 - x0, z1 - z0); L.doc(.3, 4.5, 4.4, 7.9, 2.9, 2.35, .03, "ton_gi")
    for u in (.35, 4.4):
        for v in (4.5, 7.8): L.hop(u, u + .06, v, v + .06, VH, 2.6, "go", False)
    rg = random.Random(4)
    for i in range(34): u, v = rg.uniform(.4, 4.1), rg.uniform(5.6, 7.5); w = rg.uniform(.25, .6); y = VH + rg.uniform(0, .75) * (v - 5) / 2.5; L.hop(u, u + w, v, v + w * .8, y, y + rg.uniform(.15, .4), rg.choice(["bia", "bia", "nhua", "kim_loai", "nhua_xanh", "giay"]), False)
    L.va(.3, 4.5, 5.6, 7.9, VH, VH + 1.1); L.hop(3.2, 4.3, 2.0, 3.0, VH + .35, VH + .4, "kim_loai"); L.hop(3.7, 3.75, 2.9, 2.95, VH + .4, VH + 1.2, "kim_loai", False); L.dau(1.2, 3.2, VH, .27, .13)
    d(L, "Ve chai chú Tư", 2.2, 1.0, VH, (2.4, 6)); [L.vat("old_tyre", 4.1 + rng.uniform(-.1, .1), 3.6 + i * .16, VH + .3, math.pi + rng.uniform(-.1, .1)) for i in range(4)]; L.vat("television_02", 1.0, 5.3, VH, .4); L.vat("plastic_crate_01", 1.7, 5.2, VH, .8); L.vat("plastic_crate_02", 2.4, 5.3, VH, .2); L.vat("trashbag", 3.1, 5.2, VH, 1); L.vat("trashbag", 3.6, 5.35, VH, 2.4); L.vat("plastic_bottle_gallon", 2.0, 4.8, VH, 1); L.vat("plastic_monobloc_chair_01", 1.3, 2.6, VH, 2.6)
    [L.vat("cardboard_box_01", rng.uniform(.6, 3.8), rng.uniform(5.7, 7.0), VH + rng.uniform(.35, .75), rng.uniform(0, 6), 1.1) for i in range(9)]
ve_chai()
def tra_da():
    khu("tra_da", "Quán trà đá góc phố", "vỉa hè"); x, z = mx(262), mz(242); KV[-1]["o"] = [[x - 2.4, 0, z - 1.7, x + 2.4, 3, z + 1.7]]; L = Lo((x - 2, z + 1), "s", 4, 2)
    L.vat("ban_tra_da", .7, 1.1, VH); L.va(.15, 1.25, .7, 1.5, VH, VH + .8)
    GT = lambda u, v, m, h=0., g=None: L.vat("ghe_thap_" + m, u, v, VH + h, rng.uniform(0, 6.28) if g is None else g)
    for (u, v), ten, G in (((2.2, .7), "ban_nhua_1", ((-.50, .04, "do"), (.52, .02, "xanh"), (.03, .53, "do"))), ((3.5, 1.2), "ban_nhua_2", ((-.51, .05, "xanh"), (.50, -.06, "do"), (0, .52, "do"), (.04, -.54, "xanh")))):
        L.vat(ten, u, v, VH, rng.uniform(-.12, .12)); L.va(u - .25, u + .25, v - .25, v + .25, VH, VH + .42)
        for a, b, m in G: GT(u + a, v + b, m); L.va(u + a - .14, u + a + .14, v + b - .14, v + b + .14, VH, VH + .27)
    for i in range(6): GT(-.12 + rng.uniform(-.006, .006), 1.15 + rng.uniform(-.006, .006), "do" if i != 3 else "xanh", i * .052, .2 + rng.uniform(-.05, .05))      # chồng ghế để dành
    L.va(-.26, .02, 1.0, 1.3, VH, VH + .55); a = L.p(1.62, 1.75); L.vat("o_che", 1.62, 1.75, VH, .2); hop(a[0] - .15, a[0] + .15, VH, VH + 1.2, a[1] - .15, a[1] + .15, "", True, False)
    d(L, "Quán trà đá", 1.9, -.9, VH, (2, 1.5))
tra_da()

# ------------------------------------------------------------------ cây, cột điện, dây, xe, rác
KHU[0] = "pho_do"
for x, z in ((162,135),(162,280),(162,440),(162,575),(300,232),(480,232),(580,596),(330,528),(520,528),(634,95),(634,330),(634,450),(634,690),(702,90),(702,300),(702,470),(702,660)):
    X, Z = mx(x), mz(z); g = rng.uniform(.17, .26); c = rng.uniform(3.4, 4.4); tru(X, Z, VH - .02, VH + .03, .53, "dat", 40)
    vong = lambda t: (X + .6 * math.cos(t), Z + .6 * math.sin(t), -math.cos(t), -math.sin(t)); CT_ = [(0, -.02), (0, .085), (.012, .097), (.028, .102), (.072, .102), (.088, .097), (.10, .085), (.10, -.02)]; vien([vong(math.pi * i / 24) for i in range(49)], [(.004, VH - .02), (.004, VH + .094), (.096, VH + .094), (.096, VH - .02)], "be_tong")
    for i in range(8): e = rng.uniform(-.003, .003); vien([vong(math.pi / 4 * (i + .008 + .984 * j / 6)) for j in range(7)], [(q, VH + y + e) for q, y in CT_], "bo_via")      # vành đá tròn 8 viên quanh gốc
    vat(rng.choice(["cay_1", "cay_2"]), X, VH, Z, rng.uniform(0, 6.28), rng.uniform(.8, .98)); hop(X - .16, X + .16, VH, 3, Z - .16, Z + .16, "", True, False)
    dan("la_rung", X + rng.uniform(-.5, .5), VH, Z + rng.uniform(-.5, .5), (0, 1, 0), 2.6, 2.6, rng.uniform(0, 6))
    for i in range(3): vat("co_%d" % rng.randint(1, 4), X + rng.uniform(-.4, .4), VH, Z + rng.uniform(-.4, .4), rng.uniform(0, 6), rng.uniform(1, 1.8))
COT = [(226,22,0),(233,161,1),(226,382,0),(233,599,1),(226,712,0),(400,168,0),(560,168,1),(380,592,1),(530,592,0),(698,22,0),(698,168,0),(698,380,1),(698,592,0),(698,712,0)]
NHIP = [(0,1),(1,2),(2,3),(3,4),(1,5),(5,6),(6,10),(3,7),(7,8),(8,12),(9,10),(10,11),(11,12),(12,13)]
for x, z, b in COT:
    X, Z = mx(x), mz(z); tru(X, Z, VH, 8.8, .17, "be_tong", 14, .11, True)
    for y in (8.3, 7.4, 6.4): hop(X - .8, X + .8, y, y + .08, Z - .04, Z + .04, "sat", False); hop(X - .04, X + .04, y - .1, y - .02, Z - .8, Z + .8, "sat", False)
    for k in range(3): tru(X - .7 + k * .7, Z, 8.38, 8.55, .05, "su", 8)
    if b: q = -1 if z < 300 else 1; vat("bien_ap", X, 5.0, Z + .58 * q, 0, 1.05); hop(X - .9, X + .9, 4.9, 5.0, Z - .1 * q, Z + 1.0 * q, "sat", False)
    vat("power_box_01", X, 2.1, Z - .19, math.pi, 1.25)
    for k in range(3): r = rng.uniform(.18, .3); ong([(X + r * math.cos(i * .63) + .2, 5.9 + k * .13 + r * math.sin(i * .63), Z + .17) for i in range(11)], .02, "day_dien")
    q = Vector((math.cos(0), 0, 0)); 
    if x < 240: ex = (X - 1.6, 7.5, Z)
    elif x == 698: ex = (X - 1.6, 7.5, Z)
    else: ex = (X, 7.5, Z + (1.5 if z < 300 else -1.5))
    ong([(X, 7.0, Z), ((X + ex[0]) / 2, 7.5, (Z + ex[2]) / 2), ex], .03, "sat", 6); hop(ex[0] - .28, ex[0] + .28, 7.42, 7.5, ex[2] - .12, ex[2] + .12, "den_duong", False)
    KV[0]["den"].append([round(ex[0], 2), 7.3, round(ex[2], 2)])
KHU[0] = "day"
for i, j in NHIP:
    a, b = COT[i], COT[j]; A = (mx(a[0]), mz(a[1])); B = (mx(b[0]), mz(b[1]))
    for k in range(3): day((A[0] - .7 + k * .7, 8.55, A[1]), (B[0] - .7 + k * .7, 8.55, B[1]), .35, .01)
    for k in range(11): q = rng.uniform(-.3, .3); day((A[0] + q, 6.5 + rng.uniform(-.35, 1.0), A[1] + q * .3), (B[0] + q, 6.5 + rng.uniform(-.35, 1.0), B[1] + q * .3), rng.uniform(.35, 1.25), rng.choice([.01, .013, .02]))
for i, (x, z, _) in enumerate(COT):
    for k in range(6):
        dzz = rng.uniform(-6, 6); side = [(-12.9 - 45.15 + 58.1, 0)]
        if x < 240: t = (mx(127), rng.uniform(3.4, 5), mz(z) + dzz)
        elif x == 698: t = (mx(735), rng.uniform(3.4, 5), mz(z) + dzz)
        elif z < 300: t = (mx(x) + dzz * .6, rng.uniform(3.4, 5), mz(125))
        else: t = (mx(x) + dzz * .6, rng.uniform(3.4, 5), mz(626))
        if -36 < t[2] < 36: day((mx(x), 6.6, mz(z)), t, rng.uniform(.2, .8), .008)
KHU[0] = "pho_do"
XE = [(x + 15, z, 1, 0) for x, z in ((122, 28), (122, 104), (123, 160), (123, 244), (128, 306), (128, 394), (128, 406), (128, 468), (128, 546))] + [(733 - 15, z, -1, 0) for z in (45, 60, 200, 212, 372, 384, 560, 600, 612)]
XE += [(x, 127 + 15, 0, 1) for x in (356, 368, 480, 582)] + [(x, 266 - 15, 0, -1) for x in (322, 380, 412)] + [(x, 624 - 15, 0, -1) for x in (310, 372, 384, 560)] + [(x, 493 + 15, 0, 1) for x in (300, 404)] + [(268 - 15, z, -1, 0) for z in (340, 352, 440)]
for x, z, hx, hz in XE: e = rng.uniform(-.12, .12); xe_may(mx(x), mz(z), (hx + (e if hz else 0), hz + (e if hx else 0)))
def thung_rac(x, z, h, m, i):
    """thùng rác nhựa 240 lít (model dựng riêng); h = hướng quay ra. Vài thùng đầy, nắp kênh"""
    a = Vector((h[0], 0, h[1])); b = Vector((-a.z, 0, a.x)); vat(("thung_day_" if i in (1, 5, 10, 11) else "thung_rac_") + ("cam" if m == "nhua_cam" else "xanh"), x, VH, z, math.atan2(a.x, a.z) + rng.uniform(-.10, .10))
    e = (abs(a.x) * .37 + abs(b.x) * .3, abs(a.z) * .37 + abs(b.z) * .3); hop(x - e[0], x + e[0], VH, VH + 1.05, z - e[1], z + e[1], "", True, False)
    KV[0]["diem"].append({"ten": "Thùng rác %d" % i, "p": [round(x + a.x * .95, 2), VH, round(z + a.z * .95, 2)], "nhin": [round(x, 2), VH, round(z, 2)]})
# đầu ngõ (nép tường) và cạnh cột điện, sát bó vỉa, quay vào vỉa hè
for i, (x, z, hx, hz, m) in enumerate(((112, 134.5, 0, 1, "nhua_xanhla"), (108, 272.5, 0, 1, "nhua_xanhla"), (112, 429.5, 0, 1, "nhua_xanhla"), (112, 581.5, 0, 1, "nhua_cam"), (748, 162.5, 0, 1, "nhua_xanhla"), (748, 522.5, 0, 1, "nhua_xanhla"), (426.5, 112, 1, 0, "nhua_cam"), (229, 394, 1, 0, "nhua_xanhla"), (412, 165.5, 0, -1, "nhua_xanhla"), (574, 165.5, 0, -1, "nhua_cam"), (542, 594.5, 0, 1, "nhua_xanhla"), (700, 392, 1, 0, "nhua_xanhla"), (635, 512, -1, 0, "nhua_cam")), 1): thung_rac(mx(x), mz(z), (hx, hz), m, i)
KHU[0] = "pho_do"
for i in range(15): x, z = rng.choice([(rng.uniform(176, 216), rng.uniform(10, 720)), (rng.uniform(648, 688), rng.uniform(10, 720)), (rng.uniform(230, 640), rng.uniform(178, 218)), (rng.uniform(230, 640), rng.uniform(542, 582))]); k = ("va_nhua", "vet_nut", "vet_dau")[i % 3]; w = {"va_nhua": rng.uniform(1.0, 2.2), "vet_nut": 2.4, "vet_dau": rng.uniform(.5, 1.1)}[k]; dan(k, mx(x), 0, mz(z), (0, 1, 0), w, w * rng.uniform(.6, 1), rng.choice([0, 1.57]) if k == "va_nhua" else rng.uniform(0, 6))
for x, z, hx, hz in XE[::2]: dan("vet_dau", mx(x), VH, mz(z), (0, 1, 0), .8, .7, rng.uniform(0, 6))
for x, z, n in ((268, 372, (-1, 0, 0)), (268, 452, (-1, 0, 0))): dan("vet_nut", mx(x), 2.2, mz(z), n, 1.6, 1.6, 1.4)
for ten, x, y, z, n, w, h in (("chu_khoan", 122, 1.55, 130.2, (0, 0, 1), 1.5, .5), ("chu_vaxe", 118, 1.4, 146.8, (0, 0, -1), 1.0, .55), ("chu_phot", 116, 1.4, 268.2, (0, 0, 1), 1.6, .75), ("chu_khoan", 118, 1.5, 425.2, (0, 0, 1), 1.7, .55), ("chu_cam", 118, 1.6, 577.2, (0, 0, 1), 1.6, .32), ("chu_khoan", 422, .72, 96, (1, 0, 0), 1.5, .46), ("chu_phot", 742, 1.5, 158.2, (0, 0, 1), 1.6, .75), ("chu_khoan", 742, 1.5, 518.2, (0, 0, 1), 1.6, .5)): dan(ten, mx(x), y, mz(z), n, w, h, rng.uniform(-.03, .03))
for x, z, _ in COT:
    for k in range(rng.randint(1, 3)): a = rng.uniform(-.9, .9) + (0 if k % 2 else math.pi); dan("to_%d" % rng.randrange(3), mx(x) + .15 * math.sin(a), 1.35 + k * .25, mz(z) + .15 * math.cos(a), (math.sin(a), 0, math.cos(a)), .26, .19, rng.uniform(-.12, .12))
for x0, z0, x1, z1 in ((432, 268, 432, 492), (449, 268, 449, 492), (424, 6, 424, 126), (456, 6, 456, 126), (8, 131, 120, 131), (8, 270, 120, 270), (8, 427, 120, 427), (8, 579, 120, 579), (640, 266, 640, 490), (605, 266, 605, 490)):
    for i in range(9): t = rng.random(); vat("fern_02" if rng.random() < .12 else "co_%d" % rng.randint(1, 4), mx(x0 + (x1 - x0) * t), VH, mz(z0 + (z1 - z0) * t), rng.uniform(0, 6), rng.uniform(.9, 1.7) if i else .5)
for x, z in ((428, 30), (433, 26), (442, 470)): vat("trashbag", mx(x), VH, mz(z), rng.uniform(0, 6), 1.1)
for x, z in ((447, 300), (434, 382), (447, 455)): vat("plastic_container", mx(x), VH, mz(z) + 1.1, rng.uniform(1.3, 1.8), .8); vat("plastic_crate_02", mx(x), VH, mz(z), rng.uniform(0, 6)); vat("cardboard_box_01", mx(x), VH, mz(z) + .5, rng.uniform(0, 6), 1.2)
vat("utility_box_01", mx(232), VH, mz(148), math.pi / 2, 1.0); hop(mx(232) - .25, mx(232) + .25, VH, VH + 1.1, mz(148) - .26, mz(148) + .26, "", True, False)
# nắp hố ga trên vỉa hè
tranh = [(q[1], q[3], 1.35 if q[0].startswith("cay") else .95) for q in DO if q[2] < .6 and not q[0].startswith(("co_", "fern", "song_", "nap_"))] + [(mx(x), mz(z), .9) for x, z, _ in COT]; nk = 0
for L_, f in DUONG:
    if L_ < 4: continue
    t = 5.0
    while t < L_ - 3:
        x, z, nx, nz = f(t / L_); x += nx * 1.02; z += nz * 1.02
        if mz(6) < z < mz(729) and all(math.hypot(x - a, z - b) > r_ for a, b, r_ in tranh): vat("nap_he_%d" % (1 + nk % 2), x, VH, z, math.atan2(-nx, -nz)); nk += 1; t += 11.5
        else: t += .9
print("nắp vỉa hè", nk)
# rào chắn cuối phố
for z in (-8, 743):
    for x0, x1 in ((171, 221), (643, 693)):
        for i in range(3): a = mx(x0) + .2 + i * 1.6; hop(a, a + 1.4, .55, .95, mz(z) - .03, mz(z) + .03, "rao_chan", False); [hop(a + q, a + q + .05, 0, 1.0, mz(z) - .25, mz(z) + .25, "rao_chan", False) for q in (.1, 1.25)]
    hop(mx(-20), mx(900), 0, 4, mz(-6 if z < 0 else 735), mz(0 if z < 0 else 741), "", True, False)
KV[0]["diem"] += [{"ten": "Ngã tư nhà trọ", "p": [mx(196), 0, mz(562)], "nhin": [mx(196), 0, mz(200)]}, {"ten": "Phố trên", "p": [mx(235), 0, mz(198)], "nhin": [mx(640), 0, mz(198)]}, {"ten": "Phố đông", "p": [mx(668), 0, mz(700)], "nhin": [mx(668), 0, mz(100)]}, {"ten": "Phố dưới", "p": [mx(630), 0, mz(562)], "nhin": [mx(230), 0, mz(562)]}, {"ten": "Phố tây", "p": [mx(196), 0, mz(30)], "nhin": [mx(196), 0, mz(500)]}]

# ------------------------------------------------------------------ dựng lưới + xuất
MAU = {"duong":(.16,.16,.17),"via_he":(.42,.36,.32),"bo_via":(.55,.54,.52),"be_tong":(.46,.45,.43),"dat":(.3,.24,.18),"gang":(.12,.12,.12),"tuong_vang":(.74,.6,.34),"tuong_kem":(.76,.7,.56),"tuong_trang":(.8,.79,.75),"tuong_xanh":(.5,.64,.62),"tuong_hong":(.72,.54,.48),"tuong_xam":(.56,.56,.55),"tuong_trong":(.78,.77,.72),"tran":(.82,.82,.8),"phao":(.7,.67,.6),"da":(.34,.33,.33),"gach_nen":(.6,.55,.48),"gach_bong":(.5,.38,.3),"gach_men":(.78,.8,.8),"gach_do":(.5,.24,.16),"go":(.42,.27,.15),"go_do":(.27,.1,.05),"cua_go":(.35,.2,.1),"cua_sat":(.2,.32,.3),"cua_nhom":(.6,.62,.63),"cua_cuon":(.52,.54,.55),"khung_cua":(.28,.17,.1),"kinh":(.6,.72,.72),"kinh_toi":(.05,.06,.07),"kim_loai":(.5,.5,.51),"inox":(.68,.69,.7),"tt_kem":(.84,.80,.70),"tt_xanh":(.70,.80,.76),"tt_trang":(.86,.86,.83),"tt_hong":(.84,.74,.68),"san_1":(.70,.60,.48),"san_2":(.55,.40,.32),"san_3":(.68,.62,.52),"san_4":(.60,.56,.52),"san_go":(.56,.40,.26),"sat":(.13,.17,.16),"sc_la":(.10,.30,.20),"sc_ngoc":(.16,.45,.42),"sc_lam":(.16,.30,.48),"sc_nau":(.28,.15,.09),"sc_kem":(.78,.72,.58),"sc_trang":(.84,.84,.80),"sc_xam":(.28,.30,.32),"go_canh_gian":(.40,.18,.10),"go_soi":(.66,.50,.33),"go_dinh":(.52,.30,.16),"go_oc_cho":(.29,.20,.14),"nhom_trang":(.85,.86,.86),"nhom_xam":(.25,.26,.28),"nhom_nau":(.25,.17,.13),"cuon_xanh":(.25,.42,.55),"cuon_kem":(.76,.70,.56),"cuon_nau":(.33,.22,.16),"cuon_ghi":(.36,.38,.40),"tuong_la":(.68,.75,.60),"tuong_dao":(.86,.68,.54),"tuong_lam":(.62,.72,.80),"tuong_be":(.80,.72,.60),"tuong_vang_cu":(.74,.6,.34),"tuong_kem_cu":(.76,.7,.56),"tuong_xanh_cu":(.5,.64,.62),"tuong_xam_cu":(.56,.56,.55),"son_sat_den":(.09,.10,.10),"son_sat_xanh":(.12,.36,.33),"son_sat_trang":(.72,.71,.66),"son_sat_nau":(.24,.13,.08),"chop_xanh":(.11,.30,.24),"chop_nau":(.32,.18,.10),"chop_kem":(.66,.60,.46),"sat_gi":(.32,.15,.07),"mai_ton":(.3,.42,.5),"ton_rao":(.25,.38,.32),"ton_gi":(.4,.24,.15),"bat":(.16,.3,.26),"bien_hieu":(.5,.05,.04),"chu_bien":(.92,.84,.4),"nhua":(.75,.75,.73),"nhua_do":(.62,.08,.06),"nhua_xanh":(.08,.26,.5),"nhua_xanhnhat":(.55,.68,.75),"nhua_xanhla":(.05,.26,.12),"nhua_cam":(.72,.25,.04),"nhua_den":(.05,.05,.055),"vai":(.55,.5,.45),"vai_dam":(.2,.16,.14),"vai_do":(.42,.05,.06),"vang":(.8,.58,.15),"bia":(.5,.37,.23),"giay":(.82,.81,.77),"su":(.86,.87,.87),"man_hinh":(.03,.03,.04),"ni_xanh":(.03,.25,.13),"ni_do":(.4,.04,.05),"den":(1,.97,.9),"den_duong":(1,.85,.6),"la_cay":(.12,.23,.07),"than_cay":(.24,.18,.13),"day_dien":(.03,.03,.03),"cao_su":(.04,.04,.04),"son_do":(.45,.03,.03),"son_den":(.04,.04,.045),"son_trang":(.75,.75,.74),"son_xanh":(.05,.12,.3),"rao_chan":(.8,.3,.05)}
bpy.ops.wm.read_factory_settings(use_empty=True)
def vl(m):
    k = bpy.data.materials.get(m)
    if not k:
        k = bpy.data.materials.new(m); k.use_nodes = True; b = next(n for n in k.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); c = MAU[m]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = .15 if m in ("kinh", "kinh_toi", "man_hinh") else .35 if m in ("inox", "su", "da") else .85; b.inputs["Metallic"].default_value = 1 if m in ("inox",) else 0
        if m == "kinh": b.inputs["Alpha"].default_value = .22
        if m.startswith("den"): b.inputs["Emission Color"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = 3
    return k
for kh, m, t, p, U, h, cao, rong in CHU:
    cu = bpy.data.curves.new("t", "FONT"); cu.body = t; cu.font = bpy.data.fonts.load("C:/Windows/Fonts/arialbd.ttf", check_existing=True); cu.size = cao / .72; cu.extrude = .012; cu.align_x = "CENTER"; cu.align_y = "CENTER"; ob = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.update()
    s = min(1, rong / ob.dimensions.x) if rong else 1; me = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); n = Vector((U[1], 0, -U[0])) * -1   # ra phía phố
    _them(MESH, (kh, m), [(p[0] + U[0] * v.co.x * s + n.x * v.co.z, h + v.co.y * s, p[1] + U[1] * v.co.x * s + n.z * v.co.z) for v in me.vertices], [tuple(q.vertices) for q in me.polygons]); ob.to_mesh_clear(); bpy.data.objects.remove(ob)
def luoi(ten, V, F_, m=None):
    me = bpy.data.meshes.new(ten); me.from_pydata([(x, -z, y) for x, y, z in V], [], F_); bm = bmesh.new(); bm.from_mesh(me); m == "chu_bien" and bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if m:
        uv = bm.loops.layers.uv.new("UVMap"); tron = m in ("la_cay", "than_cay"); min_ = ten.startswith("lc") and ten.split("__")[0].endswith("m")
        if min_: [setattr(e, "smooth", e.is_manifold and e.calc_face_angle(0) < .62) for e in bm.edges]
        for f in bm.faces:
            n = f.normal; a = max(range(3), key=lambda i: abs(n[i])); f.smooth = tron or min_
            for l in f.loops: c = l.vert.co; l[uv].uv = (c.x, c.y) if a == 2 else (c.y, c.z) if a == 0 else (c.x, c.z)
    bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new(ten, me); bpy.context.scene.collection.objects.link(ob)
    if m: me.materials.append(vl(m))
    return len(F_)
tong = 0
for (kh, m), (V, F_) in MESH.items():
    if m: tong += luoi("%s__%s" % (kh, m), V, F_, m)
for kh, (V, F_) in COL.items(): luoi("va_%s-colonly" % kh, V, F_)
os.makedirs(R + "/map", exist_ok=True)
bpy.ops.export_scene.gltf(filepath=R + "/map/ban_do.glb", export_format="GLB", export_yup=True, export_apply=False, export_animations=False)
json.dump({"do_vat": DO, "dan": DAN}, open(R + "/map/do_vat.json", "w", encoding="utf-8"), ensure_ascii=False)
json.dump({"khu_vuc": KV}, open(R + "/map/khu_vuc.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(CUA, open(R + "/map/cua_so.json", "w", encoding="utf-8")); print("cửa có bản lề:", len(CUA)); json.dump(DEN_NHA, open(R + "/map/den_nha.json", "w")); json.dump([[round(mx(q[0]), 2), round(mz(q[1]), 2), round(mx(q[2]), 2), round(mz(q[3]), 2)] for q, _ in BL.values()], open(R + "/map/day_nha.json", "w")); json.dump(NHA, open(R + "/map/nha_dan.json", "w", encoding="utf-8"), ensure_ascii=False); print("nhà dân:", len(NHA), "đèn:", len(DEN_NHA)); os.makedirs(R + "/_tam", exist_ok=True); json.dump({"p": PHANG, "mau": MAU}, open(R + "/_tam/mat_bang.json", "w"))
print("XONG_BD mặt:", tong, "khu:", len(KV))
