# -*- coding: utf-8 -*-
# Chuyển động tác Mixamo (_tam/dong_tac/*.fbx, khung xương mixamorig, tư thế nghỉ chữ T) sang khung xương "game_engine"
# của người MPFB (chu_tro.glb làm mẫu, mọi NPC MPFB cùng tên xương) -> models/nguoi/dong_tac_mx.glb: chỉ có khung
# xương + các hoạt ảnh (rãnh NLA đặt tên tiếng Việt). Godot nạp làm thư viện hoạt ảnh "mx" cho mọi NPC (main.gd).
# Cách chuyển: mỗi xương lấy phép quay so với tư thế nghỉ trong không gian thế giới của Mixamo, áp lên tư thế nghỉ
# của xương tương ứng (bù khác biệt chữ T / chữ A); hông lấy thêm độ dời, co theo tỉ lệ chiều cao hông.
# Khung xương MetaHuman: MX_TARGET = R + "models/nguoi/ba_nam_mh.glb"; MX_OUT = R + "models/nguoi/dong_tac_mh.glb" (tên xương MetaHuman trùng bảng MAP)
# Chạy: R = ".../gialaptrano/"; exec(open(R + "tools/blender/mixamo_dong_tac.py").read())
import bpy, os, math
from mathutils import Matrix, Quaternion, Vector

DT = R + "_tam/dong_tac/"
DS = {   # tên file Mixamo -> tên hoạt ảnh
    "Breathing Idle": "dung", "Old Man Idle": "dung_gia", "Looking Around": "nhin_quanh",
    "Walking": "di_vung", "Female Walk": "di", "Old Man Walk": "di_gia", "Running": "chay", "Jumping": "nhay",
    "Standing Turn Left 90": "quay_trai", "Standing Turn Right 90": "quay_phai",
    "Stand To Sit": "ngoi_xuong", "Sit To Stand": "dung_day", "Sitting Idle": "ngoi",
    "Sitting Talking": "ngoi_noi", "Sitting Drinking": "ngoi_uong", "Typing": "go_may",
    "Talking At Watercooler": "noi_chuyen", "Talking On Phone": "nghe_dt", "Texting While Standing": "nhan_tin",
    "Waving": "vay_tay", "Picking Up Object": "nhat_do", "Pick Fruit": "lay_do_cao", "Pushing": "day",
    "Button Pushing": "bam_nut", "Pull Heavy Object": "keo", "Box Idle": "om_do", "Holding Walk": "cam_do_di",
    "Sleeping Idle": "ngu", "Ascending Stairs": "len_thang", "Descending Stairs": "xuong_thang",
}
KHU_DOC = ["len_thang", "xuong_thang"]
# động tác rẽ khi đang đi: bỏ phần xoay thân (Godot tự xoay người theo hướng đi, chân vẫn bước kiểu rẽ) và bỏ độ dời ngang
KHU_XOAY = ["quay_lai_di", "re_trai", "re_phai"]
DS.update({"Walking Turn 180": "quay_lai_di", "Walking Left Turn": "re_trai", "Walking Right Turn": "re_phai"})     # bỏ độ lên / xuống dồn dần của hông (Godot tự nâng người theo bậc)
MAP = {"Hips": "pelvis", "Spine": "spine_01", "Spine1": "spine_02", "Spine2": "spine_03", "Neck": "neck_01", "Head": "head"}
for s, t in (("Left", "_l"), ("Right", "_r")):
    MAP.update({s + "Shoulder": "clavicle" + t, s + "Arm": "upperarm" + t, s + "ForeArm": "lowerarm" + t, s + "Hand": "hand" + t,
                s + "UpLeg": "thigh" + t, s + "Leg": "calf" + t, s + "Foot": "foot" + t, s + "ToeBase": "ball" + t})
    for f_m, f_t in (("Thumb", "thumb"), ("Index", "index"), ("Middle", "middle"), ("Ring", "ring"), ("Pinky", "pinky")):
        for k in (1, 2, 3):
            MAP["%sHand%s%d" % (s, f_m, k)] = "%s_0%d%s" % (f_t, k, t)

