# -*- coding: utf-8 -*-
# Ảnh nền render cho 3 minigame ở quán photo (scripts/mg_scan.gd, mg_banner.gd, mg_cat.gd).
# Camera trực giao nhìn thẳng xuống, khung 12,8 x 7,2 đơn vị = khung thiết kế 1280 x 720 px của minigame
# (1 đơn vị = 100 px). Vị trí máy móc khớp đúng các hằng số bố cục trong script GDScript; phần động
# (tờ giấy, đèn quét, banner, khung gỗ, laser, dao, tay kéo) vẫn vẽ 2D đè lên.
# Chạy trong Blender (MCP):  NEN_DIR = "E:/gialaptrano/textures/minigame"; exec(open(".../minigame_nen.py").read())
import math
import bpy
import bmesh

NEN_DIR = globals().get("NEN_DIR", "E:/gialaptrano/textures/minigame")
CAO, RONG = 1080, 1920


# ---------------------------------------------------------------- toạ độ, cảnh

def P(x, y):
    """Toạ độ thiết kế (px) -> Blender (x, y)."""
    return (x / 100.0 - 6.4, 3.6 - y / 100.0)


def canh_moi(ten):
    sc = bpy.data.scenes.get(ten)
    if sc is not None:
        for o in list(sc.objects):
            bpy.data.objects.remove(o, do_unlink=True)
    else:
        sc = bpy.data.scenes.new(ten)
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = RONG
    sc.render.resolution_y = CAO
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "PNG"
    try:
        sc.view_settings.view_transform = "AgX"
        sc.view_settings.look = "AgX - Medium High Contrast"
        sc.view_settings.exposure = 0.55
    except Exception:
        pass
    ee = sc.eevee
    for k, v in (("taa_render_samples", 64), ("use_raytracing", True), ("use_shadows", True),
                 ("shadow_ray_count", 3), ("shadow_step_count", 12), ("use_fast_gi", True)):
        if hasattr(ee, k):
            setattr(ee, k, v)
    w = bpy.data.worlds.new(ten + "_W")
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.09, 0.085, 0.08, 1)
    bg.inputs[1].default_value = 1.0
    sc.world = w
    # camera trực giao
    cd = bpy.data.cameras.new(ten + "_Cam")
    cd.type = "ORTHO"
    cd.ortho_scale = 12.8
    cd.clip_end = 100
    cam = bpy.data.objects.new(ten + "_Cam", cd)
    cam.location = (0, 0, 20)
    sc.collection.objects.link(cam)
    sc.camera = cam
    # nắng mềm từ trên bên trái + đèn vùng lớn bổ sung
    sd = bpy.data.lights.new(ten + "_Nang", "SUN")
    sd.energy = 2.4
    sd.angle = math.radians(9)
    sd.color = (1.0, 0.96, 0.9)
    sun = bpy.data.objects.new(ten + "_Nang", sd)
    sun.rotation_euler = (math.radians(42), math.radians(-22), math.radians(-35))
    sc.collection.objects.link(sun)
    ad = bpy.data.lights.new(ten + "_Den", "AREA")
    ad.energy = 260
    ad.size = 14
    ad.color = (1.0, 0.98, 0.95)
    den = bpy.data.objects.new(ten + "_Den", ad)
    den.location = (-2.5, 2.0, 9)
    sc.collection.objects.link(den)
    return sc


# ---------------------------------------------------------------- vật liệu

_mats = {}
for _m in [m for m in bpy.data.materials if m.name.startswith("MG_")]:
    bpy.data.materials.remove(_m)
for _i in [i for i in bpy.data.images if i.name.startswith(("go_", "tham_"))]:
    bpy.data.images.remove(_i)


def _bsdf(m):
    return m.node_tree.nodes.get("Principled BSDF")


