extends Node3D
## Thời tiết và bầu trời: mây theo ngày, mưa (hạt mưa + tia nước bắn + tiếng mưa), mưa giông có sấm chớp,
## đường ướt khi mưa rồi khô dần, mặt trăng theo đúng chu kỳ (pha + giờ mọc / lặn) và ánh trăng ban đêm.
## main.gd gọi cap_nhat_troi() trong _apply_time() và theo_doi() mỗi khung hình.

var sky_mat: ShaderMaterial
var anh_trang: DirectionalLight3D
var mua_hat: GPUParticles3D
var mua_ban: GPUParticles3D
var am_mua: AudioStreamPlayer
var am_sam: AudioStreamPlayer
var sam_ds: Array = []
var mat_uot: Array = []          # [{"m": StandardMaterial3D, "r": độ nhám gốc, "c": màu gốc, "uot": độ nhám khi ướt}]
var uot: float = 0.0             # độ ướt mặt đường 0..1
var troi: Dictionary = {"may": 0.3, "mua": 0.0, "giong": false, "gio": 0.0}
var _sam_t: float = 8.0
var _chop: float = 0.0
var _sam_cho: float = -1.0
var trong_nha: bool = false
var _pha: float = 0.0           # pha trăng (lần cập nhật gần nhất)


func _ready() -> void:
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/troi.gdshader")
	anh_trang = DirectionalLight3D.new()
	anh_trang.light_color = Color(0.62, 0.72, 1.0)
	anh_trang.shadow_enabled = true
	anh_trang.directional_shadow_max_distance = 40.0
	anh_trang.directional_shadow_blend_splits = true
	anh_trang.shadow_blur = 2.0
	anh_trang.visible = false
	add_child(anh_trang)
	_tao_mua()
	am_mua = AudioStreamPlayer.new()
	var sm: AudioStreamWAV = load("res://sfx/mua.wav")
	if sm != null:
		sm = sm.duplicate()
		sm.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sm.loop_begin = 0
		sm.loop_end = int(sm.get_length() * float(sm.mix_rate))
	am_mua.stream = sm
	am_mua.bus = "SFX"
	am_mua.volume_db = -80.0
	add_child(am_mua)
	am_mua.play()   # chạy suốt, chỉ đổi âm lượng (không giật khi bắt đầu / tạnh mưa)
	am_sam = AudioStreamPlayer.new()
	am_sam.bus = "SFX"
	add_child(am_sam)
	for i in 3:
		var p: String = "res://sfx/sam_%d.wav" % i
		if ResourceLoader.exists(p):
			sam_ds.append(load(p))


func _tao_mua() -> void:
	# hạt mưa: vệt mảnh rơi nghiêng theo gió, sinh trong hộp trên đầu người chơi (toạ độ thế giới)
	mua_hat = GPUParticles3D.new()
	mua_hat.amount = 9000
	mua_hat.lifetime = 1.3
	mua_hat.local_coords = false
	mua_hat.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
	mua_hat.amount_ratio = 0.0
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16, 0.5, 16)
	pm.direction = Vector3(0.08, -1, 0.04)
	pm.spread = 3.0
	pm.initial_velocity_min = 11.0
	pm.initial_velocity_max = 13.5
	pm.gravity = Vector3(0, -9.8, 0)
	mua_hat.process_material = pm
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.012, 0.6)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.78, 0.82, 0.88, 0.32)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_keep_scale = true
	q.material = m
	mua_hat.draw_pass_1 = q
	mua_hat.position = Vector3(0, 14, 0)
	add_child(mua_hat)
	# tia nước bắn trên mặt đất
	mua_ban = GPUParticles3D.new()
	mua_ban.amount = 1800
	mua_ban.lifetime = 0.22
	mua_ban.local_coords = false
	mua_ban.visibility_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 4, 40))
	mua_ban.amount_ratio = 0.0
	var pb: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pb.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pb.emission_box_extents = Vector3(12, 0.0, 12)
	pb.direction = Vector3(0, 1, 0)
	pb.spread = 35.0
	pb.initial_velocity_min = 0.6
	pb.initial_velocity_max = 1.4
	pb.gravity = Vector3(0, -9.8, 0)
	var sc: Curve = Curve.new()
	sc.add_point(Vector2(0, 0.3))
	sc.add_point(Vector2(1, 1.0))
	var st: CurveTexture = CurveTexture.new()
	st.curve = sc
	pb.scale_curve = st
	mua_ban.process_material = pb
	var q2: QuadMesh = QuadMesh.new()
	q2.size = Vector2(0.05, 0.07)
	var m2: StandardMaterial3D = m.duplicate()
	m2.albedo_color = Color(0.85, 0.88, 0.92, 0.35)
	m2.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q2.material = m2
	mua_ban.draw_pass_1 = q2
	add_child(mua_ban)


