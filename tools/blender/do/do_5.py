# quần áo phơi ban công: rập phẳng -> may hai thân -> mô phỏng vải rủ trên móc / kẹp -> khâu chi tiết (cổ, nẹp, túi, gấu, chỉ) lên đúng mặt vải đã rủ.
# Gốc = tâm sào phơi. Áo treo móc: gốc = trục xoay của móc (dưới sào 6 cm). Trục: d trước ngực, n ngang, c cao.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import xuong
from xuong import *
from mathutils.geometry import delaunay_2d_cdt
from mathutils.bvhtree import BVHTree
from mathutils import noise
xuong.GOC_SAC[0] = 80
ANH.update({"vai_ao": "vai_ke.jpg", "vai_quan": "vai_jean.jpg", "vai_khan": "vai_khan.jpg"})
XEM.update({"vai_thun": ((.42, .035, .03), .9, 0, 0), "bo_co": ((.36, .03, .026), .9, 0, 0), "chi_vai": ((.62, .60, .55), .8, 0, 0), "in_ao": ((.80, .78, .72), .6, 0, 0), "cuc_ao": ((.82, .80, .74), .35, 0, .3), "moc_ao": ((.06, .20, .45), .35, 0, .3), "kep_ao": ((.75, .30, .05), .4, 0, .2), "vien_ao": ((.75, .77, .80), .85, 0, 0), "thun_trang": ((.75, .74, .70), .9, 0, 0), "tat": ((.05, .05, .06), .95, 0, 0), "thep_kep": ((.5, .5, .5), .3, 1, 0)})

