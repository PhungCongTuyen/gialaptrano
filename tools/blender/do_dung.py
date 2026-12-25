# đồ tự dựng (không dùng Tripo): vật liệu đặt tên theo kho scripts/vat_lieu.gd, UV theo mét. Mặt trước quay về -Y.
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix
R = sys.argv[sys.argv.index("--") + 1]; O = R + "models/do/"; rg = random.Random(9); BM = None
def moi():
    global BM
    BM = {}
def b(m): return BM.setdefault(m, bmesh.new())
def hop(m, x0, x1, y0, y1, z0, z1, r=0., seg=2):
    B = b(m); g = bmesh.ops.create_cube(B, size=1); V = g["verts"]
    for v in V: v.co = Vector(((x0 + x1) / 2 + v.co.x * (x1 - x0), (y0 + y1) / 2 + v.co.y * (y1 - y0), (z0 + z1) / 2 + v.co.z * (z1 - z0)))
    if r > 0: E = list({e for v in V for e in v.link_edges}); bmesh.ops.bevel(B, geom=E, offset=min(r, .49 * min(x1 - x0, y1 - y0, z1 - z0)), segments=seg, profile=.5, affect="EDGES")
def vanh(m, P, n=16, kin=True, T=None):
    """P: danh sách vòng (cx, cy, z, rx, ry[, mũ]) nối thành ống"""
    B = b(m); L = []
    for p in P:
        cx, cy, z, rx, ry = p[:5]; e = p[5] if len(p) > 5 else 1.; q = []
        for i in range(n): a = 2 * math.pi * i / n; c, s = math.cos(a), math.sin(a); v = Vector((cx + rx * math.copysign(abs(c) ** e, c), cy + ry * math.copysign(abs(s) ** e, s), z)); q.append(B.verts.new(T @ v if T else v))
        L.append(q)
    for A, C in zip(L, L[1:]):
        for i in range(n): B.faces.new((A[i], A[(i + 1) % n], C[(i + 1) % n], C[i]))
    if kin: B.faces.new(L[0][::-1]); B.faces.new(L[-1])
def tien(m, x, y, P, n=12, kin=True, T=None): vanh(m, [(x, y, z, r, r) for z, r in P], n, kin, T)
def ong(m, P, r, n=8):
    B = b(m); L = []; P = [Vector(p) for p in P]
    for i, p in enumerate(P):
        a = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); s = a.cross(Vector((0, 0, 1))); s = s.normalized() if s.length > .01 else Vector((1, 0, 0)); t = s.cross(a); L.append([B.verts.new(p + s * r * math.cos(2 * math.pi * k / n) + t * r * math.sin(2 * math.pi * k / n)) for k in range(n)])
    for A, C in zip(L, L[1:]):
        for i in range(n): B.faces.new((A[i], A[(i + 1) % n], C[(i + 1) % n], C[i]))
    B.faces.new(L[0][::-1]); B.faces.new(L[-1])
def xuyen(m, c, R_, r, T=None, n=12, k=6):
    B = b(m); L = []
    for i in range(n):
        a = 2 * math.pi * i / n; q = []
        for j in range(k): t = 2 * math.pi * j / k; v = Vector(((R_ + r * math.cos(t)) * math.cos(a), (R_ + r * math.cos(t)) * math.sin(a), r * math.sin(t))); v = (T @ v if T else v) + Vector(c); q.append(B.verts.new(v))
        L.append(q)
    for i in range(n):
        for j in range(k): B.faces.new((L[i][j], L[(i + 1) % n][j], L[(i + 1) % n][(j + 1) % k], L[i][(j + 1) % k]))
