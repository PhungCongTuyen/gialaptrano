# -*- coding: utf-8 -*-
# Sáu dáng đứng, mỗi người một kiểu; chụp bóng đen chính diện + ngang hông. Gọi từ Blender: exec(...); bong(["BaTra", ...])
exec(open("E:/gialaptrano/tools/nguoi/dang_blender.py", encoding="utf-8").read())
exec(open(R + "tools/nguoi/tre_con.py", encoding="utf-8").read())


def d_BaTra(n):         # đứng chắc hai chân, bụng hơi đưa, một tay chống hông, vai xuôi
    chan(n, "l", .06, -.045); chan(n, "r", .06, -.045); n.truc("spine_01", "cui", -2); n.truc("spine_04", "cui", 7); n.truc("neck_01", "cui", 3); n.truc("head", "cui", -6)
    tay_buong(n, "l", .20, .03, .20); chong_hong(n, "r")


HX = -3


def d_XeOm(n):          # dồn trọng tâm một chân, hông lệch, hai tay chống hông nhẹ, đầu nghiêng
    n.truc("pelvis", "nghieng", HX); chan(n, "l", -.03, -.05); chan(n, "r", .12, .04, .07); n.truc("spine_02", "nghieng", -1.6 * HX); n.truc("neck_01", "nghieng", .5 * HX); n.truc("spine_01", "cui", 2); n.truc("spine_01", "xoay", -6)
    chong_hong(n, "r"); tay_buong(n, "l", .12, -.02, .14)


def d_ChuCom(n):        # ngả sau đỡ bụng, chân mở bè, tay bật ra hai bên
    chan(n, "l", .15, -.05); chan(n, "r", .15, -.05); n.truc("spine_01", "cui", -2); n.truc("neck_01", "cui", 4)
    tay_buong(n, "l", .30, .04, .26); tay_buong(n, "r", .30, .04, .26)


def d_CoGai(n):         # lưng thẳng, chân khép, hai tay chắp phía trước
    chan(n, "l", -.02, -.06); chan(n, "r", .02, -.02, .04); n.truc("spine_01", "cui", 2)
    for b in "lr": n.huong("upperarm_" + b, "lowerarm_" + b, (.12, .06, -1)); n.huong("lowerarm_" + b, "hand_" + b, (-.52, .62, -.75)); n.huong("hand_" + b, "middle_01_" + b, (-.55, .4, -.8))


def d_GiaoHang(n):      # đứng rộng chân, ngực mở, tay thả
    chan(n, "l", .10, -.02); chan(n, "r", .10, -.09); n.truc("spine_04", "cui", -1); n.truc("spine_02", "xoay", 8); n.truc("neck_01", "xoay", 14)
    tay_buong(n, "l", .20, -.03, .20); tay_buong(n, "r", .20, .02, .24)


def d_OngGia(n):        # còng có chủ ý: gù ở lưng trên, gối hơi chùng, hai tay chắp sau lưng
    chan(n, "l", .05, -.02, .10); chan(n, "r", .05, -.02, .10)
    for x, g in (("spine_01", -3), ("spine_03", 5), ("spine_04", 7), ("spine_05", 5), ("neck_01", 4), ("neck_02", -7), ("head", -9)): n.truc(x, "cui", g)
    for b in "lr": n.huong("upperarm_" + b, "lowerarm_" + b, (.20, -.42, -1)); n.huong("lowerarm_" + b, "hand_" + b, (-.85, -.42, -.55)); n.huong("hand_" + b, "middle_01_" + b, (-.9, -.1, -.45))


def chong_hong(n, b):
    n.huong("upperarm_" + b, "lowerarm_" + b, (.72, -.28, -1)); n.huong("lowerarm_" + b, "hand_" + b, (-.86, .42, -.42)); n.huong("hand_" + b, "middle_01_" + b, (-.5, .75, -.45))


def bong(ds, tep=R + "_tam/nguoi/bong", cach=1.0):
    sc = canh(); do = {}
    for i, t in enumerate(ds):
        n = (Tre if t in TRE else Nguoi)(t); globals()["d_" + t](n); n.cham_dat(); do[t] = n.do_thang(); do[t]["chan_z"] = [round(n.v("ball_" + b).z * 100, 1) for b in "lr"]
        for g in n.goc: g.location.x += (i - (len(ds) - 1) / 2) * cach
        bpy.context.view_layer.update(); globals().setdefault("NG", {})[t] = n
    den = bpy.data.materials.new("Den"); den.diffuse_color = (.012, .012, .014, 1)
    for o in sc.objects:
        if o.type == "MESH":
            o.data.materials.clear(); o.data.materials.append(den)
        if o.type == "ARMATURE": o.hide_render = True
    w = bpy.data.worlds.new("Nen"); sc.world = w; w.color = (.80, .78, .74)
    sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "MATERIAL"; sh.background_type = "WORLD"; sc.view_settings.view_transform = "Standard"
    c = bpy.data.objects.new("May", bpy.data.cameras.new("May")); sc.collection.objects.link(c); sc.camera = c; c.data.type = "ORTHO"; W = len(ds) * cach + .3; c.data.ortho_scale = W
    sc.render.resolution_x = 1920; sc.render.resolution_y = int(1920 * 2.05 / W); sc.render.resolution_percentage = 100
    c.location = (0, -20, .96); c.rotation_euler = (math.pi / 2, 0, 0); sc.render.filepath = tep + "_truoc.png"; bpy.ops.render.render(write_still=True)
    # nhìn ngang: quay từng người 90 độ quanh chân
    for i, t in enumerate(ds):
        for g in NG[t].goc:
            x = (i - (len(ds) - 1) / 2) * cach; T = Matrix.Translation((x, 0, 0)); g.matrix_world = T @ Matrix.Rotation(math.pi / 2, 4, "Z") @ T.inverted() @ g.matrix_world
    sc.render.filepath = tep + "_ngang.png"; bpy.ops.render.render(write_still=True)
    return do
