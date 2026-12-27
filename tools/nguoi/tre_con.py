# -*- coding: utf-8 -*-
# Trẻ 4-5 tuổi dựng từ MPFB (tỉ lệ cơ thể theo tuổi), LUÔN mặc quần áo; phần thân nằm dưới vải bị cắt bỏ. exec sau dang_blender.py
import importlib
_M = "bl_ext.user_default.mpfb.services."; HS = importlib.import_module(_M + "humanservice").HumanService; LS = importlib.import_module(_M + "locationservice").LocationService
TRE = {   # tuoi: số của MPFB (0 = 1 tuổi, .1875 = 10 tuổi)
    "BeTrai": dict(gioi=1., tuoi=.066, can=.50, cao=1.08, do=("male_casualsuit04", "shoes03"), toc="short02"),
    "BeGai": dict(gioi=0., tuoi=.048, can=.47, cao=1.01, do=("male_casualsuit06", "shoes03"), toc="bob01")}


class Tre(Nguoi):
    def __init__(s, ten):
        c = TRE[ten]; s.ten = ten; cu = set(bpy.data.objects); P = lambda k, n: os.path.join(LS.get_user_data(), k, n, n + ".mhclo")
        with contextlib.redirect_stdout(io.StringIO()):
            b = HS.create_human(macro_detail_dict={"gender": c["gioi"], "age": c["tuoi"], "muscle": .45, "weight": c["can"], "proportions": .55, "height": .5, "cupsize": 0., "firmness": .5, "race": {"asian": 1., "caucasian": 0., "african": 0.}}, feet_on_ground=True, scale=.1)
            HS.add_builtin_rig(b, "game_engine")
            for x in c["do"]: HS.add_mhclo_asset(P("clothes", x), b, asset_type="Clothes", subdiv_levels=0)
            HS.add_mhclo_asset(P("hair", c["toc"]), b, asset_type="Hair", subdiv_levels=0)
        moi = set(bpy.data.objects) - cu; s.xuong = [o for o in moi if o.type == "ARMATURE"]; s.luoi = [o for o in moi if o.type == "MESH"]; s.goc = list(s.xuong)
        bpy.context.view_layer.update(); r = s.xuong[0]; dg = bpy.context.evaluated_depsgraph_get(); z = []
        for o in s.luoi:       # đo lưới thật (hộp bao còn tính cả lưới phụ của MPFB); trừ tóc
            if c["toc"] in o.name: continue
            m = o.evaluated_get(dg).to_mesh(); z += [(o.matrix_world @ v.co).z for v in m.vertices]; o.evaluated_get(dg).to_mesh_clear()
        r.scale *= c["cao"] / (max(z) - min(z)); bpy.context.view_layer.update()
        s.truoc = Vector((0, (s.v("ball_l") - s.v("foot_l")).y, 0)).normalized(); s.trai = Vector(((s.v("thigh_l") - s.v("thigh_r")).x, 0, 0)).normalized()


def d_BeTrai(n):        # đứng dạng chân, bụng hơi ưỡn kiểu trẻ con, ngẩng nhìn người lớn, tay hơi xoè
    chan(n, "l", .12, -.03); chan(n, "r", .14, .02, .03); n.truc("spine_01", "cui", -5); n.truc("spine_03", "cui", 3); n.truc("head", "cui", -8)
    tay_buong(n, "l", .34, .02, .30); tay_buong(n, "r", .30, .02, .34)


def d_BeGai(n):         # chụm chân, một gối chùng, hai tay nắm phía trước
    chan(n, "l", .0, -.03); chan(n, "r", .03, .02, .10); n.truc("spine_01", "cui", -3); n.truc("neck_01", "nghieng", 5); n.truc("head", "cui", -3)
    for b in "lr": n.huong("upperarm_" + b, "lowerarm_" + b, (.22, .08, -1)); n.huong("lowerarm_" + b, "hand_" + b, (-.50, .62, -.62)); n.huong("hand_" + b, "middle_01_" + b, (-.5, .4, -.8))
