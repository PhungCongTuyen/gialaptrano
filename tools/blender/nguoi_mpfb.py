# -*- coding: utf-8 -*-
# Nhân vật người thật cho "60 Ngày", tạo bằng MPFB (MakeHuman Plugin For Blender) + gói tài nguyên hệ thống CC0.
# Cần: Blender 4.2+ có tiện ích MPFB, đã cài gói "makehuman_system_assets_cc0.zip".
# Chạy trong Blender:  OUT = "E:/gialaptrano/models/nguoi"; exec(open(".../nguoi_mpfb.py").read())
#
# Mỗi nhân vật có khung xương "game_engine" (53 xương) và các hoạt ảnh đặt tên theo rãnh NLA:
#   ngoi_go_phim (ngồi gõ phím), ngoi_cui / ngoi_ngang (giám đốc cúi xem giấy / ngẩng lên),
#   dung (đứng thở), di_bo (đi bộ, 1 giây 2 bước).
# Xuất glTF có da (skin) + hoạt ảnh. Nhân vật quay mặt về -Y trong Blender = +Z trong Godot.
import bpy, importlib, os, math
from mathutils import Vector, Matrix

try:
    OUT
except NameError:
    OUT = "E:/gialaptrano/models/nguoi"
os.makedirs(OUT, exist_ok=True)
MP = "bl_ext.user_default.mpfb.services."
HS = importlib.import_module(MP + "humanservice").HumanService
LS = importlib.import_module(MP + "locationservice").LocationService
UD = LS.get_user_data()
P = lambda *a: os.path.join(UD, *a)
FPS = 24

SC = bpy.data.scenes.get("NguoiMPFB") or bpy.data.scenes.new("NguoiMPFB")
_WIN = bpy.context.window_manager.windows[0]
_OLD = _WIN.scene
_WIN.scene = SC
SC.render.fps = FPS
LOG = []


def macro(gender, age=0.5, weight=0.5, height=0.45, muscle=0.5, prop=0.6):
    return {"gender": gender, "age": age, "muscle": muscle, "weight": weight, "proportions": prop, "height": height,
            "cupsize": 0.5, "firmness": 0.5, "race": {"asian": 1.0, "caucasian": 0.0, "african": 0.0}}


def tao_nguoi(name, mac, skin, hair, clothes, brow="eyebrow001", lashes="eyelashes01"):
    for o in list(SC.objects):
        bpy.data.objects.remove(o)
    bm = HS.create_human(macro_detail_dict=mac, feet_on_ground=True, scale=0.1)
    bm.name = name
    HS.add_builtin_rig(bm, "game_engine")
    HS.set_character_skin(P("skins", skin, skin + ".mhmat"), bm, skin_type="GAMEENGINE")
    HS.add_mhclo_asset(P("eyes", "low-poly", "low-poly.mhclo"), bm, asset_type="Eyes", subdiv_levels=0)
    HS.add_mhclo_asset(P("eyebrows", brow, brow + ".mhclo"), bm, asset_type="Eyebrows", subdiv_levels=0)
    HS.add_mhclo_asset(P("eyelashes", lashes, lashes + ".mhclo"), bm, asset_type="Eyelashes", subdiv_levels=0)
    if hair:
        HS.add_mhclo_asset(P("hair", hair, hair + ".mhclo"), bm, asset_type="Hair", subdiv_levels=0)
    for c in clothes:
        HS.add_mhclo_asset(P("clothes", c, c + ".mhclo"), bm, asset_type="Clothes", subdiv_levels=0)
    rig = bm.parent
    rig.name = name + "_rig"
    for pb in rig.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    return bm, rig


# ------------------------------------------------------------------ đặt tư thế bằng hướng xương (toạ độ khung xương)
def _upd():
    bpy.context.view_layer.update()


def reset(rig):
    for pb in rig.pose.bones:
        pb.location = (0, 0, 0)
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.scale = (1, 1, 1)
    _upd()


def aim(rig, bone, d):
    """xoay xương để trục Y (đầu -> đuôi) chỉ theo hướng d, giữ nguyên độ xoắn"""
    _upd()
    pb = rig.pose.bones[bone]
    M = pb.matrix.copy()
    y = M.to_3x3().col[1].normalized()
    q = y.rotation_difference(Vector(d).normalized())
    R = (q.to_matrix() @ M.to_3x3()).to_4x4()
    R.translation = M.translation
    pb.matrix = R


