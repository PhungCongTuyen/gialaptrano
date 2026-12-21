# -*- coding: utf-8 -*-
# Quần áo MetaHuman lấy từ UE (tủ đồ MetaHuman Creator, đã lắp ráp cho đúng dáng nhân vật) -> ghép vào glb.
# Đầu vào (xuất bằng _tam/ue/lap_rap_ao*.py): _tam/ue/ao2/MH_<Ten>_Ao.fbx (áo), _tam/ue/ao/MH_<Ten>_Outfits.fbx (quần + dép,
# bỏ áo phông ở khe vật liệu 0); texture ở .../tex/. Mỗi mức chi tiết lấy LOD tương ứng (UE_LOD).
# Da bị vải che kín (tia theo pháp tuyến chạm vải trong 6 cm) bị xoá để không xuyên vải khi cử động.
import bpy, bmesh, os, numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

UE_AO = globals().get("UE_AO", R + "_tam/ue/ao2/MH_%s_Ao.fbx" % TEN)
UE_QUAN = globals().get("UE_QUAN", R + "_tam/ue/ao/MH_%s_Outfits.fbx" % TEN)
UE_LOD = globals().get("UE_LOD", [0, 1, 3])
AO_MAU = globals().get("AO_MAU", (0.93, 0.84, 0.70))        # nhân với texture áo (nền xám nhạt hoa xám) -> be hoa nâu nhạt
QUAN_SANG = globals().get("QUAN_SANG", 0.55)                 # quần: giữ thớ vải, làm tối gần đen
DEP_MAU = globals().get("DEP_MAU", (0.09, 0.06, 0.045))
TEX_AO = globals().get("TEX_AO", 2048)

_ue = {}
def _nhap_fbx(p):
    truoc = set(SC.objects.keys())
    bpy.ops.import_scene.fbx(filepath=p)
    moi = [o for o in SC.objects if o.name not in truoc]
    ms = {}
    for o in moi:
        if o.type == 'MESH':
            mw = o.matrix_world.copy(); o.parent = None
            o.data.transform(mw); o.matrix_world = Matrix.Identity(4)
            import re
            k = re.search(r"_LOD(\d+)", o.name); ms[int(k.group(1)) if k else 0] = o
    for o in moi:
        if o.type != 'MESH': bpy.data.objects.remove(o)
    return ms

def _anh_ue(duong, kt, ham):
    im = bpy.data.images.load(duong, check_existing=False)
    im.scale(kt, kt)
    a = np.empty(kt * kt * 4, dtype=np.float32); im.pixels.foreach_get(a); a = a.reshape(-1, 4)
    bpy.data.images.remove(im)
    a[:, :3] = ham(a[:, :3]); a[:, 3] = 1.0
    ten = os.path.splitext(os.path.basename(duong))[0]
    im2 = bpy.data.images.new(ten + "_g", kt, kt); im2.pixels.foreach_set(a.ravel()); im2.update()
    dich = os.path.join(R, "_tam", "mh_tex", "%s_%s.png" % (TEN, ten))
    im2.filepath_raw = dich; im2.file_format = 'PNG'; im2.save(); bpy.data.images.remove(im2)
    return bpy.data.images.load(dich, check_existing=False)

def _vl(ten, mau_anh=None, mau=None, phap=None, rough=0.85):
    m = bpy.data.materials.new(ten); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    if mau_anh:
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = mau_anh; nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    else:
        b.inputs["Base Color"].default_value = (*mau, 1.0)
    if phap:
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = phap; n.image.colorspace_settings.name = 'Non-Color'
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    b.inputs["Roughness"].default_value = rough
    m.use_backface_culling = False
    return m