def xuat(ten):
    bpy.ops.wm.read_factory_settings(use_empty=True); obs = []; t = 0
    for m, B in BM.items():
        bmesh.ops.recalc_face_normals(B, faces=B.faces); uv = B.loops.layers.uv.new("UVMap")
        for f in B.faces:
            f.smooth = True; n = f.normal; a = max(range(3), key=lambda i: abs(n[i]))
            for l in f.loops: c = l.vert.co; l[uv].uv = (c.x, c.y) if a == 2 else (c.y, c.z) if a == 0 else (c.x, c.z)
        me = bpy.data.meshes.new(m); B.to_mesh(me); B.free(); me.materials.append(bpy.data.materials.new(m)); me.set_sharp_from_angle(angle=math.radians(38)); o = bpy.data.objects.new(m, me); bpy.context.scene.collection.objects.link(o); o.select_set(True); obs.append(o); t += len(me.polygons)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = o.data.name = ten; bpy.ops.export_scene.gltf(filepath=O + ten + ".glb", export_format="GLB", export_animations=False); print("DO", ten, t)

# bồn cầu hai khối: lưng (két) ở +Y
moi(); vanh("su", [(0, .02, 0, .12, .24, .8), (0, .02, .05, .115, .235, .8), (0, .02, .16, .10, .20, .85), (0, -.02, .27, .15, .25, .9), (0, -.05, .36, .185, .30), (0, -.05, .395, .19, .305)], 28)
vanh("nhua", [(0, -.055, .397, .185, .30), (0, -.055, .418, .188, .303), (0, -.055, .425, .182, .297)], 28); vanh("nhua", [(0, -.05, .428, .182, .295), (0, -.05, .445, .180, .292), (0, -.05, .452, .16, .27)], 28)
hop("su", -.19, .19, .16, .34, .385, .74, .025, 3); hop("su", -.2, .2, .15, .35, .742, .775, .014, 3); tien("inox", 0, .25, [(.775, .028), (.782, .028), (.785, .022)], 16); hop("su", -.11, .11, .1, .3, .2, .4, .03, 3); ong("inox", [(.13, .34, .12), (.15, .33, .16), (.15, .33, .38)], .008); hop("nhua", -.06, -.03, .13, .17, .425, .455, .006); hop("nhua", .03, .06, .13, .17, .425, .455, .006); xuat("bon_cau")
# chậu rửa chân đứng: lưng ở +Y
moi(); vanh("su", [(0, .05, 0, .11, .10, .8), (0, .05, .05, .095, .09, .8), (0, .05, .4, .08, .08, .85), (0, .05, .64, .10, .10, .85)], 24); vanh("su", [(0, .02, .62, .12, .11, .8), (0, 0, .70, .20, .17, .75), (0, 0, .78, .245, .205, .7), (0, 0, .815, .25, .21, .7), (0, 0, .82, .24, .20, .7), (0, -.025, .815, .195, .135, .8), (0, -.025, .76, .17, .115, .85), (0, -.025, .715, .09, .07, 1), (0, -.025, .71, .02, .02, 1)], 28)
hop("su", -.24, .24, .12, .21, .80, .85, .02, 3); ong("inox", [(0, .14, .84), (0, .14, .93), (0, .11, .965), (0, .05, .965), (0, .01, .935)], .013, 10); tien("inox", 0, .14, [(.845, .028), (.86, .026), (.87, .018)], 14); ong("inox", [(0, .14, .95), (.05, .15, .975)], .007); tien("inox", 0, -.025, [(.711, .022), (.715, .02)], 12); xuat("lavabo")
# ghế gỗ lưng nan: lưng ở +Y
moi()
for x in (-.19, .19): hop("go_do", x - .02, x + .02, -.2, -.16, 0, .44, .005); ong("go_do", [(x, .175, 0), (x, .18, .45), (x, .205, .7), (x, .245, .94)], .022, 6); hop("go_do", x - .011, x + .011, -.17, .17, .19, .225, .004); hop("go_do", x - .013, x + .013, -.17, .17, .385, .435, .004)
hop("go_do", -.215, .215, -.225, .2, .435, .462, .01, 3); hop("go_do", -.17, .17, -.19, -.168, .385, .435, .004); hop("go_do", -.17, .17, .165, .187, .385, .435, .004); hop("go_do", -.17, .17, -.188, -.17, .12, .15, .004)
B = [(.55, .185), (.93, .24)]
hop("go_do", -.185, .185, .228, .25, .87, .95, .009, 3); hop("go_do", -.18, .18, .183, .2, .55, .59, .006)
for i in range(5): x = -.13 + i * .065; ong("go_do", [(x, .19, .57), (x, .208, .72), (x, .237, .9)], .011, 6)
xuat("ghe_go_nan")
# tủ nhựa 5 ngăn
moi(); hop("nhua", -.275, .275, -.2, .21, .03, .06, .008); hop("nhua", -.275, .275, -.21, .21, 1.02, 1.05, .012, 3)
for x in (-.275, .26): hop("nhua", x, x + .015, -.2, .21, .04, 1.03, .004)
hop("nhua", -.27, .27, .195, .21, .04, 1.03)
for x in (-.25, .21):
    for y in (-.18, .15): hop("nhua", x, x + .04, y, y + .04, 0, .04, .006)
