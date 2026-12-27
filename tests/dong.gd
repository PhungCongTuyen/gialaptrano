extends SceneTree
## Kiểm tra động tác trong phòng trống: -- <thư mục> <bài>   -> dg_00.png ...  (chạy kèm --fixed-fps 30)
var n: NguoiDong
var c: Camera3D
var thu: String
var k: int = 0
var may: Callable
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	thu = a[0]
	root.size = Vector2i(640, 640)
	var w: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.57, 0.6)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.85, 0.95)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ssao_enabled = true
	w.environment = e
	root.add_child(w)
	var l: DirectionalLight3D = DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-48, 38, 0)
	l.light_energy = 1.5
	l.shadow_enabled = true
	root.add_child(l)
	var f: MeshInstance3D = MeshInstance3D.new()
	var q: PlaneMesh = PlaneMesh.new()
	q.size = Vector2(30, 30)
	f.mesh = q
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial; varying vec3 p; void vertex(){p=VERTEX;} void fragment(){vec2 g=abs(fract(p.xz*2.0)-0.5); ALBEDO=vec3(mix(0.42,0.30,step(0.485,max(g.x,g.y)))); ROUGHNESS=0.9;}"
	f.material_override = m
	root.add_child(f)
	n = NguoiDong.new()
	root.add_child(n)
	await process_frame
	n.dung("ba_tra")
	c = Camera3D.new()
	c.fov = 32.0
	root.add_child(c)
	c.make_current()
	may = func() -> Array: return [n.global_position + Vector3(3.6, 1.1, 0.4), n.global_position + Vector3(0, 0.75, 0)]
	process_frame.connect(_may)
	for i in 5: await process_frame
	await call("bai_" + a[1])
	print("XONG_DG ", k)
	quit()
func _may() -> void:
	var v: Array = may.call()
	c.look_at_from_position(v[0], v[1])
func chup() -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/dg_%02d.png" % [thu, k])
	k += 1
func chuoi(so: int, cach: int) -> void:
	for i in so:
		await chup()
		for j in cach: await process_frame
func bai_di() -> void:
	await chup()
	n.di([Vector3(0, 0, 2.6), Vector3(2.2, 0, 3.4)], PI)
	for i in 30: await process_frame
	await chuoi(12, 4)
	await chuoi(7, 14)
func bai_ngoi() -> void:
	may = func() -> Array: return [Vector3(3.2, 1.0, 1.2), Vector3(0, 0.6, 0.15)]
	var g: Transform3D = Transform3D.IDENTITY
	n.dat_ngoi(g)
	for i in 10: await process_frame
	await chup()
	n.dung_day()
	await chuoi(9, 7)
	n.ngoi_xuong(g)
	await chuoi(9, 7)
	await chup()
func bai_voi() -> void:
	may = func() -> Array: return [Vector3(2.6, 1.3, 1.9), Vector3(0, 0.6, 0.2)]
	var hop: MeshInstance3D = MeshInstance3D.new()
	var cy: CylinderMesh = CylinderMesh.new()
	cy.top_radius = 0.034
	cy.bottom_radius = 0.026
	cy.height = 0.095
	hop.mesh = cy
	root.add_child(hop)
	for p in [Vector3(-0.15, 0.47, 0.55), Vector3(-0.4, 0.9, 0.35), Vector3(0.1, 0.1, 0.45)]:
		hop.position = p
		n.dua_tay("r", n.nguon_co_dinh.bind(NguoiDong.cam_tru(p, 0.032, Vector3(0.55, -0.15, 0.8), Vector3(0.8, 0, -0.55))), 0.9, Vector3(0, 0.08, 0))
		n.nam("r", "coc", 0.8)
		await chuoi(3, 10)
		await n.cho(0.2)
		await chup()
	n.tha_tay("r")
	n.truot("cui", 0.0, 0.8)
	n.dat_ngoi(Transform3D.IDENTITY)
	for i in 5: await process_frame
	for p in [Vector3(-0.15, 0.51, 0.55), Vector3(-0.5, 0.2, 0.25), Vector3(0.25, 0.55, 0.7)]:
		hop.position = p
		n.dua_tay("r" if p.x < 0 else "l", n.nguon_co_dinh.bind(NguoiDong.cam_tru(p, 0.032, Vector3(0.55, -0.15, 0.8) if p.x < 0 else Vector3(-0.55, -0.15, 0.8), Vector3(0.8, 0, -0.55) if p.x < 0 else Vector3(-0.8, 0, -0.55))), 0.9, Vector3(0, 0.08, 0))
		n.nam("r" if p.x < 0 else "l", "coc", 0.8)
		await n.cho(1.2)
		await chup()

func bai_xuat() -> void:          ## quay người rồi đi ngay: hông không được tụt, chân không được xoạc
	for han in [n.han_keo]:
		var dong: String = ""
		for goc in [0.0, 45.0, 90.0, 135.0, 180.0, -90.0]:
			n.dat_cho(Vector3.ZERO, 0.0)
			for i in 20: await process_frame
			var d: Vector3 = Vector3(sin(deg_to_rad(goc)), 0, cos(deg_to_rad(goc)))
			var xong: Array = [false]
			(func() -> void:
				await n.di([d * 2.6], NAN)
				xong[0] = true).call()
			var thap: float = 9.0
			var xoac: float = 0.0
			var t: int = 0
			while not xong[0] and t < 400:
				await process_frame
				t += 1
				thap = minf(thap, n._P["pelvis"].y)
				xoac = maxf(xoac, n.chan["l"]["p"].distance_to(n.chan["r"]["p"]))
			dong += " [%d: hong %.3f xoac %.2f t %.1f]" % [goc, thap, xoac, t / 30.0]
		print("ERROR-DO han ", han, dong)
func bai_xuat2() -> void:
	n.dat_cho(Vector3.ZERO, 0.0)
	for i in 20: await process_frame
	n.di([Vector3(-2.6, 0, 0)], NAN)
	may = func() -> Array: return [n.global_position + Vector3(0.4, 1.1, -3.6), n.global_position + Vector3(0, 0.75, 0)]
	await chuoi(20, 2)
