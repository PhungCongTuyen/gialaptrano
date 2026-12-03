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
from mathutils import Vector, Matrix, Euler

try:
    OUT
except NameError:
    OUT = "E:/gialaptrano/models/nguoi"
os.makedirs(OUT, exist_ok=True)
MP = "bl_ext.user_default.mpfb.services."
HS = importlib.import_module(MP + "humanservice").HumanService
TS = importlib.import_module(MP + "targetservice").TargetService
FS = importlib.import_module(MP + "faceservice").FaceService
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


TDIR = importlib.import_module("bl_ext.user_default.mpfb.services.locationservice").LocationService.get_mpfb_data("targets")

# khuôn mặt: nét châu Á ưa nhìn (mắt to hơn chút, mũi thon, nữ cằm thon, nam hàm vuông nhẹ)
MAT_NU = {"eyes/l-eye-scale-incr": 0.3, "eyes/r-eye-scale-incr": 0.3, "nose/nose-scale-horiz-decr": 0.25,
          "nose/nose-point-width-decr": 0.35, "nose/nose-flaring-decr": 0.3, "chin/chin-width-decr": 0.35,
          "head/head-oval": 0.45, "cheek/l-cheek-volume-decr": 0.2, "cheek/r-cheek-volume-decr": 0.2,
          "mouth/mouth-upperlip-volume-incr": 0.15, "mouth/mouth-lowerlip-volume-incr": 0.2,
          "mouth/mouth-scale-horiz-decr": 0.1, "eyebrows/eyebrows-trans-up": 0.15}
MAT_NAM = {"eyes/l-eye-scale-incr": 0.12, "eyes/r-eye-scale-incr": 0.12, "nose/nose-scale-horiz-decr": 0.12,
           "nose/nose-flaring-decr": 0.15, "head/head-square": 0.3, "chin/chin-prominent-incr": 0.15,
           "mouth/mouth-scale-horiz-decr": 0.05}


def _nap_mat(bm, base, extra, seed):
    import random as _r
    rr = _r.Random(seed)
    vals = dict(base)
    for k, v in extra.items():
        vals[k] = vals.get(k, 0.0) + v
    # biến thể nhỏ để mỗi người một khuôn mặt
    for k in ("nose/nose-scale-vert-incr", "mouth/mouth-scale-vert-incr", "head/head-scale-horiz-decr",
              "chin/chin-height-decr", "eyes/l-eye-trans-up", "eyes/r-eye-trans-up", "nose/nose-trans-up"):
        vals[k] = vals.get(k, 0.0) + rr.uniform(0.0, 0.35)
    for k, v in vals.items():
        f = os.path.join(TDIR, k + ".target.gz")
        if v > 0.001 and os.path.exists(f):
            TS.load_target(bm, f, weight=min(v, 1.0), name=k.split("/")[-1])


def _mat_na_quan_ao(rig, ob, female):
    """màu đỉnh R = 1 phần áo (trên eo), 0 phần quần/váy: Godot tô màu áo, quần riêng"""
    me = ob.data
    hz = rig.data.bones["thigh_l"].head_local.z
    mw = ob.matrix_world
    eo = (rig.matrix_world @ Vector((0, 0, hz))).z + (0.1 if female else 0.115)
    a = me.color_attributes.new("mau", 'BYTE_COLOR', 'POINT')
    for i, v in enumerate(me.vertices):
        z = (mw @ v.co).z
        t = max(0.0, min(1.0, (z - eo) / 0.03 + 0.5))
        a.data[i].color = (t, t, t, 1.0)
    me.color_attributes.active_color = a
    me.color_attributes.render_color_index = me.color_attributes.find("mau")


def tao_nguoi(name, mac, skin, hair, clothes, brow="eyebrow001", lashes="eyelashes01", mat_extra=None, seed=0, mat_day_du=True):
    for o in list(SC.objects):
        bpy.data.objects.remove(o)
    bm = HS.create_human(macro_detail_dict=mac, feet_on_ground=True, scale=0.1)
    bm.name = name
    _nap_mat(bm, MAT_NU if mac["gender"] < 0.5 else MAT_NAM, mat_extra or {}, seed)
    TS.bake_targets(bm)          # gộp các khối hình dáng vào lưới gốc (không xuất thành blend shape)
    HS.add_builtin_rig(bm, "game_engine")
    HS.set_character_skin(P("skins", skin, skin + ".mhmat"), bm, skin_type="GAMEENGINE")
    HS.add_mhclo_asset(P("eyes", "low-poly", "low-poly.mhclo"), bm, asset_type="Eyes", subdiv_levels=0)
    HS.add_mhclo_asset(P("eyebrows", brow, brow + ".mhclo"), bm, asset_type="Eyebrows", subdiv_levels=0)
    HS.add_mhclo_asset(P("eyelashes", lashes, lashes + ".mhclo"), bm, asset_type="Eyelashes", subdiv_levels=0)
    HS.add_mhclo_asset(P("teeth", "teeth_base", "teeth_base.mhclo"), bm, asset_type="Teeth", subdiv_levels=0)
    HS.add_mhclo_asset(P("tongue", "tongue01", "tongue01.mhclo"), bm, asset_type="Tongue", subdiv_levels=0)
    if hair:
        HS.add_mhclo_asset(P("hair", hair, hair + ".mhclo"), bm, asset_type="Hair", subdiv_levels=0)
    for c in clothes:
        HS.add_mhclo_asset(P("clothes", c, c + ".mhclo"), bm, asset_type="Clothes", subdiv_levels=0)
    rig = bm.parent
    rig.name = name + "_rig"
    co = TOC_CO.get(name, 1.0)
    if hair and co != 1.0:
        # thu nhỏ khối tóc quanh tâm đầu (tóc xoăn uốn ngắn của các bà từ tóc afro)
        _upd()
        hb = rig.data.bones["head"]
        c = rig.matrix_world @ ((hb.head_local + hb.tail_local) / 2)
        for o in SC.objects:
            if o.parent == rig and o.type == 'MESH' and hair in o.name:
                mw = o.matrix_world
                mi = mw.inverted()
                for v in o.data.vertices:
                    w = mw @ v.co
                    d = w - c
                    v.co = mi @ (c + Vector((d.x * co, d.y * co, d.z * co * 0.92)))
    for o in SC.objects:
        if o.parent == rig and o.type == 'MESH' and any(c in o.name for c in clothes if not c.startswith("shoes")):
            _mat_na_quan_ao(rig, o, mac["gender"] < 0.5)
    bieu_cam(bm, mat_day_du)
    for pb in rig.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    return bm, rig


# ------------------------------------------------------------------ khuôn mặt: blend shape kiểu ARKit (gói faceunits01, CC0)
GIU_MAT = ["jawOpen", "mouthClose", "mouthFunnel", "mouthPucker", "mouthSmileLeft", "mouthSmileRight",
           "mouthFrownLeft", "mouthFrownRight", "mouthStretchLeft", "mouthStretchRight", "mouthLowerDownLeft",
           "mouthLowerDownRight", "mouthUpperUpLeft", "mouthUpperUpRight", "mouthPressLeft", "mouthPressRight",
           "mouthRollLower", "mouthShrugUpper", "cheekSquintLeft", "cheekSquintRight"]
