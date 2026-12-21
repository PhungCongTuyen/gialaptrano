# -*- coding: utf-8 -*-
# Quần áo cho người MetaHuman (gọi trong metahuman_nhan_vat.py, sau khi lọc thân): áo bà ba + quần ống rộng.
# Cách làm: lấy các mặt của lưới thân theo xương chi phối (thân, tay áo dài gần cổ tay; hông, đùi, bắp chân tới mắt cá),
# nhân bản thành lưới riêng (giữ trọng số da), đẩy ra theo pháp tuyến (áo ngoài quần), nới ống quần, rồi xoá phần da
# bị che (chừa một vòng mép). UV chiếu hộp theo toạ độ thế giới để hoa văn vải lặp đều.
# Tham số: QA_AO_MAU (màu nền áo), QA_HOA (True: hoa nhỏ), QA_QUAN_MAU, QA_TAY (0..1 độ dài tay áo trên cẳng tay)
import bpy, bmesh, os, math, numpy as np
from mathutils import Vector

QA_AO_MAU = globals().get("QA_AO_MAU", (0.86, 0.79, 0.66))
QA_HOA = globals().get("QA_HOA", True)
QA_QUAN_MAU = globals().get("QA_QUAN_MAU", (0.035, 0.035, 0.04))
QA_TAY = globals().get("QA_TAY", 0.85)
QA_O = 0.15     # cạnh ô hoa văn (m)
QA_MEM = globals().get("QA_MEM", 8)     # số lần làm mềm bề mặt vải

def _loai(ten):
    for k, v in (("upperarm", "tay_tren"), ("lowerarm", "tay_duoi"), ("hand", "ban_tay"), ("thumb", "ban_tay"),
                 ("index", "ban_tay"), ("middle", "ban_tay"), ("ring", "ban_tay"), ("pinky", "ban_tay"),
                 ("thigh", "dui"), ("calf", "bap"), ("foot", "ban_chan"), ("ball", "ban_chan"),
                 ("spine", "than"), ("clavicle", "than"), ("pelvis", "hong"), ("neck", "co"), ("head", "co")):
        if k in ten: return v
    return "khac"

