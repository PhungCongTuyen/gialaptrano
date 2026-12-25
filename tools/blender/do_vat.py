# rút gọn model Poly Haven thành bản nhẹ cho game -> models/do/*.glb (gốc ở chân, mặt trước quay về -Y Blender = +Z Godot)
import bpy, bmesh, os, sys, math, random
import numpy as np
from mathutils import Matrix, Vector
R = sys.argv[sys.argv.index("--") + 1]; O = R + "models/do/"; os.makedirs(O, exist_ok=True); rg = random.Random(3)
def nap(a):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=R + "models/ph/%s/%s.gltf" % (a, a)); bpy.context.view_layer.update(); return {o.name: o for o in bpy.data.objects if o.type == "MESH"}
def giam(o, n):
    t = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if t > n: m = o.modifiers.new("d", "DECIMATE"); m.ratio = n / t; bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.modifier_apply(modifier="d")
def xuat(ten, L, T=Matrix()):
    for o in list(bpy.data.objects):
        if o not in L: bpy.data.objects.remove(o)
    for o in L: o.parent = None if o.parent is None else o.parent; o.data.transform(T @ o.matrix_world); o.matrix_world = Matrix()
    bpy.ops.object.select_all(action="DESELECT"); [o.select_set(True) for o in L]; bpy.context.view_layer.objects.active = L[0]
    if len(L) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = ten; o.data.name = ten; bpy.ops.export_scene.gltf(filepath=O + ten + ".glb", export_format="GLB", export_animations=False, export_image_format="AUTO"); print("DO", ten, len(o.data.polygons))
def don(a, ten=None, n=6000, chon=None, T=Matrix()):
    D = nap(a); L = [o for k, o in D.items() if chon is None or k in chon]; [giam(o, max(60, int(n / len(L)))) for o in L]; xuat(ten or a, L, T)
TL = Matrix.Translation
don("exterior_aircon_unit", "cuc_nong_1", 1600, ["exterior_aircon_unit"], TL((.49, -.22, .32))); don("exterior_aircon_unit", "cuc_nong_2", 1600, ["exterior_aircon_unit_rusted"], TL((-.51, -.22, .32)))
D = nap("potted_plant_02"); giam(D["potted_plant_02_dirt"], 120); giam(D["potted_plant_02_leaves"], 2200); giam(D["potted_plant_02_pot"], 500); xuat("chau_1", list(D.values()))
D = nap("potted_plant_01"); giam(D["potted_plant_01_leaves"], 5000); giam(D["potted_plant_01_pot"], 500); giam(D["potted_plant_01_stem"], 700); giam(D["potted_plant_01_pebbles"], 300); xuat("chau_2", list(D.values()))
don("potted_plant_04", "chau_3", 1600, None, Matrix.Scale(1.7, 4)); don("pachira_aquatica_01", "cay_nho", 9000, ["pachira_aquatica_01_bark_c", "pachira_aquatica_01_leaves_c"], TL((-1.95, 0, 0)))
for a, n in (("cardboard_box_01", 1400), ("cement_bag", 800), ("plastic_crate_01", 3500), ("plastic_crate_02", 3000), ("small_lpg_tank", 4000), ("old_tyre", 1600), ("trashbag", 1800), ("plastic_monobloc_chair_01", 3000), ("hand_truck", 5000), ("plastic_broom", 3000), ("plastic_container", 2500), ("plastic_bottle_gallon", 2000), ("television_02", 2000), ("wall_clock", 2500), ("worn_metal_rack", 4000), ("utility_box_01", 3000), ("metal_office_desk", 5000), ("wooden_table_02", 400)): don(a, None, n)
don("power_box_01", None, 6000, ["power_box_01_box"]); don("ladder_sectioned_01", None, 5000, ["ladder_section_01"]); don("fern_02", None, 2400, ["fern_02_b"])
for i, (k, x) in enumerate((("a", 0), ("b", .51), ("c", 1.01), ("d", 1.5))): don("weed_plant_02", "co_%d" % (i + 1), 1200, ["weed_plant_02_%s_LOD0" % k], TL((-x, 0, 0)))
# ---- cây phố: khung thân tree_small_02 + chùm lá là tấm cong 4 tam giác
def cay(ten, seed, mat_do, co):
    D = nap("tree_small_02"); o = list(D.values())[0]; me = o.data; o.data.transform(o.matrix_world); o.matrix_world = Matrix(); o.parent = None; n = len(me.polygons); mi = np.empty(n, np.int32); me.polygons.foreach_get("material_index", mi); tri = np.empty(n * 3, np.int32); me.loops.foreach_get("vertex_index", tri); tri = tri.reshape(-1, 3); v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
    r = np.random.default_rng(seed); la = v[tri[mi == 1][:, 0]]; la = la[r.permutation(len(la))[:mat_do * 6]]; o_ = np.floor(la / .11).astype(int); _, i = np.unique(o_, axis=0, return_index=True); la = la[i]; la = la[r.permutation(len(la))[:mat_do]]; tam = la.mean(0); tam[2] -= .55
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index == 1], context="FACES"); bmesh.ops.delete(bm, geom=[q for q in bm.verts if not q.link_faces], context="VERTS"); bm.to_mesh(me); bm.free(); giam(o, 6500)
    V, F, U, N = [], [], [], []; S = [(.26, .02, 1, .47, 0), (0, .34, .42, .69, 0), (.25, .58, 1, 1, 1)]
    for p in la:
        s = S[r.choice(3, p=(.4, .2, .4))]; k = co * r.uniform(.75, 1.3) * (.6 if s[2] < .5 else 1); ra = p - tam; ra = ra / max(np.linalg.norm(ra), .01); a = ra * .8 + r.normal(0, .55, 3); a[2] -= .1; a /= np.linalg.norm(a); up = np.array([0, 0, 1.]) + r.normal(0, .35, 3) + ra * .3; b = np.cross(up, a); b /= max(np.linalg.norm(b), .01); c = np.cross(a, b); w = k * (s[3] - s[1]) / (s[2] - s[0]) / 2; j = len(V)
        for t in (0, .5, 1):
            for e in (-1, 1): q = p + a * k * (t - .25) + b * w * e - c * (k * .22 * t * t + w * .18); V.append(q); x = s[0] + (s[2] - s[0]) * (1 - t if s[4] else t); y = (s[1] + s[3]) / 2 + (s[3] - s[1]) / 2 * e; U.append((x, 1 - y)); m = ra * .75 + c * .5; N.append(m / np.linalg.norm(m))
        F += [(j, j + 2, j + 3, j + 1), (j + 2, j + 4, j + 5, j + 3)]
    ml = bpy.data.meshes.new("la"); ml.from_pydata([tuple(map(float, q)) for q in V], [], F); uv = ml.uv_layers.new(name="UVMap"); [setattr(uv.data[l.index], "uv", U[l.vertex_index]) for l in ml.loops]; ml.materials.append(bpy.data.materials.new("LaCay")); ml.normals_split_custom_set_from_vertices([tuple(map(float, q)) for q in N]); ol = bpy.data.objects.new("la", ml); bpy.context.scene.collection.objects.link(ol)
    for m in list(me.materials): pass
    xuat(ten, [o, ol], Matrix.Scale(1.72, 4))
cay("cay_1", 1, 6500, .36); cay("cay_2", 2, 8500, .31)
print("XONG_DO")
