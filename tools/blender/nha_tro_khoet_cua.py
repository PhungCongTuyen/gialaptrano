# -*- coding: utf-8 -*-
# Khoét cửa đi + cửa sổ thật trên mặt tiền Tripo của nhà trọ A14 (models/nha/nha_tro_tripo.glb) để đi liền mạch vào
# phòng trọ (không chuyển cảnh). Chạy trong Blender sau khi exec no60_lib.py (cần write_glb):
#   R = ".../gialaptrano/"; exec(open(R + "tools/blender/nha_tro_khoet_cua.py").read())
# - Bản gốc được giữ ở _tam/nha_tro_tripo_goc.glb (lần chạy sau luôn đọc từ bản gốc).
# - Toạ độ Godot của căn nhà: mặt tiền nhìn +Z, mặt tường ở z = -0,33; nhìn từ phố, x âm ở bên trái (phía nhà bà Năm).
#   Sau khi nhập vào Blender: (x, y, z) Godot -> (x, -z, y), tức mặt tường ở y = 0,33, mặt tiền nhìn -Y.
# - Cửa đi x -1,09..0: mảnh lưới z 0,3..3,0 (cánh cửa xanh vẽ trên texture) tách thành cánh cửa riêng
#   models/nha/nha_tro_cua.glb, gốc ở bản lề (x -1,09; z tường); dải z 0,15..0,3 bỏ đi (ngưỡng cửa, sàn phòng 0,15).
# - Cửa sổ x 0,49..1,44, z 1,47..2,84: bỏ mảnh lưới (cửa sổ thật nằm trong phòng trọ, tools/blender/phong_tro.py).
# - Texture mặt tiền tách ra textures/nha_tro/nha_tro_mt_{mau,phap,nham}.png (Godot gắn theo vật liệu NhaTroMatTien).
import bpy, bmesh, os, shutil, re, json, struct
from mathutils import Vector

GOC = R + "_tam/nha_tro_tripo_goc.glb"
if not os.path.exists(GOC):
    shutil.copy(R + "models/nha/nha_tro_tripo.glb", GOC)
CUA = (-1.09, 0.0, 0.15, 3.0, 0.3)          # x0, x1, z0 (lỗ), z1, z0 cánh
SO = (0.49, 1.44, 1.47, 2.84)
YT = 1.0                                    # khối mặt tiền dày: mặt trước y 0,33, mặt sau y 0,9 -> khoét xuyên (y < YT)
YC = 0.5                                    # mảnh cánh cửa: chỉ lấy lớp mặt trước (y < YC), lớp mặt sau bỏ đi

old = bpy.context.window.scene
sc = bpy.data.scenes.get("KhoetCua") or bpy.data.scenes.new("KhoetCua")
bpy.context.window.scene = sc
for x in list(sc.objects):
    bpy.data.objects.remove(x)
bpy.ops.import_scene.gltf(filepath=GOC)
o = [x for x in sc.objects if x.type == 'MESH'][0]
o.data.transform(o.matrix_world)
o.matrix_world.identity()
me = o.data
# texture mặt tiền
for m in me.materials:
    if m and m.name.startswith("NhaTroMatTien"):
        for n in m.node_tree.nodes:
            if n.type == 'TEX_IMAGE' and n.image:
                ten = n.image.name.lower()           # ảnh nhúng trong glb gốc: nha_tro_mt_mau / _phap / _kimloai-..._nham
                kind = "phap" if "phap" in ten else ("nham" if ("nham" in ten or "kimloai" in ten) else "mau")
                im = n.image.copy()
                im.filepath_raw = R + "textures/nha_tro/nha_tro_mt_" + kind + ".png"
                im.file_format = 'PNG'
                im.save()
                bpy.data.images.remove(im)

bm = bmesh.new()
bm.from_mesh(me)


def vung(x0, x1, z0, z1, pad=0.05):
    fs = [f for f in bm.faces if f.calc_center_median().y < YT]
    fs = [f for f in fs if any(x0 - pad < v.co.x < x1 + pad and z0 - pad < v.co.z < z1 + pad for v in f.verts)]
    vs = set(v for f in fs for v in f.verts)
    es = set(e for f in fs for e in f.edges)
    return list(vs) + list(es) + fs


def cat(x0, x1, z0, z1):
    for (co, no) in (((x0, 0, 0), (1, 0, 0)), ((x1, 0, 0), (1, 0, 0)), ((0, 0, z0), (0, 0, 1)), ((0, 0, z1), (0, 0, 1))):
        bmesh.ops.bisect_plane(bm, geom=vung(x0, x1, z0, z1), plane_co=co, plane_no=no)