def move(rig, bone, dv):
    _upd()
    pb = rig.pose.bones[bone]
    M = pb.matrix.copy()
    M.translation = M.translation + Vector(dv)
    pb.matrix = M


def hip_z(rig):
    return rig.data.bones["thigh_l"].head_local.z


def key_all(rig, f):
    for pb in rig.pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=f)
        pb.keyframe_insert("location", frame=f)


def new_action(rig, name):
    rig.animation_data_create()
    act = bpy.data.actions.new(name)
    rig.animation_data.action = act
    return act


def push_nla(rig, act, name):
    tr = rig.animation_data.nla_tracks.new()
    tr.name = name
    st = tr.strips.new(name, int(act.frame_range[0]), act)
    st.name = name
    rig.animation_data.action = None


def tu_the_ngoi(rig, seat, s_arms, head_dir, spine_lean=0.1):
    """ngồi trên ghế cao `seat` (mặt đệm), đùi nằm ngang, cẳng chân thẳng đứng"""
    move(rig, "pelvis", (0, 0.02, seat + 0.09 - hip_z(rig)))
    for b, k in (("spine_01", 0.4), ("spine_02", 0.8), ("spine_03", 1.0)):
        aim(rig, b, (0, -spine_lean * k, 1))
    for s, side in ((1, "l"), (-1, "r")):
        aim(rig, "thigh_" + side, (s * 0.06, -1, -0.02))
        aim(rig, "calf_" + side, (s * 0.02, -0.1, -1))
        aim(rig, "foot_" + side, (0, -1, -0.45))
        aim(rig, "ball_" + side, (0, -1, 0))
    s_arms(rig)
    aim(rig, "neck_01", (0, -0.2, 1))
    aim(rig, "head", head_dir)


def tay_go_phim(off_l=0.0, off_r=0.0):
    def f(rig):
        for s, side, off in ((1, "l", off_l), (-1, "r", off_r)):
            aim(rig, "upperarm_" + side, (s * 0.2, -0.5, -0.84))
            aim(rig, "lowerarm_" + side, (-s * 0.3, -0.95, 0.1 + off))
            aim(rig, "hand_" + side, (-s * 0.12, -0.98, -0.12 - off * 2))
    return f


def tay_dat_ban(rig):
    for s, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s * 0.25, -0.45, -0.85))
        aim(rig, "lowerarm_" + side, (-s * 0.36, -0.9, -0.24))
        aim(rig, "hand_" + side, (-s * 0.25, -0.95, -0.2))


def tay_buong(rig, sw=0.0):
    for s, side in ((1, "l"), (-1, "r")):
        c = sw * (1 if side == "l" else -1)
        aim(rig, "upperarm_" + side, (s * 0.12, -math.sin(c), -math.cos(c)))
        aim(rig, "lowerarm_" + side, (s * 0.04, -math.sin(c + 0.2), -math.cos(c + 0.2)))
        aim(rig, "hand_" + side, (s * 0.02, -math.sin(c + 0.15), -math.cos(c + 0.15)))


def anim_ngoi_go_phim(rig, seat=0.505):
    act = new_action(rig, "ngoi_go_phim")
    offs = [(0, 0), (0.05, -0.02), (-0.02, 0.05), (0.04, 0.0), (0, 0.04), (0.05, 0.02), (0, 0)]
    for i, (a, b) in enumerate(offs):
        reset(rig)
        tu_the_ngoi(rig, seat, tay_go_phim(a, b), (0, -0.35, 0.94), 0.12)
        key_all(rig, i * 4)
    push_nla(rig, act, "ngoi_go_phim")


def anim_giam_doc(rig, seat=0.545):
    for name, head in (("ngoi_cui", (0, -0.6, 0.8)), ("ngoi_ngang", (0, -0.05, 1))):
        act = new_action(rig, name)
        for f, br in ((0, 0.0), (24, 0.015), (48, 0.0)):   # thở nhẹ
            reset(rig)
            tu_the_ngoi(rig, seat, tay_dat_ban, head, 0.08 + br)
            key_all(rig, f)
        push_nla(rig, act, name)


def anim_dung(rig):
    act = new_action(rig, "dung")
    for f, br in ((0, 0.0), (36, 0.02), (72, 0.0)):
        reset(rig)
        aim(rig, "spine_03", (0, br, 1))
        tay_buong(rig, 0.05)
        aim(rig, "head", (0, 0.32, 1))   # hơi ngẩng lên nhìn người đối diện (cao hơn)
        key_all(rig, f)
    push_nla(rig, act, "dung")


