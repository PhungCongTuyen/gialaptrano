# -*- coding: utf-8 -*-
# NPC chân thực từ MetaHuman (UE 5.9) -> models/nguoi/<ten_file>_mh.glb
# glb gồm 3 mức chi tiết (gần / giữa / xa) của thân, đầu, tóc; mesh tên <Ten>_<Than|Dau|Toc>_L0/L1/L2.
# Godot đổi mức theo khoảng cách bằng visibility_range (xem scripts/npc_mh.gd).
# Đầu vào: _tam/ue/fbx/MH_<Ten>_Body.fbx, MH_<Ten>_Head.fbx; _tam/ue/export/MH_<Ten>/Maps/*.png; _tam/ue/toc/*.fbx|png
# Chạy:  R = "E:/gialaptrano/"; TEN = "BaNam"; ten_file = "ba_nam"
#        exec(open(R + "tools/blender/metahuman_nhan_vat.py", encoding="utf-8").read())
import bpy, os, math, re, bmesh
import numpy as np
from mathutils import Matrix

def _g(ten, mac_dinh):
    return globals().get(ten, mac_dinh)
R = _g("R", "E:/gialaptrano/"); TEN = _g("TEN", "BaNam"); ten_file = _g("ten_file", "ba_nam")
TEX = _g("TEX", 2048)            # độ phân giải texture da (gần)
TEX_TOC = _g("TEX_TOC", 2048)
# (LOD thân, LOD đầu, LOD tóc) cho từng mức
MUC = _g("MUC", [(0, 0, 0), (1, 2, 2), (3, 4, 4)])
TOC_FBX = _g("TOC_FBX", "Hair_M_BobCurly_CardsMesh_Group0_LOD%d")   # None = không tóc
TOC_BAC = _g("TOC_BAC", 0.38); TOC_NEN = _g("TOC_NEN", (0.20, 0.11, 0.055)); TOC_MAU = _g("TOC_MAU", (0.8, 0.8, 0.79))
FB = R + "_tam/ue/fbx/MH_%s_" % TEN
MP = R + "_tam/ue/export/MH_%s/Maps/" % TEN
TOC_DIR = R + "_tam/ue/toc/"
OUT = R + "models/nguoi/%s_mh.glb" % ten_file
GIU = {"head_shader": ("MH_Da_Dau", "Head_Basecolor.png", "Head_Normal.png", 0.55, False),
       "body_shader": ("MH_Da_Than", "Body_Basecolor.png", "Body_Normal.png", 0.6, False),
       "teeth_shader": ("MH_Rang", "Teeth_Color.png", "Teeth_Normal.png", 0.35, False),
       "eyeLeft_shader": ("MH_Mat", "Eyes_Color.png", "Eyes_Normal.png", 0.15, False),
       "eyeRight_shader": ("MH_Mat", "Eyes_Color.png", "Eyes_Normal.png", 0.15, False),
       "eyelashes_shader": ("MH_Mi", "Eyelashes_Color.png", None, 0.7, True)}
LOG = []
old = bpy.context.window.scene
SC = bpy.data.scenes.get("MH") or bpy.data.scenes.new("MH")
bpy.context.window.scene = SC
for o in list(bpy.data.objects):
    if o.name.startswith(("MH_", "root", "BaNam", "Armature", "Hair")) or o.name.startswith(TEN):
        bpy.data.objects.remove(o)
for m in list(bpy.data.materials):
    if m.name.startswith("MH_"): bpy.data.materials.remove(m)
for i in list(bpy.data.images):
    if i.name.startswith(("Head_", "Body_", "Eyes_", "Eyelashes_", "Teeth_", "BaNam_", "MH_", "CardsAtlas", "RooUV")): bpy.data.images.remove(i)


def nhap(path):
    truoc = set(SC.objects.keys())
    bpy.ops.import_scene.fbx(filepath=path, use_anim=False)
    moi = [o for o in SC.objects if o.name not in truoc]
    arm = next((o for o in moi if o.type == 'ARMATURE'), None)
    ms = {}
    for o in moi:
        if o.type == 'MESH':
            k = re.search(r"_LOD(\d+)", o.name)
            ms[int(k.group(1))] = o
    for o in moi:
        if o.type == 'MESH':
            mw = o.matrix_world.copy(); o.parent = None
            o.data.transform(mw); o.matrix_world = Matrix.Identity(4)
    return arm, ms, [o for o in moi if o.type == 'EMPTY']


arm_t, ms_than, em1 = nhap(FB + "Body.fbx")
arm_d, ms_dau, em2 = nhap(FB + "Head.fbx")
# armature thân: chuyển về tỉ lệ 1
for o in em1 + em2:
    if o.name in bpy.data.objects: bpy.data.objects.remove(o)