def rap(doan, buoc):
    """doan: [(kiểu, [điểm (x, z)...])] nối tiếp thành vòng kín; kiểu 's' = đường may, 'h' = mép hở. Trả về điểm viền + kiểu từng khúc"""
    P, K = [], []
    for k, q in doan:
        q = cat(q, 10) if len(q) > 2 else [tuple(p) for p in q]; L = [0]
        for a, b in zip(q[:-1], q[1:]): L.append(L[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
        n = max(1, round(L[-1] / buoc)); j = 0
        for i in range(n):
            t = L[-1] * i / n
            while L[j + 1] < t: j += 1
            u = (t - L[j]) / max(1e-9, L[j + 1] - L[j]); P.append((q[j][0] + (q[j + 1][0] - q[j][0]) * u, q[j][1] + (q[j + 1][1] - q[j][1]) * u)); K.append(k)
    return P, K
class Ao:
    """một món đồ may từ hai thân giống nhau (hoặc mot=True: một lớp)"""
    def __init__(s, doan, buoc=.0145, mot=False, day=.012):
        P, K = rap(doan, buoc); n = len(P); q = random.Random(7); X = [p[0] for p in P]; Z = [p[1] for p in P]; trong = []
        def o_trong(x, z):
            c = False; j = n - 1
            for i in range(n):
                if (P[i][1] > z) != (P[j][1] > z) and x < (P[j][0] - P[i][0]) * (z - P[i][1]) / (P[j][1] - P[i][1]) + P[i][0]: c = not c
                j = i
            return c
        z = min(Z) + buoc * .8; r = 0
        while z < max(Z):
            x = min(X) + (buoc / 2 if r % 2 else 0)
            while x < max(X):
                a, b = x + q.uniform(-.1, .1) * buoc, z + q.uniform(-.1, .1) * buoc
                if o_trong(a, b) and min((a - p[0]) ** 2 + (b - p[1]) ** 2 for p in P) > (buoc * .62) ** 2: trong.append((a, b))
                x += buoc
            z += buoc * .866; r += 1
        ket = delaunay_2d_cdt([V(p) for p in P + trong], [(i, (i + 1) % n) for i in range(n)], [], 1, 1e-6); s.Q = [tuple(p) for p in ket[0]]; T = [tuple(f) for f in ket[2]]; T = [t if sum((s.Q[t[i]][0] * s.Q[t[(i + 1) % 3]][1] - s.Q[t[(i + 1) % 3]][0] * s.Q[t[i]][1]) for i in range(3)) > 0 else t[::-1] for t in T]
        may_ = set()
        for i in range(n):
            if K[i] == "s" or K[i - 1] == "s": may_.add(i)
        goc = {k: set(o) for k, o in enumerate(ket[3])}; chung = {k for k, o in goc.items() if o & may_}; s.T = T; s.mot = mot; N = len(s.Q); s.sau = {}; k = N
        for i in range(N):
            if mot: s.sau[i] = i
            elif i in chung: s.sau[i] = i
            else: s.sau[i] = k; k += 1
        s.N = k; cach = [min(1, min((s.Q[i][0] - s.Q[j][0]) ** 2 + (s.Q[i][1] - s.Q[j][1]) ** 2 for j in chung) ** .5 / .05) if chung and i not in chung else 0 for i in range(N)]
        s.V3 = [None] * k
        for i, (x, z) in enumerate(s.Q):
            y = 0 if mot else day * cach[i]; s.V3[i] = V((x, -y, z)); mot or s.V3.__setitem__(s.sau[i], V((x, y if s.sau[i] != i else 0, z)))
        s.F = list(T) + ([] if mot else [tuple(s.sau[i] for i in t[::-1]) for t in T]); s.bvh = BVHTree.FromPolygons([V((x, z, 0)) for x, z in s.Q], T)
    def ru(s, ghim, khung=55, gio=.0, co_=0., uon=.35, cang=12, tu_cham=True, dat_=None, nhan=.007, seed=1, moc_=None):
        """thả vải: ghim(x, z) -> trọng số hoặc None; dat_(v) nắn dáng ban đầu"""
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
        if dat_: s.V3 = [dat_(v) for v in s.V3]
        me = bpy.data.meshes.new("v"); me.from_pydata([tuple(v) for v in s.V3], [], s.F); o = bpy.data.objects.new("v", me); sc = bpy.context.scene; sc.collection.objects.link(o); g = o.vertex_groups.new(name="g")
        for i, (x, z) in enumerate(s.Q):
            w = ghim(x, z)
            if w: g.add([i, s.sau[i]], w, "REPLACE")
        c = o.modifiers.new("vai", "CLOTH"); t = c.settings; t.quality = 9; t.mass = .18; t.air_damping = 2.2; t.tension_stiffness = cang; t.compression_stiffness = cang; t.shear_stiffness = cang * .35; t.bending_stiffness = uon; t.bending_damping = .6; t.tension_damping = t.compression_damping = 6; t.vertex_group_mass = "g"; t.shrink_min = co_
        k = c.collision_settings; k.use_collision = False; k.use_self_collision = tu_cham; k.self_distance_min = .0035; k.collision_quality = 3
        c.point_cache.frame_start = 1; c.point_cache.frame_end = khung + 1
        if gio:
            e = bpy.data.objects.new("gio", None); sc.collection.objects.link(e); bpy.context.view_layer.update(); bpy.context.view_layer.objects.active = e; e.select_set(True); bpy.ops.object.forcefield_toggle(); e.field.type = "TURBULENCE"; e.field.strength = gio; e.field.size = .16; e.field.noise = 1
        sc.frame_start, sc.frame_end = 1, khung + 1
        for f in range(1, khung + 1): sc.frame_set(f)
        ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = ev.to_mesh(); s.V3 = [v.co.copy() for v in m.vertices]; ev.to_mesh_clear()
        for x in list(bpy.data.objects): bpy.data.objects.remove(x)
        s.phap()
        if nhan:
            def ho(x, z, k): return (1 - abs(noise.noise(V((x * 9 + k, z * 3.2 + k * 2, k))) * 2.2)) ** 2 * .55 + (1 - abs(noise.noise(V((x * 13 + z * 7 + k, z * 11 - x * 5, k + 4))) * 2.2)) ** 3 * .45 - .42
            zt = max(q[1] for q in s.Q); D = {}
            for t, f in ((1, lambda i: i), (-1, lambda i: s.sau[i])):
                for i, (x, z) in enumerate(s.Q):
                    j = f(i)
                    if s.mot and t < 0: continue
                    g = min(1, (zt - z) / .10) if not moc_ else max(0, min(1, (-.047 - abs(x) * moc_ - z - .010) / .10)); D.setdefault(j, V((0, 0, 0))); D[j] += s.PN[j] * ho(x, z, seed * 3.1 + (0 if t > 0 else 17)) * nhan * g * (1 if s.mot or s.sau[i] != i else .5)
            for j, v in D.items(): s.V3[j] = s.V3[j] + v
        if moc_:        # vải luôn nằm ngoài móc áo
            for i, (x, z) in enumerate(s.Q):
                h = -.047 - abs(x) * moc_ - z
                if s.sau[i] == i or abs(x) > .225 or h < 0 or z < -.20: continue
                k = .0095 * min(1, h / .007) * min(1, (.225 - abs(x)) / .012) * min(1, (z + .20) / .05); a, b = s.V3[i], s.V3[s.sau[i]]; g = (a.y + b.y) / 2 * (1 - min(1, (z + .20) / .05)); a.y = min(a.y, g - k); b.y = max(b.y, g + k)
        if nhan or moc_:
            s.phap()
    def phap(s):
        s.PN = [V() for _ in s.V3]
        for f in s.F:
            a, b, c = (s.V3[i] for i in f); n = (b - a).cross(c - a)
            for i in f: s.PN[i] += n
        s.PN = [n.normalized() if n.length > 1e-12 else V((0, -1, 0)) for n in s.PN]
    def tren(s, x, z, mat=1, off=0.):
        """điểm (x, z) trên rập -> điểm trên vải đã rủ; mat = 1 thân trước, -1 thân sau"""
        p, _, i, _ = s.bvh.find_nearest(V((x, z, 0))); t = s.T[i]; a, b, c = (V((*s.Q[k], 0)) for k in t); v0, v1, v2 = b - a, c - a, p - a; d = v0.x * v1.y - v1.x * v0.y; u = (v2.x * v1.y - v1.x * v2.y) / d; w = (v0.x * v2.y - v2.x * v0.y) / d; k = t if mat > 0 or s.mot else [s.sau[j] for j in t]
        q = s.V3[k[0]] * (1 - u - w) + s.V3[k[1]] * u + s.V3[k[2]] * w; n = (s.PN[k[0]] * (1 - u - w) + s.PN[k[1]] * u + s.PN[k[2]] * w); n = n.normalized() if n.length > 1e-9 else V((0, -1, 0)); n = -n if s.mot and mat < 0 else n; return q + n * off
    @staticmethod
    def tr(p): return V((-p.y, p.x, p.z))      # hệ rập (x ngang, -y trước) -> hệ xưởng (d, n, c)
    def ve(s, m, anh=False, tl=1.):
        them(m, [s.tr(v) for v in s.V3], s.F, [[(s.Q[i][0] * tl, s.Q[i][1] * tl) for i in f] for f in s.T] + ([] if s.mot else [[(s.Q[i][0] * tl + .37, s.Q[i][1] * tl + .21) for i in f[::-1]] for f in s.T]) if anh else None)
    def dai(s, m, P, w, mat=1, off=.0012, buoc=.012, anh=False, k=2, kin=False):
        """dải vải / chỉ rộng w chạy theo đường P trên rập"""
        P = cat(P, 8) if len(P) > 2 else P; Q = []
        for a, b in zip(P[:-1], P[1:]): n = max(1, math.ceil(math.hypot(b[0] - a[0], b[1] - a[1]) / buoc)); Q += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
        Q.append(tuple(P[-1])); G = []; U = []
        for i, p in enumerate(Q):
            a, b = Q[max(i - 1, 0)], Q[min(i + 1, len(Q) - 1)]; tx, tz = b[0] - a[0], b[1] - a[1]; l = math.hypot(tx, tz) or 1; nx, nz = -tz / l, tx / l; h = [(p[0] + nx * w * (j / k - .5), p[1] + nz * w * (j / k - .5)) for j in range(k + 1)]
            G.append([s.tr(s.tren(*q, mat, off if 0 < j < k or k < 2 else off * .55)) for j, q in enumerate(h)]); U.append(h)
        a, b = len(G), k + 1; F = [(i * b + j, i * b + j + 1, (i + 1) * b + j + 1, (i + 1) * b + j) for i in range(a - 1) for j in range(b - 1)]; H = [q for h in U for q in h]; them(m, [p for g in G for p in g], F, [[H[i] for i in f] for f in F] if anh else None)
    def manh(s, m, vien, mat=1, off=.0015, buoc=.012, anh=False):
        """miếng vải đắp (túi, hình in) theo viền trên rập"""
        P, _ = rap([("h", vien + [vien[0]])] if len(vien) < 3 else [("h", [a, b]) for a, b in zip(vien, vien[1:] + vien[:1])], buoc); x0, x1 = min(p[0] for p in P), max(p[0] for p in P); z0, z1 = min(p[1] for p in P), max(p[1] for p in P); I = []; n = len(P)
        for i in range(1, int((x1 - x0) / buoc)):
            for j in range(1, int((z1 - z0) / buoc)):
                x, z = x0 + i * buoc, z0 + j * buoc; c = False; b = n - 1
                for a in range(n):
                    if (P[a][1] > z) != (P[b][1] > z) and x < (P[b][0] - P[a][0]) * (z - P[a][1]) / (P[b][1] - P[a][1]) + P[a][0]: c = not c
                    b = a
                if c and min((x - p[0]) ** 2 + (z - p[1]) ** 2 for p in P) > (buoc * .5) ** 2: I.append((x, z))
        k = delaunay_2d_cdt([V(p) for p in P + I], [(i, (i + 1) % n) for i in range(n)], [], 1, 1e-6); them(m, [s.tr(s.tren(p[0], p[1], mat, off)) for p in k[0]], [tuple(f) for f in k[2]], [[tuple(k[0][i]) for i in f] for f in k[2]] if anh else None)
    def chu_in(s, m, t, x, z, cao, mat=1, off=.0030, font="C:/Windows/Fonts/arialbd.ttf", rong=None):
        cu = bpy.data.curves.new("t", "FONT"); cu.body = t; cu.font = bpy.data.fonts.load(font, check_existing=True); cu.size = cao / .72; cu.align_x = cu.align_y = "CENTER"; cu.resolution_u = 3; o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); b = bmesh.new(); b.from_mesh(me); bpy.data.objects.remove(o)
        def noi(a, c): p = s.tren(a, c, mat); f = min if mat > 0 else max; p.y = f(s.tren(a + e, c, mat).y for e in (-.016, -.008, 0, .008, .016)) - off * mat * .6; return p
        for _ in range(4): bmesh.ops.subdivide_edges(b, edges=[e for e in b.edges if e.calc_length() > .007], cuts=1)
        bmesh.ops.triangulate(b, faces=b.faces); k = min(1, rong / (max(v.co.x for v in b.verts) - min(v.co.x for v in b.verts))) if rong else 1; b.verts.index_update(); them(m, [s.tr(noi(x + v.co.x * k * mat, z + v.co.y * k)) for v in b.verts], [[v.index for v in f.verts] for f in b.faces]); b.free()
    def cuc(s, m, x, z, r=.0055, off=.003):
        p, q = s.tren(x, z, 1, off), s.tren(x, z, 1, off + .01); tron(m, [(0, 0), (r * .5, 0), (r * .6, .0006), (r * .85, .0014), (r, .0008), (r, -.0008), (0, -.0010)], s.tr(p), s.tr(q - p), 14)

def moc(kieu="nhua", w=.205, doc=.27, day=.0040):
    """móc áo: thanh vai dốc + thanh ngang; điểm xoay ở gốc"""
    m = "moc_ao"; z = -.035; H = lambda x: z - .0245 - abs(x) * doc - max(0, abs(x) - w * .86) * .8
    ong("thep_kep", [(0, 0, .004), (0, 0, -.058)], .0019, 8, 1); tron(m, [(0, 0), (.007, 0), (.008, -.004), (.008, -.022), (.006, -.026), (0, -.026)], (0, 0, z - .002), "c", 16)
    X = [i / 14 * 2 - 1 for i in range(15)]; ong(m, [(0, w * x, H(w * x)) for x in X], [day * (1.15 if abs(x) < .3 else 1) for x in X], 10, 2, dep=1.15); ong(m, [(0, -w * .93, H(w * .93) - .002), (0, -w * .8, H(w) - .022), (0, 0, H(w) - .026), (0, w * .8, H(w) - .022), (0, w * .93, H(w * .93) - .002)], day * .75, 8, 4)
    for s in (1, -1): ong(m, [(0, s * .06, H(.06)), (0, s * .066, H(.06) - .02), (0, s * .072, H(w) - .025)], day * .6, 6, 3)
    return H
def moc_treo():
    """móc thép vắt qua sào (sào ở gốc), nối xuống trục xoay"""
    ong("thep_kep", [(0, .0135 * math.sin(a), .0135 * math.cos(a)) for a in [math.radians(g) for g in range(-128, 95, 14)]] + [(0, .0135, -.010), (0, .008, -.026), (0, 0, -.036), (0, 0, -.066)], .0015, 8, 2); tron("moc_ao", [(0, 0), (.0024, .001), (.0028, .004), (.002, .007), (0, .008)], (0, -.0112, -.0145), "c", 10)
def kep(x, z=0., k=0, y=0.):
    """kẹp nhựa hai càng kẹp trên sào ở vị trí n = x"""
    for s in (1, -1): loft("kep_ao", [((y + s * .0125, x, z + .030), .0016, .0048, .0044, 3) if False else (0, 0, 0, 0, 0, 0, 1)], 4, 2) if False else ong("kep_ao", [(y + s * .013, x, z + .034), (y + s * .008, x, z + .016), (y + s * .0142, x, z + .001), (y + s * .0105, x, z - .013), (y + s * .0035, x, z - .034)], [.0042, .0044, .0036, .0044, .0036], 8, 3, dep=1.5)
    ong("thep_kep", [(y + .009 * math.cos(a), x + .0052 * math.sin(a * 2), z + .015 + .003 * math.sin(a)) for a in [i * pi / 8 for i in range(17)]], .0008, 5, 1)

def _than_ao(w, dai_, tay, tay_w, co_r, co_s, doc, xoe=0.):
    """rập áo: nửa phải rồi đối xứng. w nửa ngực, tay = dài tay từ vai, tay_w nửa rộng tay"""
    zv = -.047; vai = w * .90; zb = zv - vai * doc; g = math.atan(doc) + .34; ax, az = math.cos(g), -math.sin(g); tx, tz = vai + ax * tay, zb + az * tay; ux, uz = tx - (-az) * -0 - math.sin(g) * tay_w * 1, tz - math.cos(g) * tay_w; nz = zv - dai_
    P = {"co": (co_r, zv - co_r * doc), "vai": (vai, zb), "tay1": (tx, tz), "tay2": (ux, uz), "nach": (w, zb - tay_w * 1.12), "gau": (w + xoe, nz)}; M = lambda p: (-p[0], p[1])
    return P, [("h", [M(P["co"]), (-co_r * .72, zv - co_s * .75), (0, zv - co_s), (co_r * .72, zv - co_s * .75), P["co"]]), ("s", [P["co"], P["vai"]]), ("s", [P["vai"], P["tay1"]]), ("h", [P["tay1"], P["tay2"]]), ("s", [P["tay2"], P["nach"]]), ("s", [P["nach"], (w * .985, (P["nach"][1] + nz) / 2), P["gau"]]), ("h", [P["gau"], M(P["gau"])]), ("s", [M(P["gau"]), (-w * .985, (P["nach"][1] + nz) / 2), M(P["nach"])]), ("s", [M(P["nach"]), M(P["tay2"])]), ("h", [M(P["tay2"]), M(P["tay1"])]), ("s", [M(P["tay1"]), M(P["vai"])]), ("s", [M(P["vai"]), M(P["co"])])]
def _ghim_moc(H, w, doc, co_r):
    def g(x, z):
        zs = -.047 - abs(x) * doc; return 1. if co_r * .9 <= abs(x) <= w * .97 and abs(z - zs) < .006 else None
    return g
def gay(A, m, cr, co_s, doc, anh=False, bo=None):
    """phần gáy: lấp khoảng khoét cổ ở thân sau cho cao hơn thân trước"""
    zv = -.047; ze = zv - cr * doc; N = cat([(-cr, ze), (-cr * .72, zv - co_s * .75), (0, zv - co_s), (cr * .72, zv - co_s * .75), (cr, ze)], 6); G, U = [], []
    for x, z in N:
        d = A.tren(x, z - .004, -1, .0012); tp = V((x, max(.009, d.y * .5) * (1 - (x / cr) ** 4), ze - .010 * (1 - (x / cr) ** 2))); k = [d.lerp(tp, t / 5) for t in range(6)]; G.append([A.tr(p) for p in k]); U.append([(x + .37, p.z + .21) for p in k])
    F = [(i * 6 + j, i * 6 + j + 1, (i + 1) * 6 + j + 1, (i + 1) * 6 + j) for i in range(len(G) - 1) for j in range(5)]; H = [q for h in U for q in h]; them(m, [p for g in G for p in g], F, [[H[i] for i in f] for f in F] if anh else None)
    if bo: luoi(bo, [[g[-1] + (g[-2] - g[-1]).normalized() * t + V((-o, 0, 0)) for t, o in ((0, 0), (.001, .0022), (.009, .0026), (.0175, .0022), (.019, .0006))] for g in G]); luoi("vien_ao", [[g[-1] + (g[-2] - g[-1]).normalized() * t + V((-.0024, y * 1.0, 0)) for t in (.024, .050)] for g, y in ((G[len(G) // 2], -.011), (G[len(G) // 2], .011))])
def _gau(A, m, P, nz, w, rong=.020, chi=True, anh=False):
    for t in (1, -1):
        A.dai(m, [(-w + .004, nz + rong / 2), (w - .004, nz + rong / 2)], rong, t, .0011, anh=anh)
        if chi: [A.dai("chi_vai", [(-w + .006, nz + rong - e), (w - .006, nz + rong - e)], .0011, t, .0017, .012, k=1) for e in (.001, .0045)]
def ao_thun(ten_in=None, seed=3):
    w, D, doc = .245, .66, .27; H = moc(w=.200, doc=doc); P, R_ = _than_ao(w, D, .165, .115, .088, .062, doc); A = Ao(R_); q = random.Random(seed); A.ru(_ghim_moc(H, .2, doc, .088), 60, 2.5 if ten_in else 8, -.006 if ten_in else -.030, .30 if ten_in else .22, nhan=.006 if ten_in else .0085, seed=seed, moc_=doc); A.ve("vai_thun")
    nz = -.047 - D; _gau(A, "vai_thun", P, nz, w)
    for s in (1, -1):
        a, b = P["tay1"], P["tay2"]; l = math.hypot(b[0] - a[0], b[1] - a[1]); u = ((P["vai"][0] - a[0]), (P["vai"][1] - a[1])); lu = math.hypot(*u); u = (u[0] / lu * .010, u[1] / lu * .010)
        for t in (1, -1): A.dai("vai_thun", [(s * (a[0] + u[0]), a[1] + u[1]), (s * (b[0] + u[0]), b[1] + u[1])], .019, t, .0011); A.dai("chi_vai", [(s * (a[0] + u[0] * 1.9), a[1] + u[1] * 1.9), (s * (b[0] + u[0] * 1.9), b[1] + u[1] * 1.9)], .0011, t, .0016, k=1); A.dai("vai_thun", [(s * P["vai"][0], P["vai"][1]), (s * (P["vai"][0] - .012), P["vai"][1] - .06), (s * P["nach"][0], P["nach"][1])], .0035, t, .0012, k=2)
    # bo cổ dệt gân: thân trước khoét sâu, thân sau nông
    c = P["co"]; zv = -.047
    for t in (1,): A.dai("bo_co", [(-c[0] - .004, c[1] - .001), (-c[0] * .76, zv - .055), (0, zv - .072), (c[0] * .76, zv - .055), (c[0] + .004, c[1] - .001)], .019, t, .0018, .008, k=4); A.dai("chi_vai", [(-c[0] - .013, c[1] - .004), (-c[0] * .84, zv - .064), (0, zv - .0835), (c[0] * .84, zv - .064), (c[0] + .013, c[1] - .004)], .0010, t, .0016, .008, k=1)
    gay(A, "vai_thun", .088, .062, doc, bo="bo_co")
    if ten_in: A.chu_in("in_ao", ten_in, 0, -.245, .046, 1, rong=.27); A.dai("in_ao", [(-.13, -.285), (.13, -.285)], .007, 1, .0030, .006); A.chu_in("in_ao", "1986", 0, -.310, .022, 1)
def ao_thun_in(): ao_thun("HÀ NỘI", 1)
def ao_ba_lo():
    w, D, doc = .215, .60, .27; H = moc(w=.200, doc=doc); zv = -.047; xo = [(.062, zv - .062 * doc), (.108, zv - .108 * doc)]; nz = zv - D; M = lambda p: (-p[0], p[1])
    R_ = [("h", [M(xo[0]), (-.060, zv - .10), (0, zv - .165), (.060, zv - .10), xo[0]]), ("s", [xo[0], xo[1]]), ("h", [xo[1], (.118, zv - .13), (.165, zv - .225), (w, zv - .255)]), ("s", [(w, zv - .255), (w * .97, zv - .42), (w, nz)]), ("h", [(w, nz), (-w, nz)]), ("s", [(-w, nz), (-w * .97, zv - .42), (-w, zv - .255)]), ("h", [(-w, zv - .255), (-.165, zv - .225), (-.118, zv - .13), M(xo[1])]), ("s", [M(xo[1]), M(xo[0])])]
    A = Ao(R_); A.ru(lambda x, z: 1. if abs(z - (zv - abs(x) * doc)) < .006 else None, 60, 12, -.035, .10, nhan=.006, seed=4, moc_=doc); A.ve("thun_trang"); _gau(A, "thun_trang", None, nz, w, .018)
    for t in (1, -1):
        A.dai("thun_trang", [(-.066, xo[0][1]), (-.064, zv - .104), (0, zv - .170), (.064, zv - .104), (.066, xo[0][1])], .012, t, .0016, .008, k=3)
        for s in (1, -1): A.dai("thun_trang", [(s * .103, xo[1][1]), (s * .113, zv - .13), (s * .160, zv - .230), (s * (w - .004), zv - .261)], .012, t, .0016, .008, k=3)
def ao_so_mi():
    w, D, doc = .265, .74, .27; H = moc(w=.192, doc=doc); zv = -.047; P, R_ = _than_ao(w, D, .56, .105, .070, .070, doc, .004); A = Ao(R_, .0155); A.ru(_ghim_moc(H, .205, doc, .070), 70, 16, -.035, .25, nhan=.0085, seed=6, moc_=doc); A.ve("vai_ao", True); nz = zv - D
    # nẹp khuy + cúc
    A.dai("vai_ao", [(0, zv - .072), (0, nz + .001)], .032, 1, .0016, anh=True, k=3); [A.dai("chi_vai", [(e, zv - .075), (e, nz + .002)], .0009, 1, .0021, k=1) for e in (-.0125, .0125)]; [A.cuc("cuc_ao", 0, zv - .10 - i * .088) for i in range(7)]
    for t in (1, -1): A.dai("vai_ao", [(-w, nz + .006), (w, nz + .006)], .012, t, .0011, anh=True); A.dai("chi_vai", [(-w + .004, nz + .011), (w - .004, nz + .011)], .0009, t, .0016, k=1)
    # túi ngực
    tx, tz = .105, zv - .205; V_ = [(tx - .052, tz), (tx + .052, tz), (tx + .052, tz - .105), (tx, tz - .128), (tx - .052, tz - .105)]; A.manh("vai_ao", V_, 1, .0022, anh=True); A.dai("vai_ao", [(tx - .052, tz - .011), (tx + .052, tz - .011)], .022, 1, .0032, anh=True); [A.dai("chi_vai", [a, b], .0009, 1, .0030, k=1) for a, b in zip([(x * .97 + tx * .03, z + .002) for x, z in V_[1:]] , [(x * .97 + tx * .03, z + .002) for x, z in V_[2:] + V_[:1]])]
    # măng sét + vai
    for s in (1, -1):
        a, b, v = P["tay1"], P["tay2"], P["vai"]; u = (v[0] - a[0], v[1] - a[1]); l = math.hypot(*u); u = (u[0] / l, u[1] / l)
        for t in (1, -1): A.dai("vai_ao", [(s * (a[0] + u[0] * .029), a[1] + u[1] * .029), (s * (b[0] + u[0] * .029), b[1] + u[1] * .029)], .056, t, .0020, anh=True, k=4); A.dai("chi_vai", [(s * (a[0] + u[0] * .054), a[1] + u[1] * .054), (s * (b[0] + u[0] * .054), b[1] + u[1] * .054)], .0009, t, .0025, k=1); A.dai("vai_ao", [(s * v[0], v[1]), (s * (v[0] - .014), v[1] - .055), (s * P["nach"][0], P["nach"][1])], .005, t, .0013, anh=True)
        A.cuc("cuc_ao", s * (b[0] + u[0] * .028 + .02), b[1] + u[1] * .028 + .012, .0048)
    A.dai("vai_ao", [(-.21, zv - .10), (.21, zv - .10)], .006, -1, .0013, anh=True)
    gay(A, "vai_ao", .070, .070, doc, True)
    # cổ đứng + hai lá cổ lật nằm trên vai và ngực
    cr = .070; vong = []
    for i in range(33):
        a = -pi + 2 * pi * i / 32; x = cr * math.sin(a) * 1.02; truoc = math.cos(a); y = .021 * truoc; z = zv - cr * doc * abs(math.sin(a)) - (.052 * max(0, truoc) ** 1.5) - .006; vong.append((x, y, z, a))
    def la(k):
        G = []
        for x, y, z, a in vong:
            f = max(0, math.cos(a)); mui = max(0, 1 - abs(abs(a) - .28) / .55) if abs(a) < 1.2 else 0; r = V((y * 1.0, x, 0)); r = r.normalized() if r.length else V((1, 0, 0)); xa = .040 + .026 * mui; c = [(0, .026), (.004, .030), (.012, .028), (.022, .012), (.026 + .012 * f, .026 - xa)]; G.append([V((y, x, z)) + r * p + V((0, 0, q)) for p, q in cat(c, 3)] if k else [V((y, x, z)) + r * p + V((0, 0, q)) for p, q in ((-.002, -.026), (.001, .006), (0, .026))])
        return G
    G = la(1); G = G[:16] + [G[16]] + G[17:]; n = len(G[0])
    for doan in (G[1:16], G[17:32]): pass
    for G_ in ([la(1)[i] for i in range(0, 16)], [la(1)[i] for i in range(17, 33)]): them("vai_ao", [p for g in G_ for p in g], [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(len(G_) - 1) for j in range(n - 1)], [[(k_ // n * .013, k_ % n * .006) for k_ in (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)] for i in range(len(G_) - 1) for j in range(n - 1)])
    G_ = la(0); n = 3; them("vai_ao", [p for g in G_ for p in g], [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(len(G_) - 1) for j in range(n - 1)], [[(k_ // n * .013, k_ % n * .013) for k_ in (i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j)] for i in range(len(G_) - 1) for j in range(n - 1)])
def _quan(L_, w, ong_, day_ngan, jean):
    """quần kẹp cạp lên sào. w nửa cạp, L_ dài, ong_ nửa gấu"""
    z0 = -.012; dq = .265; hong = w * 1.24; M = lambda p: (-p[0], p[1]); nz = z0 - L_; a, b, c, d_, e = (w, z0), (hong, z0 - .20), (hong * .86 if not day_ngan else hong * 1.04, nz), ((hong * .86 if not day_ngan else hong * 1.04) - 2 * ong_, nz), (0, z0 - dq)
    R_ = [("h", [M(a), a]), ("s", [a, (w * 1.12, z0 - .08), b]), ("s", [b, ((b[0] + c[0]) / 2 + .006, (b[1] + nz) / 2), c]), ("h", [c, d_]), ("s", [d_, (.034 if not day_ngan else .05, (z0 - dq + nz) / 2), (.010, z0 - dq - .035), e]), ("s", [e, (-.010, z0 - dq - .035), (-.034 if not day_ngan else -.05, (z0 - dq + nz) / 2), M(d_)]), ("h", [M(d_), M(c)]), ("s", [M(c), (-(b[0] + c[0]) / 2 - .006, (b[1] + nz) / 2), M(b)]), ("s", [M(b), (-w * 1.12, z0 - .08), M(a)])]
    m = "vai_quan"; A = Ao(R_, .0165); kx = w * .74; A.ru(lambda x, z: 1. if z > z0 - .020 and abs(abs(x) - kx) < .016 else (.25 if z > z0 - .012 else None), 65, 14, -.03, .7 if jean else .15, nhan=.0095 if jean else .008, seed=9 if jean else 12, dat_=lambda v: V((v.x * .985, v.y + .004 * math.sin(v.x * 40), v.z)))
    A.ve(m, True)
    for t in (1, -1):
        A.dai(m, [(-w + .002, z0 - .019), (w - .002, z0 - .019)], .037, t, .0020, anh=True, k=4); [A.dai("chi_vai", [(-w + .003, z0 - y), (w - .003, z0 - y)], .0012, t, .0027, k=1) for y in (.004, .034)]
        for x in (-.72, -.30, .30, .72): A.dai(m, [(x * w, z0 + .001), (x * w, z0 - .046)], .010, t, .0036, .006, anh=True, k=2)
        for s in (1, -1):
            A.dai(m, [(s * (c[0] - .002), nz + .012), (s * (d_[0] + .002), nz + .012)], .024, t, .0014, anh=True); A.dai("chi_vai", [(s * (c[0] - .003), nz + .022), (s * (d_[0] + .003), nz + .022)], .0012, t, .0020, k=1); jean and A.dai("chi_vai", [(s * (a[0] - .006), z0 - .04), (s * (w * 1.12 - .008), z0 - .08), (s * (b[0] - .008), z0 - .20), (s * (c[0] - .008), nz + .03)], .0010, t, .0014, .016, k=1)
        A.dai("chi_vai", [(0, z0 - .038), (0, z0 - dq + .01)], .0010, t, .0016, k=1)
    for s in (1, -1):       # túi chéo trước, túi hậu
        A.dai(m, [(s * w * .52, z0 - .038), (s * w * .72, z0 - .085), (s * (w * 1.10), z0 - .112)], .006, 1, .0020, .008, anh=True); A.dai("chi_vai", [(s * w * .48, z0 - .040), (s * w * .69, z0 - .091), (s * (w * 1.09), z0 - .119)], .0012, 1, .0018, .008, k=1); x = s * w * .56; V_ = [(x - .062, z0 - .075), (x + .062, z0 - .075), (x + .058, z0 - .185), (x, z0 - .208), (x - .058, z0 - .185)]; A.manh(m, V_, -1, .0024, anh=True); [A.dai("chi_vai", [p, q_], .0012, -1, .0031, k=1) for p, q_ in zip([(p[0] * .96 + x * .04, p[1] - .004 if i < 2 else p[1] + .004) for i, p in enumerate(V_)], [(p[0] * .96 + x * .04, p[1] - .004 if i < 2 else p[1] + .004) for i, p in enumerate(V_[1:] + V_[:1], 1)])]
    A.dai("chi_vai", [(.036, z0 - .038), (.036, z0 - .13), (.026, z0 - .165), (.002, z0 - .185)], .0012, 1, .0016, .008, k=1); A.dai(m, [(.017, z0 - .038), (.017, z0 - .165)], .034, 1, .0014, anh=True, k=2); A.cuc("cuc_ao" if not jean else "thep_kep", 0.0, z0 - .019, .0085, .0045)
    [kep(s * kx, -.002) for s in (1, -1)]
def quan_dai(): _quan(1.00, .205, .100, False, True)
def quan_dui(): _quan(.50, .195, .140, True, False)
def khan_tam():
    """khăn tắm vắt qua sào, một bên dài một bên ngắn"""
    W, a, b = .30, .62, .46; L_ = a + b + .045; R_ = [("h", [(-W, 0), (W, 0)]), ("h", [(W, 0), (W, L_)]), ("h", [(W, L_), (-W, L_)]), ("h", [(-W, L_), (-W, 0)])]; r = .0135; A = Ao(R_, .0150, True)
    def dat_(v):
        s = v.z - a; x = v.x * .955; g = .004 * math.sin(v.x * 21) + .003 * math.sin(v.x * 47 + 1); cu = pi * r
        if s < 0: return V((x, -r - .002 - g * min(1, -s * 6), s))
        if s > cu: return V((x, r + .002 + g * min(1, (s - cu) * 6), -(s - cu)))
        t = s / r; return V((x, -r * math.cos(t), r * math.sin(t)))
    A.ru(lambda x, z: 1. if -.002 <= z - a <= pi * r + .002 else None, 55, 9, -.03, .8, dat_=dat_, nhan=.005, seed=15); A.ve("vai_khan", True)
    for z in (.0065, L_ - .0065): [A.dai("vai_khan", [(-W, z), (W, z)], .013, t, .0016, anh=True) for t in (1, -1)]
    for x in (-W + .004, W - .004): [A.dai("vien_ao", [(x, .0), (x, L_)], .008, t, .0014, .014) for t in (1, -1)]
    [A.dai("vien_ao", [(-W, z), (W, z)], .016, t, .0013) for z in (.075, .102, L_ - .075, L_ - .102) for t in (1, -1)]; [kep(s * .20, .002) for s in (1, -1)]
def moc_tat():
    """móc tròn nhiều kẹp phơi tất, khăn mặt"""
    R2 = .150; z = -.17; ong("moc_ao", [(R2 * math.cos(2 * pi * i / 36), R2 * math.sin(2 * pi * i / 36), z) for i in range(37)], .0042, 8, 1); [ong("moc_ao", [(-R2 * math.cos(g), -R2 * math.sin(g), z), (R2 * math.cos(g), R2 * math.sin(g), z)], .0030, 8, 1) for g in (0, pi / 3, 2 * pi / 3)]; [ong("vien_ao", [(R2 * math.cos(g), R2 * math.sin(g), z), (0, 0, -.004)], .0010, 5, 1) for g in (.3, .3 + 2 * pi / 3, .3 + 4 * pi / 3)]; q = random.Random(2)
    for k in range(8):
        g = 2 * pi * k / 8 + .15; x, y = R2 * math.cos(g), R2 * math.sin(g)
        with dat(dich(x, y, z - .012) @ quay(math.degrees(g) + q.uniform(-25, 25))):
            for s in (1, -1): hop("kep_ao", (s * .0035, 0, -.010), (.0045, .0085, .036), .0012, 2, quay(s * 7, "n"))
            if k == 6: continue
            m = "tat" if k % 4 < 2 else "vien_ao"; h = .150 if k % 4 < 2 else .075; T = cat([(0, -.020, .037, .004), (.001, -.045, .036, .006), (0, -.02 - h * .75, .035, .008), (.010, -.03 - h, .040, .010), (.045, -.062 - h, .037, .010), (.080, -.082 - h, .036, .008), (.100, -.092 - h, .029, .006), (.110, -.097 - h, .016, .004), (.114, -.099 - h, .002, .001)], 4); G = []
            for i, (n_, c_, w_, t_) in enumerate(T):
                a, b = T[max(i - 1, 0)], T[min(i + 1, len(T) - 1)]; e = V((0, b[0] - a[0], b[1] - a[1])).normalized(); w1 = V((0, -e.z, e.y)); nh = .0022 * math.sin(i * 1.3 + k) + .003 * math.sin(c_ * 55 + k)
                G.append([V((nh, n_, c_)) + V((1, 0, 0)) * t_ * math.sin(2 * pi * q_ / 16) + w1 * w_ * math.cos(2 * pi * q_ / 16) for q_ in range(16)])
            luoi(m, G, True); luoi("bo_co" if m == "vien_ao" else "vien_ao", [[p + V((.0008 * (1 if p.x > 0 else -1), .0008 * (1 if p.y > 0 else -1), 0)) for p in G[i]] for i in range(0, 5)], True)
BANG = {f.__name__: f for f in (ao_thun, ao_thun_in, ao_ba_lo, ao_so_mi, quan_dai, quan_dui, khan_tam, moc_tat, moc_treo)}
if __name__ == "__main__":
    for t in sys.argv[sys.argv.index("--") + 2:]: BANG[t](); [UV.__setitem__(m, [u and [(a * k, b * k) for a, b in u] for u in UV[m]]) for m, k in (("vai_ao", 4), ("vai_quan", 5), ("vai_khan", 3)) if m in UV]; xuat(t); bpy.data.objects[t].location.z += 1.6; bpy.context.view_layer.update(); chup(t, ((-24, 6), (150, 10)), 760, 900, xa=.84)