## Đăng ký vật liệu mặt đất để làm ướt khi mưa (độ nhám giảm, màu sẫm lại).
func them_mat_uot(m: StandardMaterial3D, nham_uot: float) -> void:
	if m == null:
		return
	mat_uot.append({"m": m, "r": m.roughness, "c": m.albedo_color, "uot": nham_uot})


static func _huong(gio_tr: float) -> Vector3:
	# cùng quỹ đạo với mặt trời trong main._apply_time (6h mọc - 18h lặn), kéo dài xuống dưới chân trời
	var e: float = (gio_tr - 6.0) / 12.0 * 180.0
	var b: Basis = Basis.from_euler(Vector3(deg_to_rad(-e), deg_to_rad(-40.0 + e * 0.3), 0.0))
	return (b * Vector3(0, 0, 1)).normalized()


## Gọi mỗi lần thời gian trong game đổi. h: giờ thực (0..24), dem/hoang_hon như main._apply_time.
## Trả về {"may", "mua", "sang_trang"} để main chỉnh nắng, ánh sáng môi trường, sương mù.
func cap_nhat_troi(h: float, dem: float, hoang_hon: float, mau_dinh: Color, mau_chan: Color, mau_mt: Color) -> Dictionary:
	var g = GameState
	troi = g.troi_luc()
	var may: float = float(troi["may"])
	var mua: float = float(troi["mua"])
	var pha: float = g.pha_trang()
	_pha = pha
	var huong_mt: Vector3 = _huong(h)
	var huong_trang: Vector3 = _huong(fposmod(h - pha * 24.0, 24.0))
	# phần sáng của trăng (0 = non, 1 = tròn)
	var sang_trang: float = 0.5 - 0.5 * cos(pha * TAU)
	sky_mat.set_shader_parameter("mau_dinh", mau_dinh)
	sky_mat.set_shader_parameter("mau_chan", mau_chan)
	sky_mat.set_shader_parameter("mau_dat", Color(0.2, 0.18, 0.16).lerp(Color(0.02, 0.02, 0.03), dem))
	sky_mat.set_shader_parameter("mau_mt", mau_mt)
	sky_mat.set_shader_parameter("dem", dem)
	sky_mat.set_shader_parameter("may", may)
	sky_mat.set_shader_parameter("mua", mua)
	var gc: float = float(troi["gio"])
	sky_mat.set_shader_parameter("gio", Vector2(cos(gc), sin(gc)) * (1.0 + mua * 1.5))
	# màu mây: ngày trắng / xám, hoàng hôn ửng cam, đêm phản chiếu đèn thành phố (xám cam)
	var sang: Color = Color(1, 1, 1).lerp(Color(1.0, 0.72, 0.5), clampf(hoang_hon, 0.0, 1.0) * (1.0 - dem))
	sang = sang.lerp(Color(0.2, 0.17, 0.16) + Color(0.12, 0.13, 0.16) * sang_trang, dem)
	var toi: Color = Color(0.58, 0.62, 0.68).lerp(Color(0.55, 0.42, 0.4), clampf(hoang_hon, 0.0, 1.0) * (1.0 - dem))
	toi = toi.lerp(Color(0.1, 0.085, 0.08), dem)
	sky_mat.set_shader_parameter("mau_may_sang", sang)
	sky_mat.set_shader_parameter("mau_may_toi", toi)
	# ánh trăng: chỉ ban đêm, khi trăng trên trời; mạnh theo phần sáng, yếu đi khi nhiều mây
	var cao: float = huong_trang.y
	var e_trang: float = 0.16 * sang_trang * clampf(cao * 4.0, 0.0, 1.0) * dem * (1.0 - may * 0.85)
	anh_trang.visible = e_trang > 0.003
	if anh_trang.visible:
		anh_trang.light_energy = e_trang
	dat_huong(h)
	return {"may": may, "mua": mua, "sang_trang": sang_trang * clampf(cao * 4.0, 0.0, 1.0)}