def _xuong(arm):
    b = arm.data.bones
    g = lambda n: (arm.matrix_world @ b[n].head_local) if n in b else None
    return {n: g(n) for n in ("pelvis", "neck_01", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r", "foot_l", "foot_r", "calf_l", "calf_r", "thigh_l", "thigh_r")}

_mat_ao = None; _mat_quan = None
def _vai_hoa():
    kt = 512
    nen = np.array(QA_AO_MAU, dtype=np.float32)
    img = np.ones((kt, kt, 3), dtype=np.float32) * nen
    yy, xx = np.mgrid[0:kt, 0:kt].astype(np.float32)
    # thớ vải nhẹ
    img *= (0.97 + 0.03 * np.sin(xx * 1.7) * np.sin(yy * 1.3))[..., None]
    if QA_HOA:
        rng = np.random.default_rng(7)
        mau_hoa = [np.array(c, dtype=np.float32) for c in ((0.70, 0.36, 0.34), (0.55, 0.42, 0.55), (0.80, 0.55, 0.40))]
        la = np.array((0.42, 0.52, 0.36), dtype=np.float32)
        for k in range(46):
            cx, cy = rng.uniform(0, kt, 2); r = rng.uniform(5.5, 8.0); c = mau_hoa[k % 3]; q = rng.uniform(0, 6.28)
            def dx(a, b):
                d = a - b; return (d + kt / 2) % kt - kt / 2
            X = dx(xx, cx); Y = dx(yy, cy)
            # hai lá nhỏ
            for s in (-1, 1):
                lx = X - s * math.cos(q + 0.6) * r * 1.6; ly = Y - s * math.sin(q + 0.6) * r * 1.6
                img[(lx * lx) / 9.0 + (ly * ly) / 3.0 < r * 0.35] = la
            for p in range(5):
                a = q + p * 2 * math.pi / 5
                px = X - math.cos(a) * r * 0.75; py = Y - math.sin(a) * r * 0.75
                img[px * px + py * py < (r * 0.55) ** 2] = c
            img[X * X + Y * Y < (r * 0.28) ** 2] = (0.92, 0.80, 0.35)
    out = np.ones((kt, kt, 4), dtype=np.float32); out[..., :3] = img
    im = bpy.data.images.new("MH_Ao_Vai", kt, kt)
    im.pixels.foreach_set(out[::-1].ravel()); im.update()
    dich = os.path.join(R, "_tam", "mh_tex", TEN + "_Ao.png")
    im.filepath_raw = dich; im.file_format = 'PNG'; im.save()
    bpy.data.images.remove(im)
    return bpy.data.images.load(dich, check_existing=False)

def _vat_lieu_ao():
    global _mat_ao, _mat_quan
    if _mat_ao: return _mat_ao, _mat_quan
    m = bpy.data.materials.new("MH_Ao"); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = _vai_hoa()
    nt.links.new(tx.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.85
    m.use_backface_culling = False
    q = bpy.data.materials.new("MH_Quan"); q.use_nodes = True; b2 = q.node_tree.nodes["Principled BSDF"]
    b2.inputs["Base Color"].default_value = (*QA_QUAN_MAU, 1.0); b2.inputs["Roughness"].default_value = 0.7
    q.use_backface_culling = False
    _mat_ao, _mat_quan = m, q
    return m, q

def _phan_loai(o):
    ten_nhom = {g.index: g.name for g in o.vertex_groups}
    lo = []
    for v in o.data.vertices:
        if not v.groups: lo.append("khac"); continue
        g = max(v.groups, key=lambda x: x.weight)
        lo.append(_loai(ten_nhom.get(g.group, "")))
    return lo

def _cat(o, chon_f):
    """bản sao của o chỉ giữ các mặt chon_f(face) -> (object mới, tập chỉ số mặt da bị che hẳn)"""
    n = o.copy(); n.data = o.data.copy(); SC.collection.objects.link(n)
    bm = bmesh.new(); bm.from_mesh(n.data)
    giu_f = set(f for f in bm.faces if chon_f(f))
    bien = set()
    for f in giu_f:
        for e in f.edges:
            if sum(1 for ff in e.link_faces if ff in giu_f) < 2:
                bien.update(v.index for v in e.verts)
    xoa = {f.index for f in giu_f if not any(v.index in bien for v in f.verts)}
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f not in giu_f], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(n.data); bm.free()
    return n, xoa

def _xoa_mat(o, xoa):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in xoa], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(o.data); bm.free()

def _noi(a, b):
    bpy.ops.object.select_all(action='DESELECT')
    a.select_set(True); b.select_set(True); bpy.context.view_layer.objects.active = a
    bpy.ops.object.join()
    bm = bmesh.new(); bm.from_mesh(a.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0015)
    bm.to_mesh(a.data); bm.free()
    return a

def quan_ao(o, od, arm, idx):
    X = _xuong(arm)
    pz = X["pelvis"].z; zc = X["neck_01"].z + 0.03          # cổ áo tròn ôm chân cổ
    co = [v.co.copy() for v in o.data.vertices]; lo = _phan_loai(o)
    cod = [v.co.copy() for v in od.data.vertices]; lod = _phan_loai(od)
    def ao_dinh(i):
        l = lo[i]; p = co[i]
        if l in ("than", "tay_tren"): return True
        if l == "tay_duoi":
            s = "_l" if p.x * X["hand_l"].x > 0 else "_r"
            a = X["lowerarm" + s]; b = X["hand" + s]; d = b - a
            return (p - a).dot(d) / d.length_squared < QA_TAY
        if l in ("hong", "dui"): return p.z > pz - 0.05
        if l == "co": return p.z < zc
        return False
    def quan_dinh(i):
        l = lo[i]; p = co[i]
        if l in ("hong", "dui", "than"): return p.z < pz + 0.07
        if l == "bap":
            s = "_l" if p.x * X["foot_l"].x > 0 else "_r"
            return p.z > X["foot" + s].z + 0.045
        return False
    A = [ao_dinh(i) for i in range(len(co))]; Q = [quan_dinh(i) for i in range(len(co))]
    # phần cổ / vai nằm trong lưới đầu
    Ad = [lod[i] != "head" and cod[i].z < zc for i in range(len(cod))]
    mat_ao, mat_quan = _vat_lieu_ao()
    ao, x1 = _cat(o, lambda f: all(A[v.index] for v in f.verts))
    quan, x2 = _cat(o, lambda f: all(Q[v.index] for v in f.verts))
    co_ao, x3 = _cat(od, lambda f: all(Ad[v.index] for v in f.verts))
    _xoa_mat(o, x1 | x2); _xoa_mat(od, x3)
    if len(co_ao.data.polygons): ao = _noi(ao, co_ao)
    else: bpy.data.objects.remove(co_ao)
    ket = []
    for ten, n, day, mat in (("Ao", ao, 0.016, mat_ao), ("Quan", quan, 0.009, mat_quan)):
        bm = bmesh.new(); bm.from_mesh(n.data); bm.normal_update()
        dl = bm.verts.layers.deform.active
        ten_nhom = {g.index: g.name for g in n.vertex_groups}
        lv = {v: (_loai(ten_nhom.get(max(v[dl].items(), key=lambda x: x[1])[0], "")) if dl and v[dl] else "khac") for v in bm.verts}
        trong = [v for v in bm.verts if not v.is_boundary]
        goc_co = {v: v.co.copy() for v in bm.verts}
        for _ in range(QA_MEM * (4 if ten == "Ao" else 1)):
            bmesh.ops.smooth_vert(bm, verts=trong, factor=0.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
        bm.normal_update()
        for v in bm.verts:
            lun = max(0.0, (goc_co[v] - v.co).dot(v.normal))
            v.co += v.normal * (day + lun)
        if ten == "Ao":
            _rung_ao(bm, lv, X, pz)
        else:
            for v in bm.verts:
                if lv[v] in ("dui", "bap"):
                    s = "_l" if v.co.x * X["foot_l"].x > 0 else "_r"
                    tr = X["thigh" + s]; ft = X["foot" + s]
                    d = (ft - tr); t = max(0.0, min(1.0, (v.co - tr).dot(d) / d.length_squared))
                    truc = tr + d * t
                    r = Vector((v.co.x - truc.x, v.co.y - truc.y, 0.0))
                    if r.length > 1e-4: v.co += r.normalized() * (0.006 + 0.03 * t)
        uv = bm.loops.layers.uv.active or bm.loops.layers.uv.new()
        for f in bm.faces:
            nn = f.normal; ax = max(range(3), key=lambda k: abs(nn[k]))
            for lp in f.loops:
                c = lp.vert.co
                a, b = ((c.y, c.z), (c.x, c.z), (c.x, c.y))[ax]
                lp[uv].uv = (a / QA_O, b / QA_O)
        bm.to_mesh(n.data); bm.free()
        n.data.materials.clear(); n.data.materials.append(mat)
        n.name = "%s_%s_L%d" % (TEN, ten, idx)
        ket.append(n)
    return ket

def _rung_ao(bm, lv, X, pz):
    """vải áo rủ: phía trước ngực căng thẳng qua hai bên ngực rồi buông thẳng xuống, không ôm khe ngực / dưới ngực"""
    than = [v for v in bm.verts if lv[v] in ("than", "hong", "dui", "co")]
    if not than: return
    cy = sum(v.co.y for v in than) / len(than)
    truoc = [v for v in than if v.co.y < cy]          # mặt trước = -Y (Blender)
    # chiều cao ngực: nơi thân nhô ra trước nhiều nhất trong khoảng eo..vai
    zs = [v for v in truoc if pz + 0.12 < v.co.z < X["neck_01"].z - 0.05]
    if not zs: return
    dinh = min(zs, key=lambda v: v.co.y); zn = dinh.co.z
    # mặt cắt ngang tại tầm ngực: y nhỏ nhất theo từng dải x 1,5 cm, rồi lấy bao (min trong ±6 cm) để vải căng qua khe ngực
    B = 0.015; prof = {}
    for v in truoc:
        if abs(v.co.z - zn) < 0.05:
            k = int(math.floor(v.co.x / B)); prof[k] = min(prof.get(k, 9.0), v.co.y)
    if not prof: return
    def bao(x):
        k = int(math.floor(x / B)); m = 9.0
        for j in range(k - 4, k + 5):
            if j in prof: m = min(m, prof[j])
        return m
    for v in truoc:
        z = v.co.z
        if z > zn + 0.07 or z < pz - 0.06: continue
        y0 = bao(v.co.x)
        if y0 > 8.0: continue
        if z <= zn:
            muc = y0 + (zn - z) * 0.10          # buông gần thẳng xuống, hơi thu vào
        else:
            muc = y0 + (z - zn) * 0.9           # từ đỉnh ngực lên xương đòn
        if v.co.y > muc:
            # chỉ kéo ra những chỗ lõm (khe ngực, dưới ngực, bụng); hai bên sườn giữ nguyên
            w = max(0.0, min(1.0, (cy - v.co.y) / 0.06))
            v.co.y = v.co.y + (muc - v.co.y) * w