for i in range(5):
    z = .07 + i * .19; m = "nhua_xanhnhat"; hop(m, -.255, .255, -.212, -.19, z, z + .175, .012, 3); hop(m, -.23, .23, -.216, -.21, z + .02, z + .115, .003); hop("nhua", -.09, .09, -.232, -.21, z + .125, z + .155, .009, 3); hop(m, -.25, .25, -.19, .18, z + .01, z + .15)
    for k in range(4): xuyen("nhua", (-.165 + k * .11, -.217, z + .068), .026, .0025, Matrix.Rotation(math.pi / 2, 4, "X"), 14, 4)
xuat("tu_nhua")
# khay nữ trang 36 x 42 cm + cổ trưng dây chuyền
moi(); hop("vai_do", -.18, .18, -.2, .2, 0, .022, .008); hop("go_do", -.185, .185, -.205, -.2, 0, .03); hop("go_do", -.185, .185, .2, .205, 0, .03)
for i in range(6):
    for j in range(4): x, y = -.14 + i * .056, -.155 + j * .06; hop("vai_do", x - .022, x + .022, y - .006, y + .006, .02, .03, .004); xuyen("vang", (x, y, .034), .0095, .0022, Matrix.Rotation(math.pi / 2, 4, "X") @ Matrix.Rotation(rg.uniform(-.2, .2), 4, "Y"), 14, 5)
for k in range(3): xuyen("vang", (-.11 + k * .11, .13, .027), .034, .0035, None, 22, 6)
xuat("khay_vang")
moi(); vanh("vai_do", [(0, .03, 0, .09, .06), (0, .03, .02, .085, .055), (0, .02, .10, .10, .05), (0, .015, .17, .085, .045), (0, .02, .21, .04, .035), (0, .025, .26, .032, .03), (0, .025, .265, .028, .026)], 20); P = []
for i in range(25): a = math.pi * (i / 24) ; x = .062 * math.cos(a); P.append((x, -.03 - .012 * math.sin(a), .205 - .085 * math.sin(a)))
ong("vang", P, .0028, 5); xuyen("vang", (0, -.045, .108), .012, .004, Matrix.Rotation(math.pi / 2, 4, "X")); xuat("co_vang")
# tủ mát siêu thị 2,1 m
moi(); W, D, H = 1.05, .35, 2.1; hop("nhua", -W, W, -D, D, 0, .28, .01); hop("nhua", -W, W, -D, D, 1.92, H, .012); hop("nhua", -W, W, D - .05, D, .28, 1.92)
for x in (-W, W - .05): hop("nhua", x, x + .05, -D, D, .28, 1.92, .006)
hop("den", -W + .06, W - .06, -D + .06, -D + .09, 1.885, 1.915); hop("nhua_xanh", -W + .04, W - .04, -D - .004, -D, 1.95, 2.07)
for i in range(14): hop("nhua_den", -W + .1, W - .1, -D - .003, -D, .05 + i * .013, .056 + i * .013)
for k in range(2): x0, x1 = (-W + .05, .02) if k == 0 else (-.02, W - .05); y = -D + (.012 if k else .03); hop("kinh", x0 + .03, x1 - .03, y, y + .004, .31, 1.89); [hop("cua_nhom", a, a + .03, y - .006, y + .01, .28, 1.92, .003) for a in (x0, x1 - .03)]; hop("cua_nhom", x0, x1, y - .006, y + .01, .28, .31); hop("cua_nhom", x0, x1, y - .006, y + .01, 1.89, 1.92)
MAUC = ["nhua_do", "nhua_xanh", "nhua_xanhla", "nhua_cam", "nhua", "vang"]
for t in range(5):
    z = .30 + t * .32; hop("nhua", -W + .05, W - .05, -D + .06, D - .05, z - .012, z)
    x = -W + .09
    while x < W - .1:
        m = rg.choice(MAUC); h = rg.choice([.22, .24, .2]) if t < 4 else .125; loai = rg.randint(3, 5)
        for _ in range(loai):
            if x > W - .1: break
            for y in (-D + .11, -D + .19):
                if h < .15 or t == 2: tien(m, x, y, [(z, .029), (z + .005, .032), (z + .11, .032), (z + .12, .027)], 9)
                else: tien(m, x, y, [(z, .03), (z + .13, .032), (z + .17, .026), (z + h - .02, .011), (z + h - .018, .014), (z + h, .014)], 9)
            x += .068
