# -*- coding: utf-8 -*-
# Mặt tiền nhà bà Năm từ mô hình Tripo (Tripo Studio, text-to-model HD v3.1: nhà ống một gian, mặt tiền phẳng,
# ban công nông lan can sắt, cửa sổ song sắt, cục nóng điều hoà, tường chắn mái + bồn nước; xuất glb meshopt).
# Godot không đọc được lưới nén meshopt nên đọc vào Blender, bỏ tầng trệt (tầng trệt vẫn là bản Blender: cửa xếp,
# bạt, biển, đi vào trong được), giữ 2 m phía trước, phóng đều cho tường rộng đúng 4,2 m, sàn tầng 2 ở F1 = 3,5 m,
# rồi xuất lại bằng write_glb + 3 texture JPG 2048 (màu / pháp tuyến / nhám-kim loại). Chạy trong Blender:
#   SRC = ".../_tam/tripo/nha_ong_meshopt.glb"; R = ".../gialaptrano/"; exec(open(R + "tools/blender/tripo_mat_tien.py").read())
# Toạ độ mô hình Tripo sau khi nhập: mặt tiền nhìn về +X (mặt tường X 0,207), bề ngang theo Y (tường -0,1715..0,1157),
# cao Z 0..1, mặt trên tầng trệt Z 0,273.
import bpy, bmesh
from mathutils import Matrix

old = bpy.context.window.scene
sc = bpy.data.scenes.get("TripoMT") or bpy.data.scenes.new("TripoMT")
bpy.context.window.scene = sc
for x in list(sc.objects):
    bpy.data.objects.remove(x)
bpy.ops.import_scene.gltf(filepath=SRC)
src = [x for x in sc.objects if x.type == 'MESH'][0]
me = src.data.copy()
o = bpy.data.objects.new("MT_cat", me)
sc.collection.objects.link(o)
bm = bmesh.new()
bm.from_mesh(me)


def cat(co, no):
    """xoá phần lưới nằm phía pháp tuyến no của mặt phẳng"""
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, clear_outer=True)


cat((0, 0, 0.258), (0, 0, -1))
cat((0.071, 0, 0), (-1, 0, 0))
bm.to_mesh(me)
bm.free()
# phóng đều 14,7 lần (tường 0,287 -> 4,22 m), tâm tường Y -0,028 -> x = 0, mặt tường -> y = 0,05
S, YC = 14.7, -0.028
M = Matrix(((0, S, 0, -YC * S), (-S, 0, 0, 0.207 * S + 0.05), (0, 0, S, 3.5 - 0.273 * S), (0, 0, 0, 1)))
me.transform(M)
me.update()
mat = src.data.materials[0]
mat.name = "MatTienTripo"
for n in mat.node_tree.nodes:
    if n.type == 'TEX_IMAGE' and n.image:
        to = [l.to_node.type + ":" + l.to_socket.name for l in n.outputs[0].links]
        kind = "mau" if any("Base Color" in t for t in to) else ("phap" if any("NORMAL" in t for t in to) else "nham")
        im = n.image.copy()
        im.scale(2048, 2048)
        tmp = R + "_tam/tripo/mt_" + kind + ".png"
        im.filepath_raw = tmp
        im.file_format = 'PNG'
        im.save()
        bpy.data.images.remove(im)
        # JPG do Blender ghi có khi Godot không đọc được: ghi PNG rồi chuyển bằng sips (macOS)
        import subprocess
        subprocess.run(["sips", "-s", "format", "jpeg", "-s", "formatOptions", "90", tmp, "--out", R + "textures/nha_chu_tro/mat_tien_" + kind + ".jpg"])
write_glb(R + "models/nha/mat_tien_ba_tripo.glb", [(o, 35)])
bpy.context.window.scene = old