GIU_MAT_MAT = ["eyeBlinkLeft", "eyeBlinkRight", "eyeSquintLeft", "eyeSquintRight", "eyeWideLeft", "eyeWideRight",
               "browDownLeft", "browDownRight", "browInnerUp", "browOuterUpLeft", "browOuterUpRight"]


def _xoa_dinh_bi_che(bm):
    """xoá hẳn các đỉnh bị modifier Mask ẩn (khung phụ, da dưới quần áo) để giữ được blend shape khi xuất"""
    import bmesh
    me = bm.data
    masks = [m for m in bm.modifiers if m.type == 'MASK' and m.vertex_group]
    if not masks:
        return
    rules = [(bm.vertex_groups[m.vertex_group].index, m.invert_vertex_group) for m in masks if m.vertex_group in bm.vertex_groups]
    b = bmesh.new()
    b.from_mesh(me)
    dl = b.verts.layers.deform.active
    kill = []
    for v in b.verts:
        d = v[dl] if dl else {}
        for gi, inv in rules:
            inside = d.get(gi, 0.0) > 0.0
            if inside == inv:          # giữ nhóm (không đảo) -> xoá đỉnh ngoài nhóm; đảo -> xoá đỉnh trong nhóm
                kill.append(v)
                break
    bmesh.ops.delete(b, geom=kill, context='VERTS')
    b.to_mesh(me)
    b.free()
    for m in masks:
        bm.modifiers.remove(m)


def _chuyen_shape_key(body, ob, keys):
    """tạo blend shape cho lông mày/mi theo da mặt bằng Surface Deform"""
    if ob is None:
        return
    md = ob.modifiers.new("SD", 'SURFACE_DEFORM')
    md.target = body
    ob.modifiers.move(len(ob.modifiers) - 1, 0)
    with bpy.context.temp_override(object=ob, active_object=ob, selected_objects=[ob]):
        bpy.ops.object.surfacedeform_bind(modifier="SD")
    arm = [m for m in ob.modifiers if m.type == 'ARMATURE']
    for m in arm:
        m.show_viewport = False
    if ob.data.shape_keys is None:
        ob.shape_key_add(name="Basis")
    kb = body.data.shape_keys.key_blocks
    for k in keys:
        if k not in kb:
            continue
        kb[k].value = 1.0
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        ev = ob.evaluated_get(dg)
        co = [v.co.copy() for v in ev.data.vertices]
        kb[k].value = 0.0
        sk = ob.shape_key_add(name=k, from_mix=False)
        for i, c in enumerate(co):
            sk.data[i].co = c
    for m in arm:
        m.show_viewport = True
    ob.modifiers.remove(md)
    bpy.context.view_layer.update()


def _rang_theo_ham(body, ob, keys, la_luoi):
    """răng dưới / lưỡi dịch theo hàm như vật cứng (Surface Deform làm răng bị kéo dãn)"""
    vs = ob.data.vertices
    zs = [v.co.z for v in vs]
    mid = (min(zs) + max(zs)) / 2.0
    duoi = [i for i, v in enumerate(vs) if la_luoi or v.co.z < mid]
    if not duoi:
        return
    c = Vector((0, 0, 0))
    for i in duoi:
        c += vs[i].co
    c /= len(duoi)
    kb = body.data.shape_keys.key_blocks
    base = kb["Basis"].data
    gan = [i for i, d in enumerate(base) if (d.co - c).length < 0.045 and d.co.z < c.z + 0.01]
    if ob.data.shape_keys is None:
        ob.shape_key_add(name="Basis")
    for k in keys:
        if k not in kb or not gan:
            continue
        dv = Vector((0, 0, 0))
        for i in gan:
            dv += kb[k].data[i].co - base[i].co
        dv /= len(gan)
        sk = ob.shape_key_add(name=k, from_mix=False)
        for i in duoi:
            sk.data[i].co = vs[i].co + dv * (0.85 if la_luoi else 1.0)


GIU_NV = ["jawOpen", "mouthClose", "mouthSmileLeft", "mouthSmileRight", "eyeBlinkLeft", "eyeBlinkRight",
          "eyeSquintLeft", "eyeSquintRight", "browInnerUp"]


def bieu_cam(bm, day_du=True):
    FS.load_targets(bm, load_microsoft_visemes=False, load_meta_visemes=False, load_arkit_faceunits=True)
    keep = set((GIU_MAT + GIU_MAT_MAT) if day_du else GIU_NV) | {"Basis"}
    for kbk in list(bm.data.shape_keys.key_blocks):
        if kbk.name not in keep:
            bm.shape_key_remove(kbk)
    _xoa_dinh_bi_che(bm)
    for o in SC.objects:
        if o.parent == bm.parent and o != bm and ("eyebrow" in o.name or "eyelash" in o.name):
            _chuyen_shape_key(bm, o, [k for k in GIU_MAT_MAT if k in keep])
        elif o.parent == bm.parent and ("teeth" in o.name or "tongue" in o.name):
            _rang_theo_ham(bm, o, ["jawOpen", "mouthLowerDownLeft", "mouthLowerDownRight"], "tongue" in o.name)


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


def rotz(rig, bone, ang):
    """xoay xương quanh trục đứng (toạ độ khung xương) tại đầu xương"""
    _upd()
    pb = rig.pose.bones[bone]
    M = pb.matrix.copy()
    R = Matrix.Rotation(ang, 3, 'Z') @ M.to_3x3()
    N = R.to_4x4()
    N.translation = M.translation
    pb.matrix = N


def hip_z(rig):
    return rig.data.bones["thigh_l"].head_local.z


_ACT = {}


def key_all(rig, f):
    """chèn khoá cho tư thế hiện tại. Khi dựng tư thế, khung xương KHÔNG gắn action và tắt NLA,
    nếu không mỗi lần cập nhật depsgraph hoạt ảnh sẽ ghi đè lên tư thế đang dựng."""
    ad = rig.animation_data
    ad.action = _ACT[rig.name]
    for pb in rig.pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=f)
        pb.keyframe_insert("location", frame=f)
    ad.action = None


def new_action(rig, name):
    ad = rig.animation_data_create()
    act = bpy.data.actions.new(name)
    ad.action = None
    ad.use_nla = False
    _ACT[rig.name] = act
    return act


def push_nla(rig, act, name):
    ad = rig.animation_data
    tr = ad.nla_tracks.new()
    tr.name = name
    st = tr.strips.new(name, int(act.frame_range[0]), act)
    st.name = name
    st.extrapolation = 'NOTHING'
    ad.action = None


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


def ngon_tay(rig, curl=0.35, cai=0.2):
    """ngón tay hơi co tự nhiên (không duỗi thẳng cứng)"""
    for pb in rig.pose.bones:
        n = pb.name
        if any(n.startswith(f) for f in ("index_", "middle_", "ring_", "pinky_")):
            k = 1.0 + 0.25 * ("pinky" in n) + 0.12 * ("ring" in n)
            pb.rotation_quaternion = Euler((curl * k, 0, 0)).to_quaternion()
        elif n.startswith("thumb_"):
            pb.rotation_quaternion = Euler((cai, 0, 0)).to_quaternion()
    _upd()


