extends CharacterBody3D
## Nhân vật góc nhìn thứ nhất: WASD di chuyển, chuột nhìn, Shift chạy, Space nhảy, E tương tác,
## Q giơ tay xem đồng hồ. (Esc mở menu tạm dừng: xử lý trong hud.gd)

signal interact(target: Node)
signal stand_requested     # đang ngồi bấm E (không nhắm vào vật gì): xin đứng dậy

const SPEED: float = 1.45       # đi bộ ~5 km/h
const SPRINT: float = 3.2       # chạy bộ
const ACCEL: float = 7.0        # tăng tốc / dừng dần như người thật
const DECEL: float = 9.0
const JUMP: float = 4.2
const GRAVITY: float = 12.0
const SENS: float = 0.0025

var locked: bool = false
var crouching: bool = false  # Ctrl: cúi người (đi chậm, khó bị bảo vệ phát hiện)
var target: Node = null
var cam: Camera3D
var ray: RayCast3D
var pitch: float = 0.0
var viewmodel: Node3D
var wrist: Node3D      # tay trái (đeo đồng hồ)
var arm_r: Node3D      # tay phải
var watch_label: Label3D
var watch_raised: bool = false
# Hai tay luôn ở mép dưới màn hình (kiểu CS2). Toạ độ theo camera.
const ARM_IDLE_POS: Vector3 = Vector3(0.27, -0.25, -0.46)   # tay phải; tay trái lật dấu x
const ARM_IDLE_ROT: Vector3 = Vector3(0.34, 0.24, -0.3)    # tay phải; tay trái lật dấu y, z
# Xem đồng hồ (kiểu Green Hell): cẳng tay trái nằm ngang từ mép trái, nắm tay, mặt đồng hồ quay về camera
const WRIST_UP: Vector3 = Vector3(-0.035, -0.165, -0.36)
var WRIST_UP_ROT: Vector3 = (Basis(Vector3.UP, -PI / 2.0) * Basis(Vector3.BACK, deg_to_rad(-74.0)) * Basis(Vector3.RIGHT, 0.12)).get_euler()
# Cầm giấy hai tay: bàn tay dựng đứng hai mép, lòng bàn tay hướng vào giấy, ngón cái ở mặt trước
var DOC_ROT_R: Vector3 = (Basis(Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, -1, 0)) * Basis(Vector3.RIGHT, -0.12)).get_euler()
var DOC_ROT_L: Vector3 = (Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0)) * Basis(Vector3.RIGHT, -0.12)).get_euler()
var _w_watch: float = 0.0   # 0..1: mức giơ tay xem đồng hồ
var _w_dig: float = 0.0     # 0..1: mức cúi người bới
var _bob_t: float = 0.0
var _bob_amp: float = 0.0
var _cam_y: float = 0.7
var _life_t: float = 0.0
const STEP_H: float = 0.3      # bước qua bậc / vật thấp (gạch vụn, mép bồn cây) không bị chặn đứng
var _ket_t: float = 0.0        # thời gian đang cố đi mà không nhích được
var _ket_pos: Vector3 = Vector3.ZERO
# ---- thân thể đầy đủ (models/nguoi/toi.glb, cao ~1,68 m, mắt 1,58 m)
const LOP_THAN_DU: int = 2      # lớp hình 2: thân đủ đầu (bóng, gương)
const LOP_GOC_NHAT: int = 4     # lớp hình 3: thân góc thứ nhất + tay cầm đồ (gương không vẽ)
var _step_off: float = 0.0      # bù độ cao camera khi bước lên / xuống bậc: camera nâng hạ mượt
var _last_y: float = 0.0
var _lop_t: float = 0.0
var _nhay_t: float = 0.0        # còn hiệu lực bao lâu cho lần bấm Space nhảy
const PITCH_CUI: float = 1.1
const THAN_LUI: float = 0.17   # lùi thân ra sau mắt một chút: cúi xuống thấy ngực, bụng, chân như người thật
var than: Node3D = null        # bản nhìn thấy (đầu + hai tay thu về 0, không đổ bóng)
var than_bong: Node3D = null   # bản chỉ đổ bóng (đủ đầu, tay)
var _than_aps: Array = []
var _than_anim: String = ""
var _than_md: Array = []       # các SkeletonModifier3D than_an.gd (ẩn đầu / tay của thân)
var _w_tay_l: float = 0.0      # 0..1: tay trái góc nhìn thứ nhất đang được dùng (xem đồng hồ, bới)
var _w_tay_r: float = 0.0      # 0..1: tay phải đang được dùng (cầm đồ, giấy tờ, nhặt, ăn uống, bới)


func _ready() -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.75
	cs.shape = cap
	add_child(cs)

	cam = Camera3D.new()
	cam.position = Vector3(0, 0.7, 0)
	cam.fov = 75.0
	add_child(cam)
	cam.make_current()

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -3.2)
	cam.add_child(ray)
	ray.add_exception(self)
	viewmodel = Node3D.new()
	viewmodel.scale = Vector3.ONE * 0.5  # thu nhỏ & kéo sát camera: hình y hệt nhưng không xuyên tường
	cam.add_child(viewmodel)
	wrist = _make_arm(-1.0, true)
	arm_r = _make_arm(1.0, false)
	_update_arms(0.0)