xuat("tu_mat")
# máy biến áp treo cột: gốc ở đáy
moi(); hop("sat", -.36, .36, -.22, .22, .06, .82, .03, 3); hop("sat", -.4, .4, -.26, .26, .82, .86, .008)
for i in range(11): x = -.33 + i * .066; hop("sat", x - .006, x + .006, -.36, -.22, .14, .74, .003); hop("sat", x - .006, x + .006, .22, .36, .14, .74, .003)
for y in (-.18, .13): hop("sat", -.42, .42, y, y + .05, 0, .06, .004)
for i in range(3):
    x = -.24 + i * .24; P = [(.86, .05)]
    for k in range(5): P += [(.88 + k * .05, .05), (.895 + k * .05, .075), (.91 + k * .05, .05)]
    tien("su", x, .06, P + [(1.13, .03)], 14); tien("vang", x, .06, [(1.13, .012), (1.19, .012)], 8); tien("su", x, -.14, [(.86, .03), (.9, .045), (.92, .03), (.95, .03), (.96, .015)], 12)
T = Matrix.Translation((0, 0, 0)); vanh("sat", [(0, 0, z, .09, .09) for z in (-.3, .3)], 18, True, Matrix.Translation((0, .17, 1.02)) @ Matrix.Rotation(math.pi / 2, 4, "Y")); ong("sat", [(.2, .17, .95), (.2, .17, .85)], .02); hop("sat_gi", -.30, .30, -.225, -.221, .08, .14); hop("nhua", -.09, .09, -.368, -.36, .4, .52); xuat("bien_ap")
# kệ chén bát inox 80 cm: lưng ở +Y
moi()
for x in (-.39, .39):
    for y in (-.17, .17): ong("inox", [(x, y, 0), (x, y, 1.75)], .011)
for z in (.12, .55, .98, 1.42, 1.72):
    for y in (-.17, .17): ong("inox", [(-.39, y, z), (.39, y, z)], .008, 6)
    for x in (-.39, .39): ong("inox", [(x, -.17, z), (x, .17, z)], .008, 6)
    if z < 1.7:
        for i in range(19): x = -.37 + i * .041; ong("inox", [(x, -.17, z), (x, .17, z)], .003, 4)
def bat(m, x, y, z, r=.062, h=.055): tien(m, x, y, [(z, r * .45), (z + .008, r * .45), (z + h * .5, r * .8), (z + h, r), (z + h, r * .95), (z + h * .5, r * .74), (z + .014, r * .3)], 14)
for i in range(4):
    for k in range(rg.randint(3, 7)): bat("su", -.3 + i * .15, -.05 + rg.uniform(-.004, .004), .985 + k * .017)