def vl(ten, mau, nham=0.5, kim=0.0, nhieu=0.0, ty_nhieu=40.0, phu=0.0):
    """Vật liệu cơ bản; nhieu > 0: sần (bump nhiễu); phu > 0: lớp phủ bóng (coat)."""
    if ten in _mats:
        return _mats[ten]
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    b = _bsdf(m)
    b.inputs["Base Color"].default_value = (*mau, 1)
    b.inputs["Roughness"].default_value = nham
    b.inputs["Metallic"].default_value = kim
    if phu > 0 and "Coat Weight" in b.inputs:
        b.inputs["Coat Weight"].default_value = phu
        b.inputs["Coat Roughness"].default_value = 0.05
    if nhieu > 0:
        nt = m.node_tree
        nz = nt.nodes.new("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = ty_nhieu
        nz.inputs["Detail"].default_value = 8
        bp = nt.nodes.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = nhieu
        bp.inputs["Distance"].default_value = 0.02
        nt.links.new(nz.outputs["Fac"], bp.inputs["Height"])
        nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    _mats[ten] = m
    return m


def vl_anh(ten, anh, ty_le=1.0, nham=0.5, bump=0.15, xoay=0.0, mau_nhan=None, kim=0.0):
    """Vật liệu dùng ảnh texture lặp (toạ độ Generated theo thế giới), bump lấy từ chính ảnh."""
    if ten in _mats:
        return _mats[ten]
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    nt = m.node_tree
    b = _bsdf(m)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1.0 / ty_le, 1.0 / ty_le, 1.0)
    mp.inputs["Rotation"].default_value = (0, 0, xoay)
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    im = nt.nodes.new("ShaderNodeTexImage")
    im.image = bpy.data.images.load(NEN_DIR + "/" + anh, check_existing=True)
    im.extension = "REPEAT"
    nt.links.new(mp.outputs["Vector"], im.inputs["Vector"])
    if mau_nhan is not None:
        mx = nt.nodes.new("ShaderNodeMix")
        mx.data_type = "RGBA"
        mx.blend_type = "MULTIPLY"
        mx.inputs["Factor"].default_value = 1.0
        mx.inputs[7].default_value = (*mau_nhan, 1)
        nt.links.new(im.outputs["Color"], mx.inputs[6])
        nt.links.new(mx.outputs[2], b.inputs["Base Color"])
    else:
        nt.links.new(im.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = nham
    b.inputs["Metallic"].default_value = kim
    if bump > 0:
        bp = nt.nodes.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump
        bp.inputs["Distance"].default_value = 0.01
        nt.links.new(im.outputs["Color"], bp.inputs["Height"])
        nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    _mats[ten] = m
    return m


# ---------------------------------------------------------------- hình khối

def _obj(sc, ten, me, mat):
    o = bpy.data.objects.new(ten, me)
    sc.collection.objects.link(o)
    if mat is not None:
        o.data.materials.append(mat)
    return o


def hop(sc, ten, x, y, w, h, z0, z1, mat, vat=0.0, xoay=0.0, seg=4):
    """Hộp theo hình chữ nhật thiết kế (x, y, w, h px), cao z0..z1 đơn vị Blender; vat = bo cạnh."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    me = bpy.data.meshes.new(ten)
    bm.to_mesh(me)
    bm.free()
    o = _obj(sc, ten, me, mat)
    cx, cy = P(x + w / 2.0, y + h / 2.0)
    o.location = (cx, cy, (z0 + z1) / 2.0)
    o.scale = (w / 100.0, h / 100.0, z1 - z0)
    o.rotation_euler = (0, 0, xoay)
    # áp tỉ lệ + xoay vào lưới (bevel đều cạnh, toạ độ Object của texture = đơn vị thế giới)
    me.transform(o.matrix_basis.to_3x3().to_4x4())
    o.scale = (1, 1, 1)
    o.rotation_euler = (0, 0, 0)
    if vat > 0:
        md = o.modifiers.new("Vat", "BEVEL")
        md.width = vat
        md.segments = seg
        md.limit_method = "NONE"
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def tru(sc, ten, x, y, r, z0, z1, mat, seg=48, vat=0.0):
    """Trụ đứng tâm (x, y) px, bán kính r px."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r / 100.0, radius2=r / 100.0, depth=z1 - z0)
    me = bpy.data.meshes.new(ten)
    bm.to_mesh(me)
    bm.free()
    o = _obj(sc, ten, me, mat)
    cx, cy = P(x, y)
    o.location = (cx, cy, (z0 + z1) / 2.0)
    if vat > 0:
        md = o.modifiers.new("Vat", "BEVEL")
        md.width = vat
        md.segments = 3
        md.limit_method = "ANGLE"
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def tru_nam(sc, ten, x, y, r, dai, z, mat, xoay=0.0, seg=40):
    """Trụ nằm ngang (trục theo x thiết kế, xoay quanh trục đứng), tâm (x, y) px."""
    o = tru(sc, ten, 0, 0, r, -dai / 200.0, dai / 200.0, mat, seg)
    cx, cy = P(x, y)
    o.location = (cx, cy, z)
    o.rotation_euler = (0, math.radians(90), xoay)
    return o


def xuyen(sc, ten, x, y, R, r, z, mat):
    """Vòng xuyến nằm (cuộn băng dính, vòng kéo)."""
    bpy.ops.mesh.primitive_torus_add(major_radius=R / 100.0, minor_radius=r / 100.0, major_segments=48, minor_segments=16)
    o = bpy.context.active_object
    for c in o.users_collection:
        c.objects.unlink(o)
    sc.collection.objects.link(o)
    o.name = ten
    cx, cy = P(x, y)
    o.location = (cx, cy, z)
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def chu(sc, ten, txt, x, y, co, z, mat, xoay=0.0, day=0.002):
    cu = bpy.data.curves.new(ten, "FONT")
    cu.body = txt
    cu.size = co / 100.0
    cu.extrude = day
    cu.align_x = "LEFT"
    o = _obj(sc, ten, cu, mat)
    cx, cy = P(x, y)
    o.location = (cx, cy, z)
    o.rotation_euler = (0, 0, xoay)
    return o


def ong(sc, ten, diem, r, mat):
    """Dây / ống mềm đi qua các điểm (x, y, z) với z đơn vị Blender."""
    cu = bpy.data.curves.new(ten, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = r / 100.0
    cu.bevel_resolution = 4
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(diem) - 1)
    for bp, (x, y, z) in zip(sp.bezier_points, diem):
        cx, cy = P(x, y)
        bp.co = (cx, cy, z)
        bp.handle_left_type = bp.handle_right_type = "AUTO"
    return _obj(sc, ten, cu, mat)


def mat_ban(sc, anh, ty_le, ten):
    """Mặt bàn phủ kín khung hình."""
    hop(sc, ten, -40, -40, 1360, 800, -0.2, 0.0, vl_anh(ten, anh, ty_le, nham=0.62, bump=0.12))


def render(sc, file):
    win = bpy.context.window
    cu = win.scene
    win.scene = sc
    bpy.context.view_layer.update()
    sc.render.filepath = NEN_DIR + "/" + file
    bpy.ops.render.render(write_still=True, scene=sc.name)
    win.scene = cu
    print("render", file)


# ---------------------------------------------------------------- 1) bàn máy scan

def nen_scan():
    sc = canh_moi("MG_Scan")
    mat_ban(sc, "go_toi.png", 8.0, "MG_GoToi")
    nhua = vl("MG_NhuaBac", (0.62, 0.63, 0.65), 0.32, nhieu=0.08, ty_nhieu=300, phu=0.3)
    nhua_toi = vl("MG_NhuaToi", (0.2, 0.21, 0.22), 0.4, nhieu=0.05, ty_nhieu=200)
    kinh = vl("MG_Kinh", (0.012, 0.016, 0.022), 0.04, phu=1.0)
    den_bong = vl("MG_DenBong", (0.01, 0.01, 0.012), 0.12, phu=1.0)
    man = vl("MG_ManHinh", (0.0, 0.0, 0.0), 0.3)
    chu_m = vl("MG_ChuXam", (0.22, 0.23, 0.25), 0.5)
    # máy scan (MAY 56,88,640,476): thân, gioăng đen, kính (KINH 86,116,580,418), dải nút, bản lề
    hop(sc, "Scan_Than", 56, 88, 640, 476, 0.0, 0.42, nhua, vat=0.09)
    hop(sc, "Scan_Gioang", 80, 110, 592, 430, 0.40, 0.43, nhua_toi, vat=0.01)
    hop(sc, "Scan_Kinh", 86, 116, 580, 418, 0.41, 0.435, kinh, vat=0.004)
    hop(sc, "Scan_Dai", 68, 542, 616, 16, 0.42, 0.44, vl("MG_NhuaBac2", (0.5, 0.51, 0.53), 0.35), vat=0.02)
    for k in range(3):
        tru(sc, "Scan_Nut%d" % k, 596 + k * 34, 550, 9, 0.42, 0.47, vl("MG_Nut", (0.82, 0.83, 0.85), 0.25, phu=0.5), vat=0.02)
    for hx in (126, 506):
        hop(sc, "Scan_BanLe%d" % hx, hx, 82, 120, 12, 0.3, 0.48, nhua_toi, vat=0.03)
    chu(sc, "Scan_Ten", "CanoScan  LiDE 400", 82, 556, 12, 0.442, chu_m)
    # máy tính bảng nằm trên bàn (MH 726,88,500,476), màn hình đen để vẽ 2D lên
    hop(sc, "Tab_Than", 726, 88, 500, 476, 0.0, 0.09, den_bong, vat=0.12)
    hop(sc, "Tab_Vien", 726 + 3, 88 + 3, 494, 470, 0.09, 0.093, vl("MG_VienNhom", (0.55, 0.56, 0.58), 0.25, kim=1.0), vat=0.1)
    hop(sc, "Tab_Man", 738, 100, 476, 446, 0.09, 0.096, man)
    tru(sc, "Tab_Cam", 976, 94, 3, 0.09, 0.1, vl("MG_Cam", (0.05, 0.06, 0.1), 0.1))
    # dây USB từ máy scan sang máy tính bảng
    ong(sc, "Day", [(694, 470, 0.15), (712, 520, 0.04), (735, 585, 0.03), (780, 600, 0.03), (870, 566, 0.04)], 4, vl("MG_Day", (0.08, 0.08, 0.09), 0.5))
    # bút bi và kẹp giấy ở khe giữa
    tru_nam(sc, "But", 712, 260, 5, 160, 0.05, vl("MG_But", (0.1, 0.25, 0.7), 0.3, phu=0.6), xoay=math.radians(80))
    tru_nam(sc, "But_Nap", 714, 196, 5.5, 34, 0.055, vl("MG_ButNap", (0.08, 0.15, 0.45), 0.3), xoay=math.radians(80))
    for k, (kx, ky) in enumerate(((24, 200), (30, 240), (20, 460))):
        xuyen(sc, "Kep%d" % k, kx, ky, 7, 1.0, 0.01, vl("MG_Kep", (0.75, 0.76, 0.8), 0.2, kim=1.0))
    render(sc, "nen_scan.png")


# ---------------------------------------------------------------- 2) bàn dán banner

def nen_banner():
    sc = canh_moi("MG_Banner")
    mat_ban(sc, "go_ban.png", 8.0, "MG_GoBan")
    # cuộn bạt hiflex nằm dưới góc trái
    tru_nam(sc, "Cuon", 400, 640, 34, 360, 0.34, vl("MG_Bat", (0.9, 0.9, 0.88), 0.45, nhieu=0.05, ty_nhieu=120))
    tru_nam(sc, "Cuon_Loi", 400, 640, 12, 376, 0.34, vl("MG_LoiGiay", (0.55, 0.4, 0.25), 0.7))
    # cuộn băng dính
    xuyen(sc, "BangDinh", 690, 642, 30, 13, 0.13, vl("MG_BangDinh", (0.75, 0.55, 0.25), 0.15, phu=0.8))
    # kéo: hai lưỡi + hai vòng cán cam
    thep = vl("MG_Thep", (0.75, 0.77, 0.8), 0.18, kim=1.0)
    cam = vl("MG_CanCam", (0.95, 0.45, 0.08), 0.35, phu=0.4)
    for k, g in enumerate((-0.12, 0.12)):
        hop(sc, "Keo_Luoi%d" % k, 820, 632, 190, 10, 0.02 + k * 0.02, 0.04 + k * 0.02, thep, vat=0.01, xoay=g)
    xuyen(sc, "Keo_Vong1", 1035, 622, 20, 6, 0.06, cam)
    xuyen(sc, "Keo_Vong2", 1038, 660, 20, 6, 0.06, cam)
    tru(sc, "Keo_Oc", 912, 637, 5, 0.04, 0.07, thep)
    # hộp ghim + bút chì ở góc trên trái
    hop(sc, "HopGhim", 26, 82, 110, 64, 0.0, 0.2, vl("MG_HopGhim", (0.85, 0.12, 0.1), 0.4), vat=0.02)
    hop(sc, "HopGhim_Nhan", 40, 96, 82, 36, 0.2, 0.205, vl("MG_NhanGhim", (0.95, 0.92, 0.8), 0.6))
    chu(sc, "HopGhim_Chu", "No.23/13", 48, 122, 16, 0.21, vl("MG_ChuDen", (0.05, 0.05, 0.05), 0.5))
    tru_nam(sc, "ButChi", 260, 112, 6, 180, 0.06, vl("MG_ButChi", (0.95, 0.75, 0.1), 0.45), xoay=math.radians(-8), seg=6)
    render(sc, "nen_banner.png")


# ---------------------------------------------------------------- 3) máy xén giấy

def nen_cat():
    sc = canh_moi("MG_Cat")
    mat_ban(sc, "go_toi.png", 8.0, "MG_GoToi")
    D = 180   # máy đặt giữa màn hình (bảng bên phải đã bỏ, phiếu đơn dán bên trái)
    son = vl("MG_SonBua", (0.07, 0.13, 0.11), 0.5, kim=0.3, nhieu=0.35, ty_nhieu=90)
    thep = vl("MG_Thep", (0.75, 0.77, 0.8), 0.22, kim=1.0, nhieu=0.02, ty_nhieu=400)
    # thân gang (MAY 50,92,820,556)
    hop(sc, "Xen_Than", 50 + D, 92, 820, 556, 0.0, 0.5, son, vat=0.1)
    # thảm cắt (90,242,710,366)
    hop(sc, "Xen_Tham", 90 + D, 242, 710, 366, 0.5, 0.515, vl_anh("MG_Tham", "tham_cat.png", 10.24, nham=0.7, bump=0.05), vat=0.005)
    # thanh chặn inox (THUOC 130,196,660,46 nới thêm)
    hop(sc, "Xen_Chan", 116 + D, 190, 688, 58, 0.5, 0.62, thep, vat=0.02)
    for xx in (124 + D, 796 + D):
        tru(sc, "Xen_OcChan%d" % xx, xx, 219, 6, 0.6, 0.64, thep, seg=6)
    # ray dẫn dao bên phải (tay kéo vẽ 2D)
    hop(sc, "Xen_Ray", 806 + D, 120, 44, 500, 0.5, 0.58, vl("MG_ThepToi", (0.32, 0.33, 0.35), 0.3, kim=1.0), vat=0.02)
    # tem nhôm tên máy
    hop(sc, "Xen_Tem", 86 + D, 114, 150, 50, 0.5, 0.505, vl("MG_Nhom", (0.8, 0.81, 0.83), 0.35, kim=1.0, nhieu=0.02, ty_nhieu=500), vat=0.004)
    chu(sc, "Xen_TemChu", "IDEAL 4705", 98 + D, 140, 18, 0.506, vl("MG_ChuXanh", (0.06, 0.12, 0.1), 0.5))
    chu(sc, "Xen_TemChu2", "Made in Germany", 98 + D, 156, 10, 0.506, vl("MG_ChuXanh", (0.06, 0.12, 0.1), 0.5))
    # ốc bốn góc
    for (ox, oy) in ((72 + D, 114), (848 + D, 114), (72 + D, 626), (780 + D, 626)):
        tru(sc, "Xen_Oc%d_%d" % (ox, oy), ox, oy, 7, 0.5, 0.53, thep, seg=6)
    # tờ giấy vụn trên bàn
    hop(sc, "Vun1", 1120, 640, 60, 10, 0.0, 0.003, vl("MG_GiayVun", (0.9, 0.9, 0.88), 0.8), xoay=0.3)
    render(sc, "nen_cat.png")


nen_scan()
nen_banner()
nen_cat()
