# -*- coding: utf-8 -*-
# Trong Blender: nạp thân + đầu MetaHuman, đặt tư thế bằng HƯỚNG xương trong không gian thật (không chép động tác từ bộ xương khác,
# nên không bị khom lây), đo độ thẳng lưng và chụp bóng dáng.
import bpy, os, io, math, contextlib, json
from mathutils import Matrix, Vector
R = "E:/gialaptrano/"; D = R + "_tam/nguoi/than/"


def canh(ten="Nguoi", xoa=True):
    sc = bpy.data.scenes.get(ten) or bpy.data.scenes.new(ten); bpy.context.window.scene = sc
    if xoa:
        for o in list(sc.objects): bpy.data.objects.remove(o)
        bpy.data.orphans_purge(do_recursive=True)
    return sc


class Nguoi:
    def __init__(s, ten):
        s.ten = ten; s.xuong = []; s.luoi = []; s.goc = []
        for p in ("Body", "Head"):
            cu = set(bpy.data.objects)
            with contextlib.redirect_stdout(io.StringIO()): bpy.ops.import_scene.fbx(filepath=D + "MH_%s_%s.fbx" % (ten, p))
            for o in set(bpy.data.objects) - cu:
                (s.xuong if o.type == "ARMATURE" else s.luoi if o.type == "MESH" else s.goc).append(o)
                if o.type == "ARMATURE": o.animation_data_clear()
        s.xuong.sort(key=lambda a: len(a.data.bones)); bpy.context.view_layer.update()
        s.truoc = Vector((0, (s.v("ball_l") - s.v("foot_l")).y, 0)).normalized()      # hướng mặt
        s.trai = Vector(((s.v("thigh_l") - s.v("thigh_r")).x, 0, 0)).normalized()

    def pb(s, x): return next(a.pose.bones[x] for a in s.xuong if x in a.pose.bones)

    def v(s, x):
        a = next(a for a in s.xuong if x in a.pose.bones); return a.matrix_world @ a.pose.bones[x].head

    def quay(s, x, q, tam=None):
        """xoay xương quanh khớp của nó bằng ma trận xoay trong không gian thật; cả bộ xương thân và đầu"""
        t = tam or s.v(x); M = Matrix.Translation(t) @ q.to_4x4() @ Matrix.Translation(-t)
        for a in s.xuong:
            if x in a.pose.bones:
                W = a.matrix_world; a.pose.bones[x].matrix = W.inverted() @ M @ W @ a.pose.bones[x].matrix
        bpy.context.view_layer.update()

    def truc(s, x, ten, do):
        """cui (+ = gập về trước), nghieng (+ = về bên trái), xoay (+ = quay sang trái)"""
        t = {"cui": Vector((0, 0, 1)).cross(s.truoc), "nghieng": s.truoc, "xoay": Vector((0, 0, 1))}[ten]
        if ten == "nghieng": t = t if t.cross(Vector((0, 0, 1))).dot(s.trai) > 0 else -t
        s.quay(x, Matrix.Rotation(math.radians(do), 3, t))

    def huong(s, x, con, h):
        """h = (sang ngoài / trái, về trước, lên)"""
        ben = -1 if x.endswith("_r") else 1
        dich = (s.trai * h[0] * ben + s.truoc * h[1] + Vector((0, 0, h[2]))).normalized()
        s.quay(x, (s.v(con) - s.v(x)).normalized().rotation_difference(dich).to_matrix())

    def do_thang(s):
        """lệch trước / sau (cm) so với mắt cá, + là nhô về trước"""
        g = (s.v("foot_l") + s.v("foot_r")) / 2; f = lambda a: round((a - g).dot(s.truoc) * 100, 1)
        return {"hong": f((s.v("thigh_l") + s.v("thigh_r")) / 2), "vai": f((s.v("upperarm_l") + s.v("upperarm_r")) / 2), "dau": f(s.v("head")), "co": f(s.v("neck_01"))}

    def cham_dat(s):
        dg = bpy.context.evaluated_depsgraph_get(); z = 9
        for o in s.luoi:
            m = o.evaluated_get(dg).to_mesh(); z = min(z, min((o.matrix_world @ v.co).z for v in m.vertices)); o.evaluated_get(dg).to_mesh_clear()
        for g in s.goc: g.location.z -= z
        bpy.context.view_layer.update(); return z


def tay_buong(n, b, ngoai=.13, truoc=.02, khuyu=.16):
    n.huong("upperarm_" + b, "lowerarm_" + b, (ngoai, truoc, -1)); n.huong("lowerarm_" + b, "hand_" + b, (ngoai * .35, khuyu, -1)); n.huong("hand_" + b, "middle_01_" + b, (0, khuyu * .8, -1))


def chan(n, b, rong=.05, truoc=0., goi=0.):
    n.huong("thigh_" + b, "calf_" + b, (rong, truoc + goi, -1)); n.huong("calf_" + b, "foot_" + b, (rong * .6, truoc - goi, -1)); n.huong("foot_" + b, "ball_" + b, (.18, 1, -.52))