def _ease(t):
    return t * t * (3 - 2 * t)


def _lerp3(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def tho(f, chu_ky=96, bien=0.012):
    """nhịp thở: độ ngả thêm của lưng theo khung hình"""
    return bien * math.sin(2 * math.pi * f / chu_ky)


SEAT = 0.505


def _ngoi(rig, arms, head, lean, f, curl=0.35):
    reset(rig)
    tu_the_ngoi(rig, SEAT, arms, head, lean + tho(f))
    ngon_tay(rig, curl)


def anim_ngoi_go_phim(rig):
    """gõ phím 6 giây: hai tay nhấp nhô lệch nhịp, đầu nhìn màn hình, có lúc liếc xuống bàn phím"""
    act = new_action(rig, "ngoi_go_phim")
    import random as _r
    rr = _r.Random(sum(ord(c) for c in rig.name))
    for f in range(0, 145, 6):
        a, b = (0.0, 0.0) if f in (0, 144) else (rr.uniform(-0.03, 0.06), rr.uniform(-0.03, 0.06))
        nhin = 0.0 if not (66 <= f <= 90) else 1.0
        head = (0.03 * math.sin(f / 23.0), -0.33 - 0.3 * nhin, 0.94 - 0.15 * nhin)
        _ngoi(rig, tay_go_phim(a, b), head, 0.13, f, 0.3)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_go_phim")


def tay_chuot(dx=0.0, dy=0.0):
    def f(rig):
        tay_go_phim(0.02, 0.0)(rig)
        aim(rig, "upperarm_r", (-0.38, -0.42, -0.82))
        aim(rig, "lowerarm_r", (-0.08 + dx, -0.98, 0.04 + dy))
        aim(rig, "hand_r", (-0.05 + dx * 0.5, -0.97, -0.2))
        aim(rig, "lowerarm_l", (0.38, -0.9, -0.02))
        aim(rig, "hand_l", (0.3, -0.92, -0.25))
    return f


def anim_ngoi_chuot(rig):
    """dùng chuột 6 giây: tay phải rê chuột từng nhịp, tay trái đặt bàn, người hơi chồm tới màn hình"""
    act = new_action(rig, "ngoi_chuot")
    pts = [(0, 0), (0.03, 0.01), (0.03, 0.01), (-0.02, 0.0), (0.0, -0.01), (0.04, 0.0), (0.04, 0.0), (0.01, 0.01), (0, 0)]
    for i, (dx, dy) in enumerate(pts):
        f = i * 18
        head = (-0.02 + 0.04 * math.sin(f / 30.0), -0.28, 0.96)
        _ngoi(rig, tay_chuot(dx, dy), head, 0.18, f, 0.45)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_chuot")


def tay_tua(rig):
    """cẳng tay gác lên tay vịn ghế"""
    for s_, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s_ * 0.16, 0.12, -1))
        aim(rig, "lowerarm_" + side, (s_ * 0.06, -1, -0.03))
        aim(rig, "hand_" + side, (s_ * 0.02, -1, -0.3))


def anim_ngoi_doc(rig):
    """ngả lưng đọc màn hình 8 giây, gật gù nhẹ"""
    act = new_action(rig, "ngoi_doc")
    for f in range(0, 193, 16):
        head = (0.04 * math.sin(f / 40.0), -0.18 - 0.06 * math.sin(f / 25.0), 1)
        _ngoi(rig, tay_tua, head, -0.06, f, 0.5)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_doc")


def tay_chong_cam(rig):
    tay_go_phim(0.0, 0.0)(rig)
    aim(rig, "lowerarm_l", (0.45, -0.88, -0.05))
    aim(rig, "hand_l", (0.35, -0.9, -0.2))
    aim(rig, "upperarm_r", (-0.22, -0.6, -0.77))
    aim(rig, "lowerarm_r", (0.22, 0.32, 0.92))
    aim(rig, "hand_r", (0.18, 0.15, 0.97))


def anim_ngoi_nghi(rig):
    """chống cằm suy nghĩ 6 giây"""
    act = new_action(rig, "ngoi_nghi")
    for f in range(0, 145, 24):
        head = (0.08 + 0.03 * math.sin(f / 20.0), -0.32, 0.94)
        _ngoi(rig, tay_chong_cam, head, 0.2, f, 0.55)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_nghi")


def anim_ngoi_vuon_vai(rig):
    """vươn vai 5 giây (chạy một lần rồi quay lại gõ phím)"""
    act = new_action(rig, "ngoi_vuon_vai")
    def len_(rig):
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "upperarm_" + side, (s_ * 0.22, 0.02, 1))
            aim(rig, "lowerarm_" + side, (-s_ * 0.42, 0.04, 0.9))
            aim(rig, "hand_" + side, (-s_ * 0.7, 0.0, 0.7))
    def nua(rig):
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "upperarm_" + side, (s_ * 0.6, -0.2, 0.2))
            aim(rig, "lowerarm_" + side, (s_ * 0.1, -0.3, 0.95))
            aim(rig, "hand_" + side, (0, -0.2, 1))
    seq = [(0, tay_go_phim(0, 0), (0, -0.33, 0.94), 0.13, 0.3),
           (14, nua, (0, -0.1, 1), 0.05, 0.3),
           (30, len_, (0, 0.28, 1), -0.14, 0.15),
           (60, len_, (0, 0.32, 1), -0.16, 0.15),
           (76, nua, (0, 0.0, 1), -0.02, 0.4),
           (96, tay_tua, (0, -0.2, 1), 0.0, 0.5),
           (120, tay_go_phim(0, 0), (0, -0.33, 0.94), 0.13, 0.3)]
    for f, arms, head, lean, curl in seq:
        reset(rig)
        tu_the_ngoi(rig, SEAT, arms, head, lean)
        ngon_tay(rig, curl)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_vuon_vai")


# ------------------------------------------------------------------ giám đốc (ghế cao hơn)
SEAT_GD = 0.545


def tay_dan(rig):
    """hai tay đan vào nhau trên bàn"""
    for s_, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s_ * 0.28, -0.45, -0.85))
        aim(rig, "lowerarm_" + side, (-s_ * 0.55, -0.83, -0.08))
        aim(rig, "hand_" + side, (-s_ * 0.62, -0.75, -0.12))


def _gd(rig, arms, head, lean, f, curl=0.45):
    reset(rig)
    tu_the_ngoi(rig, SEAT_GD, arms, head, lean + tho(f, 110, 0.01))
    ngon_tay(rig, curl)