NGUOC = {v: [k] for k, v in MAP.items()}
TIEP = {"pelvis": "spine_01", "spine_01": "spine_02", "spine_02": "spine_03", "spine_03": "neck_01", "neck_01": "head"}
for _s in ("_l", "_r"):
    TIEP.update({"clavicle" + _s: "upperarm" + _s, "upperarm" + _s: "lowerarm" + _s, "lowerarm" + _s: "hand" + _s, "hand" + _s: "middle_01" + _s,
                 "thigh" + _s: "calf" + _s, "calf" + _s: "foot" + _s, "foot" + _s: "ball" + _s})
    for _f in ("thumb", "index", "middle", "ring", "pinky"):
        TIEP.update({"%s_01%s" % (_f, _s): "%s_02%s" % (_f, _s), "%s_02%s" % (_f, _s): "%s_03%s" % (_f, _s)})
TRUOC = {v: k for k, v in TIEP.items()}
old = bpy.context.window.scene
sc = bpy.data.scenes.get("MX") or bpy.data.scenes.new("MX")
bpy.context.window.scene = sc
sc.render.fps = 30
for o in list(sc.objects):
    bpy.data.objects.remove(o)
for a in list(bpy.data.actions):
    if a.users == 0:
        bpy.data.actions.remove(a)
bpy.ops.import_scene.gltf(filepath=globals().get("MX_TARGET", R + "models/nguoi/chu_tro.glb"))
arm = [o for o in sc.objects if o.type == 'ARMATURE'][0]
for o in list(sc.objects):
    if o.type != 'ARMATURE':
        bpy.data.objects.remove(o)
ad = arm.animation_data_create()
ad.action = None
for tr in list(ad.nla_tracks):
    ad.nla_tracks.remove(tr)
TB = arm.data.bones
order = [b.name for b in TB]           # cha luôn đứng trước con
for pb in arm.pose.bones:
    pb.rotation_mode = 'QUATERNION'
AW = arm.matrix_world.copy()
AWr = AW.to_quaternion()
Rt = {b.name: (AW @ b.matrix_local).to_quaternion() for b in TB}
LOG = []