def anim_di_bo(rig):
    act = new_action(rig, "di_bo")
    for f in range(0, 25, 3):
        p = 2 * math.pi * f / 24
        reset(rig)
        move(rig, "pelvis", (0, 0, 0.018 * math.cos(2 * p) - 0.01))
        for s, side, ph in ((1, "l", 0.0), (-1, "r", math.pi)):
            a = 0.42 * math.sin(p + ph)
            b = 0.08 + 0.75 * max(0.0, math.cos(p + ph))   # gập gối khi chân đưa về trước
            aim(rig, "thigh_" + side, (s * 0.02, -math.sin(a), -math.cos(a)))
            aim(rig, "calf_" + side, (s * 0.01, -math.sin(a - b), -math.cos(a - b)))
            aim(rig, "foot_" + side, (0, -1, -0.3 + 0.25 * max(0.0, -math.sin(p + ph))))
        tay_buong(rig, 0.3 * math.sin(p))
        aim(rig, "spine_03", (0.03 * math.sin(p), -0.03, 1))
        aim(rig, "head", (0, -0.04, 1))
        key_all(rig, f)
    push_nla(rig, act, "di_bo")


def xuat(name, rig, max_tex=1024):
    objs = [rig] + [o for o in SC.objects if o.parent == rig]
    for o in SC.objects:
        o.select_set(o in objs)
    bpy.context.view_layer.objects.active = rig
    # thu nhỏ texture cho game
    for o in objs:
        if o.type != 'MESH':
            continue
        for m in o.data.materials:
            if not m or not m.node_tree:
                continue
            for n in m.node_tree.nodes:
                if n.type == 'TEX_IMAGE' and n.image and max(n.image.size) > max_tex:
                    n.image.scale(max_tex, max_tex)
    reset(rig)
    path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=True, export_skins=True,
                              export_animations=True, export_animation_mode='NLA_TRACKS', export_yup=True,
                              export_image_format='AUTO', export_force_sampling=True)
    LOG.append("%s: %.1f MB" % (name, os.path.getsize(path) / 1e6))


NHAN_VAT = [
    # tên, giới (1 nam), tuổi, cân nặng, cao, da, tóc, quần áo, lông mày, mi, hoạt ảnh
    ("nv_nam_a", 1.0, 0.5, 0.5, 0.45, "young_asian_male", "short04", ["male_casualsuit01", "shoes04"], "eyebrow001", "eyelashes01", "ngoi"),
    ("nv_nam_b", 1.0, 0.55, 0.6, 0.4, "young_asian_male", "short02", ["male_casualsuit03", "shoes03"], "eyebrow003", "eyelashes01", "ngoi"),
    ("nv_nu_a", 0.0, 0.5, 0.45, 0.42, "young_asian_female", "bob01", ["female_elegantsuit01", "shoes03"], "eyebrow010", "eyelashes02", "ngoi"),
    ("nv_nu_b", 0.0, 0.45, 0.4, 0.4, "young_asian_female", "ponytail01", ["female_elegantsuit01", "shoes04"], "eyebrow011", "eyelashes02", "ngoi"),
    ("linh", 0.0, 0.42, 0.42, 0.45, "young_asian_female", "long01", ["female_elegantsuit01", "shoes03"], "eyebrow010", "eyelashes03", "linh"),
    ("giam_doc", 1.0, 0.78, 0.68, 0.42, "middleage_asian_male", "short01", ["male_elegantsuit01", "shoes04"], "eyebrow005", "eyelashes01", "giam_doc"),
]

CHI = globals().get("CHI_TAO")   # đặt CHI_TAO = ["linh"] để chỉ tạo vài nhân vật
for (name, g, age, w, h, skin, hair, clothes, brow, lashes, kind) in NHAN_VAT:
    if CHI and name not in CHI:
        continue
    bm, rig = tao_nguoi(name, macro(g, age, w, h), skin, hair, clothes, brow, lashes)
    if kind == "ngoi":
        anim_ngoi_go_phim(rig)
    elif kind == "giam_doc":
        anim_giam_doc(rig)
    else:
        anim_dung(rig)
        anim_di_bo(rig)
    xuat(name, rig)

_WIN.scene = _OLD
result = {"log": LOG}