def anim_giam_doc(rig):
    # cúi đọc giấy 8 giây, giữa chừng lật trang
    act = new_action(rig, "ngoi_cui")
    for f in range(0, 193, 12):
        lat = math.sin(math.pi * min(1.0, max(0.0, (f - 108) / 36.0))) if 108 <= f <= 144 else 0.0
        def arms(rig, lat=lat):
            tay_dat_ban(rig)
            if lat > 0:
                aim(rig, "lowerarm_r", _lerp3((0.36, -0.9, -0.24), (0.75, -0.62, -0.1), lat))
                aim(rig, "hand_r", _lerp3((0.25, -0.95, -0.2), (0.85, -0.45, 0.1), lat))
        head = (0.05 * math.sin(f / 31.0) - 0.08 * lat, -0.62, 0.78)
        _gd(rig, arms, head, 0.1, f)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_cui")
    # ngồi thẳng, hai tay đan trên bàn, nghe/nhìn người đối diện
    act = new_action(rig, "ngoi_ngang")
    for f in range(0, 145, 24):
        head = (0.02 * math.sin(f / 19.0), -0.05 + 0.02 * math.sin(f / 27.0), 1)
        _gd(rig, tay_dan, head, 0.06, f, 0.6)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_ngang")


def anim_giam_doc_noi(rig):
    """vừa nói vừa ra hiệu: tay phải mở lòng bàn tay nhấn nhá, tay trái đặt bàn; đầu gật theo câu (6 giây)"""
    act = new_action(rig, "noi")
    keys = [  # khung, cẳng tay phải, bàn tay phải, đầu, cẳng tay trái
        (0, (0.5, -0.85, -0.1), (0.55, -0.8, -0.12), (0, -0.05, 1), (-0.5, -0.85, -0.1)),
        (18, (0.2, -0.85, 0.42), (0.05, -0.75, 0.6), (0.03, -0.1, 1), (-0.5, -0.85, -0.1)),
        (34, (0.08, -0.9, 0.3), (-0.12, -0.85, 0.45), (0, 0.0, 1), (-0.45, -0.87, -0.12)),
        (52, (0.25, -0.8, 0.45), (0.3, -0.75, 0.55), (-0.03, -0.12, 1), (-0.4, -0.9, -0.12)),
        (70, (0.15, -0.9, 0.25), (0.05, -0.92, 0.3), (0, -0.04, 1), (-0.45, -0.87, -0.12)),
        (92, (0.3, -0.85, 0.35), (0.25, -0.8, 0.4), (0.02, -0.1, 1), (-0.5, -0.85, -0.1)),
        (118, (0.5, -0.85, -0.1), (0.55, -0.8, -0.12), (0, -0.05, 1), (-0.5, -0.85, -0.1)),
        (144, (0.5, -0.85, -0.1), (0.55, -0.8, -0.12), (0, -0.05, 1), (-0.5, -0.85, -0.1)),
    ]
    for f, la, ha, hd, ll in keys:
        def arms(rig, la=la, ha=ha, ll=ll):
            tay_dan(rig)
            aim(rig, "upperarm_r", (-0.32, -0.55, -0.77))
            aim(rig, "lowerarm_r", (-la[0], la[1], la[2]))
            aim(rig, "hand_r", (-ha[0], ha[1], ha[2]))
            aim(rig, "lowerarm_l", (-ll[0], ll[1], ll[2]))
        _gd(rig, arms, hd, 0.06, f, 0.3)
        key_all(rig, f)
    push_nla(rig, act, "noi")
    # mời ngồi: đưa tay phải chỉ về ghế khách (2,5 giây, một lần)
    act = new_action(rig, "moi_ngoi")
    for f, t in ((0, 0.0), (16, 1.0), (40, 1.0), (60, 0.0)):
        def arms(rig, t=t):
            tay_dan(rig)
            if t > 0:
                aim(rig, "upperarm_r", _lerp3((-0.28, -0.45, -0.85), (-0.45, -0.72, -0.5), t))
                aim(rig, "lowerarm_r", _lerp3((0.55, -0.83, -0.08), (-0.35, -0.93, 0.05), t))
                aim(rig, "hand_r", _lerp3((0.62, -0.75, -0.12), (-0.45, -0.88, 0.0), t))
        _gd(rig, arms, (-0.05 * t, -0.05, 1), 0.06, f, 0.25)
        key_all(rig, f)
    push_nla(rig, act, "moi_ngoi")
    # đẩy tờ giấy qua bàn về phía mình (3 giây, một lần)
    act = new_action(rig, "day_giay")
    seq = [(0, 0.0, 0.0), (14, 0.6, 0.0), (24, 1.0, 0.0), (44, 1.0, 1.0), (54, 0.8, 1.0), (72, 0.0, 0.0)]
    for f, reach, push in seq:
        def arms(rig, reach=reach, push=push):
            tay_dan(rig)
            if reach > 0:
                aim(rig, "upperarm_r", _lerp3((-0.28, -0.45, -0.85), (-0.15, -0.72 - 0.15 * push, -0.68 + 0.2 * push), reach))
                aim(rig, "lowerarm_r", _lerp3((0.55, -0.83, -0.08), (0.08, -0.98, -0.18 + 0.1 * push), reach))
                aim(rig, "hand_r", _lerp3((0.62, -0.75, -0.12), (0.05, -0.95, -0.3), reach))
        _gd(rig, arms, (0, -0.35 + 0.1 * push, 0.94), 0.06 + 0.22 * reach * (0.5 + 0.5 * push), f, 0.15)
        key_all(rig, f)
    push_nla(rig, act, "day_giay")


# ------------------------------------------------------------------ Linh đứng
def tay_dan_truoc(rig):
    """hai tay đan nhẹ trước bụng"""
    for s_, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s_ * 0.1, -0.22, -1))
        aim(rig, "lowerarm_" + side, (-s_ * 0.55, -0.72, -0.35))
        aim(rig, "hand_" + side, (-s_ * 0.75, -0.45, -0.45))


def _dung(rig, f, sway, arms, head, curl=0.4):
    reset(rig)
    # dồn trọng tâm sang một chân: hông lệch và nghiêng nhẹ, chân trụ thẳng, chân kia chùng gối
    move(rig, "pelvis", (0.022 * sway, 0, -0.004 * abs(sway)))
    rotz(rig, "pelvis", 0.04 * sway)
    for s_, side in ((1, "l"), (-1, "r")):
        tru = max(0.0, s_ * sway)
        aim(rig, "thigh_" + side, (s_ * 0.04 - 0.02 * sway, -0.03 + 0.05 * (1 - tru) * abs(sway), -1))
        aim(rig, "calf_" + side, (s_ * 0.02, 0.06 * (1 - tru) * abs(sway), -1))
        aim(rig, "foot_" + side, (s_ * 0.06, -1, -0.42))
    aim(rig, "spine_01", (-0.02 * sway, 0, 1))
    aim(rig, "spine_03", (0.015 * sway, tho(f, 90, 0.015), 1))
    arms(rig)
    aim(rig, "neck_01", (0, -0.05, 1))
    aim(rig, "head", head)
    ngon_tay(rig, curl)


def tay_sau_lung(rig):
    """chắp tay sau lưng (bảo vệ đứng gác)"""
    for s_, side in ((1, "l"), (-1, "r")):
        aim(rig, "upperarm_" + side, (s_ * 0.14, 0.28, -0.95))
        aim(rig, "lowerarm_" + side, (-s_ * 0.62, 0.55, -0.3))
        aim(rig, "hand_" + side, (-s_ * 0.75, 0.4, -0.35))


def tay_buong_tu_nhien(rig):
    tay_buong(rig, 0.05)