def chuyen(path, ten):
    for o in list(sc.objects):
        if o.type == 'ARMATURE' and o != arm:
            bpy.data.objects.remove(o)
    bpy.ops.import_scene.fbx(filepath=path)
    mx = [o for o in sc.objects if o.type == 'ARMATURE' and o != arm][0]
    for o in list(sc.objects):
        if o.type == 'MESH':
            bpy.data.objects.remove(o)
    src_act = mx.animation_data.action
    f0, f1 = int(src_act.frame_range[0]), int(src_act.frame_range[1])
    MW = mx.matrix_world.copy()
    MB = {b.name.split(":")[-1]: b for b in mx.data.bones}
    # tư thế nghỉ chuẩn (chữ T) lấy từ file có da (Breathing Idle): file "Without Skin" lấy khung đầu làm tư thế
    # nghỉ nên tay bị lệch nếu dùng tư thế nghỉ của chính nó
    Rs = REF if REF else {n: (MW @ b.matrix_local) for n, b in MB.items()}
    troi = None
    if ten in KHU_DOC:
        sc.frame_set(f0)
        z0 = (MW @ mx.pose.bones[MB["Hips"].name].matrix).translation.z
        sc.frame_set(f1)
        z1 = (MW @ mx.pose.bones[MB["Hips"].name].matrix).translation.z
        troi = (z0, z1)
    # tư thế nghỉ của người MPFB là chữ A, Mixamo là chữ T: xoay hướng nghỉ của từng xương đích cho trùng hướng
    # xương nguồn lúc nghỉ, rồi mới áp phép quay của động tác (không thì tay lệch đúng bằng góc chữ A / chữ T)
    RtT = {}
    # hướng xương = từ đầu xương tới đầu xương kế tiếp trong chuỗi (không dùng tail: khung xương nhập từ FBX của UE có tail tuỳ ý)
    ht = {bn: AW @ TB[bn].head_local for bn in NGUOC if bn in TB}
    hs = {bn: MW @ MB[ks[0]].head_local for bn, ks in NGUOC.items() if ks[0] in MB}
    def _huong(h, bn):
        n = TIEP.get(bn)
        if n and n in h and bn in h:
            v = h[n] - h[bn]
        elif bn in h and TRUOC.get(bn) in h:
            v = h[bn] - h[TRUOC[bn]]
        else:
            return None
        return v.normalized() if v.length > 1e-9 else None
    for bn, ks in NGUOC.items():
        if ks[0] not in MB or bn not in TB:
            continue
        dt = _huong(ht, bn)
        ds = _huong(hs, bn)
        if dt is None or ds is None:
            bt = TB[bn]; bs = MB[ks[0]]
            dt = (AW.to_3x3() @ (bt.tail_local - bt.head_local)).normalized()
            ds = (MW.to_3x3() @ (bs.tail_local - bs.head_local)).normalized()
        RtT[bn] = dt.rotation_difference(ds) @ Rt[bn]
    def _yaw(f):
        sc.frame_set(f)
        q = (MW @ mx.pose.bones[MB["Hips"].name].matrix).to_quaternion() @ Rs["Hips"].to_quaternion().inverted()
        v = q @ Vector((0.0, -1.0, 0.0))
        return math.atan2(v.x, -v.y)
    yaw0 = _yaw(f0) if ten in KHU_XOAY else 0.0
    ti_le = TB["pelvis"].head_local.z * arm.matrix_world.to_scale()[2] / max(0.01, Rs["Hips"].translation.z)
    act = bpy.data.actions.new(ten)
    ad.action = act
    for f in range(f0, f1 + 1):
        Y = Quaternion()
        if ten in KHU_XOAY:
            Y = Quaternion((0.0, 0.0, 1.0), -(_yaw(f) - yaw0))
        sc.frame_set(f)
        dat = {}            # tên xương đích -> ma trận armature-space sau khi đặt
        for bn in order:
            b = TB[bn]
            pb = arm.pose.bones[bn]
            P = dat.get(b.parent.name, b.parent.matrix_local) if b.parent else Matrix.Identity(4)
            rest_rel = (b.parent.matrix_local.inverted() @ b.matrix_local) if b.parent else b.matrix_local
            goc = P @ rest_rel
            src = NGUOC.get(bn)
            if not src or src[0] not in MB:
                dat[bn] = goc
                continue
            sp = mx.pose.bones[MB[src[0]].name]
            Ps = MW @ sp.matrix
            dq = Y @ Ps.to_quaternion() @ Rs[src[0]].to_quaternion().inverted()
            want_w = dq @ RtT.get(bn, Rt[bn])
            if NGA and bn in THAN_TREN and ten.startswith(("di", "dung", "quay", "re_", "chay", "nhin", "noi_", "vay")):
                # bù thân ngả sau (khung xương MetaHuman): nghiêng cả thân trên về trước quanh trục ngang của nhân vật
                want_w = Quaternion((1.0, 0.0, 0.0), math.radians(NGA + (NGA_DAU if bn == "head" else 0.0))) @ want_w
            if DUI and bn.startswith("thigh_") and ten.startswith(("di", "dung", "quay", "re_", "chay", "nhin", "noi_", "vay")):
                # kéo cả hai đùi về sau quanh khớp hông (bù dáng chân bước hơi lệch về trước)
                want_w = Quaternion((1.0, 0.0, 0.0), math.radians(DUI)) @ want_w
            if TAY and bn in TAY_DAU and ten.startswith(("di", "dung", "quay", "re_", "chay", "nhin")):
                # khép hai tay sát thân (bù tay bè ra ngoài khi chuyển sang khung MetaHuman): quay cả chuỗi tay quanh trục trước-sau
                want_w = Quaternion((0.0, 1.0, 0.0), math.radians(TAY * TAY_DAU[bn])) @ want_w
            Ra = AWr.inverted() @ want_w
            pos = goc.translation
            if bn == "pelvis":
                dpos = (Ps.translation - Rs["Hips"].translation)
                if troi:
                    dpos.z -= (troi[1] - troi[0]) * (f - f0) / max(1, f1 - f0)
                if ten in KHU_XOAY:
                    dpos.x = 0.0
                    dpos.y = 0.0
                dpos = dpos * ti_le
                pos = b.matrix_local.translation + (AW.inverted().to_3x3() @ dpos)
            D = Matrix.Translation(pos) @ Ra.to_matrix().to_4x4()
            basis = goc.inverted() @ D
            pb.rotation_quaternion = basis.to_quaternion()
            pb.keyframe_insert("rotation_quaternion", frame=f - f0 + 1)
            if bn == "pelvis":
                pb.location = basis.translation
                pb.keyframe_insert("location", frame=f - f0 + 1)
            dat[bn] = D
    ad.action = None
    tr = ad.nla_tracks.new()
    tr.name = ten
    st = tr.strips.new(ten, 1, act)
    st.name = ten
    tr.mute = False
    for o in list(sc.objects):
        if o.type == 'ARMATURE' and o != arm:
            bpy.data.objects.remove(o)
    bpy.data.actions.remove(src_act)
    LOG.append("%s: %d khung" % (ten, f1 - f0 + 1))


