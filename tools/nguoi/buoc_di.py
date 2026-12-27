# -*- coding: utf-8 -*-
# Rút nhịp đi từ một đoạn đi bộ (bộ xương mixamo, đi tại chỗ) thành số đo theo pha 0..1: hông, ngực, đầu, cổ tay so với vai, bàn chân.
# blender -b -P buoc_di.py -- <fbx> <ra.json>   Hệ trục ra: X trái, Y lên, Z trước.
import bpy, sys, json, numpy as np
from mathutils import Matrix, Quaternion, Vector
f, ra = sys.argv[sys.argv.index("--") + 1:][:2]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=f)
a = next(o for o in bpy.data.objects if o.type == "ARMATURE"); sc = bpy.context.scene; r = a.animation_data.action.frame_range; pre = a.pose.bones[0].name.split("Hips")[0]; C = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))
W = a.matrix_world; nghi = {b.name[len(pre):]: (W @ b.matrix_local).to_3x3().normalized() for b in a.data.bones}; n0 = int(r[0]); n1 = int(r[1]); F = []
for i in range(n0, n1):
    sc.frame_set(i); d = {}
    for b in a.pose.bones: k = b.name[len(pre):]; M = W @ b.matrix; d[k] = (np.array(C @ M.translation), (C @ (M.to_3x3().normalized() @ nghi[k].inverted()) @ C.transposed()).to_quaternion())
    F.append(d)
N = len(F); L = float(np.linalg.norm(F[0]["LeftArm"][0] - F[0]["LeftForeArm"][0]) + np.linalg.norm(F[0]["LeftForeArm"][0] - F[0]["LeftHand"][0])); chan = float(np.linalg.norm(F[0]["LeftUpLeg"][0] - F[0]["LeftLeg"][0]) + np.linalg.norm(F[0]["LeftLeg"][0] - F[0]["LeftFoot"][0]))
P = lambda k: np.array([d[k][0] for d in F]); hong = P("Hips"); tb = hong.mean(0); ra_ = {"so": N, "giay": N / 30, "chan": chan, "hong": ((hong - tb) / chan).round(4).tolist()}
q = lambda k: [[round(v, 4) for v in (d[k][1].x, d[k][1].y, d[k][1].z, d[k][1].w)] for d in F]; ra_["q_hong"] = q("Hips"); ra_["q_nguc"] = q("Spine2"); ra_["q_dau"] = q("Head")
for s, t in (("l", "Left"), ("r", "Right")):
    ra_["co_tay_" + s] = ((P(t + "Hand") - P(t + "Arm")) / L).round(4).tolist(); e = P(t + "ForeArm") - (P(t + "Arm") + P(t + "Hand")) / 2; ra_["khuyu_" + s] = (e / np.linalg.norm(e, axis=1)[:, None]).round(3).tolist()
    ft = P(t + "Foot"); tb_ = P(t + "ToeBase"); v = tb_ - ft; v0 = np.array(C @ (W @ a.data.bones[pre + t + "ToeBase"].matrix_local).translation) - np.array(C @ (W @ a.data.bones[pre + t + "Foot"].matrix_local).translation)
    goc = np.degrees(np.arctan2(v[:, 1], np.hypot(v[:, 0], v[:, 2])) - np.arctan2(v0[1], np.hypot(v0[0], v0[2]))); ra_["chan_" + s] = {"z": ((ft[:, 2] - tb[2]) / chan).round(4).tolist(), "x": ((ft[:, 0] - tb[0]) / chan).round(4).tolist(), "y": ((ft[:, 1]) / chan).round(4).tolist(), "goc": goc.round(1).tolist(), "mui": (tb_[:, 1] / chan).round(4).tolist()}
json.dump(ra_, open(ra, "w")); print("OK", N, chan, L)
for k in ("z", "y", "goc", "mui"): print(k, ra_["chan_l"][k])
print("tay", ra_["co_tay_l"][::4]); print("hong", ra_["hong"][::4])