cat(CUA[0], CUA[1], CUA[2], CUA[3])
cat(CUA[0], CUA[1], CUA[4], CUA[3])
cat(*SO)


def trong(f, x0, x1, z0, z1):
    c = f.calc_center_median()
    return c.y < YT and x0 < c.x < x1 and z0 < c.z < z1


canh = [f for f in bm.faces if trong(f, CUA[0], CUA[1], CUA[4], CUA[3]) and f.calc_center_median().y < YC]
_sc = set(canh)
xoa = [f for f in bm.faces if (trong(f, CUA[0], CUA[1], CUA[2], CUA[3]) and f not in _sc) or trong(f, *SO)]
# cánh cửa: chép các mặt sang lưới riêng
bm2 = bmesh.new()
uv = bm.loops.layers.uv.active
uv2 = bm2.loops.layers.uv.new("UVMap")
vmap = {}
for f in canh:
    vs = []
    for v in f.verts:
        if v not in vmap:
            vmap[v] = bm2.verts.new(v.co - Vector((CUA[0], 0.33, 0.0)))     # gốc ở bản lề
        vs.append(vmap[v])
    try:
        nf = bm2.faces.new(vs)
    except ValueError:
        continue
    nf.material_index = f.material_index
    for l, l2 in zip(f.loops, nf.loops):
        l2[uv2].uv = l[uv].uv
# lớp vỏ trong của khối nhà Tripo (tường bên, mái dày) chồi vào lòng phòng trọ: xoá mọi mặt có tâm nằm trong
# khoảng không của phòng (x ±1,84; sâu 0,97..7,08; cao tới trần 3,44 tính từ vỉa hè)
PX, PY0, PY1, PZ = 1.99, 0.97, 7.08, 3.6     # tới sát mặt ngoài tường phòng (±2,0) và qua khỏi trần (3,55)


def trong_hop(f):
    return any(abs(v.co.x) < PX + 0.05 and PY0 - 0.05 < v.co.y < PY1 + 0.05 and v.co.z < PZ + 0.05 for v in f.verts)


set_canh = set(canh)
for (co, no) in (((PX, 0, 0), (1, 0, 0)), ((-PX, 0, 0), (1, 0, 0)), ((0, PY0, 0), (0, 1, 0)), ((0, PY1, 0), (0, 1, 0)), ((0, 0, PZ), (0, 0, 1))):
    fs = [f for f in bm.faces if f not in set_canh and trong_hop(f)]
    geom = list(set(v for f in fs for v in f.verts)) + list(set(e for f in fs for e in f.edges)) + fs
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no)
canh = [f for f in canh if f.is_valid]
xoa = [f for f in xoa if f.is_valid]
sc_ = set(canh) | set(xoa)
for f in bm.faces:
    c = f.calc_center_median()
    if f not in sc_ and abs(c.x) < PX and PY0 < c.y < PY1 and c.z < PZ:
        xoa.append(f)
bmesh.ops.delete(bm, geom=canh + xoa, context='FACES')
bm.to_mesh(me)
bm.free()
me2 = bpy.data.meshes.new("nha_tro_cua")
bm2.to_mesh(me2)
bm2.free()
for m in me.materials:
    me2.materials.append(m)
o2 = bpy.data.objects.new("nha_tro_cua", me2)
sc.collection.objects.link(o2)
for ob in (o, o2):
    for m in ob.data.materials:
        if m:
            m.name = re.sub(r"\.\d{3}$", "", m.name)
t1 = write_glb(R + "models/nha/nha_tro_tripo.glb", [(o, 30)])
t2 = write_glb(R + "models/nha/nha_tro_cua.glb", [(o2, 30)])


def bo_hau_to(path):
    """write_glb ghi tên vật liệu nguyên trạng: bỏ hậu tố .001 Blender thêm khi trùng tên"""
    b = open(path, "rb").read()
    l = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + l])
    for m in j.get("materials", []):
        m["name"] = re.sub(r"\.\d{3}$", "", m["name"])
    jb = json.dumps(j, separators=(",", ":")).encode()
    jb += b" " * ((4 - len(jb) % 4) % 4)
    rest = b[20 + l:]
    with open(path, "wb") as fo:
        fo.write(struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(jb) + len(rest)))
        fo.write(struct.pack("<I4s", len(jb), b"JSON"))
        fo.write(jb)
        fo.write(rest)


bo_hau_to(R + "models/nha/nha_tro_tripo.glb")
bo_hau_to(R + "models/nha/nha_tro_cua.glb")
bpy.context.window.scene = old
KQ = {"nha": t1, "cua": t2, "so_mat_canh": len(canh), "so_mat_xoa": len(xoa)}