arm_t.parent = None
bpy.ops.object.select_all(action='DESELECT'); arm_t.select_set(True); bpy.context.view_layer.objects.active = arm_t
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
arm_t.name = "Armature"
# xương FBX của UE tính bằng cm trong khi lưới đã đổi sang mét: đưa xương về mét (để động tác dùng chung đúng đơn vị)
if arm_t.data.bones["pelvis"].head_local.z > 10:
    arm_t.data.transform(Matrix.Scale(0.01, 4))
    for b in arm_t.data.bones: pass
bpy.data.objects.remove(arm_d)
ten_xuong = {b.name for b in arm_t.data.bones}

# ---- vật liệu
_anh = {}
def anh(ten, cs, kt):
    k = (ten, cs, kt)
    if k not in _anh:
        im = bpy.data.images.load(MP + ten, check_existing=True)
        if max(im.size) > kt: im.scale(kt, kt)
        if ten == "Body_Basecolor.png" and _g("XOA_DO_LOT", True):
            # đồ lót xám in sẵn trong texture thân -> tô màu da (quần áo may riêng sẽ che), chỗ hở cổ áo không lộ dây áo
            w, h = im.size
            px = np.empty(w * h * 4, dtype=np.float32); im.pixels.foreach_get(px); px = px.reshape(-1, 4)
            c = px[:, :3]; mx = c.max(1); mn = c.min(1)
            sat = (mx - mn) / np.maximum(mx, 1e-4)
            da = (sat > 0.28) & (mx > 0.15)
            xam = (sat < 0.16) & (mx > 0.08)
            if da.any() and xam.any():
                tb = c[da].mean(0); sang = mx[xam] / max(1e-4, float(np.median(mx[xam])))
                c[xam] = tb[None, :] * np.clip(0.92 + 0.08 * sang, 0.85, 1.08)[:, None]
                px[:, :3] = c; im.pixels.foreach_set(px.ravel()); im.update()
        tmp = os.path.join(R, "_tam", "mh_tex"); os.makedirs(tmp, exist_ok=True)
        dich = os.path.join(tmp, "%s_%s.png" % (TEN, os.path.splitext(ten)[0]))
        sc = bpy.context.scene
        sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
        sc.render.image_settings.compression = 70
        im.save_render(dich, scene=sc)
        im = bpy.data.images.load(dich, check_existing=False)
        im.colorspace_settings.name = 'sRGB' if cs else 'Non-Color'
        _anh[k] = im
    return _anh[k]

def vat_lieu(ten, mau, pt, rough, alpha):
    m = bpy.data.materials.get(ten)
    if m: return m
    m = bpy.data.materials.new(ten); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    kt = TEX
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = anh(mau, True, kt)
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    if alpha:
        nt.links.new(t.outputs["Alpha"], b.inputs["Alpha"])
    if pt:
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = anh(pt, False, kt)
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    b.inputs["Roughness"].default_value = rough
    return m

def loc_va_gan(o):
    """bỏ phần không dùng, gắn vật liệu game"""
    me = o.data
    bm = bmesh.new(); bm.from_mesh(me)
    ten = [m.name if m else "" for m in me.materials]
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not any(k in ten[f.material_index] for k in GIU)], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(me); bm.free()
    for i, s in enumerate(list(me.materials)):
        n = s.name if s else ""
        k = next((k for k in GIU if k in n), None)
        if k:
            g = GIU[k]; me.materials[i] = vat_lieu(g[0], g[1], g[2], g[3], g[4])

def dau_xuong_mat(o):
    vg = o.vertex_groups
    hd = vg.get("head") or vg.new(name="head")
    ten_nhom = {g.index: g.name for g in vg}
    for v in o.data.vertices:
        them = sum(g.weight for g in v.groups if ten_nhom[g.group] not in ten_xuong)
        if them > 0: hd.add([v.index], them, 'ADD')
    for g in list(vg):
        if g.name not in ten_xuong: vg.remove(g)

# ---- tóc
def doc(f, kt):
    im = bpy.data.images.load(TOC_DIR + f, check_existing=False)
    im.scale(kt, kt)
    a = np.empty(kt * kt * 4, dtype=np.float32); im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(-1, 4)

