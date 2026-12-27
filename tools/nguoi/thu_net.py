# -*- coding: utf-8 -*-
# Trong Blender: bảng thử nét mặt trên lưới xám -> _tam/nguoi/net.png
exec(open("E:/gialaptrano/tools/nguoi/mat_blender.py", encoding="utf-8").read())
def gop(*a):
    r = {}
    for x in a: r.update(NET[x] if isinstance(x, str) else x)
    return r
def bang(ten, DS, cot=7):
    sc = canh("Mat"); D2 = R + "_tam/nguoi/ra/%s/" % ten; h = nhap(D2 + "MH_%s_Head.fbx" % ten); o = [x for x in h if x.name.endswith("LOD0")][0]; g = [x for x in nhap(R + "_tam/nguoi/khung/%s_gia.fbx" % ten) if x.type == "MESH"][0]
    m = Mat(D2 + "MH_%s/head.dna" % ten); m.gan(o); F, nh = pha_tuoi(o, g); fc = [tuple(p.vertices) for p in o.data.polygons]; mi = [p.material_index for p in o.data.polygons]; tv = [s.name.split("_shader")[0] for s in o.material_slots]; bo = {i for i, t in enumerate(tv) if t in ("eyeshell", "saliva", "eyeEdge", "eyelashes")}
    for x in list(sc.objects): bpy.data.objects.remove(x)
    mau = {"teeth": (.85, .82, .75, 1), "eyeLeft": (.93, .93, .93, 1), "eyeRight": (.93, .93, .93, 1)}; ML = []
    for t in tv: q = bpy.data.materials.new(t); q.diffuse_color = mau.get(t, (.60, .45, .36, 1)); ML.append(q)
    giu = [i for i in range(len(fc)) if mi[i] not in bo and max(F[v, 2] for v in fc[i]) > 1.30]
    for i, c in enumerate(DS):
        P = m.tinh(F, c) + [(i % cot - (cot - 1) / 2) * .21, 0, -(i // cot) * .26]; e = bpy.data.meshes.new("k"); e.from_pydata(P.tolist(), [], [fc[j] for j in giu])
        for q in ML: e.materials.append(q)
        e.polygons.foreach_set("material_index", [mi[j] for j in giu]); e.polygons.foreach_set("use_smooth", [True] * len(giu)); sc.collection.objects.link(bpy.data.objects.new("k", e))
    sc.render.engine = "BLENDER_WORKBENCH"; s = sc.display.shading; s.light = "STUDIO"; s.color_type = "MATERIAL"; s.show_cavity = True; s.background_type = "VIEWPORT"; s.background_color = (.12, .12, .13); n = (len(DS) + cot - 1) // cot
    c = bpy.data.objects.new("May", bpy.data.cameras.new("May")); sc.collection.objects.link(c); sc.camera = c; c.data.type = "ORTHO"; W = .21 * cot; H = .26 * n; c.data.ortho_scale = max(W, H); c.location = (0, -5, 1.415 - .13 * (n - 1)); c.rotation_euler = (math.pi / 2, 0, 0)
    sc.render.resolution_x = 300 * cot; sc.render.resolution_y = int(300 * cot * H / W); sc.render.filepath = R + "_tam/nguoi/net.png"; bpy.ops.render.render(write_still=True)