TAY_DUNG = {"dan_truoc": tay_dan_truoc, "sau_lung": tay_sau_lung, "buong": tay_buong_tu_nhien}


def anim_dung(rig, tay="dan_truoc", cui=0.0):
    """đứng chờ 8 giây, dồn trọng tâm qua lại; cui > 0: lưng hơi còng (người già)"""
    act = new_action(rig, "dung")
    arms = TAY_DUNG[tay]
    for f in range(0, 193, 16):
        sway = math.sin(2 * math.pi * f / 192)
        head = (0.04 * math.sin(f / 29.0), 0.3 + 0.03 * math.sin(f / 17.0) - cui * 0.5, 1)
        _dung(rig, f, sway, arms, head, 0.45)
        if cui > 0:
            aim(rig, "spine_02", (0, -cui, 1))
            aim(rig, "spine_03", (0, -cui * 1.3, 1))
            aim(rig, "neck_01", (0, -cui * 0.4, 1))
            aim(rig, "head", head)
        key_all(rig, f)
    push_nla(rig, act, "dung")


def anim_chi_tay(rig):
    """chủ nợ quát: tay phải chỉ thẳng vào mặt người đối diện, nhấn nhịp, ngực ưỡn, đầu hất (4 giây)"""
    act = new_action(rig, "dung_noi")
    for f in range(0, 97, 8):
        g = 0.5 + 0.5 * math.sin(2 * math.pi * f / 24)
        def arms(rig, g=g):
            tay_buong(rig, 0.05)
            aim(rig, "upperarm_r", (-0.2, -0.75, -0.25 + 0.1 * g))
            aim(rig, "lowerarm_r", (-0.02, -1, 0.1 + 0.12 * g))
            aim(rig, "hand_r", (0.0, -1, 0.1 + 0.1 * g))
            aim(rig, "upperarm_l", (0.25, 0.05, -1))
            aim(rig, "lowerarm_l", (0.15, -0.6, -0.3))
            aim(rig, "hand_l", (0.05, -0.7, -0.4))
        head = (0.03 * math.sin(f / 9.0), 0.38 - 0.05 * g, 1)
        _dung(rig, f, 0.3 * math.sin(2 * math.pi * f / 96), arms, head, 0.5)
        # ngón trỏ duỗi thẳng để chỉ
        for pb in rig.pose.bones:
            if pb.name.startswith("index_") and pb.name.endswith("_r"):
                pb.rotation_quaternion = Euler((0.0, 0, 0)).to_quaternion()
        _upd()
        key_all(rig, f)
    push_nla(rig, act, "dung_noi")


def anim_nam_ngu(rig):
    """nằm ngửa ngủ (Godot xoay cả người nằm xuống giường): tay xuôi hơi co, chân duỗi, thở chậm"""
    act = new_action(rig, "nam_ngu")
    for f in range(0, 145, 24):
        reset(rig)
        b = 0.02 * math.sin(2 * math.pi * f / 144)
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "thigh_" + side, (s_ * 0.08, 0.0, -1))
            aim(rig, "calf_" + side, (s_ * 0.06, 0.04, -1))
            aim(rig, "foot_" + side, (s_ * 0.25, -0.4, -1))
            aim(rig, "upperarm_" + side, (s_ * 0.22, 0.04, -1))
            aim(rig, "lowerarm_" + side, (s_ * 0.05, -0.45, -0.9))
            aim(rig, "hand_" + side, (-s_ * 0.1, -0.5, -0.85))
        aim(rig, "spine_03", (0, b, 1))
        aim(rig, "head", (0.25, 0.05, 1))
        ngon_tay(rig, 0.6)
        key_all(rig, f)
    push_nla(rig, act, "nam_ngu")


def anim_dung_noi(rig):
    """Linh đứng nói: tay phải đưa lên nhấn nhá ngang eo, tay trái buông nhẹ (4 giây)"""
    act = new_action(rig, "dung_noi")
    for f in range(0, 97, 8):
        g = 0.5 + 0.5 * math.sin(2 * math.pi * f / 48)
        sway = 0.4 * math.sin(2 * math.pi * f / 96)
        def arms(rig, g=g):
            tay_dan_truoc(rig)
            aim(rig, "upperarm_l", (0.12, -0.05, -1))
            aim(rig, "lowerarm_l", (0.05, -0.25, -1))
            aim(rig, "hand_l", (0.02, -0.2, -1))
            aim(rig, "upperarm_r", (-0.22, -0.3, -0.93))
            aim(rig, "lowerarm_r", (0.05, -0.95, 0.15 + 0.25 * g))
            aim(rig, "hand_r", (-0.25, -0.85, 0.25 + 0.3 * g))
        head = (0.05 * math.sin(f / 13.0), 0.3 - 0.04 * g, 1)
        _dung(rig, f, sway, arms, head, 0.25)
        key_all(rig, f)
    push_nla(rig, act, "dung_noi")


def anim_di_bo(rig, nu=False):
    """chu kỳ đi bộ 1 giây (2 bước, ~1,3 m/s), dáng người thẳng lưng (đo trên khung xương, xem tests/di_bo_do):
    - bước đều trước / sau hông (gót chạm đất ~+0,3 m trước hông, mũi chân rời đất ~-0,3 m sau hông)
    - gối gập nhiều nhất ngay sau khi nhấc chân (đùi còn ở sau), duỗi thẳng trước khi gót chạm đất: chân đưa
      ra trước chứ không lê phía sau
    - hai bàn chân gần như trên một đường (cách nhau ~10 cm), đùi khép vào trong, không dạng háng
    - hông cao nhất lúc hai chân lướt qua nhau; thân thẳng, đầu nhìn thẳng
    - tay buông sát thân, vung ngược chân từ vai, khuỷu chỉ hơi gập"""
    act = new_action(rig, "di_bo")
    A = 0.36            # biên độ đùi (rad)
    LECH = 0.05         # đùi lệch về trước một chút: bước cân hai phía hông
    for f in range(0, 25, 2):
        p = 2 * math.pi * f / 24
        reset(rig)
        move(rig, "pelvis", (0, 0, -0.008 + 0.01 * math.cos(2 * p)))
        rotz(rig, "pelvis", 0.06 * math.sin(p))
        for s_, side, ph in ((1, "l", 0.0), (-1, "r", math.pi)):
            q = p + ph
            a = A * math.sin(q) + LECH              # >0: đùi ở phía trước
            # gối: đỉnh ~0,85 rad sớm trong pha lướt (đùi còn ở sau), duỗi gần thẳng khi gót sắp chạm đất
            b = 0.04 + 0.66 * max(0.0, math.cos(q + 0.4)) ** 2
            b += 0.1 * max(0.0, -math.cos(q)) * max(0.0, math.sin(q))     # chùng gối nhẹ khi gót vừa chạm
            aim(rig, "thigh_" + side, (-s_ * 0.075, -math.sin(a), -math.cos(a)))   # khép đùi vào trong
            aim(rig, "calf_" + side, (-s_ * 0.03, -math.sin(a - b), -math.cos(a - b)))
            lui = max(0.0, math.cos(q))
            sau = max(0.0, -(a - LECH) / A)
            truoc = max(0.0, (a - LECH) / A) * (1.0 - lui)
            fp = 0.42 - 0.35 * truoc + 0.5 * sau * (1.0 - lui) + 0.22 * lui
            aim(rig, "foot_" + side, (0, -1, -fp))
            aim(rig, "ball_" + side, (0, -1, 0.15 * sau * (1.0 - lui)))
        rotz(rig, "spine_03", -0.08 * math.sin(p))
        # nữ: khung xương MPFB nữ vốn hơi ngả sau (lúc đứng đầu ở sau hông) nên lưng dựng ít hơn nam,
        # nếu không sẽ trông ngửa người ra sau khi đi
        k = 0.045 if nu else 0.0
        aim(rig, "spine_01", (0, 0.05 - k, 1))
        aim(rig, "spine_02", (0, 0.06 - k, 1))
        aim(rig, "spine_03", (0, 0.05 - k, 1))
        for s_, side in ((1, "l"), (-1, "r")):
            c = -0.23 * math.sin(p) * s_ - 0.03 + (0.12 if nu else 0.0)   # tay trái vung ngược chân trái (nữ: bù vai ngả sau)
            truoc_t = max(0.0, c)
            aim(rig, "upperarm_" + side, (s_ * 0.02, -math.sin(c), -math.cos(c)))
            ck = c + 0.1 + 0.55 * truoc_t
            aim(rig, "lowerarm_" + side, (s_ * 0.0, -math.sin(ck), -math.cos(ck)))
            aim(rig, "hand_" + side, (-s_ * 0.01, -math.sin(ck + 0.04), -math.cos(ck + 0.04)))
        aim(rig, "neck_01", (0, 0.02 - k, 1))
        aim(rig, "head", (0, 0.03 - k * 0.5, 1))
        ngon_tay(rig, 0.3)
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
    rig.animation_data.use_nla = True
    reset(rig)
    path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=False, export_skins=True, export_morph=True,
                              export_morph_normal=False, export_try_sparse_sk=True,
                              export_animations=True, export_animation_mode='NLA_TRACKS', export_yup=True,
                              export_image_format='AUTO', export_force_sampling=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False,
                              export_active_vertex_color_when_no_material=True)
    LOG.append("%s: %.1f MB" % (name, os.path.getsize(path) / 1e6))


