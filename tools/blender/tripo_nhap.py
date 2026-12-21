# -*- coding: utf-8 -*-
# Nhập một mô hình Tripo (glb nén meshopt, Godot không đọc được) và xuất lại cho game:
#   - quay cho mặt trước nhìn về Blender -Y (Tripo: mặt trước nhìn về +X), thêm góc XOAY nếu cần;
#   - co giãn theo kích thước thật (rộng X, sâu Y, cao Z), gốc ở tâm đáy;
#   - xuất bằng write_glb (models/<NHOM>/<TEN>.glb) + 3 texture PNG (màu / pháp tuyến / nhám-kim loại:
#     kênh G nhám, B kim loại) ở textures/<NHOM_TEX>/<TEN>_mau.png, _phap.png, _nham.png.
# Chạy trong Blender sau khi exec no60_lib.py (cần write_glb):
#   SRC = ".../_tam/tripo/x.glb"; TEN = "tp_tu_vai"; NHOM = "phong_tro"; NHOM_TEX = "phong_tro"
#   KICH = (0.9, 0.45, 1.7); XOAY = 0.0; CO_TEX = 1024; exec(open(R + "tools/blender/tripo_nhap.py").read())
import bpy, math
from mathutils import Matrix, Vector


def nhap_tripo(R, SRC, TEN, NHOM, NHOM_TEX, KICH, XOAY=0.0, CO_TEX=1024, NGHIENG=0.0):
    """KICH = (rộng X, sâu Y, cao Z); số 0 = không ép trục đó: khi có số 0 thì co giãn ĐỀU theo các trục đã cho
    (giữ đúng tỉ lệ mô hình, hợp với đồ nhỏ)."""
    old = bpy.context.window.scene
    sc = bpy.data.scenes.get("TripoNhap") or bpy.data.scenes.new("TripoNhap")
    bpy.context.window.scene = sc
    for x in list(sc.objects):
        bpy.data.objects.remove(x)
    bpy.ops.import_scene.gltf(filepath=SRC)
    o = [x for x in sc.objects if x.type == 'MESH'][0]
    me = o.data
    me.transform(o.matrix_world)
    o.matrix_world = Matrix.Identity(4)
    o.parent = None
    # NGHIENG: lật quanh trục Y trước (vd. -pi/2 đặt nằm một mô hình Tripo dựng đứng, mặt +X -> lên trên)
    if NGHIENG:
        me.transform(Matrix.Rotation(NGHIENG, 4, 'Y'))
    # mặt trước +X -> -Y, rồi xoay thêm
    me.transform(Matrix.Rotation(-math.pi / 2 + XOAY, 4, 'Z'))
    vs = [v.co for v in me.vertices]
    mn = Vector([min(v[i] for v in vs) for i in range(3)])
    mx = Vector([max(v[i] for v in vs) for i in range(3)])
    c = (mn + mx) / 2
    if 0 in KICH or 0.0 in KICH:
        tl = [KICH[i] / (mx[i] - mn[i]) for i in range(3) if KICH[i]]
        s = sum(tl) / len(tl)
        S = Matrix.Diagonal((s, s, s, 1))
    else:
        S = Matrix.Diagonal((KICH[0] / (mx.x - mn.x), KICH[1] / (mx.y - mn.y), KICH[2] / (mx.z - mn.z), 1))
    me.transform(S @ Matrix.Translation(Vector((-c.x, -c.y, -mn.z))))
    me.update()
    mat = me.materials[0]
    mat.name = TEN
    for n in mat.node_tree.nodes:
        if n.type == 'TEX_IMAGE' and n.image:
            to = [l.to_node.type + ":" + l.to_socket.name for l in n.outputs[0].links]
            kind = "mau" if any("Base Color" in t for t in to) else ("phap" if any("NORMAL" in t for t in to) else "nham")
            im = n.image.copy()
            if im.size[0] > CO_TEX:
                im.scale(CO_TEX, CO_TEX)
            im.filepath_raw = R + "textures/" + NHOM_TEX + "/" + TEN + "_" + kind + ".png"
            im.file_format = 'PNG'
            im.save()
            bpy.data.images.remove(im)
    tri = write_glb(R + "models/" + NHOM + "/" + TEN + ".glb", [(o, 40)])
    bpy.context.window.scene = old
    return tri
