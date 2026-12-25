# xưởng dựng đồ: hàm tạo hình mịn, dùng chung cho mọi món. Hệ trục riêng (d, n, c) = (dài về phía trước, ngang sang trái, cao);
# khi xuất: trước = -Y Blender = +Z Godot.
import bpy, bmesh, math, random, sys, os
from mathutils import Vector, Matrix
V = Vector; pi = math.pi
R = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "E:/gialaptrano/"
rg = random.Random(12); KHO = {}; UV = {}; TM = [Matrix()]
class dat:
    """with dat(ma_trận): mọi thứ dựng bên trong được đặt theo ma trận đó"""
    def __init__(s, M): s.M = M
    def __enter__(s): TM.append(TM[-1] @ s.M)
    def __exit__(s, *a): TM.pop()
def dich(d=0, n=0, c=0): return Matrix.Translation((d, n, c))
def quay(g, t="c"): return Matrix.Rotation(math.radians(g), 4, {"d": "X", "n": "Y", "c": "Z"}[t] if isinstance(t, str) else V(t))
def co(a, b=None, c=None): return Matrix.Diagonal((a, a if b is None else b, a if c is None else c, 1))
def them(m, P, F, uv=None):
    """uv: danh sách toạ độ ảnh theo từng góc mặt (chỉ dùng cho nhãn hàng)"""
    v, f = KHO.setdefault(m, ([], [])); k = len(v); UV.setdefault(m, []).extend(uv or [None] * len(F)); M = TM[-1]; v += [M @ V(p) for p in P]; f += [tuple(i + k for i in q) for q in F]
def cat(P, k):
    """đường cong Catmull-Rom đi qua các điểm (số chiều tuỳ ý), k đoạn nhỏ mỗi khúc"""
    P = [tuple(p) for p in P]
    if len(P) < 3 or k < 2: return P
    Q = [tuple(2 * a - b for a, b in zip(P[0], P[1]))] + P + [tuple(2 * a - b for a, b in zip(P[-1], P[-2]))]; o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for j in range(k): t = j / k; o.append(tuple(.5 * (2 * q + (r - p) * t + (2 * p - 5 * q + 4 * r - s) * t * t + (3 * q - p - 3 * r + s) * t ** 3) for p, q, r, s in zip(a, b, c, d)))
    return o + [P[-1]]
def luoi(m, G, kin_v=False, kin_u=False, nap=False):
    """G: các hàng điểm bằng nhau -> mặt lưới"""
    a, b = len(G), len(G[0]); P = [p for g in G for p in g]; F = [(i * b + j, i * b + (j + 1) % b, ((i + 1) % a) * b + (j + 1) % b, ((i + 1) % a) * b + j) for i in range(a if kin_u else a - 1) for j in range(b if kin_v else b - 1)]
    if nap: F += [tuple(range(b))[::-1], tuple(range((a - 1) * b, a * b))]
    them(m, P, F)
def vo(m, G, t, m2=None):
    """tấm vỏ có độ dày t từ lưới G (dày về phía ngược pháp tuyến), viền bịt kín"""
    a, b = len(G), len(G[0]); G = [[V(p) for p in g] for g in G]; N = [[None] * b for _ in range(a)]
    for i in range(a):
        for j in range(b):
            u = G[min(i + 1, a - 1)][j] - G[max(i - 1, 0)][j]; v = G[i][min(j + 1, b - 1)] - G[i][max(j - 1, 0)]; n = u.cross(v); N[i][j] = n.normalized() if n.length > 1e-9 else V((0, 0, 1))
    K = [[G[i][j] - N[i][j] * t for j in range(b)] for i in range(a)]; luoi(m, G); luoi(m2 or m, K); vien = [(i, 0) for i in range(a)] + [(a - 1, j) for j in range(1, b)] + [(i, b - 1) for i in range(a - 2, -1, -1)] + [(0, j) for j in range(b - 2, 0, -1)]
    mid = [[(G[i][j] + K[i][j]) / 2 + ((G[i][j] - G[min(max(i, 1), a - 2)][min(max(j, 1), b - 2)]).normalized() * t * .35) for i, j in vien]]; luoi(m, [[G[i][j] for i, j in vien], mid[0], [K[i][j] for i, j in vien]], True)