def _chuan_bi():
    if _ue: return
    _ue["ao"] = _nhap_fbx(UE_AO); _ue["quan"] = _nhap_fbx(UE_QUAN)
    ta = os.path.join(os.path.dirname(UE_AO), "tex"); tq = os.path.join(os.path.dirname(UE_QUAN), "tex")
    tint = np.array(AO_MAU, dtype=np.float32)
    bc = _anh_ue(os.path.join(ta, "T_KhaosMDF492_Size6_BC.png"), TEX_AO, lambda c: c * tint[None, :])
    nn = _anh_ue(os.path.join(ta, "T_KhaosMDF492_Size6_N.png"), TEX_AO // 2, lambda c: c)
    _ue["m_ao"] = _vl("MH_Ao", bc, phap=nn, rough=0.8)
    def toi(c):
        l = c.mean(1, keepdims=True); return np.clip(l * QUAN_SANG, 0, 1) * np.array([1.0, 0.97, 0.95], dtype=np.float32)
    qb = _anh_ue(os.path.join(tq, "T_F_Casual_Pant_BaseColor.png"), 1024, toi)
    qn = _anh_ue(os.path.join(tq, "T_F_Casual_Pant_Normal.png"), 1024, lambda c: c)
    _ue["m_quan"] = _vl("MH_Quan", qb, phap=qn, rough=0.75)
    _ue["m_dep"] = _vl("MH_Dep", mau=DEP_MAU, rough=0.6)

def _sao(o):
    n = o.copy(); n.data = o.data.copy(); SC.collection.objects.link(n); return n

def _xoa_da_bi_che(o, vai, chi_duoi=None):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    che = set()
    for v in bm.verts:
        if chi_duoi is not None and v.co.z > chi_duoi: continue
        for t in vai:
            h = t.ray_cast(v.co + v.normal * 0.002, v.normal, 0.06)
            if h[0] is not None: che.add(v.index); break
    bm.verts.ensure_lookup_table()
    xoa = [f for f in bm.faces if all(v.index in che for v in f.verts)]
    # chừa một vòng mép để không hở khe giữa da và mép vải
    giu = set(xoa); bien = set()
    for f in xoa:
        for e in f.edges:
            if sum(1 for ff in e.link_faces if ff in giu) < 2: bien.update(e.verts)
    xoa = [f for f in xoa if not any(v in bien for v in f.verts)]
    bmesh.ops.delete(bm, geom=xoa, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(o.data); bm.free()
    return len(xoa)

def quan_ao(o, od, arm, idx):
    _chuan_bi()
    lod = UE_LOD[idx]
    a_src = _ue["ao"].get(lod) or _ue["ao"][max(_ue["ao"])]
    q_src = _ue["quan"].get(lod) or _ue["quan"][max(_ue["quan"])]
    ao = _sao(a_src); quan = _sao(q_src)
    # quần + dép: thứ tự khe vật liệu trong FBX không chắc chắn -> nhận theo độ cao trung bình:
    # cao nhất = áo phông (bỏ), thấp nhất (sát đất) = dép, còn lại = quần
    bm = bmesh.new(); bm.from_mesh(quan.data)
    cao = {}
    for f in bm.faces:
        s = cao.setdefault(f.material_index, [0.0, 0]); s[0] += f.calc_center_median().z; s[1] += 1
    tb = {k: v[0] / v[1] for k, v in cao.items()}
    ao_phong = max(tb, key=tb.get)
    LOG.append("quan_ao_ue L%d: do cao theo khe %s -> bo khe %d" % (idx, {k: round(v, 2) for k, v in tb.items()}, ao_phong))
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index == ao_phong], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    for f in bm.faces: f.material_index = 1 if tb[f.material_index] < 0.12 else 0
    bm.to_mesh(quan.data); bm.free()
    quan.data.materials.clear(); quan.data.materials.append(_ue["m_quan"]); quan.data.materials.append(_ue["m_dep"])
    ao.data.materials.clear(); ao.data.materials.append(_ue["m_ao"])
    for n in (ao, quan):
        while len(n.data.uv_layers) > 1: n.data.uv_layers.remove(n.data.uv_layers[1])
    vai = []
    for n in (ao, quan):
        bm = bmesh.new(); bm.from_mesh(n.data); vai.append(BVHTree.FromBMesh(bm)); bm.free()
    co = arm.data.bones["neck_01"].head_local.z - 0.01     # lưới đầu: chỉ xoá phần vai / ngực, không đụng cổ (cổ áo hở)
    LOG.append("da bi che L%d: than %d, dau %d" % (idx, _xoa_da_bi_che(o, vai), _xoa_da_bi_che(od, vai, chi_duoi=co)))
    ao.name = "%s_Ao_L%d" % (TEN, idx); quan.name = "%s_Quan_L%d" % (TEN, idx)
    return [ao, quan]

def don_ue():
    for k in ("ao", "quan"):
        for o in _ue.get(k, {}).values():
            if o.name in bpy.data.objects: bpy.data.objects.remove(o)