## Hướng mặt trời / mặt trăng trên bầu trời và hướng ánh trăng: main gọi mỗi khung hình (h có phần lẻ)
## để đĩa mặt trời, trăng và bóng đổ dưới trăng trôi đều, không nhảy theo từng phút.
func dat_huong(h: float) -> void:
	var huong_trang: Vector3 = _huong(fposmod(h - _pha * 24.0, 24.0))
	sky_mat.set_shader_parameter("huong_mt", _huong(h))
	sky_mat.set_shader_parameter("huong_trang", huong_trang)
	if anh_trang.visible:
		var hd: Vector3 = huong_trang
		if hd.y < 0.25:
			hd = Vector3(hd.x, 0.25, hd.z).normalized()
		anh_trang.look_at_from_position(Vector3.ZERO, -hd, Vector3.UP if absf(hd.y) < 0.99 else Vector3.FORWARD)


## Mỗi khung hình: hạt mưa đi theo máy quay, tiếng mưa, sấm chớp, độ ướt mặt đường.
func theo_doi(delta: float, cam: Camera3D) -> void:
	var mua: float = float(troi.get("mua", 0.0))
	var ngoai: bool = not trong_nha and cam != null
	if cam != null:
		var p: Vector3 = cam.global_position
		mua_hat.global_position = p + Vector3(0, 12, 0)
		mua_ban.global_position = Vector3(p.x, p.y - 1.55, p.z)
	var r: float = mua if ngoai else 0.0
	mua_hat.amount_ratio = r
	mua_ban.amount_ratio = r * 0.9
	mua_hat.emitting = r > 0.01
	mua_ban.emitting = r > 0.01
	# tiếng mưa: ngoài trời to, trong nhà vẫn nghe lộp độp trên mái
	# tiếng mưa êm, nằm dưới các âm khác: mưa nhỏ ~-27 dB, mưa to nhất ~-15 dB; trong nhà nhỏ hơn 7 dB
	var to: float = mua
	var db: float = -80.0 if to < 0.01 else lerpf(-27.0, -15.0, clampf(to, 0.0, 1.0)) - (0.0 if ngoai else 7.0)
	am_mua.volume_db = move_toward(am_mua.volume_db, db, delta * (12.0 if db > am_mua.volume_db else 20.0))
	am_mua.stream_paused = am_mua.volume_db < -70.0
	# đường ướt khi mưa (vài phút thực là ướt đẫm), tạnh thì khô chậm
	uot = move_toward(uot, 1.0, delta * mua * 0.08) if mua > 0.05 else move_toward(uot, 0.0, delta * 0.006)
	for e in mat_uot:
		var m: StandardMaterial3D = e["m"]
		m.roughness = lerpf(float(e["r"]), float(e["uot"]), uot)
		m.albedo_color = (e["c"] as Color).lerp((e["c"] as Color) * Color(0.62, 0.62, 0.64), uot)
	# sấm chớp khi mưa giông
	_chop = maxf(_chop - delta * 6.0, 0.0)
	if bool(troi.get("giong", false)):
		_sam_t -= delta
		if _sam_t <= 0.0:
			_sam_t = randf_range(14.0, 45.0)
			_chop = 1.0
			_sam_cho = randf_range(0.6, 3.5)       # tiếng sấm đến sau tia chớp
	if _sam_cho > 0.0:
		_sam_cho -= delta
		if _sam_cho <= 0.0 and not sam_ds.is_empty():
			am_sam.stream = sam_ds[randi() % sam_ds.size()]
			am_sam.volume_db = (-10.0 if ngoai else -16.0) + randf_range(-4.0, 0.0)
			am_sam.play()
	var c: float = _chop * (0.6 + 0.4 * sin(_chop * 40.0))
	sky_mat.set_shader_parameter("chop", c if ngoai else 0.0)


## Độ sáng chớp hiện tại (main cộng vào ánh sáng môi trường).
func do_chop() -> float:
	return _chop if not trong_nha else 0.0