# ------------------------------------------------------------------ nhân vật chính "toi" (góc nhìn thứ nhất, thân thể đầy đủ)
def anim_ngoi_yen(rig):
    """ngồi ghế, cẳng tay đặt lên đùi, thở đều 6 giây"""
    act = new_action(rig, "ngoi_yen")
    def tay_dui(rig):
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "upperarm_" + side, (s_ * 0.12, -0.25, -0.96))
            aim(rig, "lowerarm_" + side, (-s_ * 0.12, -1, -0.12))
            aim(rig, "hand_" + side, (-s_ * 0.1, -1, -0.35))
    for f in range(0, 145, 24):
        _ngoi(rig, tay_dui, (0.02 * math.sin(f / 20.0), -0.1, 1), 0.05, f, 0.45)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_yen")


def anim_ngoi_xom(rig):
    """ngồi xổm (bới đồ, cúi người): đùi gập sát, gót chạm đất, người đổ về trước"""
    act = new_action(rig, "ngoi_xom")
    for f in range(0, 97, 24):
        reset(rig)
        h = hip_z(rig)
        move(rig, "pelvis", (0, 0.12, -h * 0.58))
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "thigh_" + side, (s_ * 0.32, -0.94, 0.12))
            aim(rig, "calf_" + side, (s_ * 0.08, 0.42, -0.9))
            aim(rig, "foot_" + side, (s_ * 0.1, -1, -0.15))
            aim(rig, "ball_" + side, (0, -1, 0))
        for b, k in (("spine_01", 0.5), ("spine_02", 0.8), ("spine_03", 1.0)):
            aim(rig, b, (0, -0.55 * k - tho(f, 96, 0.02), 1))
        for s_, side in ((1, "l"), (-1, "r")):
            aim(rig, "upperarm_" + side, (s_ * 0.2, -0.7, -0.7))
            aim(rig, "lowerarm_" + side, (-s_ * 0.1, -0.8, -0.6))
            aim(rig, "hand_" + side, (-s_ * 0.1, -0.7, -0.7))
        aim(rig, "neck_01", (0, -0.3, 1))
        aim(rig, "head", (0, -0.2, 1))
        ngon_tay(rig, 0.4)
        key_all(rig, f)
    push_nla(rig, act, "ngoi_xom")


def anim_chay(rig):
    """chạy bộ: chu kỳ 0,67 giây (16 khung), gối gập nhiều, khuỷu tay vuông góc vung mạnh, người đổ trước"""
    act = new_action(rig, "chay")
    A = 0.62
    for f in range(0, 17, 2):
        p = 2 * math.pi * f / 16
        reset(rig)
        move(rig, "pelvis", (0, 0, -0.03 - 0.03 * math.cos(2 * p)))
        rotz(rig, "pelvis", 0.1 * math.sin(p))
        for s_, side, ph in ((1, "l", 0.0), (-1, "r", math.pi)):
            q = p + ph
            a = A * math.sin(q)
            lui = max(0.0, math.cos(q))
            b = 0.25 + 1.6 * lui ** 1.3
            aim(rig, "thigh_" + side, (s_ * 0.03, -math.sin(a), -math.cos(a)))
            aim(rig, "calf_" + side, (s_ * 0.01, -math.sin(a - b), -math.cos(a - b)))
            sau = max(0.0, -a / A)
            aim(rig, "foot_" + side, (0, -1, -(0.35 + 0.6 * sau)))
        for b_, k in (("spine_01", 0.4), ("spine_02", 0.8), ("spine_03", 1.0)):
            aim(rig, b_, (0, -0.16 * k, 1))
        rotz(rig, "spine_03", -0.2 * math.sin(p))
        for s_, side in ((1, "l"), (-1, "r")):
            c = -0.6 * math.sin(p) * s_
            aim(rig, "upperarm_" + side, (s_ * 0.15, -math.sin(c), -math.cos(c)))
            aim(rig, "lowerarm_" + side, (s_ * 0.1, -math.cos(c * 0.5) * 0.95, 0.35 + 0.3 * math.sin(c)))
            aim(rig, "hand_" + side, (s_ * 0.05, -0.9, 0.4 + 0.3 * math.sin(c)))
        aim(rig, "neck_01", (0, -0.02, 1))
        aim(rig, "head", (0, 0.12, 1))
        ngon_tay(rig, 0.8, 0.5)
        key_all(rig, f)
    push_nla(rig, act, "chay")


def do_chieu_cao(rig, bm):
    """in chiều cao và độ cao mắt (tư thế nghỉ) để Godot đặt camera đúng"""
    rig.data.pose_position = 'REST'
    _upd()
    dg = bpy.context.evaluated_depsgraph_get()
    def zr(o):
        e = o.evaluated_get(dg)
        m = e.to_mesh()
        zs = [(e.matrix_world @ v.co).z for v in m.vertices]
        e.to_mesh_clear()
        return min(zs), max(zs)
    lo, hi = zr(bm)
    eye = -1
    for o in SC.objects:
        if o.parent == rig and o.name.endswith("low-poly"):
            a, b = zr(o)
            eye = (a + b) / 2
    rig.data.pose_position = 'POSE'
    _upd()
    max_zs = hi
    LOG.append("toi: dinh dau %.3f m, mat %.3f m" % (max_zs, eye))