for k in range(9): vanh("su", [(-.3 + k * .03, 0, 0, .1, .1), (-.3 + k * .03, 0, .008, .115, .115)], 20, True, Matrix.Translation((-.3 + k * .03, 0, .668)) @ Matrix.Rotation(1.35, 4, "Y") @ Matrix.Translation((.3 - k * .03, 0, 0)))
tien("inox", .2, 0, [(.555, .12), (.56, .125), (.70, .125), (.705, .13), (.715, .10), (.73, .02), (.755, .02)], 22); tien("nhua_do", -.2, 0, [(.125, .12), (.13, .13), (.3, .15), (.3, .143), (.14, .12)], 20); tien("inox", .17, 0, [(.125, .15), (.25, .155), (.25, .148), (.135, .14)], 24)
for i, m in enumerate(["nhua_den", "nhua_cam", "vang", "nhua_xanhla", "nhua_do"]): tien(m, -.31 + i * .085, -.02, [(1.425, .03), (1.56, .031), (1.60, .024), (1.64, .012), (1.67, .012)], 12)
tien("inox", .24, 0, [(1.425, .045), (1.56, .05), (1.56, .046), (1.435, .04)], 14)
for i in range(14): a = rg.uniform(0, 6.28); ong("go", [(.24 + .02 * math.cos(a), .02 * math.sin(a), 1.44), (.24 + .045 * math.cos(a), .045 * math.sin(a), 1.655)], .003, 4)
xuat("ke_chen")
# quạt trần 3 cánh kiểu cũ: gốc ở điểm treo trần (thấp hơn là z âm)
moi(); tien("nhua", 0, 0, [(-.06, .055), (-.02, .06), (0, .03)], 18); tien("nhua", 0, 0, [(-.33, .011), (-.05, .011)], 10); tien("nhua", 0, 0, [(-.36, .05), (-.33, .03)], 18); tien("nhua", 0, 0, [(-.50, .03), (-.49, .10), (-.46, .135), (-.41, .135), (-.375, .10), (-.36, .05)], 26); tien("inox", 0, 0, [(-.44, .1365), (-.43, .1365)], 26)
for k in range(3):
    M = Matrix.Rotation(k * 2 * math.pi / 3 + .3, 4, "Z"); B = b("nhua"); V = []
    for i, (x, w) in enumerate(((.2, .05), (.28, .065), (.45, .075), (.62, .072), (.68, .055), (.70, .03))):
        for s in (-1, 1):
            for t in (0, .004): V.append(B.verts.new(M @ Vector((x, s * w, -.45 + s * w * .22 + t))))
    for i in range(5): a = i * 4; [B.faces.new([V[a + q] for q in f]) for f in ((0, 4, 6, 2), (1, 3, 7, 5), (0, 1, 5, 4), (2, 6, 7, 3))]
    B.faces.new([V[q] for q in (0, 2, 3, 1)]); B.faces.new([V[20 + q] for q in (0, 1, 3, 2)]); P = [M @ Vector(q) for q in ((.1, 0, -.445), (.18, 0, -.452), (.27, 0, -.445))]; ong("inox", P, .012, 6)
xuat("quat_tran")
# sofa 2 m bọc vải: lưng ở +Y
moi(); m = "vai_dam"; hop(m, -1.0, 1.0, -.4, .4, .10, .30, .04, 3)
for s in (-1, 1): hop(m, min(s * .82, s * 1.0), max(s * .82, s * 1.0), -.41, .41, .10, .62, .06, 4)
hop(m, -.84, .84, .2, .41, .25, .80, .08, 4)
for i in range(2): x = -.82 + i * .82; hop(m, x + .005, x + .815, -.41, .24, .30, .455, .055, 4); hop(m, x + .02, x + .80, .10, .27, .44, .80, .07, 4)
for x in (-.92, .88):
    for y in (-.36, .32): hop("go_do", x, x + .05, y, y + .05, 0, .1, .006)
xuat("sofa"); print("XONG_DUNG")