def khung(P):
    """khung toạ độ trượt dọc đường (không xoắn)"""
    P = [V(p) for p in P]; T = [(P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized() for i in range(len(P))]; a = V((0, 0, 1)) if abs(T[0].z) < .9 else V((1, 0, 0)); s = T[0].cross(a).normalized(); o = []
    for p, t in zip(P, T): s = (s - t * s.dot(t)).normalized(); o.append((p, s, t.cross(s).normalized()))
    return o
def ong(m, P, r, n=12, muot=6, kin=False, dep=1.):
    """ống theo đường; r = số hoặc danh sách theo điểm gốc; dep = độ dẹt"""
    if isinstance(r, (list, tuple)): Q = cat([tuple(p) + (q,) for p, q in zip(P, r)], muot); P = [q[:3] for q in Q]; r = [q[3] for q in Q]
    else: P = cat(P, muot); r = [r] * len(P)
    luoi(m, [[p + s * q * math.cos(2 * pi * j / n) + b * q * dep * math.sin(2 * pi * j / n) for j in range(n)] for (p, s, b), q in zip(khung(P), r)], True, nap=not kin)
def tron(m, prof, c=(0, 0, 0), truc="c", n=48, goc=(0, 360), nap=False):
    """xoay biên dạng [(bán kính, dọc trục)] quanh trục"""
    t = {"d": V((1, 0, 0)), "n": V((0, 1, 0)), "c": V((0, 0, 1))}[truc] if isinstance(truc, str) else V(truc).normalized(); a = V((1, 0, 0)) if abs(t.x) < .8 else V((0, 0, 1)); s = (a - t * a.dot(t)).normalized(); b = t.cross(s); c = V(c); day = abs(goc[1] - goc[0]) >= 360; k = n if day else n + 1
    G = [[c + t * h + (s * math.cos(g) + b * math.sin(g)) * max(r, 1e-5) for g in (math.radians(goc[0] + (goc[1] - goc[0]) * j / n) for j in range(k))] for r, h in prof]; luoi(m, G, day)
def hop(m, c, kt, r=0., seg=3, X=None):
    """hộp bo cạnh: c = tâm, kt = kích thước (d, n, c)"""
    B = bmesh.new(); bmesh.ops.create_cube(B, size=1)
    for v in B.verts: v.co = V((v.co.x * kt[0], v.co.y * kt[1], v.co.z * kt[2]))
    if r > 0: bmesh.ops.bevel(B, geom=list(B.edges), offset=min(r, .499 * min(kt)), segments=seg, profile=.5, affect="EDGES")
    M = dich(*c) @ (X or Matrix()); B.verts.index_update(); them(m, [M @ v.co for v in B.verts], [[v.index for v in f.verts] for f in B.faces]); B.free()
def se(g, e): c, s = math.cos(g), math.sin(g); return math.copysign(abs(c) ** e, c), math.copysign(abs(s) ** e, s)
def loft(m, S, n=40, muot=6, nap=True, truc="d", nua=None):
    """khối theo mặt cắt. S: (vị trí dọc trục, tâm_a, tâm_b, nửa_a, nửa_b_trên, nửa_b_dưới, mũ) ; truc d: a=ngang b=cao; n: a=dài b=cao; c: a=dài b=ngang"""
    G = []
    for l, a0, b0, ra, b1, b2, e in cat(S, muot):
        h = []
        for j in range(n + (1 if nua else 0)):
            g = (nua[0] + (nua[1] - nua[0]) * j / n) * pi / 180 if nua else 2 * pi * j / n; x, y = se(g, max(e, .05)); a = a0 + ra * x; b = b0 + (b1 if y > 0 else b2) * y; h.append({"d": (l, a, b), "n": (a, l, b), "c": (a, b, l)}[truc])
        G.append(h)
    luoi(m, G, not nua, nap=nap and not nua); return G
def dun(m, B, n0, n1, r=.002, mp="dc", seg=2, lo=()):
    """đùn hình phẳng B [(x, y)] từ n0 tới n1, bo mép r. mp = mặt phẳng: dc (vuông trục ngang), nc (vuông trục dài), dn (nằm ngang)"""
    f = {"dc": lambda x, y, z: (x, z, y), "nc": lambda x, y, z: (z, x, y), "dn": lambda x, y, z: (x, y, z)}[mp]; b = bmesh.new(); vs = [b.verts.new(f(x, y, n0)) for x, y in B]; q = b.faces.new(vs)
    e = bmesh.ops.extrude_face_region(b, geom=[q]); t = V(f(0, 0, n1)) - V(f(0, 0, n0)); vm = [x for x in e["geom"] if isinstance(x, bmesh.types.BMVert)]
    for v in vm: v.co += t
    bmesh.ops.recalc_face_normals(b, faces=b.faces); s = set(vs); s2 = set(vm)
    if r > 0: bmesh.ops.bevel(b, geom=[x for x in b.edges if (x.verts[0] in s and x.verts[1] in s) or (x.verts[0] in s2 and x.verts[1] in s2)], offset=r, segments=seg, profile=.5, affect="EDGES")
    b.verts.index_update(); them(m, [v.co for v in b.verts], [[v.index for v in f_.verts] for f_ in b.faces]); b.free()
def bo(P, r=.01, k=5):
    """bo tròn góc đa giác 2D; r = số hoặc danh sách"""
    o = []; n = len(P)
    for i in range(n):
        p = V(P[i]); a = V(P[i - 1]) - p; b = V(P[(i + 1) % n]) - p; q = r[i] if isinstance(r, (list, tuple)) else r; q = min(q, a.length * .49, b.length * .49)
        if q <= 1e-5: o.append(tuple(p)); continue
        A, B = p + a.normalized() * q, p + b.normalized() * q
        for j in range(k + 1): t = j / k; o.append(tuple(A * (1 - t) ** 2 + p * 2 * t * (1 - t) + B * t * t))
    return o
def tru(m, c, r, h, truc="c", n=32, bv=.0015):
    tron(m, [(0, 0), (r - bv, 0), (r - bv * .3, bv * .3), (r, bv), (r, h - bv), (r - bv * .3, h - bv * .3), (r - bv, h), (0, h)], c, truc, n)
def bulong(m, c, truc="n", r=.006, h=.005, giac=True):
    t = {"d": V((1, 0, 0)), "n": V((0, 1, 0)), "c": V((0, 0, 1))}[truc] if isinstance(truc, str) else V(truc).normalized(); tron(m, [(0, 0), (r * 1.55, 0), (r * 1.55, h * .3), (0, h * .3)], c, t, 14)
    tron(m, [(0, h * .3), (r * 1.12, h * .3), (r * 1.12, h * .85), (r * .95, h), (0, h)] if giac else [(0, h * .3), (r, h * .3), (r * .95, h * .7), (r * .6, h), (0, h * .9)], c, t, 6 if giac else 14)
def lo_xo(m, a, b, R_, r, vong, n=7, k=14):
    a, b = V(a), V(b); t = (b - a).normalized(); s = t.cross(V((0, 1, 0))).normalized(); q = t.cross(s); N = int(vong * k); P = [a + (b - a) * (i / N) + (s * math.cos(2 * pi * i / k) + q * math.sin(2 * pi * i / k)) * R_ for i in range(N + 1)]; ong(m, P, r, n, 1)
def doi(f):
    """dựng hai bên: gọi f(+1), f(-1)"""
    f(1); f(-1)
def chu(m, t, cao, T, day=.001, font="C:/Windows/Fonts/arialbd.ttf"):
    """chữ nổi nằm trên mặt phẳng XY của ma trận T"""
    cu = bpy.data.curves.new("t", "FONT"); cu.body = t; cu.font = bpy.data.fonts.load(font, check_existing=True); cu.size = cao / .72; cu.extrude = day; cu.align_x = "CENTER"; cu.align_y = "CENTER"; o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); them(m, [T @ v.co for v in me.vertices], [tuple(p.vertices) for p in me.polygons]); bpy.data.objects.remove(o)