NHAN_VAT = [
    # tên, giới (1 nam), tuổi (MPFB: 0,5 ~ 25 tuổi, dưới 0,4 là tuổi teen nên thấp hẳn), cân nặng, cao, da, tóc, quần áo, lông mày, mi, loại, mặt thêm
    ("nv_nam_1", 1.0, 0.45, 0.48, 0.55, "young_asian_male", "short04", ["male_casualsuit01", "shoes04"], "eyebrow001", "eyelashes01", "ngoi", {}),
    ("nv_nam_2", 1.0, 0.5, 0.62, 0.5, "young_asian_male", "short02", ["male_casualsuit03", "shoes03"], "eyebrow003", "eyelashes01", "ngoi", {"head/head-round": 0.3}),
    ("nv_nam_3", 1.0, 0.4, 0.42, 0.56, "young_asian_male", "short03", ["male_casualsuit02", "shoes02"], "eyebrow006", "eyelashes02", "ngoi", {"head/head-oval": 0.3}),
    ("nv_nam_4", 1.0, 0.62, 0.58, 0.52, "middleage_asian_male", "short01", ["male_casualsuit05", "shoes04"], "eyebrow005", "eyelashes01", "ngoi", {"head/head-rectangular": 0.3}),
    ("nv_nam_5", 1.0, 0.42, 0.5, 0.54, "young_asian_male", "short04", ["male_casualsuit06", "shoes05"], "eyebrow002", "eyelashes02", "ngoi", {"chin/chin-width-decr": 0.2}),
    ("nv_nam_6", 1.0, 0.55, 0.7, 0.51, "young_asian_male", "short02", ["male_casualsuit04", "shoes06"], "eyebrow004", "eyelashes01", "ngoi", {"head/head-fat-incr": 0.3}),
    ("nv_nu_1", 0.0, 0.45, 0.42, 0.53, "young_asian_female", "bob01", ["female_elegantsuit01", "shoes03"], "eyebrow010", "eyelashes02", "ngoi", {}),
    ("nv_nu_2", 0.0, 0.5, 0.5, 0.51, "young_asian_female", "ponytail01", ["female_casualsuit01", "shoes01"], "eyebrow011", "eyelashes03", "ngoi", {"head/head-round": 0.25}),
    ("nv_nu_3", 0.0, 0.4, 0.38, 0.54, "young_asian_female", "bob02", ["female_casualsuit01", "shoes03"], "eyebrow012", "eyelashes04", "ngoi", {"eyes/l-eye-scale-incr": 0.1, "eyes/r-eye-scale-incr": 0.1}),
    ("nv_nu_4", 0.0, 0.58, 0.55, 0.52, "middleage_asian_female", "braid01", ["female_elegantsuit01", "shoes04"], "eyebrow009", "eyelashes02", "ngoi", {}),
    ("nv_nu_5", 0.0, 0.42, 0.44, 0.55, "young_asian_female", "long01", ["female_elegantsuit01", "shoes01"], "eyebrow008", "eyelashes03", "ngoi", {"head/head-oval": 0.2}),
    ("linh", 0.0, 0.45, 0.4, 0.55, "young_asian_female", "long01", ["female_elegantsuit01", "shoes03"], "eyebrow010", "eyelashes03", "linh", {"eyes/l-eye-scale-incr": 0.08, "eyes/r-eye-scale-incr": 0.08}),
    ("giam_doc", 1.0, 0.78, 0.68, 0.53, "middleage_asian_male", "short01", ["male_elegantsuit01", "shoes04"], "eyebrow005", "eyelashes01", "giam_doc", {"head/head-square": 0.2}),
    # ---- ngoài phố / ở nhà (loại: "vo", "chu_no", "chu_tu", "bao_ve", "pho")
    ("vo", 0.0, 0.42, 0.45, 0.52, "young_asian_female", "ponytail01", ["female_casualsuit02", "shoes01"], "eyebrow010", "eyelashes02", "vo", {"head/head-oval": 0.25}),
    ("chu_no", 1.0, 0.55, 0.85, 0.55, "middleage_asian_male", "short02", ["male_casualsuit05", "shoes04"], "eyebrow004", "eyelashes01", "chu_no", {"head/head-square": 0.45, "head/head-fat-incr": 0.35}),
    ("chu_tu", 1.0, 0.88, 0.35, 0.47, "old_asian_male", "short01", ["male_worksuit01", "shoes02", "fedora01"], "eyebrow005", "eyelashes01", "chu_tu", {"head/head-age-incr": 0.4}),
    ("bao_ve", 1.0, 0.5, 0.6, 0.55, "middleage_asian_male", "short04", ["male_casualsuit01", "shoes04"], "eyebrow003", "eyelashes01", "bao_ve", {"head/head-square": 0.3}),
    ("chu_tro", 0.0, 0.84, 0.62, 0.46, "old_asian_female", "afro01", ["female_casualsuit01", "shoes02"], "eyebrow008", "eyelashes01", "chu_tro", {"head/head-age-incr": 0.45, "head/head-round": 0.3}),
    ("nguoi_bui", 1.0, 0.55, 0.6, 0.48, "middleage_asian_male", "short04", ["male_casualsuit04", "shoes06"], "eyebrow004", "eyelashes01", "bui", {}),
    ("tran_lot", 1.0, 0.42, 0.45, 0.56, "young_asian_male", "short03", ["male_casualsuit06", "shoes02"], "eyebrow006", "eyelashes01", "pho", {"chin/chin-prominent-incr": 0.3}),
    ("toi", 1.0, 0.4, 0.46, 0.56, "young_asian_male", "short02", ["male_casualsuit03", "shoes04"], "eyebrow002", "eyelashes01", "toi", {}),
    ("pho_nam_1", 1.0, 0.42, 0.4, 0.53, "young_asian_male", "short02", ["male_casualsuit02", "shoes05"], "eyebrow002", "eyelashes01", "pho", {}),
    ("pho_nam_2", 1.0, 0.6, 0.65, 0.5, "middleage_asian_male", "short01", ["male_casualsuit04", "shoes06"], "eyebrow004", "eyelashes01", "pho", {"head/head-round": 0.3}),
    ("pho_nam_3", 1.0, 0.4, 0.38, 0.55, "young_asian_male", "short04", ["male_casualsuit06", "shoes01"], "eyebrow001", "eyelashes02", "pho", {}),
    ("pho_nam_4", 1.0, 0.75, 0.5, 0.49, "old_asian_male", "short03", ["male_casualsuit03", "shoes04", "fedora_cocked"], "eyebrow005", "eyelashes01", "pho", {}),
    ("pho_nu_1", 0.0, 0.42, 0.4, 0.52, "young_asian_female", "long01", ["female_casualsuit01", "shoes01"], "eyebrow011", "eyelashes03", "pho", {}),
    ("pho_nu_2", 0.0, 0.55, 0.62, 0.48, "middleage_asian_female", "bob01", ["female_elegantsuit01", "shoes03"], "eyebrow009", "eyelashes02", "pho", {"head/head-round": 0.3}),
    ("pho_nu_3", 0.0, 0.4, 0.38, 0.54, "young_asian_female", "ponytail01", ["female_sportsuit01", "shoes05"], "eyebrow012", "eyelashes04", "pho", {}),
    ("pho_nu_4", 0.0, 0.8, 0.5, 0.45, "old_asian_female", "braid01", ["female_elegantsuit01", "shoes06"], "eyebrow008", "eyelashes01", "pho", {"head/head-age-incr": 0.3}),
    # ---- thêm người trong khu phố (data/cu_dan.json: 30 cư dân, mỗi người một model + màu áo riêng)
    ("pho_nam_5", 1.0, 0.4, 0.36, 0.55, "young_asian_male", "short04", ["male_casualsuit02", "shoes05"], "eyebrow001", "eyelashes02", "pho", {"head/head-oval": 0.3}),
    ("pho_nam_6", 1.0, 0.55, 0.56, 0.5, "middleage_asian_male", "short02", ["male_casualsuit05", "shoes04"], "eyebrow003", "eyelashes01", "pho", {"head/head-square": 0.25}),
    ("pho_nam_7", 1.0, 0.88, 0.42, 0.45, "old_asian_male", "short01", ["male_worksuit01", "shoes02"], "eyebrow005", "eyelashes01", "pho", {"head/head-age-incr": 0.35}),
    ("pho_nam_8", 1.0, 0.45, 0.5, 0.54, "young_asian_male", "short03", ["male_elegantsuit01", "shoes04"], "eyebrow002", "eyelashes01", "pho", {}),
    ("pho_nam_9", 1.0, 0.5, 0.75, 0.5, "middleage_asian_male", "short04", ["male_worksuit01", "shoes06"], "eyebrow004", "eyelashes01", "pho", {"head/head-fat-incr": 0.3}),
    ("pho_nam_10", 1.0, 0.42, 0.52, 0.58, "young_asian_male", "short02", ["male_casualsuit06", "shoes05"], "eyebrow006", "eyelashes02", "pho", {"chin/chin-prominent-incr": 0.2}),
    ("pho_nu_5", 0.0, 0.4, 0.4, 0.55, "young_asian_female", "long01", ["female_casualsuit01", "shoes01"], "eyebrow012", "eyelashes04", "pho", {"head/head-oval": 0.2}),
    ("pho_nu_6", 0.0, 0.6, 0.6, 0.5, "middleage_asian_female", "ponytail01", ["female_elegantsuit01", "shoes03"], "eyebrow009", "eyelashes02", "pho", {"head/head-round": 0.25}),
    ("pho_nu_7", 0.0, 0.86, 0.45, 0.44, "old_asian_female", "bob01", ["female_elegantsuit01", "shoes06"], "eyebrow008", "eyelashes01", "pho", {"head/head-age-incr": 0.35}),
    ("pho_nu_8", 0.0, 0.45, 0.42, 0.53, "young_asian_female", "bob02", ["female_elegantsuit01", "shoes03"], "eyebrow011", "eyelashes03", "pho", {}),
    ("pho_nu_9", 0.0, 0.52, 0.5, 0.52, "young_asian_female", "braid01", ["female_elegantsuit01", "shoes04"], "eyebrow010", "eyelashes02", "pho", {"head/head-oval": 0.15}),
    ("pho_nu_10", 0.0, 0.5, 0.48, 0.54, "middleage_asian_female", "ponytail01", ["female_sportsuit01", "shoes05"], "eyebrow012", "eyelashes02", "pho", {}),
    # thêm ở cuối để không đổi hạt giống (seed theo thứ tự) của các nhân vật đã có
    ("chu_photo", 0.0, 0.5, 0.5, 0.52, "young_asian_female", "ponytail01", ["female_casualsuit02", "shoes01"], "eyebrow011", "eyelashes02", "chu_photo", {"head/head-oval": 0.2}),
]
TEX_NHO = {"pho": 512, "bao_ve": 512}
# Cộng thêm vào thông số chiều cao MPFB (giống châu Á làm người thấp): nam ~1,63-1,75 m, nữ ~1,55-1,62 m,
# "toi" ~1,70 m. 1 đơn vị "height" ~ 1,33 m.
DH = 0.07
# tỉ lệ thu nhỏ khối tóc theo tên nhân vật
TOC_CO = {}   # afro01 vốn ôm sát đầu (~0,2 m): để nguyên là tóc xoăn uốn ngắn của bà

