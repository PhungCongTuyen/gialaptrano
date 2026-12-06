# -*- coding: utf-8 -*-
# Ghép mặt tiền nhà tạo bằng Tripo vào model nhà Blender có sẵn (đã dùng cho nhà trọ A14 -> models/nha/nha_tro_tripo.glb).
# Chạy trong Blender (MCP hoặc Text Editor), sau khi đã kéo mặt tiền Tripo vào scene:
#   G = {"__name__": "__main__"}; exec(open(".../tripo_mat_tien.py", encoding="utf-8").read(), G)
#   G["ghep_mat_tien"]("<tên object mặt tiền Tripo>", "E:/gialaptrano/models/nha/nha_tro.glb",
#                      "E:/gialaptrano/models/nha/nha_tro_tripo.glb", rong=4.0, ten="nha_tro")
#
# Quy ước toạ độ (giống tools/blender/nha_tro.py): X = bề ngang (tâm x = 0), mặt tiền ở y = 0 quay về -Y (ra phố),
# thân nhà kéo về +Y, Z lên. Tripo xuất mặt tiền cũng quay về -Y.
#
# Các bước:
#   1. Giảm lưới Tripo (có khi tới 4,9 triệu tam giác) xuống TAM_GIAC tam giác: chi tiết nhỏ nằm ở normal map.
#   2. Co đều về đúng bề ngang ô đất (rong), đặt mặt tường (đo ở ba điểm giữa tường) đúng y = 0.
#   3. Nhà cũ: xoá mọi mặt nằm hẳn trong dải y < 0,35 m (tường mặt tiền, cửa, thềm, đồ trước cửa cũ),
#      giữ thân nhà, mái, tường hồi.
#   4. Ảnh Tripo 4096 -> PNG: ảnh màu 2048, ảnh pháp tuyến / nhám / kim loại 1024 (JPEG gốc Godot 4.7 đọc lỗi).
#   5. Gộp thành một object, xuất GLB.
# Sau khi xuất: chỉnh khối va chạm, vị trí cửa, bóng đèn trong town.gd (_nha_tro_model) theo vị trí cửa / đồ trên mặt tiền mới.
import bpy, bmesh, io, contextlib
import numpy as np
from mathutils import Vector, Matrix

TAM_GIAC = 150000


def _scene():
    sc = bpy.data.scenes.get("TripoNha") or bpy.data.scenes.new("TripoNha")
    return sc


def _giam_luoi(ob, sc, toi_da):
    n = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    if n <= toi_da:
        return n
    win = bpy.context.window_manager.windows[0]
    cu = win.scene
    win.scene = sc
    try:
        dm = ob.modifiers.new("giam", "DECIMATE")
        dm.decimate_type = 'COLLAPSE'
        dm.ratio = toi_da / n
        dm.use_collapse_triangulate = True
        dg = bpy.context.evaluated_depsgraph_get()
        dg.update()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
        old = ob.data
        ob.data = me
        bpy.data.meshes.remove(old)
    finally:
        win.scene = cu
    return sum(len(p.vertices) - 2 for p in ob.data.polygons)


def _anh_png(ob, tien_to):
    for m in ob.data.materials:
        for nd in m.node_tree.nodes:
            if nd.type == 'TEX_IMAGE' and nd.image:
                im = nd.image
                nm = im.name.lower()
                loai = "mau" if "basecolor" in nm else "phap" if "normal" in nm else "nham" if "rough" in nm else "kimloai"
                cap = 2048 if loai == "mau" else 1024
                moi = im.copy()
                if max(moi.size) > cap:
                    moi.scale(cap, cap)
                w, h = moi.size
                px = np.empty(w * h * 4, dtype=np.float32)
                moi.pixels.foreach_get(px)
                im2 = bpy.data.images.new(tien_to + "_" + loai, w, h, alpha=False)
                im2.colorspace_settings.name = im.colorspace_settings.name
                im2.pixels.foreach_set(px)
                im2.file_format = 'PNG'
                im2.pack()
                bpy.data.images.remove(moi)
                nd.image = im2


def ghep_mat_tien(ten_tripo, glb_cu, glb_ra, rong=4.0, ten="nha", xoa_y=0.35):
    sc = _scene()
    for o in list(sc.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    src = bpy.data.objects[ten_tripo]
    mt = src.copy()
    mt.data = src.data.copy()
    mt.name = ten + "_mat_tien"
    sc.collection.objects.link(mt)
    tam_giac = _giam_luoi(mt, sc, TAM_GIAC)
    # co về bề ngang, đặt mặt tường ở y = 0
    P = [mt.matrix_world @ v.co for v in mt.data.vertices]
    x0, x1 = min(p.x for p in P), max(p.x for p in P)
    k = rong / (x1 - x0)
    z0 = min(p.z for p in P)
    W = x1 - x0

    zmax = max(p.z for p in P)
    L = []
    for fx, fz in ((0.04, 0.55), (0.5, 0.72), (0.96, 0.5)):
        cand = [p.y for p in P if abs(p.x - (x0 + fx * W)) < 0.03 * W and abs((p.z - z0) / (zmax - z0) - fz) < 0.04]
        if cand:
            L.append(min(cand))
    y_tuong = sorted(L)[len(L) // 2] if L else 0.0
    mt.matrix_world = (Matrix.Translation((-(x0 + x1) / 2 * k, -y_tuong * k, -z0 * k))
                       @ Matrix.Diagonal((k, k, k, 1)) @ mt.matrix_world)
    _anh_png(mt, ten + "_mt")
    for m in mt.data.materials:
        m.name = "MatTienTripo"
    # nhà cũ: bỏ mặt tiền cũ
    win = bpy.context.window_manager.windows[0]
    cu = win.scene
    win.scene = sc
    try:
        truoc = set(sc.objects)
        with contextlib.redirect_stdout(io.StringIO()):
            bpy.ops.import_scene.gltf(filepath=glb_cu)
        nha = [o for o in sc.objects if o not in truoc and o.type == 'MESH'][0]
        bm = bmesh.new()
        bm.from_mesh(nha.data)
        M = nha.matrix_world
        xoa = [f for f in bm.faces if max((M @ v.co).y for v in f.verts) < xoa_y]
        bmesh.ops.delete(bm, geom=xoa, context='FACES')
        bm.to_mesh(nha.data)
        bm.free()
        for o in list(sc.objects):
            if o not in (nha, mt):
                bpy.data.objects.remove(o, do_unlink=True)
        for o in sc.objects:
            o.select_set(True)
        sc.view_layers[0].objects.active = nha
        with bpy.context.temp_override(active_object=nha, selected_editable_objects=[nha, mt], selected_objects=[nha, mt]):
            bpy.ops.object.join()
        nha.name = ten
        for s2 in bpy.data.scenes:
            if s2 == sc:
                continue
            for vl in s2.view_layers:
                for o in vl.objects:
                    o.select_set(False, view_layer=vl)
        with contextlib.redirect_stdout(io.StringIO()):
            bpy.ops.export_scene.gltf(filepath=glb_ra, export_format='GLB', use_selection=True, export_apply=True, export_yup=True)
    finally:
        win.scene = cu
    return {"tam_giac_mat_tien": tam_giac, "xoa_mat_cu": len(xoa), "he_so": k}