# ---- hàng hoá có nhãn (ảnh ghép 8x8 ô: textures/rieng/nhan_hang.jpg)
def o_anh(i, u, v): return ((i % 8 + .012 + .976 * u) / 8, 1 - (i // 8 + 1 - .012 - .976 * v) / 8)
def hop_nhan(i, c, kt, X=None, m="nhan_hang", bv=.0015, vung=(0, 0, 1, 1)):
    """hộp giấy in nhãn i: mặt trước/sau in đủ, bốn mặt bên lấy màu nền"""
    a, b, h = (q / 2 for q in kt); M = dich(*c) @ (X or Matrix()); P = []; F = []; U = []; u0, v0, u1, v1 = vung
    def mat(o, x, y, n, q):
        k = len(P); x, y, n, o = V(x), V(y), V(n), V(o); lx, ly = x.length, y.length; ex, ey = x.normalized() * min(bv, lx * .2), y.normalized() * min(bv, ly * .2); P.extend([o - x + ex - y + ey, o + x - ex - y + ey, o + x - ex + y - ey, o - x + ex + y - ey]); F.append((k, k + 1, k + 2, k + 3)); U.append([o_anh(i, *z) for z in q]); return k
    A = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]; L = [(.02, .1), (.05, .1), (.05, .9), (.02, .9)]; T = [(.02, .94), (.9, .94), (.9, .985), (.02, .985)]
    f = mat((a, 0, 0), (0, b, 0), (0, 0, h), 0 or (1, 0, 0), A); s = mat((-a, 0, 0), (0, -b, 0), (0, 0, h), (1, 0, 0), A); l = mat((0, -b, 0), (a, 0, 0), (0, 0, h), (1, 0, 0), L); r = mat((0, b, 0), (-a, 0, 0), (0, 0, h), (1, 0, 0), L); t = mat((0, 0, h), (0, b, 0), (-a, 0, 0), (1, 0, 0), T); d = mat((0, 0, -h), (0, b, 0), (a, 0, 0), (1, 0, 0), T); g = o_anh(i, .03, .5); g2 = o_anh(i, .03, .96)
    for q in ((f + 1, r, r + 3, f + 2), (r + 1, s, s + 3, r + 2), (s + 1, l, l + 3, s + 2), (l + 1, f, f + 3, l + 2), (f + 3, f + 2, t + 1, t), (r + 3, r + 2, t + 2, t + 1), (s + 3, s + 2, t + 3, t + 2), (l + 3, l + 2, t, t + 3), (f + 1, f, d + 3, d + 2), (r + 1, r, d + 2, d + 1), (s + 1, s, d + 1, d), (l + 1, l, d, d + 3)): F.append(q); U.append([g2 if q[2] >= t else g] * 4)
    for q in ((f + 2, r + 3, t + 1), (r + 2, s + 3, t + 2), (s + 2, l + 3, t + 3), (l + 2, f + 3, t), (r, f + 1, d + 2), (s, r + 1, d + 1), (l, s + 1, d), (f, l + 1, d + 3)): F.append(q); U.append([g] * 3)
    them(m, [M @ p for p in P], F, U)
def nhan_tru(i, c, r, h, n=20, v0=0, v1=1, m="nhan_hang", rong=200, X=None, r2=None):
    """nhãn quấn quanh chai / lon"""
    M = dich(*c) @ (X or Matrix()); P = []; F = []; U = []; f = lambda g: min(.985, max(.015, .5 + g / rong)); r2 = r if r2 is None else r2
    for j in range(n + 1): g = -180 + 360 * j / n; q = math.radians(g); P += [M @ V((r * math.cos(q), r * math.sin(q), 0)), M @ V((r2 * math.cos(q), r2 * math.sin(q), h))]
    for j in range(n): a, b = f(-180 + 360 * j / n), f(-180 + 360 * (j + 1) / n); F.append((2 * j, 2 * j + 2, 2 * j + 3, 2 * j + 1)); U.append([o_anh(i, a, v0), o_anh(i, b, v0), o_anh(i, b, v1), o_anh(i, a, v1)])
    them(m, P, F, U)
def goi(i, c, w, h, day, X=None, n=8):
    """gói phồng hàn mép trên dưới"""
    M = dich(*c) @ (X or Matrix()); P = []; F = []; U = []
    for s in (1, -1):
        k = len(P)
        for a in range(n + 1):
            for b in range(n + 1): u, v = a / n, b / n; e = (max(0, 1 - abs(2 * u - 1) ** 2.6) * max(0, 1 - abs(2 * v - 1) ** 3.2)) ** .6; P.append(M @ V((s * day / 2 * e * (1 + .10 * math.sin(u * 17 + v * 9 + i)), (u - .5) * w * (1 - .05 * math.sin(pi * v)), v * h)))
        for a in range(n):
            for b in range(n): q = [(a, b), (a + 1, b), (a + 1, b + 1), (a, b + 1)]; q = q if s > 0 else q[::-1]; F.append([k + x * (n + 1) + y for x, y in q]); U.append([o_anh(i, x / n if s > 0 else 1 - x / n, y / n) for x, y in q])
    them("nhan_hang", P, F, U)
def lon(i, c, r=.033, h=.12): c = V(c); tron("nhom", [(0, .004), (r * .72, .004), (r * .80, 0), (r * .97, .008), (r, .012)], c, "c", 20); nhan_tru(i, c + V((0, 0, .012)), r, h - .026, 20); tron("nhom", [(r, h - .014), (r * .86, h - .003), (r * .84, h), (r * .80, h - .002), (r * .78, h - .006), (0, h - .006)], c, "c", 20)
def chai(i, c, r=.033, h=.24, than="nhua_trong", nap="nhua_nap", co=.30):
    c = V(c); tron(than, [(0, .002), (r * .8, 0), (r, .008), (r, h * .16), (r * .96, h * .18), (r * .96, h * (.84 - co)), (r, h * (.86 - co)), (r * .92, h * (.94 - co)), (r * .55, h * .88), (r * .40, h * .92), (r * .40, h * .97)], c, "c", 20); nhan_tru(i, c + V((0, 0, h * .18)), r * .975, h * (.66 - co), 20); tron(nap, [(r * .44, h * .915), (r * .46, h * .93), (r * .46, h * .985), (r * .40, h), (0, h)], c, "c", 16)
def thung(c, kt, X=None, bang=True, i=52):
    """thùng các-tông có băng keo, mép nắp"""
    hop_nhan(i, c, kt, X, bv=.003)
    with dat(dich(*c) @ (X or Matrix())): hop("bang_keo", (0, 0, kt[2] / 2 + .0006), (kt[0] * .16 if kt[0] < kt[1] else kt[0] * 1.002, kt[1] * 1.002 if kt[0] < kt[1] else kt[1] * .16, .0008), .0002, 1); hop("muc_den", (0, 0, kt[2] / 2 + .0002), ((.0016, kt[1] * .98, .0005) if kt[0] < kt[1] else (kt[0] * .98, .0016, .0005)), 0)
# ---- xuất
UVR = {}      # vật liệu có UV riêng: tên -> hàm(điểm, pháp tuyến) -> (u, v)
GOC_SAC = [33]
def xuat(ten, goc=0., nguyen=False):
    """gộp mọi thứ đã dựng thành models/do/<ten>.glb"""
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    M = Matrix.Rotation(math.radians(goc), 4, "Z") @ Matrix(((0, 1, 0, 0), (-1, 0, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))); obs = []; t = 0
    for m, (P, F) in KHO.items():
        me = bpy.data.meshes.new(m); me.from_pydata([tuple(p) for p in P], [], F); b = bmesh.new(); b.from_mesh(me); uv = b.loops.layers.uv.new("UVMap"); co_ = b.faces.layers.int.new("co")
        for f, u in zip(b.faces, UV[m]):
            if u: f[co_] = 1; [setattr(l[uv], "uv", q) for l, q in zip(f.loops, u)]
        bmesh.ops.remove_doubles(b, verts=b.verts, dist=2e-5); bmesh.ops.dissolve_degenerate(b, edges=b.edges, dist=1e-6); 
        if m != "nhan_hang": bmesh.ops.recalc_face_normals(b, faces=b.faces)
        fu = UVR.get(m)
        for f in b.faces:
            f.smooth = True
            if f[co_]: continue
            n = f.normal; a = max(range(3), key=lambda i: abs(n[i]))
            for l in f.loops: c = l.vert.co; l[uv].uv = fu(c, n) if fu else ((c.x, c.y) if a == 2 else (c.y, c.z) if a == 0 else (c.x, c.z))
        b.transform(M); b.to_mesh(me); b.free(); me.set_sharp_from_angle(angle=math.radians(GOC_SAC[0])); mt = bpy.data.materials.get(m) or vl(m); me.materials.append(mt); o = bpy.data.objects.new(m, me); bpy.context.scene.collection.objects.link(o); obs.append(o); t += sum(len(p.vertices) - 2 for p in me.polygons)
    bpy.ops.object.select_all(action="DESELECT"); [o.select_set(True) for o in obs]; bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = o.data.name = ten; w = o.modifiers.new("w", "WEIGHTED_NORMAL"); w.keep_sharp = True; d = o.dimensions; os.makedirs(R + "models/do", exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=R + "models/do/" + ten + ".glb", export_format="GLB", export_animations=False, export_apply=True, export_image_format="NONE"); print("DO %s tam giac=%d kt=%s vl=%s" % (ten, t, [round(x, 3) for x in d], list(KHO))); KHO.clear(); UV.clear(); return o
# ---- vật liệu xem thử trong Blender (trong game lấy theo tên ở scripts/vat_lieu.gd)
XEM = {"son_xe": ((.13, .008, .016), .24, .25, 1), "crom": ((.75, .76, .77), .08, 1, 0), "nhom": ((.55, .56, .57), .38, 1, 0), "thep_den": ((.03, .03, .032), .45, .3, 0), "cao_su": ((.022, .022, .023), .82, 0, 0), "da_yen": ((.028, .027, .027), .55, 0, 0), "nhua_nham": ((.04, .04, .042), .6, 0, 0), "nhua_giap": ((.72, .69, .60), .4, 0, .3), "den_do": ((.5, .01, .01), .12, 0, .5), "den_cam": ((.85, .25, .01), .12, 0, .5), "den_pha": ((.86, .87, .88), .12, .9, 0), "guong": ((.8, .8, .82), .02, 1, 0), "kinh_xe": ((.97, .97, .97), .03, 0, 0), "nhom_den": ((.05, .05, .052), .35, .6, .3), "bien_so": ((.85, .85, .83), .35, 0, 0), "chi_may": ((.30, .30, .29), .7, 0, 0), "vo_xich": ((.46, .44, .40), .42, .2, .2), "bac": ((.55, .55, .55), .3, .6, .5), "son_cam": ((.72, .28, .03), .3, 0, .5), "son_do_tuoi": ((.52, .02, .02), .3, 0, .5), "nhua_thung": ((.02, .13, .055), .5, 0, 0), "chu_thung": ((.75, .77, .72), .6, 0, 0), "tui_den": ((.02, .02, .022), .3, 0, 0), "tui_xanh": ((.03, .12, .32), .3, 0, 0), "tui_trang": ((.72, .73, .73), .35, 0, 0), "ly_nhua": ((.75, .78, .78), .15, 0, 0), "nhua_ban": ((.03, .12, .42), .4, 0, .1), "nuoc_dong": ((.10, .12, .14), .03, 0, 1), "tro_tan": ((.18, .17, .16), .95, 0, 0), "dau_loc": ((.62, .36, .13), .8, 0, 0), "be_tong_do": ((.34, .33, .30), .92, 0, 0), "bat_do": ((.50, .03, .03), .8, 0, 0), "bat_kem": ((.70, .63, .46), .8, 0, 0), "bang_vang": ((.88, .68, .10), .45, 0, 0), "thit": ((.42, .16, .12), .5, 0, .3), "nuoc_dung": ((.42, .24, .09), .08, 0, 1), "mo_hanh": ((.75, .48, .12), .05, 0, 1), "xuong": ((.66, .55, .42), .5, 0, 0), "hanh": ((.13, .36, .06), .5, 0, 0), "banh_pho": ((.80, .78, .70), .35, 0, .3), "su": ((.82, .82, .80), .1, 0, .5), "ro_nhua": ((.75, .10, .08), .35, 0, 0), "chai_nau": ((.10, .03, .01), .05, 0, .5), "chai_vang": ((.80, .55, .06), .05, 0, .5), "chai_xanh": ((.25, .62, .08), .05, 0, .5), "da_ban": ((.1, .1, .1), .6, 0, 0), "da_nau": ((.13, .06, .03), .55, 0, 0), "may": ((.52, .33, .15), .6, 0, 0), "vai_do": ((.42, .03, .04), .95, 0, 0), "keo_lac": ((.62, .36, .12), .3, 0, .5), "keo_xanh": ((.10, .55, .25), .2, 0, .5), "keo_hong": ((.80, .20, .32), .2, 0, .5), "huong_duong": ((.10, .09, .08), .5, 0, 0), "tra": ((.35, .20, .04), .05, 0, 1), "da_lanh": ((.85, .90, .92), .05, 0, 1), "son_ke": ((.74, .75, .75), .35, 0, .2), "nuoc_kho": ((.20, .07, .02), .08, 0, 1), "thit_ba_chi": ((.33, .12, .05), .3, 0, .6), "mo": ((.74, .48, .26), .2, 0, .8), "bi_heo": ((.42, .15, .04), .15, 0, .8), "trung": ((.62, .36, .16), .2, 0, .6), "rau_xanh": ((.05, .19, .025), .25, 0, .6), "cong_rau": ((.24, .42, .10), .25, 0, .5), "toi": ((.78, .70, .48), .4, 0, 0), "sot_ca": ((.62, .10, .03), .12, 0, 1), "dau_ran": ((.74, .47, .16), .45, 0, .2), "ca_chua": ((.70, .06, .03), .15, 0, .7), "ca_ran": ((.40, .20, .07), .35, 0, .4), "ca_sem": ((.14, .06, .02), .5, 0, 0), "ga_ran": ((.48, .20, .05), .25, 0, .6), "gia_do": ((.80, .77, .62), .25, 0, .4), "cha_la": ((.60, .32, .12), .35, 0, .4), "trung_ran": ((.82, .56, .14), .4, 0, .2), "bi_trang": ((.82, .79, .70), .06, 0, 1), "bi_vang": ((.80, .48, .02), .06, 0, 1), "bi_xanh": ((.02, .07, .38), .06, 0, 1), "bi_do": ((.58, .015, .012), .06, 0, 1), "bi_tim": ((.12, .02, .22), .06, 0, 1), "bi_cam": ((.80, .20, .01), .06, 0, 1), "bi_luc": ((.01, .20, .06), .06, 0, 1), "bi_nau": ((.22, .03, .02), .06, 0, 1), "bi_den": ((.012, .012, .013), .08, 0, 1), "giay_trang": ((.85, .85, .83), .8, 0, 0), "vang_nhat": ((.85, .75, .25), .8, 0, 0), "vai_vien": ((.78, .78, .76), .8, 0, 0), "kinh_den": ((.012, .012, .014), .05, 0, 1), "bang_keo": ((.55, .42, .26), .25, 0, .5), "nhua_ghe": ((.62, .04, .03), .35, 0, .2), "nhua_nap": ((.1, .25, .6), .35, 0, 0), "nhua_trong": ((.7, .8, .82), .1, 0, 0), "vo_may": ((.74, .73, .69), .45, 0, 0), "vo_xam": ((.35, .36, .38), .5, 0, 0), "inox": ((.62, .62, .62), .28, 1, 0), "go_do": ((.17, .065, .035), .35, 0, .4), "go": ((.35, .21, .11), .5, 0, .2), "vai_luoi": ((.03, .03, .032), .9, 0, 0), "canh_quat": ((.15, .35, .55), .15, 0, 0), "son_tu": ((.70, .72, .72), .25, 0, .5), "nem": ((.75, .72, .66), .9, 0, 0), "goi_trang": ((.8, .78, .74), .95, 0, 0), "ni_xanh": ((.02, .19, .10), .95, 0, 0), "vang": ((.8, .55, .2), .25, 1, 0), "son_ket": ((.05, .10, .09), .4, .3, .3), "man_hinh": ((.01, .01, .012), .1, 0, 0), "den_xanh": ((.05, .7, .2), .2, 0, 0), "muc_den": ((.02, .02, .02), .5, 0, 0), "gang_may": ((.36, .36, .37), .5, .8, 0)}
ANH = {"nhan_hang": "nhan_hang.jpg", "ga_giuong": "ga_giuong.jpg", "vai_tu": "vai_tu.jpg", "chan_ke": "chan_ke.jpg"}
def vl(m):
    k = bpy.data.materials.new(m); k.use_nodes = True; c, r, me, cc = XEM.get(m, ((.5, .5, .5), .5, 0, 0)); b = next(x for x in k.node_tree.nodes if x.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = me; b.inputs["Coat Weight"].default_value = cc
    if m in ANH: t = k.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(R + "textures/rieng/" + ANH[m], check_existing=True); k.node_tree.links.new(t.outputs[0], b.inputs[0])
    if m.startswith("kinh"): b.inputs["Transmission Weight"].default_value = 1
    return k
def chup(ten, goc=((-60, 14), (-90, 6), (55, 18), (120, 14)), w=900, h=640, ls=62, nhin=None, xa=1.):
    """chụp xem thử món vừa xuất (goc = hướng máy, độ ngẩng)"""
    s = bpy.context.scene; o = bpy.data.objects[ten]; bb = [o.matrix_world @ V(c) for c in o.bound_box]; c = sum(bb, V()) / 8 if nhin is None else V(nhin); r = max((p - sum(bb, V()) / 8).length for p in bb); s.render.engine = "CYCLES"; s.cycles.samples = 40; s.cycles.use_denoising = True
    try:
        p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices(); [setattr(x, "use", x.type != "CPU") for x in p.devices]; s.cycles.device = "GPU"
    except Exception as e: print("CPU", e)
    wd = bpy.data.worlds.new("w"); s.world = wd; wd.use_nodes = True; nt = wd.node_tree; bg = next(x for x in nt.nodes if x.type == "BACKGROUND"); im = nt.nodes.new("ShaderNodeTexEnvironment"); im.image = bpy.data.images.load(R + "textures/ph/troi_kep.hdr"); nt.links.new(im.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = 2.2
    me = bpy.data.meshes.new("san"); me.from_pydata([(-9, -9, 0), (9, -9, 0), (9, 9, 0), (-9, 9, 0)], [], [(0, 1, 2, 3)]); sn = bpy.data.objects.new("san", me); g = bpy.data.materials.new("san"); g.use_nodes = True; next(x for x in g.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.32, .31, .30, 1); me.materials.append(g); s.collection.objects.link(sn)
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); cam.data.lens = ls; cam.data.clip_start = .01; s.collection.objects.link(cam); s.camera = cam; s.render.resolution_x, s.render.resolution_y = w, h; s.view_settings.view_transform = "AgX"; s.render.image_settings.file_format = "JPEG"; os.makedirs(R + "_tam/xem_do", exist_ok=True)
    for i, (a, e) in enumerate(goc): a, e = math.radians(a), math.radians(e); d = V((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))); cam.location = c + d * r * ls / 17 * xa; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); s.render.filepath = R + "_tam/xem_do/%s_%d.jpg" % (ten, i); bpy.ops.render.render(write_still=True)