CHI = globals().get("CHI_TAO")   # đặt CHI_TAO = ["linh"] để chỉ tạo vài nhân vật
for i, (name, g, age, w, h, skin, hair, clothes, brow, lashes, kind, mx) in enumerate(NHAN_VAT):
    if CHI and name not in CHI:
        continue
    bm, rig = tao_nguoi(name, macro(g, age, w, h + DH), skin, hair, clothes, brow, lashes, mx, seed=i * 7 + 3,
                        mat_day_du=kind in ("linh", "giam_doc", "vo", "chu_no", "chu_tu", "chu_tro", "chu_photo"))
    if kind == "ngoi":
        anim_ngoi_go_phim(rig)
        anim_ngoi_chuot(rig)
        anim_ngoi_doc(rig)
        anim_ngoi_nghi(rig)
        anim_ngoi_vuon_vai(rig)
    elif kind == "giam_doc":
        anim_giam_doc(rig)
        anim_giam_doc_noi(rig)
    elif kind == "linh":
        anim_dung(rig)
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
    elif kind == "vo":
        anim_dung(rig)
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
        anim_nam_ngu(rig)
    elif kind == "chu_no":
        anim_dung(rig, "buong")
        anim_chi_tay(rig)
        anim_di_bo(rig, g < 0.5)
    elif kind == "chu_tu":
        anim_dung(rig, "buong", cui=0.18)
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
    elif kind == "chu_tro":   # bà chủ nhà trọ: lưng hơi còng, tay đan trước bụng; ngồi ghế xem tivi
        anim_dung(rig, "dan_truoc", cui=0.12)
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
        anim_ngoi_yen(rig)
    elif kind == "chu_photo":  # chị chủ quán photo: đứng sau quầy, tay đặt trước, hay nói chuyện với khách
        anim_dung(rig, "dan_truoc")
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
    elif kind == "bui":       # người ngồi xổm trong bụi cây
        anim_ngoi_xom(rig)
        anim_dung(rig, "buong")
    elif kind == "bao_ve":
        anim_dung(rig, "sau_lung")
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
    elif kind == "toi":
        do_chieu_cao(rig, bm)
        anim_dung(rig, "buong")
        anim_di_bo(rig, g < 0.5)
        anim_chay(rig)
        anim_ngoi_yen(rig)
        anim_ngoi_xom(rig)
    else:   # người đi đường
        anim_dung(rig, "buong")
        anim_dung_noi(rig)
        anim_di_bo(rig, g < 0.5)
    xuat(name, rig, TEX_NHO.get(kind, 1024))

_WIN.scene = _OLD
result = {"log": LOG}