# MX_NGA: độ nghiêng thêm về trước của thân trên (0 = giữ nguyên); MX_NGA_DAU: độ chỉnh riêng cho đầu
NGA = globals().get("MX_NGA", 0.0); NGA_DAU = globals().get("MX_NGA_DAU", 0.0)
DUI = globals().get("MX_DUI", 0.0)
TAY = globals().get("MX_TAY", 0.0)
TAY_DAU = {}     # xương thuộc chuỗi tay -> dấu (+1 tay bên +X, -1 tay bên -X)
for _b in TB:
    _p = _b
    while _p:
        if _p.name in ("upperarm_l", "upperarm_r"):
            TAY_DAU[_b.name] = 1.0 if TB[_p.name].head_local.x > 0 else -1.0
            break
        _p = _p.parent
THAN_TREN = set()
for _b in TB:
    _p = _b
    while _p:
        if _p.name == "spine_01":
            THAN_TREN.add(_b.name)
            break
        _p = _p.parent
REF = None
_p_ref = DT + "Breathing Idle.fbx"
if os.path.exists(_p_ref):
    bpy.ops.import_scene.fbx(filepath=_p_ref)
    _mr = [o for o in sc.objects if o.type == 'ARMATURE' and o != arm][0]
    REF = {b.name.split(":")[-1]: (_mr.matrix_world @ b.matrix_local) for b in _mr.data.bones}
    for o in list(sc.objects):
        if o != arm:
            bpy.data.objects.remove(o)
CHI = globals().get("MX_CHI", None)     # chỉ chuyển một số động tác (thử nhanh)
for fn, ten in DS.items():
    if CHI and ten not in CHI:
        continue
    p = DT + fn + ".fbx"
    if os.path.exists(p):
        chuyen(p, ten)
for pb in arm.pose.bones:
    pb.rotation_quaternion = Quaternion()
    pb.location = Vector()
bpy.ops.object.select_all(action='DESELECT')
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
OUT_MX = globals().get("MX_OUT", R + "models/nguoi/dong_tac_mx.glb")
bpy.ops.export_scene.gltf(filepath=OUT_MX, export_format='GLB', use_selection=True, use_active_scene=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_skins=True, export_morph=False, export_def_bones=False)
bpy.context.window.scene = old
result = {"log": LOG, "file": os.path.getsize(OUT_MX)}