## Một cánh tay gắn vào camera (trong khung "viewmodel" thu nhỏ 1/2 để không bao giờ xuyên tường).
## Dùng mô hình Blender (models/tay/tay_<tư thế>.glb); thiếu file thì dựng bằng khối hộp.
## Tay trái là bản lật gương của tay phải và có đồng hồ ở cổ tay.
func _make_arm(side: float, watch: bool) -> Node3D:
	var arm: Node3D = Node3D.new()
	viewmodel.add_child(arm)
	var mir: Node3D = Node3D.new()
	mir.name = "mirror"
	mir.scale = Vector3(side, 1, 1)
	arm.add_child(mir)
	if _load_pose_meshes():
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "hand"
		mi.mesh = _pose_meshes["tha_long"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mir.add_child(mi)
		_apply_hand_mats(mi)
	else:
		_box_arm(mir, side)
	var grip: Node3D = Node3D.new()
	grip.name = "grip"
	grip.position = GRIP_POS
	mir.add_child(grip)
	if watch:
		# dây đồng hồ: vòng elip dẹt ôm quanh cổ tay (cổ tay rộng 6,8 cm, dày 4,6 cm ở z = 0.04..0.08)
		var smat: StandardMaterial3D = StandardMaterial3D.new()
		smat.albedo_color = Color(0.09, 0.08, 0.075)
		smat.roughness = 0.55
		smat.metallic_specular = 0.3
		smat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var strap: MeshInstance3D = MeshInstance3D.new()
		strap.mesh = _band_mesh(0.0372, 0.0262, 0.0032, 0.02)
		strap.position = Vector3(0, -0.001, WATCH_Z)
		strap.material_override = smat
		strap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.add_child(strap)
		# khóa dây ở mặt dưới
		var buckle: MeshInstance3D = MeshInstance3D.new()
		var bb: BoxMesh = BoxMesh.new()
		bb.size = Vector3(0.016, 0.003, 0.022)
		buckle.mesh = bb
		buckle.position = Vector3(0, -0.0305, WATCH_Z)
		var bmat: StandardMaterial3D = StandardMaterial3D.new()
		bmat.albedo_color = Color(0.7, 0.7, 0.72)
		bmat.metallic = 1.0
		bmat.roughness = 0.3
		buckle.material_override = bmat
		arm.add_child(buckle)
		# vỏ đồng hồ nằm trên dây, mặt kính sẫm
		var case_mi: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.0205
		cm.bottom_radius = 0.0215
		cm.height = 0.009
		cm.radial_segments = 32
		case_mi.mesh = cm
		case_mi.position = Vector3(0, 0.0295, WATCH_Z)
		var cmat: StandardMaterial3D = StandardMaterial3D.new()
		cmat.albedo_color = Color(0.2, 0.2, 0.22)
		cmat.metallic = 0.85
		cmat.roughness = 0.35
		case_mi.material_override = cmat
		arm.add_child(case_mi)
		var face_mi: MeshInstance3D = MeshInstance3D.new()
		var fm: CylinderMesh = CylinderMesh.new()
		fm.top_radius = 0.0172
		fm.bottom_radius = 0.0172
		fm.height = 0.0015
		fm.radial_segments = 32
		face_mi.mesh = fm
		face_mi.position = Vector3(0, 0.0343, WATCH_Z)
		var fmat: StandardMaterial3D = StandardMaterial3D.new()
		fmat.albedo_color = Color(0.03, 0.035, 0.045)
		fmat.roughness = 0.08
		fmat.metallic_specular = 0.8
		face_mi.material_override = fmat
		arm.add_child(face_mi)
		watch_label = Label3D.new()
		watch_label.position = Vector3(0, 0.0352, WATCH_Z)
		# nằm trên mặt đồng hồ; chữ đứng thẳng khi giơ tay xem (đầu chữ hướng về phía khuỷu... xoay 90°)
		watch_label.rotation = Vector3(-PI / 2.0, PI / 2.0, 0)
		watch_label.pixel_size = 0.0001
		watch_label.font_size = 64
		watch_label.outline_size = 0
		watch_label.modulate = Color(0.55, 1.0, 0.65)
		watch_label.double_sided = false
		watch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		watch_label.text = "07:00"
		arm.add_child(watch_label)
	return arm


const WATCH_Z: float = 0.05


## Dải vòng elip dẹt (dây đồng hồ) quanh trục Z: bán trục trong rx, ry; dày th; rộng w.
func _band_mesh(rx: float, ry: float, th: float, w: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 40
	for i in n:
		var a0: float = TAU * i / n
		var a1: float = TAU * (i + 1) / n
		var quads: Array = []
		for e in [[a0, a1]]:
			var c0: Vector2 = Vector2(cos(e[0]), sin(e[0]))
			var c1: Vector2 = Vector2(cos(e[1]), sin(e[1]))
			var i0: Vector3 = Vector3(c0.x * rx, c0.y * ry, 0)
			var i1: Vector3 = Vector3(c1.x * rx, c1.y * ry, 0)
			var o0: Vector3 = Vector3(c0.x * (rx + th), c0.y * (ry + th), 0)
			var o1: Vector3 = Vector3(c1.x * (rx + th), c1.y * (ry + th), 0)
			var h: Vector3 = Vector3(0, 0, w / 2.0)
			# mặt ngoài, mặt trong, hai mép
			quads.append([o0 - h, o1 - h, o1 + h, o0 + h])
			quads.append([i0 + h, i1 + h, i1 - h, i0 - h])
			quads.append([i0 - h, i1 - h, o1 - h, o0 - h])
			quads.append([o0 + h, o1 + h, i1 + h, i0 + h])
		for q in quads:
			for idx in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[idx])
	st.generate_normals()
	return st.commit()


const HAND_POSES: Array = ["tha_long", "cao", "nam", "kep"]
const GRIP_POS: Vector3 = Vector3(0.0, -0.032, -0.072)  # tâm nắm tay (toạ độ bàn tay)
var _pose_meshes: Dictionary = {}


func _load_pose_meshes() -> bool:
	if not _pose_meshes.is_empty():
		return true
	for p in HAND_POSES:
		var path: String = "res://models/tay/tay_%s.glb" % p
		if not ResourceLoader.exists(path):
			_pose_meshes.clear()
			return false
		var n: Node = (load(path) as PackedScene).instantiate()
		var mis: Array = n.find_children("*", "MeshInstance3D", true, false)
		if not mis.is_empty():
			_pose_meshes[p] = (mis[0] as MeshInstance3D).mesh
		n.free()
	return _pose_meshes.size() == HAND_POSES.size()


func _set_pose(arm: Node3D, pose: String) -> void:
	var hand: MeshInstance3D = arm.get_node_or_null("mirror/hand") as MeshInstance3D
	if hand != null and _pose_meshes.has(pose) and hand.mesh != _pose_meshes[pose]:
		hand.mesh = _pose_meshes[pose]
		_apply_hand_mats(hand)


# ---- chất liệu da / vải / móng cho tay (thay vật liệu trơn trong file glb)
var _mat_skin: StandardMaterial3D
var _mat_skin_vr: StandardMaterial3D   # tay VR Hands (PolyOne Studio, CC BY 4.0): texture gốc + lớp chi tiết UV2
var _mat_cloth: StandardMaterial3D
var _mat_nail: StandardMaterial3D


func _hand_mats() -> void:
	if _mat_skin != null:
		return
	_mat_skin = StandardMaterial3D.new()
	_mat_skin.albedo_color = Color(0.8, 0.62, 0.53)
	_mat_skin.vertex_color_use_as_albedo = true      # đầu ngón, khớp hồng hơn; lòng bàn tay sáng; cẳng tay rám
	_mat_skin.roughness = 0.62
	_mat_skin.metallic_specular = 0.35
	_mat_skin.rim_enabled = true                      # viền sáng mềm như da thật
	_mat_skin.rim = 0.15
	_mat_skin.rim_tint = 0.4
	_mat_skin.subsurf_scatter_enabled = true          # ánh sáng xuyên da (Forward+)
	_mat_skin.subsurf_scatter_strength = 0.3
	_mat_skin.subsurf_scatter_skin_mode = true
	_mat_skin_vr = StandardMaterial3D.new()
	_mat_skin_vr.albedo_color = Color(0.96, 0.85, 0.77)  # ấm hơn texture gốc (hơi hồng)
	if ResourceLoader.exists("res://textures/tay/tay_vr_mau_da.png"):
		_mat_skin_vr.albedo_texture = load("res://textures/tay/tay_vr_mau_da.png")
	_mat_skin_vr.roughness = 0.6
	_mat_skin_vr.metallic_specular = 0.35
	_mat_skin_vr.rim_enabled = true
	_mat_skin_vr.rim = 0.15
	_mat_skin_vr.rim_tint = 0.4
	_mat_skin_vr.subsurf_scatter_enabled = true
	_mat_skin_vr.subsurf_scatter_strength = 0.3
	_mat_skin_vr.subsurf_scatter_skin_mode = true
	if ResourceLoader.exists("res://textures/tay/da_normal.png"):
		# lỗ chân lông, vân da: lớp chi tiết theo UV2 (chiếu hộp, lặp mỗi 5 cm)
		_mat_skin_vr.detail_enabled = true
		_mat_skin_vr.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
		_mat_skin_vr.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		_mat_skin_vr.detail_albedo = load("res://textures/tay/da_chi_tiet_nhe.png")
		_mat_skin_vr.detail_normal = load("res://textures/tay/da_normal.png")
	_mat_skin_vr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_cloth = StandardMaterial3D.new()
	_mat_cloth.albedo_color = Color(0.17, 0.22, 0.34)
	_mat_cloth.roughness = 0.95
	_mat_cloth.metallic_specular = 0.15
	_mat_nail = StandardMaterial3D.new()
	_mat_nail.albedo_color = Color(0.86, 0.66, 0.62)
	_mat_nail.roughness = 0.3
	_mat_nail.vertex_color_use_as_albedo = false
	for spec in [[_mat_skin, "da_chi_tiet", "da_normal", "da_nham", 0.05], [_mat_cloth, "vai_chi_tiet", "vai_normal", "", 0.12]]:
		var m: StandardMaterial3D = spec[0]
		var a: String = "res://textures/tay/%s.png" % spec[1]
		if ResourceLoader.exists(a):
			m.albedo_texture = load(a)
		var n: String = "res://textures/tay/%s.png" % spec[2]
		if ResourceLoader.exists(n):
			m.normal_enabled = true
			m.normal_texture = load(n)
			m.normal_scale = 0.7
		if str(spec[3]) != "" and ResourceLoader.exists("res://textures/tay/%s.png" % spec[3]):
			m.roughness_texture = load("res://textures/tay/%s.png" % spec[3])
			m.roughness = 1.0
		# chiếu theo toạ độ của chính bàn tay: lặp mỗi vài cm, không cần UV
		m.uv1_triplanar = true
		m.uv1_world_triplanar = false
		m.uv1_scale = Vector3.ONE / float(spec[4])
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


func _apply_hand_mats(hand: MeshInstance3D) -> void:
	_hand_mats()
	for i in hand.mesh.get_surface_count():
		var sm: Material = hand.mesh.surface_get_material(i)
		var nm: String = sm.resource_name.to_lower() if sm != null else ""
		if nm.begins_with("davr"):
			hand.set_surface_override_material(i, _mat_skin_vr)
		elif nm.begins_with("da"):
			hand.set_surface_override_material(i, _mat_skin)
		elif nm.begins_with("ao"):
			hand.set_surface_override_material(i, _mat_cloth)
		elif nm.begins_with("mong"):
			hand.set_surface_override_material(i, _mat_nail)


func _box_arm(parent: Node3D, side: float) -> void:
	var skin: StandardMaterial3D = _overlay_mat(Color(0.85, 0.65, 0.5))
	var shirt: StandardMaterial3D = _overlay_mat(Color(0.25, 0.3, 0.45))
	for pt in [[Vector3(0.085, 0.07, 0.45), Vector3(0, 0, 0.2), skin], [Vector3(0.11, 0.09, 0.2), Vector3(0, 0, 0.42), shirt],
			[Vector3(0.09, 0.03, 0.12), Vector3(0, -0.006, -0.08), skin]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = pt[0]
		mi.mesh = bm
		mi.position = pt[1]
		mi.material_override = pt[2]
		parent.add_child(mi)


func _overlay_mat(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.no_depth_test = true
	m.render_priority = 10
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func set_watch(text: String) -> void:
	if watch_label != null:
		watch_label.text = text


func raise_watch(up: bool) -> void:
	watch_raised = up


func set_pitch(p: float) -> void:
	pitch = p
	cam.rotation.x = p


func face(yaw: float) -> void:
	rotation = Vector3(0, yaw, 0)
	pitch = 0.0
	cam.rotation = Vector3.ZERO


func teleport(pos: Vector3, yaw: float) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	face(yaw)


func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE:
		_nhay_t = 0.15
	if busy and event is InputEventMouseMotion:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = SENS * Settings.mouse_sens
		rotate_y(-event.relative.x * sens)
		pitch = clampf(pitch - event.relative.y * sens, -PITCH_CUI, 1.45)   # cúi tối đa ~63 độ: không nhìn xuyên vào trong thân
		cam.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_Q:
			raise_watch(not watch_raised)
		elif event.physical_keycode == KEY_E and target != null:
			interact.emit(target)
		elif event.physical_keycode == KEY_E and seated and not busy:
			stand_requested.emit()     # đang ngồi, không nhìn vào gì để tương tác: E = đứng dậy
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var dir_in: Vector2 = Vector2.ZERO
	var sprint: bool = false
	var jump: bool = false
	if not locked and not seated and not busy:
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			dir_in.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			dir_in.y += 1.0
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			dir_in.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			dir_in.x += 1.0
		sprint = Input.is_physical_key_pressed(KEY_SHIFT)
		jump = can_jump and _nhay_t > 0.0   # chỉ nhảy khi vừa bấm Space lúc đang chơi (không phải bấm để qua thoại)
	crouching = (not locked) and not seated and Input.is_physical_key_pressed(KEY_CTRL)
	var cam_h: float = 0.7
	if seated:
		cam_h = SEAT_CAM_Y
	elif crouching:
		cam_h = 0.09   # mắt khi ngồi xổm ~0,97 m
	elif dig_time >= 0.0:
		cam_h = 0.25  # cúi người xuống bới
	_cam_y = lerpf(_cam_y, cam_h, minf(1.0, delta * 8.0))
	_step_off = move_toward(_step_off, 0.0, delta * maxf(0.6, absf(_step_off) * 9.0))
	cam.position.y = _cam_y + _step_off
	cam.position.z = lerpf(cam.position.z, -0.28 if dig_time >= 0.0 else 0.0, minf(1.0, delta * 8.0))  # chồm về phía trước
	var d: Vector3 = (transform.basis * Vector3(dir_in.x, 0.0, dir_in.y)).normalized()
	if be_cam_chay:
		sprint = false
	dang_chay = sprint and dir_in.length() > 0.1
	var spd: float = (SPRINT if sprint else SPEED) * be_he_so
	if crouching:
		spd = 1.8
	var want: Vector3 = d * spd
	var k: float = ACCEL if want.length() > Vector2(velocity.x, velocity.z).length() else DECEL
	velocity.x = move_toward(velocity.x, want.x, k * delta * maxf(spd, 1.0))
	velocity.z = move_toward(velocity.z, want.z, k * delta * maxf(spd, 1.0))
	if seated or _walk_tw != null:
		velocity = Vector3.ZERO     # ngồi / tự đi theo kịch bản: vị trí do tween đặt
	else:
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		elif jump:
			velocity.y = JUMP
			_nhay_t = 0.0
		_nhay_t = maxf(0.0, _nhay_t - delta)
		_last_y = global_position.y
		_buoc_len(delta)
		move_and_slide()
		var dy: float = global_position.y - _last_y
		if is_on_floor() and absf(dy) > 0.004 and absf(dy) < STEP_H + 0.1:
			_step_off = clampf(_step_off - dy, -0.35, 0.35)   # thân lên/xuống bậc ngay, mắt theo sau mượt
		_chong_ket(delta, want)
	var hs: float = Vector2(velocity.x, velocity.z).length()
	if _walk_tw != null:
		hs = SPEED * 0.85
	_cap_nhat_than(hs)
	_bob_amp = lerpf(_bob_amp, clampf(hs / SPEED, 0.0, 1.6) if is_on_floor() else 0.0, minf(1.0, delta * 8.0))
	_bob_t += delta * (hs * 3.9 + 0.5)   # ~1,8 bước/giây khi đi bộ
	# đầu nhún theo bước chân và lắc nhẹ sang hai bên
	cam.position.y += -absf(sin(_bob_t)) * 0.028 * _bob_amp + 0.014 * _bob_amp
	cam.position.x = sin(_bob_t) * 0.012 * _bob_amp
	cam.rotation.z = sin(_bob_t) * 0.006 * _bob_amp

	target = null
	if not locked and ray.is_colliding():
		var c: Object = ray.get_collider()
		if c != null and c is Node and (c as Node).has_meta("interact"):
			target = c as Node


# ---------------------------------------------------------------- tư thế hai tay: đứng / đi / xem đồng hồ / bới / cầm đồ

var dig_time: float = -1.0
var dig_len: float = 5.0
var held_id: String = ""        # món đang cầm ở tay phải (ô đang chọn trên thanh đồ)
var held_node: Node3D = null
var doc_kind: String = ""       # "report" / "paper": cầm giấy tờ bằng hai tay (intro)
var doc_node: Node3D = null
var use_time: float = -1.0      # đang ăn / uống
var use_len: float = 1.6
var use_kind: String = ""       # "eat" / "drink"
var _w_hold: float = 0.0
var _w_doc: float = 0.0
var _w_use: float = 0.0
## Bê vác đồ (việc ở quán photo): "om" hai tay ôm thùng trước bụng, "tay" một tay cầm, "vai" vác trên vai phải.
var be_node: Node3D = null
var be_kieu: String = ""
var be_he_so: float = 1.0        # nhân tốc độ đi khi đang bê
var be_cam_chay: bool = false    # đồ nặng / cồng kềnh: không chạy được
var dang_chay: bool = false      # đang giữ Shift chạy (để việc bê đồ dễ vỡ kiểm tra)
var _w_be: float = 0.0

# món -> [model, tỉ lệ, tư thế tay, xoay thêm]
const HOLD_MODELS: Dictionary = {
	"water": ["chai_nuoc", 1.0, "nam"], "bottle": ["chai_nuoc", 0.95, "nam"],
	"soda": ["lon_nuoc", 1.0, "nam"], "can": ["lon_nuoc", 0.95, "nam"],
	"banhmi": ["banh_mi", 1.0, "nam", Vector3(-1.0, 0, 0)], "mi_ly": ["ly_mi", 1.0, "nam"], "com_hop": ["hop_com", 1.0, "nam"],
	"paper": ["to_giay", 0.6, "kep"], "phone_broken": ["dien_thoai", 1.0, "nam"], "lighter": ["bat_lua", 1.0, "nam"],
	"copper": ["cuon_day_dong", 0.8, "nam"], "copper_s": ["cuon_day_dong", 0.6, "nam"], "copper_m": ["cuon_day_dong", 0.8, "nam"],
	"copper_l": ["cuon_day_dong", 1.0, "nam"], "copper_coil": ["cuon_day_dong", 1.5, "nam"],
}


## Bắt đầu động tác bới trong `seconds` giây (người cúi xuống, hai tay cào bới).
func play_dig(seconds: float) -> void:
	dig_len = seconds
	dig_time = 0.0
	watch_raised = false


func stop_dig() -> void:
	dig_time = -1.0


## Động tác ăn ("eat") hoặc uống ("drink") món đang cầm.
func play_use(kind: String, seconds: float = 1.6) -> void:
	use_kind = kind
	use_len = seconds
	use_time = 0.0
	watch_raised = false


## Bắt đầu bê `node` (đồ dựng sẵn, gốc ở tâm món đồ). kieu: "om" / "tay" / "vai". he_so: nhân tốc độ đi.
func be(node: Node3D, kieu: String, he_so: float = 1.0, cam_chay: bool = false) -> void:
	be_tha()
	be_node = node
	be_kieu = kieu
	be_he_so = he_so
	be_cam_chay = cam_chay
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if kieu == "tay":
		(arm_r.get_node("mirror/grip") as Node3D).add_child(node)
		node.position = Vector3(0.0, 0.0, -0.02)
		node.rotation = Vector3(0, 0, PI / 2.0)
	else:
		viewmodel.add_child(node)
		if kieu == "vai":
			# trục dài (X của món đồ) chạy từ vai phải ra phía trước, đầu trước chúc xuống nhẹ
			node.position = Vector3(0.36, -0.24, -0.2)
			node.rotation = Vector3(0.0, PI / 2.0 + 0.1, -0.22)
		else:
			node.position = Vector3(0.0, -0.44, -0.5)
			node.rotation = Vector3(0.0, 0.0, 0.0)


## Bỏ đồ đang bê (đặt xuống / giao xong). Trả lại tốc độ thường.
func be_tha() -> void:
	if be_node != null:
		be_node.queue_free()
	be_node = null
	be_kieu = ""
	be_he_so = 1.0
	be_cam_chay = false


## Cầm món `id` ở tay phải ("" = tay không).
func hold_item(id: String) -> void:
	if id == held_id:
		return
	held_id = id
	if held_node != null:
		held_node.queue_free()
		held_node = null
	if id == "":
		return
	held_node = _make_held(id)
	(arm_r.get_node("mirror/grip") as Node3D).add_child(held_node)


func _make_held(id: String) -> Node3D:
	var root: Node3D = Node3D.new()
	var spec: Array = HOLD_MODELS.get(id, [])
	var item: Node3D = null
	if not spec.is_empty() and ResourceLoader.exists("res://models/do_cam/%s.glb" % spec[0]):
		item = (load("res://models/do_cam/%s.glb" % spec[0]) as PackedScene).instantiate()
		item.scale = Vector3.ONE * float(spec[1])
		if spec.size() > 3:
			item.rotation = spec[3]  # xoay thêm cho tự nhiên (vd. bánh mì chúc về trước)
	else:
		item = _small_item_mesh(id)
	root.add_child(item)
	# trục dài của đồ (Y) nằm ngang theo nắm tay (X)
	root.rotation = Vector3(0, 0, PI / 2.0)
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


## Đồ nhỏ không có model Blender: trang sức, lockpick, sắt vụn...
func _small_item_mesh(id: String) -> Node3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var info: Dictionary = GameState.item_info(id)
	var typ: String = str(info.get("type", ""))
	if typ == "jewelry":
		var tm: TorusMesh = TorusMesh.new()
		var big: bool = id.begins_with("necklace") or id.begins_with("bracelet")
		tm.inner_radius = 0.028 if big else 0.008
		tm.outer_radius = 0.033 if big else 0.011
		mi.mesh = tm
		m.albedo_color = Color(0.95, 0.75, 0.25) if id.ends_with("gold") else Color(0.85, 0.86, 0.9)
		m.metallic = 1.0
		m.roughness = 0.2
		mi.rotation.x = PI / 2.0
	elif id == "lockpick":
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.004, 0.11, 0.008)
		mi.mesh = bm
		m.albedo_color = Color(0.7, 0.7, 0.72)
		m.metallic = 1.0
	else:
		var bm2: BoxMesh = BoxMesh.new()
		bm2.size = Vector3(0.05, 0.08, 0.03)
		mi.mesh = bm2
		m.albedo_color = Color(0.45, 0.42, 0.4)
		m.metallic = 0.6
	mi.material_override = m
	return mi


## Cầm giấy tờ bằng hai tay trước mặt: "report" (bản báo cáo), "paper" (giấy cho nghỉ việc), "" = cất đi.
func hold_document(kind: String) -> void:
	doc_kind = kind
	_make_doc(kind)
	if doc_node != null:
		doc_node.position = DOC_POS
		doc_node.rotation = DOC_ROT


## Hình tờ giấy / bìa báo cáo (đứng, mặt chữ quay +Z) — dùng cho cả giấy cầm tay lẫn giấy nằm trên bàn.
const GIAY_THOI_VIEC: String = "res://textures/giay/giay_thoi_viec.png"


static func build_doc_visual(kind: String) -> Node3D:
	var doc_node: Node3D = Node3D.new()
	if kind == "paper" and ResourceLoader.exists(GIAY_THOI_VIEC):
		# tờ quyết định thôi việc in sẵn (tools/tao_giay_thoi_viec.py): mặt trước có chữ, mặt sau giấy trắng.
		# Mặt phẳng XY, chữ nhìn từ +Z, đầu trang ở +Y
		for mat_truoc in [true, false]:
			var q: MeshInstance3D = MeshInstance3D.new()
			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(0.21, 0.297)
			q.mesh = qm
			var m: StandardMaterial3D = StandardMaterial3D.new()
			m.roughness = 0.92
			if mat_truoc:
				m.albedo_texture = load(GIAY_THOI_VIEC)
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				q.position.z = 0.0006
			else:
				m.albedo_color = Color(0.95, 0.94, 0.9)
				q.rotation.y = PI
				q.position.z = -0.0006
			q.material_override = m
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			doc_node.add_child(q)
		return doc_node
	var model: String = "bia_bao_cao" if kind == "report" else "to_giay"
	var path: String = "res://models/do_cam/%s.glb" % model
	if ResourceLoader.exists(path):
		doc_node.add_child((load(path) as PackedScene).instantiate())
	else:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.21, 0.297, 0.002)
		mi.mesh = bm
		doc_node.add_child(mi)
	var lb: Label3D = Label3D.new()
	lb.pixel_size = 0.00042
	lb.font_size = 32
	lb.outline_size = 0
	lb.modulate = Color(0.08, 0.08, 0.1)
	lb.width = 420
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.position = Vector3(0, 0.02, 0.0075 if kind == "report" else 0.0035)
	if kind == "report":
		lb.text = "BÁO CÁO CÔNG VIỆC\nQUÝ IV\n\nPhòng Vận hành\nNgười lập: ..."
		lb.modulate = Color(0.08, 0.14, 0.32)
		lb.font_size = 40
	else:
		# giấy A4 (0,21 x 0,297 m): chữ nhỏ, căn từ mép trên xuống, lề 1,5 cm mỗi bên để không tràn ra ngoài
		lb.font_size = 24
		lb.width = 430          # 430 px x 0.00042 = 0,18 m
		lb.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		lb.position = Vector3(0, 0.13, 0.0035)
		lb.line_spacing = -2.0
		lb.text = "CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM\nĐộc lập - Tự do - Hạnh phúc\n\nQUYẾT ĐỊNH\nV/v chấm dứt hợp đồng lao động\n\nĐiều 1. Chấm dứt hợp đồng lao động đối với nhân viên kể từ ngày ký.\nLý do: cơ cấu lại nhân sự, ứng dụng hệ thống AI.\n\nGIÁM ĐỐC"
	doc_node.add_child(lb)
	if kind == "paper":
		var stamp: Label3D = Label3D.new()
		stamp.text = "◯"
		stamp.font_size = 160
		stamp.pixel_size = 0.0004
		stamp.modulate = Color(0.85, 0.1, 0.1, 0.8)
		stamp.position = Vector3(0.0, -0.088, 0.004)   # con dấu đè lên chữ ký dưới chữ GIÁM ĐỐC
		doc_node.add_child(stamp)
	for mi in doc_node.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return doc_node


func _make_doc(kind: String) -> void:
	if doc_node != null:
		doc_node.queue_free()
		doc_node = null
	if kind == "":
		return
	doc_node = build_doc_visual(kind)
	viewmodel.add_child(doc_node)


# ---------------------------------------------------------------- nhặt / đặt giấy tờ, tự đi, ngồi (kịch bản intro)
const SEAT_CAM_Y: float = 0.4         # mắt khi ngồi ghế ~1,27 m (khớp thân ngồi models/nguoi/toi.glb)
const REACH_ROT: Vector3 = Vector3(-0.62, 0.18, -0.12)   # tay phải úp xuống, ngón chúc về trước để nhón giấy
var busy: bool = false
var seated: bool = false
var can_jump: bool = true             # tắt trong intro (đang trong phòng, cảnh dựng sẵn)
const STAND_Y: float = 0.875          # tâm capsule khi đứng trên sàn (cao 1,75 m)
var pick_time: float = -1.0
var pick_dir: int = 1                 # 1 = nhặt lên, -1 = đặt xuống
var _pick_len: float = 1.5
var _pick_xf: Transform3D
var _pick_kind: String = ""
var _pick_cb: Callable
var _walk_tw: Tween = null
const PICK_GRAB: float = 0.62         # thời điểm ngón tay kẹp được giấy
const PICK_LIFT: float = 0.72


## Nhặt tờ giấy/bìa báo cáo `obj` trên bàn: nhìn xuống, tay phải với tới, kẹp mép giấy, nhấc lên,
## đưa về trước mặt rồi tay trái đỡ mép bên kia. Xong thì gọi cb. obj bị ẩn lúc ngón tay kẹp giấy.
func pick_up(obj: Node3D, kind: String, cb: Callable = Callable()) -> void:
	_pick_xf = obj.global_transform
	_pick_kind = kind
	_pick_cb = cb
	pick_dir = 1
	pick_time = 0.0
	busy = true
	_make_doc(kind)
	if doc_node != null:
		doc_node.visible = false
	set_meta("pick_obj", obj)
	_look_at_point(_pick_xf.origin, 0.5)


## Đặt giấy tờ đang cầm xuống điểm `xf` (mặt bàn). Xong thì gọi cb (để hiện vật thật trên bàn).
func place_doc(xf: Transform3D, cb: Callable = Callable()) -> void:
	if doc_node == null:
		if cb.is_valid():
			cb.call()
		return
	_pick_xf = xf
	_pick_cb = cb
	pick_dir = -1
	pick_time = 0.0
	busy = true
	_look_at_point(xf.origin, 0.55)


func _look_at_point(p: Vector3, dur: float) -> void:
	var to: Vector3 = p - cam.global_position
	var want_yaw: float = atan2(-to.x, -to.z)
	var want_pitch: float = clampf(atan2(to.y, Vector2(to.x, to.z).length()) + 0.12, -1.2, 0.5)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_method(func(v: float): rotation.y = v, rotation.y, rotation.y + wrapf(want_yaw - rotation.y, -PI, PI), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(set_pitch, pitch, want_pitch, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Tự đi theo các điểm (toạ độ thế giới, y = mặt sàn) với tốc độ đi bộ, nhìn theo hướng đi.
## nhin_yaw / nhin_pitch (khác NAN): không quay đầu theo từng đoạn mà xoay một mạch mượt từ hướng đang nhìn
## sang hướng này trong suốt quãng đi (đi vòng nhiều điểm mà camera không bị giật qua lại).
func walk_path(pts: Array, cb: Callable = Callable(), nhin_yaw: float = NAN, nhin_pitch: float = NAN) -> void:
	if not is_nan(nhin_yaw):
		_walk_mot_huong(pts, cb, nhin_yaw, nhin_pitch)
		return
	busy = true
	if _walk_tw != null:
		_walk_tw.kill()
	_walk_tw = create_tween()
	var cur: Vector3 = global_position
	var yaw: float = rotation.y
	for p in pts:
		var q: Vector3 = Vector3((p as Vector3).x, (p as Vector3).y + STAND_Y, (p as Vector3).z)   # luôn bám sàn
		var d: float = cur.distance_to(q)
		var want: float = atan2(-(q - cur).x, -(q - cur).z)
		var to_yaw: float = yaw + wrapf(want - yaw, -PI, PI)
		_walk_tw.tween_method(func(v: float): rotation.y = v, yaw, to_yaw, 0.35).set_trans(Tween.TRANS_SINE)
		_walk_tw.parallel().tween_method(set_pitch, pitch, -0.12, 0.35)
		_walk_tw.tween_property(self, "global_position", q, d / (SPEED * 0.85)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		cur = q
		yaw = to_yaw
	_walk_tw.tween_callback(func():
		_walk_tw = null
		busy = false
		if cb.is_valid():
			cb.call())


## Ngồi xuống ghế tại `pos` (sàn), quay mặt theo yaw: hạ camera, khóa di chuyển (vẫn nhìn, tương tác được).
var cho_dung_day: Vector3 = Vector3.ZERO   # chỗ đứng trước ghế lúc bắt đầu ngồi: đứng dậy thì bước ra đây


func _walk_mot_huong(pts: Array, cb: Callable, to_yaw: float, to_pitch: float) -> void:
	busy = true
	if _walk_tw != null:
		_walk_tw.kill()
	_walk_tw = create_tween()
	var cur: Vector3 = global_position
	var tong: float = 0.0
	for p in pts:
		var q: Vector3 = Vector3((p as Vector3).x, (p as Vector3).y + STAND_Y, (p as Vector3).z)
		var d: float = cur.distance_to(q)
		_walk_tw.tween_property(self, "global_position", q, maxf(0.05, d / (SPEED * 0.85)))
		tong += maxf(0.05, d / (SPEED * 0.85))
		cur = q
	var y0: float = rotation.y
	var y1: float = y0 + wrapf(to_yaw - y0, -PI, PI)
	var tw2: Tween = create_tween().set_parallel(true)
	tw2.tween_method(func(v: float): rotation.y = v, y0, y1, maxf(0.4, tong)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not is_nan(to_pitch):
		tw2.tween_method(set_pitch, pitch, to_pitch, maxf(0.4, tong)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_walk_tw.tween_callback(func():
		_walk_tw = null
		busy = false
		if cb.is_valid():
			cb.call())


func sit_at(pos: Vector3, yaw: float, look_pitch: float = -0.12, cb: Callable = Callable()) -> void:
	cho_dung_day = Vector3(global_position.x, global_position.y - STAND_Y, global_position.z)
	seated = true
	busy = true
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(self, "global_position", Vector3(pos.x, pos.y + STAND_Y, pos.z), 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v: float): rotation.y = v, rotation.y, rotation.y + wrapf(yaw - rotation.y, -PI, PI), 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_method(set_pitch, pitch, look_pitch, 0.9).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(func():
		busy = false
		if cb.is_valid():
			cb.call())


func stand_up() -> void:
	seated = false
	busy = false


## Đứng dậy khỏi ghế và bước ra điểm p (sàn) trong 0,8 s: thân trượt theo tween (không qua vật lý, nên
## không bị ghế đẩy bật ra), mắt nâng dần lên tầm đứng. Xong thì đi lại tự do.
func stand_up_to(p: Vector3, cb: Callable = Callable()) -> void:
	seated = false
	busy = true
	if _walk_tw != null:
		_walk_tw.kill()
	_walk_tw = create_tween()
	_walk_tw.tween_property(self, "global_position", Vector3(p.x, p.y + STAND_Y, p.z), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_walk_tw.tween_callback(func():
		_walk_tw = null
		busy = false
		velocity = Vector3.ZERO
		if cb.is_valid():
			cb.call())


func _smooth(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


## Vị trí cánh tay để điểm kẹp (GRIP_POS của bàn tay) nằm đúng điểm p (toạ độ camera).
func _arm_for_grip(p: Vector3, b: Basis) -> Vector3:
	return p - b * GRIP_POS


## Hướng cẳng tay khi với tới điểm p: trục +Z của tay (về phía khuỷu) chỉ ngược về vai,
## mu bàn tay hướng lên. Nhờ vậy ống tay áo nằm khuất dưới góc màn hình chứ không chắn mặt.
func _reach_basis(p: Vector3, up_c: Vector3, side: float) -> Basis:
	var shoulder: Vector3 = Vector3(0.24 * side, -0.42, 0.12)
	var z: Vector3 = (shoulder - p).normalized()
	var x: Vector3 = up_c.cross(z).normalized()
	var y: Vector3 = z.cross(x).normalized()
	return Basis(x, y, z) * Basis(Vector3.FORWARD, -0.25 * side)


func _update_pick(delta: float) -> void:
	if pick_time < 0.0:
		return
	pick_time += delta
	var t: float = pick_time
	var inv: Transform3D = cam.global_transform.affine_inverse()
	var up_c: Vector3 = (inv.basis * Vector3.UP).normalized()
	# điểm kẹp: mép giấy gần người chơi; tâm giấy trên bàn
	var center_c: Vector3 = inv * _pick_xf.origin
	var near_w: Vector3 = _pick_xf.origin + (Vector3(global_position.x, _pick_xf.origin.y, global_position.z) - _pick_xf.origin).normalized() * 0.11
	var grip_c: Vector3 = inv * (near_w + Vector3.UP * 0.012)
	var lie: Basis = inv.basis * _pick_xf.basis * Basis(Vector3.RIGHT, -PI / 2.0)
	var hd: Array = _doc_hand(RDOC_POS, Basis.from_euler(RDOC_ROT))
	var hold_r: Vector3 = hd[0]
	var idle_r: Vector3 = Vector3(ARM_IDLE_POS.x, ARM_IDLE_POS.y, ARM_IDLE_POS.z)
	var idle_rr: Vector3 = ARM_IDLE_ROT
	var idle_l: Vector3 = Vector3(-ARM_IDLE_POS.x, ARM_IDLE_POS.y, ARM_IDLE_POS.z)
	var idle_lr: Vector3 = Vector3(ARM_IDLE_ROT.x, -ARM_IDLE_ROT.y, -ARM_IDLE_ROT.z)
	var rb: Basis = _reach_basis(grip_c, up_c, 1.0)
	var reach_hover: Vector3 = _arm_for_grip(grip_c + up_c * 0.08, rb)
	var reach_at: Vector3 = _arm_for_grip(grip_c, rb)
	var rp: Vector3
	var rr: Quaternion
	var lp: Vector3 = idle_l
	var lr: Quaternion = Quaternion.from_euler(idle_lr)
	var doc_p: Vector3 = DOC_POS
	var doc_r: Quaternion = Quaternion.from_euler(DOC_ROT)
	var tt: float = t if pick_dir > 0 else _pick_len - t   # đặt xuống = nhặt lên chạy ngược
	var a: float = _smooth(tt / 0.5)
	var b: float = _smooth((tt - 0.48) / 0.16)
	var c: float = _smooth((tt - PICK_LIFT) / (_pick_len - PICK_LIFT - 0.05))
	rp = idle_r.lerp(reach_hover, a).lerp(reach_at, b)
	rr = Quaternion.from_euler(idle_rr).slerp(Quaternion(rb.orthonormalized()), a)
	var lift: Vector3 = up_c * 0.06 * _smooth((tt - PICK_GRAB) / 0.12) * (1.0 - c)
	rp = rp.lerp(hold_r, c) + lift
	rr = rr.slerp(hd[1], c)
	doc_p = center_c.lerp(RDOC_POS, c) + lift
	doc_r = Quaternion(lie.orthonormalized()).slerp(Quaternion.from_euler(RDOC_ROT), c)
	arm_r.position = rp
	arm_r.rotation = rr.get_euler()
	wrist.position = lp
	wrist.rotation = lr.get_euler()
	_set_pose(arm_r, "kep" if tt > PICK_GRAB - 0.08 else "tha_long")
	var grabbed: bool = tt >= PICK_GRAB
	if doc_node != null:
		doc_node.visible = grabbed
		doc_node.position = doc_p
		doc_node.rotation = doc_r.get_euler()
	if pick_dir > 0 and grabbed and has_meta("pick_obj"):
		var o: Node3D = get_meta("pick_obj")
		if is_instance_valid(o):
			o.visible = false
		remove_meta("pick_obj")
	if pick_dir < 0 and not grabbed and doc_node != null and doc_node.visible == false and _pick_cb.is_valid():
		var cb0: Callable = _pick_cb
		_pick_cb = Callable()
		cb0.call()      # giấy đã nằm trên bàn
	if t >= _pick_len:
		pick_time = -1.0
		busy = false
		if pick_dir > 0:
			doc_kind = _pick_kind
			_w_doc = 1.0
		else:
			doc_kind = ""
			_w_doc = 0.0
			_make_doc("")
		if _pick_cb.is_valid():
			var cb: Callable = _pick_cb
			_pick_cb = Callable()
			cb.call()


const DOC_POS: Vector3 = Vector3(0.0, -0.015, -0.43)
const DOC_ROT: Vector3 = Vector3(-0.12, 0.0, 0.0)
# Cầm giấy tờ bằng TAY PHẢI như các vật khác: tờ giấy dựng nghiêng ở góc dưới bên phải,
# mép trên ngả ra xa, mặt chữ hơi quay vào giữa -> thấy đang cầm nhưng không che tầm nhìn.
var RDOC_POS: Vector3 = Vector3(0.3, -0.27, -0.5)
var RDOC_ROT: Vector3 = Vector3(-1.0, -0.62, 0.0)
var RDOC_GRIP: Vector3 = Vector3(0.098, -0.06, 0.0)   # chỗ ngón cái + trỏ kẹp: mép phải, nửa dưới tờ giấy


## Tư thế tay phải khi kẹp mép giấy đang cầm: [vị trí tay, quaternion tay]. Cẳng tay chỉ ngược về vai,
## mu bàn tay quay ra ngoài (phía mép giấy), ngón cái ở mặt trước tờ giấy.
func _doc_hand(doc_p: Vector3, doc_b: Basis) -> Array:
	var g: Vector3 = doc_p + doc_b * RDOC_GRIP
	var shoulder: Vector3 = Vector3(0.26, -0.45, 0.1)
	var z: Vector3 = (shoulder - g).normalized()
	var x: Vector3 = (doc_b.x).cross(z).normalized()
	var y: Vector3 = z.cross(x).normalized()
	var hb: Basis = Basis(x, y, z)
	return [g - hb * GRIP_POS, Quaternion(hb.orthonormalized())]
const HOLD_POS: Vector3 = Vector3(0.2, -0.2, -0.42)      # tay phải cầm đồ
const HOLD_ROT: Vector3 = Vector3(0.25, 0.3, -1.35)
const MOUTH_POS: Vector3 = Vector3(0.05, -0.12, -0.2)    # đưa lên miệng
const MOUTH_ROT: Vector3 = Vector3(0.55, 0.35, -1.4)


func _process(delta: float) -> void:
	_life_t += delta
	if dig_time >= 0.0:
		dig_time += delta
	if use_time >= 0.0:
		use_time += delta
		if use_time >= use_len:
			use_time = -1.0
	_update_arms(delta)
	_update_pick(delta)
	_tay_hien(delta)


func _update_arms(delta: float) -> void:
	var k: float = minf(1.0, delta * 10.0) if delta > 0.0 else 1.0
	var k2: float = minf(1.0, delta * 7.0) if delta > 0.0 else 1.0
	_w_watch = lerpf(_w_watch, 1.0 if watch_raised else 0.0, k)
	_w_dig = lerpf(_w_dig, 1.0 if dig_time >= 0.0 else 0.0, k2)
	_w_doc = lerpf(_w_doc, 1.0 if doc_kind != "" else 0.0, k2)
	_w_hold = lerpf(_w_hold, 1.0 if ((held_id != "" or be_kieu == "tay") and doc_kind == "") else 0.0, k2)
	_w_be = lerpf(_w_be, 1.0 if (be_kieu == "om" or be_kieu == "vai") else 0.0, k2)
	var use_w: float = 0.0
	if use_time >= 0.0:
		use_w = clampf(use_time / 0.35, 0.0, 1.0) * clampf((use_len - use_time) / 0.35, 0.0, 1.0)
	_w_use = use_w
	if held_node != null:
		held_node.visible = doc_kind == "" and dig_time < 0.0
	# tư thế ngón tay
	var pose_r: String = "tha_long"
	var pose_l: String = "tha_long"
	if dig_time >= 0.0:
		pose_r = "cao"
		pose_l = "cao"
	elif doc_kind != "":
		pose_r = "kep"
	elif be_kieu != "":
		pose_r = "nam"
		pose_l = "nam" if be_kieu == "om" else "tha_long"
	elif held_id != "":
		pose_r = str(HOLD_MODELS.get(held_id, ["", 1.0, "kep"])[2])
	if watch_raised and dig_time < 0.0 and doc_kind == "":
		pose_l = "nam"
	_set_pose(arm_r, pose_r)
	_set_pose(wrist, pose_l)
	var breathe: float = sin(_life_t * 1.6) * 0.004
	for e in [[wrist, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = e[0]
		var side: float = e[1]
		var bob: Vector3 = Vector3(sin(_bob_t) * 0.012 * side, -absf(cos(_bob_t)) * 0.016, 0.0) * _bob_amp
		var pos: Vector3 = Vector3(ARM_IDLE_POS.x * side, ARM_IDLE_POS.y + breathe, ARM_IDLE_POS.z) + bob
		var rot: Vector3 = Vector3(ARM_IDLE_ROT.x, ARM_IDLE_ROT.y * side, ARM_IDLE_ROT.z * side)
		# tay phải cầm đồ: đưa ra trước, ngón cái hướng lên
		if side > 0.0 and _w_hold > 0.001:
			pos = pos.lerp(HOLD_POS + bob + Vector3(0, breathe, 0), _w_hold)
			rot = rot.lerp(HOLD_ROT, _w_hold)
			if _w_use > 0.001:
				var chew: float = sin(use_time * TAU * 2.2) * 0.012 if use_kind == "eat" else 0.0
				var mrot: Vector3 = MOUTH_ROT + (Vector3(0.6, 0, 0) if use_kind == "drink" else Vector3.ZERO)
				pos = pos.lerp(MOUTH_POS + Vector3(0, chew, 0), _w_use)
				rot = rot.lerp(mrot, _w_use)
		# bê đồ: ôm thùng hai tay hai bên / tay phải đỡ cuộn banner trên vai
		if _w_be > 0.001:
			var bp: Vector3
			var br: Vector3
			if be_kieu == "vai":
				bp = Vector3(0.3, -0.3, -0.44) if side > 0.0 else pos
				br = Vector3(0.9, 0.2, -1.3) if side > 0.0 else rot
			else:
				bp = Vector3(0.235 * side, -0.4, -0.46) + bob * 0.6
				br = Vector3(0.3, 0.1 * side, -1.5 * side)
			pos = pos.lerp(bp + Vector3(0, breathe, 0), _w_be)
			rot = rot.lerp(br, _w_be)
		# tay phải kẹp mép giấy tờ ở góc dưới phải (tay trái để tự do)
		if side > 0.0 and _w_doc > 0.001:
			var hd: Array = _doc_hand(RDOC_POS + bob, Basis.from_euler(RDOC_ROT))
			pos = pos.lerp((hd[0] as Vector3) + Vector3(0, breathe, 0), _w_doc)
			rot = Quaternion.from_euler(rot).slerp(hd[1], _w_doc).get_euler()
		# bới: hai bàn tay thay nhau cào xuống đụn
		if _w_dig > 0.001:
			var t: float = maxf(dig_time, 0.0)
			var ph: float = t * TAU * 1.7 + (0.0 if side < 0.0 else PI)
			var sc: float = sin(ph)
			var dn: float = maxf(0.0, sc)
			var dpos: Vector3 = Vector3(0.14 * side - 0.035 * side * sc, -0.25 - 0.06 * dn + 0.03 * maxf(0.0, -sc), -0.64 - 0.13 * sc)
			var drot: Vector3 = Vector3(0.12 + 0.35 * dn - 0.12 * maxf(0.0, -sc), 0.32 * side, 0.25 * side * cos(ph))
			pos = pos.lerp(dpos, _w_dig)
			rot = rot.lerp(drot, _w_dig)
		# tay trái giơ lên xem đồng hồ
		if side < 0.0 and _w_watch > 0.001:
			pos = pos.lerp(WRIST_UP, _w_watch)
			rot = Quaternion.from_euler(rot).slerp(Quaternion.from_euler(WRIST_UP_ROT), _w_watch).get_euler()
		arm.position = pos
		arm.rotation = rot
	if doc_node != null and pick_time < 0.0:
		var bob_r: Vector3 = Vector3(sin(_bob_t) * 0.012, -absf(cos(_bob_t)) * 0.016, 0.0) * _bob_amp
		doc_node.position = RDOC_POS + bob_r + Vector3(0, breathe, 0)
		doc_node.rotation = RDOC_ROT


## Bước lên vật thấp (<= STEP_H) phía trước thay vì bị chặn đứng như đâm vào tường.
func _buoc_len(delta: float) -> void:
	floor_snap_length = STEP_H + 0.05
	if not is_on_floor():
		return
	var hv: Vector3 = Vector3(velocity.x, 0.0, velocity.z) * delta
	if hv.length() < 0.0005:
		return
	hv = hv.normalized() * maxf(hv.length(), 0.06)
	var col: KinematicCollision3D = KinematicCollision3D.new()
	# thân nhân vật là con nhộng tròn đáy: chạm mép bậc 15 cm (bó vỉa) cho pháp tuyến nghiêng ~0,5-0,6,
	# vẫn là bậc cần bước lên chứ không phải dốc đi được (dốc đi được: > 0,7)
	if not test_move(global_transform, hv, col) or absf(col.get_normal().y) > 0.7:
		return
	var up: Vector3 = Vector3(0.0, STEP_H, 0.0)
	if test_move(global_transform, up):
		return
	var t2: Transform3D = global_transform.translated(up)
	if test_move(t2, hv):
		return  # vật cao hơn bậc: là tường thật
	var col2: KinematicCollision3D = KinematicCollision3D.new()
	if test_move(t2.translated(hv), Vector3(0.0, -STEP_H - 0.05, 0.0), col2) and col2.get_normal().y > 0.7:
		global_position += up


## Chống kẹt: đang bấm đi mà hơn 1 giây không nhích được, và bị chặn gần như mọi phía
## (kẹt giữa xe máy / người / tường) thì đưa nhân vật ra chỗ trống gần nhất.
func _chong_ket(delta: float, want: Vector3) -> void:
	if want.length() < 0.5 or seated or busy or locked:
		_ket_t = 0.0
		_ket_pos = global_position
		return
	if global_position.distance_to(_ket_pos) > 0.06:
		_ket_t = 0.0
		_ket_pos = global_position
		return
	_ket_t += delta
	if _ket_t < 1.0:
		return
	_ket_t = 0.0
	if _so_huong_chan(global_transform) < 6 and not _chong_lan(global_transform):
		return  # chỉ đang đi vào tường, không phải kẹt
	var best: Vector3 = Vector3.INF
	var r: float = 0.3
	while r <= 3.0 and best == Vector3.INF:
		for i in 16:
			var a: float = i * TAU / 16.0
			var t: Transform3D = global_transform
			t.origin += Vector3(sin(a), 0.0, cos(a)) * r
			if not _chong_lan(t) and _so_huong_chan(t) <= 3:
				best = t.origin
				break
		r += 0.15
	if best != Vector3.INF:
		global_position = best
		velocity = Vector3.ZERO
		print("Chống kẹt: đưa nhân vật ra chỗ trống ", best)


func _so_huong_chan(t: Transform3D) -> int:
	var n: int = 0
	var t2: Transform3D = t.translated(Vector3(0.0, 0.03, 0.0))
	for i in 8:
		var a: float = i * PI / 4.0
		if test_move(t2, Vector3(sin(a), 0.0, cos(a)) * 0.35):
			n += 1
	return n


func _chong_lan(t: Transform3D) -> bool:
	var cs: CollisionShape3D = null
	for c in get_children():
		if c is CollisionShape3D:
			cs = c
			break
	if cs == null:
		return false
	var q: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	q.shape = cs.shape
	q.transform = t.translated(Vector3(0.0, 0.03, 0.0)) * cs.transform
	q.collision_mask = collision_mask
	q.exclude = [get_rid()]
	return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Gắn thân thể cho nhân vật chính. nhin / bong: hai bản dựng từ cùng một model (đã chỉnh vật liệu).
func gan_than(nhin: Node3D, bong: Node3D) -> void:
	than = nhin
	than_bong = bong
	for n in [nhin, bong]:
		add_child(n)
		n.position = Vector3(0.0, -STAND_Y, THAN_LUI)
		n.rotation = Vector3(0.0, PI, 0.0)   # model nhìn về +Z, nhân vật nhìn về -Z
		for ap in n.find_children("*", "AnimationPlayer", true, false):
			var a: AnimationPlayer = ap
			for nm in a.get_animation_list():
				a.get_animation(nm).loop_mode = Animation.LOOP_LINEAR
			_than_aps.append(a)
	# Bản đủ đầu, tay (lớp 2): camera người chơi không vẽ nhưng vẫn đổ bóng và hiện trong gương.
	for node in bong.find_children("*", "GeometryInstance3D", true, false):
		var gi: GeometryInstance3D = node
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		gi.layers = LOP_THAN_DU
	# Bản góc thứ nhất (lớp 3): gương không vẽ. Vẽ cả mặt trong để nhìn qua cổ áo không thấy thân rỗng.
	for node in nhin.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = LOP_GOC_NHAT
		mi.extra_cull_margin = 0.5
		for i in mi.mesh.get_surface_count():
			var am: Material = mi.get_active_material(i)
			if am != null:
				mi.set_surface_override_material(i, _hai_mat(am))
		var an: bool = false
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			var nm: String = m.resource_name if m != null else ""
			for k in ["short0", "long0", "bob0", "ponytail", "braid", "afro0", "eyebrow", "eyelash", "low-poly", "teeth", "tongue", "fedora"]:
				if nm.find(k) >= 0:
					an = true
		if an or mi.mesh.get_aabb().size.length() < 0.05:
			mi.visible = false
	for sk in nhin.find_children("*", "Skeleton3D", true, false):
		var md: SkeletonModifier3D = preload("res://scripts/than_an.gd").new()
		(sk as Skeleton3D).add_child(md)
		_than_md.append(md)
	cam.cull_mask = 0xFFFFF & ~LOP_THAN_DU
	_than_chon("dung", 1.0)


var _hai_mat_cache: Dictionary = {}


## Bản sao vật liệu vẽ cả hai mặt (cổ áo, ống tay nhìn từ trên xuống không lộ khoảng rỗng bên trong).
func _hai_mat(m: Material) -> Material:
	if _hai_mat_cache.has(m):
		return _hai_mat_cache[m]
	var c: Material = m.duplicate()
	if c is BaseMaterial3D:
		(c as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	elif c is ShaderMaterial and (c as ShaderMaterial).shader != null:
		var sh: Shader = Shader.new()
		sh.code = (c as ShaderMaterial).shader.code.replace("cull_back", "cull_disabled")
		(c as ShaderMaterial).shader = sh
	_hai_mat_cache[m] = c
	return c


func _than_chon(a: String, sp: float) -> void:
	for ap in _than_aps:
		var p: AnimationPlayer = ap
		p.speed_scale = sp
		if _than_anim != a and p.has_animation(a):
			p.play(a, 0.3)
	_than_anim = a


## Chọn hoạt ảnh cho thân theo trạng thái: ngồi ghế / ngồi xổm / chạy / đi / đứng.
func _cap_nhat_than(hs: float) -> void:
	if than == null:
		return
	var a: String = "dung"
	var sp: float = 1.0
	if seated:
		a = "ngoi_yen"
	elif crouching or dig_time >= 0.0:
		a = "ngoi_xom"
	elif hs > 2.3:
		a = "chay"
		sp = clampf(hs / 3.2, 0.7, 1.3)
	elif hs > 0.15:
		a = "di_bo"
		sp = clampf(hs / 1.3, 0.45, 1.5)
	_than_chon(a, sp)
	# ngồi xổm: thân lùi thêm để đầu gối không chắn hết tầm nhìn
	var lui: float = THAN_LUI + (0.12 if a == "ngoi_xom" else 0.0)
	for n in [than, than_bong]:
		n.position.z = lerpf(n.position.z, lui, 0.2)


## Tay góc nhìn thứ nhất chỉ hiện khi đang làm gì đó bằng tay; lúc thường người chơi chỉ thấy thân thật
## (tay buông hai bên, vung theo bước chân). Tay nào được dùng thì đưa từ dưới lên, tay thật bên đó thu lại.
func _tay_hien(delta: float) -> void:
	var can_r: bool = held_id != "" or doc_kind != "" or pick_time >= 0.0 or use_time >= 0.0 or dig_time >= 0.0 or be_kieu != ""
	var can_l: bool = watch_raised or dig_time >= 0.0 or be_kieu == "om"
	if than == null:
		can_r = true
		can_l = true
	var k: float = minf(1.0, delta * 9.0) if delta > 0.0 else 1.0
	_w_tay_r = move_toward(_w_tay_r, 1.0 if can_r else 0.0, k)
	_w_tay_l = move_toward(_w_tay_l, 1.0 if can_l else 0.0, k)
	for e in [[arm_r, _w_tay_r], [wrist, _w_tay_l]]:
		var arm: Node3D = e[0]
		var w: float = e[1]
		var h: float = 1.0 - _smooth(w)
		arm.position += Vector3(0.0, -0.42 * h, 0.12 * h)   # hạ xuống dưới khung hình khi không dùng
		arm.visible = w > 0.01
	_lop_t -= delta
	if _lop_t <= 0.0 and than != null:
		_lop_t = 0.4
		for g in cam.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).layers = LOP_GOC_NHAT
	for md in _than_md:
		md.an_phai = _w_tay_r > 0.01
		md.an_trai = _w_tay_l > 0.01
