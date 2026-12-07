extends RefCounted
## Ánh sáng & hậu kỳ cho các phòng trong nhà (văn phòng, phòng giám đốc).
## Môi trường riêng: tone map AgX, ánh sáng gián tiếp (VoxelGI nướng lúc chạy, dự phòng SDFGI),
## SSAO + SSIL cho góc khuất, glow nhẹ, hộp phản chiếu cho sàn/gỗ bóng.


## Môi trường trong nhà. kind = "van_phong" (sáng trung tính, hơi lạnh) | "giam_doc" (ấm, tương phản hơn).
static func env_trong_nha(kind: String) -> Environment:
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.6, 0.66) if kind == "van_phong" else Color(0.12, 0.1, 0.09)
	var tro: bool = kind == "phong_tro"
	e.background_energy_multiplier = 1.0
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.64, 0.66) if kind == "van_phong" else Color(0.55, 0.47, 0.4)
	e.ambient_light_energy = 0.18
	if tro:
		e.ambient_light_color = Color(0.6, 0.62, 0.6)
		e.ambient_light_energy = 0.12
	e.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	# AgX: vùng sáng (đèn, cửa sổ) cuộn mềm, không cháy trắng; màu da tự nhiên
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.2 if kind == "van_phong" else 1.1
	e.tonemap_white = 9.0
	# ánh sáng gián tiếp màn hình + che khuất
	e.ssao_enabled = true
	e.ssao_radius = 0.9
	e.ssao_intensity = 2.2
	e.ssao_power = 1.6
	e.ssao_detail = 0.6
	e.ssao_light_affect = 0.15
	e.ssil_enabled = true
	e.ssil_radius = 3.5
	e.ssil_intensity = 0.9
	e.ssr_enabled = kind == "giam_doc"   # sàn gỗ bóng phản chiếu đồ đạc
	e.ssr_max_steps = 48
	e.ssr_fade_in = 0.2
	e.ssr_fade_out = 2.5
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_strength = 0.9
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.1
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	# chỉnh màu nhẹ
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.06
	e.adjustment_saturation = 1.04 if kind == "van_phong" else 1.08
	# không khí có chút bụi: tia nắng qua cửa sổ
	e.volumetric_fog_enabled = kind == "van_phong" or tro
	e.volumetric_fog_density = 0.012
	e.volumetric_fog_albedo = Color(0.95, 0.95, 0.95)
	e.volumetric_fog_anisotropy = 0.6
	e.volumetric_fog_length = 24.0
	e.volumetric_fog_ambient_inject = 0.0
	return e


## Ánh sáng gián tiếp cho một phòng hộp (tâm = gốc root, kích thước sz).
## Nướng VoxelGI lúc chạy (1-3 giây). Trả về node VoxelGI.
static func gi_phong(root: Node3D, sz: Vector3, energy: float = 1.2) -> VoxelGI:
	var gi: VoxelGI = VoxelGI.new()
	gi.size = sz + Vector3(0.6, 0.6, 0.6)
	gi.position = Vector3(0, sz.y / 2.0, 0)
	gi.subdiv = VoxelGI.SUBDIV_128
	root.add_child(gi)
	var d: VoxelGIData = VoxelGIData.new()
	gi.data = d
	gi.set_meta("energy", energy)
	return gi


static func nuong_gi(gi: VoxelGI) -> void:
	if gi == null:
		return
	var t0: int = Time.get_ticks_msec()
	# phòng không đổi giữa các lần tải lại cảnh: dùng lại dữ liệu đã nướng (khoá theo vị trí + cỡ hộp)
	var khoa: String = "%s|%s" % [str(gi.global_position.snapped(Vector3.ONE * 0.01)), str(gi.size.snapped(Vector3.ONE * 0.01))]
	var gs: Node = gi.get_node_or_null("/root/GameState")
	if gs != null and (gs.gi_luu as Dictionary).has(khoa):
		gi.data = gs.gi_luu[khoa]
		print("VoxelGI dùng lại bản đã nướng")
		return
	gi.bake(null, false)
	if gs != null and gi.data != null:
		gs.gi_luu[khoa] = gi.data
	if gi.data != null:
		gi.data.energy = float(gi.get_meta("energy", 1.2))
		gi.data.propagation = 0.75
		gi.data.bias = 1.5
		gi.data.normal_bias = 0.5
		gi.data.interior = true
		gi.data.use_two_bounces = true
	print("VoxelGI nướng xong trong %d ms" % (Time.get_ticks_msec() - t0))


## Hộp phản chiếu (chiếu hộp) phủ cả phòng.
static func phan_chieu(root: Node3D, sz: Vector3, ambient: Color) -> ReflectionProbe:
	var p: ReflectionProbe = ReflectionProbe.new()
	p.size = sz + Vector3(0.2, 0.2, 0.2)
	p.position = Vector3(0, sz.y / 2.0, 0)
	p.origin_offset = Vector3(0, -sz.y / 2.0 + 1.5, 0)
	p.box_projection = true
	p.interior = true
	p.update_mode = ReflectionProbe.UPDATE_ONCE
	p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	p.ambient_color = ambient
	p.ambient_color_energy = 0.15
	p.intensity = 0.8
	root.add_child(p)
	return p


## Đèn âm trần chiếu xuống (thay đèn điểm): mềm, có bóng.
static func den_am_tran(root: Node3D, pos: Vector3, energy: float, color: Color, angle_deg: float, rng: float, shadow: bool) -> SpotLight3D:
	var l: SpotLight3D = SpotLight3D.new()
	l.position = pos
	l.rotation = Vector3(-PI / 2.0, 0, 0)
	l.spot_angle = angle_deg
	l.spot_angle_attenuation = 0.7
	l.spot_range = rng
	l.spot_attenuation = 1.0
	l.light_energy = energy
	l.light_indirect_energy = 1.4
	l.light_volumetric_fog_energy = 0.0
	l.light_color = color
	l.light_size = 0.35          # bóng mềm như tấm đèn LED
	l.shadow_enabled = shadow
	l.shadow_blur = 1.5
	l.shadow_bias = 0.04
	l.distance_fade_enabled = false
	root.add_child(l)
	return l


## Nhân vật, tay người chơi: không tham gia GI (vẫn NHẬN ánh sáng gián tiếp).
## Không dùng GI_MODE_DYNAMIC: chế độ đó bắt VoxelGI voxel hoá lại từng người có xương mỗi khung hình
## -> 36 người làm văn phòng tụt từ 130 xuống 30 FPS.
static func loai_khoi_gi(n: Node) -> void:
	for mi in n.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