mat_toc = None
def vat_lieu_toc():
    global mat_toc
    if mat_toc: return mat_toc
    kt = TEX_TOC
    att = doc("CardsAtlas_Attribute.png", kt); cov = doc("RooUVSeedCoverage.png", kt)
    sang = 0.6 + 0.4 * att[:, 1]
    ngau = np.mod(att[:, 2] * 7.13 + att[:, 0] * 3.77, 1.0)
    la_bac = (ngau < TOC_BAC)[:, None]
    bac = np.array(TOC_MAU, dtype=np.float32)[None, :]
    nen = np.array(TOC_NEN, dtype=np.float32)[None, :]
    out = np.empty((kt * kt, 4), dtype=np.float32)
    out[:, :3] = np.where(la_bac, bac, nen) * sang[:, None]
    out[:, 3] = cov[:, 3]
    im = bpy.data.images.new("MH_Toc_Mau", kt, kt, alpha=True)
    im.pixels.foreach_set(out.ravel()); im.update()
    dich = os.path.join(R, "_tam", "mh_tex", TEN + "_Toc.png")
    im.filepath_raw = dich; im.file_format = 'PNG'; im.save()
    im2 = bpy.data.images.load(dich, check_existing=False); im2.alpha_mode = 'STRAIGHT'
    mt = bpy.data.materials.new("MH_Toc"); mt.use_nodes = True
    nt = mt.node_tree; b = nt.nodes["Principled BSDF"]
    tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = im2
    nt.links.new(tx.outputs["Color"], b.inputs["Base Color"]); nt.links.new(tx.outputs["Alpha"], b.inputs["Alpha"])
    b.inputs["Roughness"].default_value = 0.6
    mt.blend_method = 'CLIP'
    try: mt.alpha_threshold = 0.4
    except Exception: pass
    mat_toc = mt
    return mt

def nhap_toc(lod):
    truoc = set(SC.objects.keys())
    bpy.ops.import_scene.fbx(filepath=TOC_DIR + (TOC_FBX % lod) + ".fbx")
    moi = [o for o in SC.objects if o.name not in truoc]
    m = next(o for o in moi if o.type == 'MESH')
    mw = m.matrix_world.copy(); m.parent = None
    m.data.transform(mw); m.matrix_world = Matrix.Identity(4)
    for o in moi:
        if o != m: bpy.data.objects.remove(o)
    while len(m.data.uv_layers) > 1: m.data.uv_layers.remove(m.data.uv_layers[1])
    m.data.materials.clear(); m.data.materials.append(vat_lieu_toc())
    vg = m.vertex_groups.new(name="head"); vg.add(list(range(len(m.data.vertices))), 1.0, 'REPLACE')
    return m

# ---- quần áo (tools/blender/metahuman_quan_ao.py)
QUAN_AO = globals().get("QUAN_AO", "ue")
if QUAN_AO == "ue":      # quần áo mặc trong MetaHuman Creator (UE), xuất bằng _tam/ue/lap_rap_ao*.py
    exec(open(os.path.join(R, "tools", "blender", "metahuman_quan_ao_ue.py"), encoding="utf-8").read())
elif QUAN_AO:           # quần áo tự dựng từ lưới thân (áo bà ba đơn giản)
    exec(open(os.path.join(R, "tools", "blender", "metahuman_quan_ao.py"), encoding="utf-8").read())

# ---- dựng từng mức
giu = []
for idx, (lt, ld, lc) in enumerate(MUC):
    ds = [("Than", ms_than[lt]), ("Dau", ms_dau[ld])]
    for ten, o in ds:
        loc_va_gan(o)
        if ten == "Dau": dau_xuong_mat(o)
        o.name = "%s_%s_L%d" % (TEN, ten, idx)
        giu.append(o)
    if QUAN_AO:
        giu.extend(quan_ao(ds[0][1], ds[1][1], arm_t, idx))
    if TOC_FBX:
        m = nhap_toc(lc); m.name = "%s_Toc_L%d" % (TEN, idx); giu.append(m)
if QUAN_AO == "ue": don_ue()
for k, o in list(ms_than.items()) + list(ms_dau.items()):
    if o not in giu and o.name in bpy.data.objects: bpy.data.objects.remove(o)

for o in giu:
    for md in list(o.modifiers): o.modifiers.remove(md)
    md = o.modifiers.new("Armature", 'ARMATURE'); md.object = arm_t
    o.parent = arm_t
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)

for o in SC.objects: o.select_set(o in giu or o == arm_t)
bpy.context.view_layer.objects.active = arm_t
os.makedirs(os.path.dirname(OUT), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_apply=False, export_skins=True, export_morph=False,
                          export_animations=False, export_yup=True, export_image_format='AUTO')
tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in giu}
LOG.append("%s: %.1f MB, %s" % (OUT, os.path.getsize(OUT) / 1e6, tris))
bpy.context.window.scene = old
result = {"log": LOG}
