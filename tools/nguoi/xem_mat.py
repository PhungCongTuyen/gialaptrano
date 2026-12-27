# -*- coding: utf-8 -*-
# Trong Blender: chụp đầu (lưới xám, đèn studio) chính diện + 3/4 cho nhiều tệp fbx cạnh nhau
exec(open("E:/gialaptrano/tools/nguoi/dang_blender.py", encoding="utf-8").read())
def xem(ds, tep):
    sc = canh(); X = .30
    for i, f in enumerate(ds):
        cu = set(bpy.data.objects)
        with contextlib.redirect_stdout(io.StringIO()): bpy.ops.import_scene.fbx(filepath=f)
        moi = set(bpy.data.objects) - cu; bpy.context.view_layer.update()
        for o in moi:
            if o.type == "ARMATURE": o.hide_render = True
            if o.type == "MESH":
                z = max((o.matrix_world @ v.co).z for v in o.data.vertices)
                for k, s in enumerate(o.material_slots):
                    m = bpy.data.materials.new("x"); n = s.name.lower(); m.diffuse_color = (.95, .95, .95, 1) if "eyeleft" in n or "eyeright" in n else (.62, .47, .38, 1)
                    if any(q in n for q in ("eyeshell", "saliva", "eyeedge", "cartilage", "eyelash")): m.diffuse_color = (0, 0, 0, 0)
                    s.material = m
        for g in moi:
            if g.type == "EMPTY":
                x = (i - (len(ds) - 1) / 2) * X; g.location += Vector((x, 0, -z)); bpy.context.view_layer.update()
    sc.render.engine = "BLENDER_WORKBENCH"; h = sc.display.shading; h.light = "STUDIO"; h.color_type = "MATERIAL"; h.show_cavity = True; h.show_shadows = False; h.background_type = "VIEWPORT"; h.background_color = (.12, .12, .13)
    c = bpy.data.objects.new("May", bpy.data.cameras.new("May")); sc.collection.objects.link(c); sc.camera = c; c.data.type = "ORTHO"; c.data.ortho_scale = X * len(ds)
    sc.render.resolution_x = 320 * len(ds); sc.render.resolution_y = 380; c.location = (0, -5, -.145); c.rotation_euler = (math.pi / 2, 0, 0); sc.render.filepath = tep + "_1.png"; bpy.ops.render.render(write_still=True)
    for i in range(len(ds)):
        pass
    for g in sc.objects:
        if g.type == "EMPTY": g.matrix_world = Matrix.Translation((g.location.x, 0, 0)) @ Matrix.Rotation(math.radians(38), 4, "Z") @ Matrix.Translation((-g.location.x, 0, 0)) @ g.matrix_world
    sc.render.filepath = tep + "_2.png"; bpy.ops.render.render(write_still=True)
