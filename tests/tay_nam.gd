extends SceneTree
## Soi từng kiểu cầm: tay thật ôm món đồ thật, hai góc máy. -- [tên kiểu...]
var n: NguoiDong
func _initialize() -> void:
	BaiGia.that = true
	physics_interpolation = false
	root.size = Vector2i(1000, 500)
	n = NguoiDong.new()
	root.add_child(n)
	var L: DirectionalLight3D = DirectionalLight3D.new()
	root.add_child(L)
	L.rotation = Vector3(-0.8, 0.6, 0)
	var e: WorldEnvironment = WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.45, 0.5, 0.55)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.7, 0.7, 0.7)
	root.add_child(e)
	root.size = Vector2i(500, 500)
	var may: Camera3D = Camera3D.new()
	may.fov = 26
	may.near = 0.02
	root.add_child(may)
	await process_frame
	n.dung("ba_tra")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(500, 500)
	for i in 3: await process_frame
	n.dat_cho(Vector3.ZERO, 0.0)
	# tên, món, tay, kiểu, điểm, trục, r, lui, nghiêng, chỗ món (hệ người), xoay, khe lòng tay
	var P: Array = [
		["coc", "qt_coc", "l", "om", Vector3(0, 0.044, 0), Vector3.UP, 0.030, 0.082, 0.35, Vector3(0.12, 0.95, 0.36), Vector3.ZERO, 0.004],
		["coc_r", "qt_coc", "r", "om", Vector3(0, 0.044, 0), Vector3.UP, 0.030, 0.082, 0.35, Vector3(-0.12, 0.95, 0.36), Vector3.ZERO, 0.003],
		["chai", "qt_chai_1", "r", "om", Vector3(0, 0.112, 0), Vector3.UP, 0.031, 0.080, 0.35, Vector3(-0.12, 0.90, 0.36), Vector3.ZERO, 0.0],
		["co_chai", "qt_chai_1", "l", "om", Vector3(0, 0.172, 0), Vector3.UP, 0.021, 0.086, 0.5, Vector3(0.12, 0.85, 0.36), Vector3.ZERO, 0.002],
		["muoi", "qt_muoi", "l", "muoi", Vector3(0, 0.001, -0.020), Vector3.BACK, 0.006, 0.084, 0.6, Vector3(0.10, 0.95, 0.36), Vector3(0.3, -0.5, 0), 0.0],
		["am", "qt_am", "r", "quai", Vector3(0, 0.290, 0), Vector3.BACK, 0.0085, 0.088, 0.3, Vector3(-0.10, 0.70, 0.36), Vector3(0, 1.2, 0), 0.004],
		["khay", "qt_khay_1", "r", "ban", Vector3.ZERO, Vector3.UP, 0.0, 0.0, 0.0, Vector3(-0.15, 0.88, 0.40), Vector3(0, 2.4, 0), 0.0],
		["ban", "qt_ban", "r", "ban", Vector3(-0.525, 0.449, 0.10), Vector3.BACK, 0.010, 0.080, 0.6, Vector3(0, 0.45, 0.42), Vector3.ZERO, 0.0],
	]
	var chi: PackedStringArray = OS.get_cmdline_user_args()
	for p in P:
		if chi.size() > 0 and not p[0] in chi: continue
		var g: MeshInstance3D = MeshInstance3D.new()
		g.mesh = BaiGia.luoi(p[1])
		var o: Node3D = Node3D.new()
		root.add_child(o)
		o.add_child(g)
		o.transform = Transform3D(Basis.from_euler(p[10]), p[9])
		var h: Array = HinhDo.cua(p[1])
		var b: String = p[2]
		var t0: int = Time.get_ticks_msec()
		var ban: Callable = func(m: Transform3D) -> bool: return m.basis.y.x * -1.0 > 0.35 and m.basis.x.y < -0.2
		var cam: Transform3D = n.chon_cam(b, p[4], p[5], p[6], [o.global_transform], p[7], p[8], ban if p[0] == "ban" else Callable())
		var t1: int = Time.get_ticks_msec()
		if p[0] == "khay": cam = Transform3D(NguoiDong._khung(Vector3(0, -0.10, -1.0), Vector3(0.62, -0.76, 0.10)), Vector3(0.0, 0.020, 0.176))
		cam = n.ap_long(b, h, cam, p[11], p[3])
		var d: Array = n.khep_tay(b, h, cam, p[3])
		if OS.has_environment("CAI"):
			d = d.duplicate()
			d[4] = str_to_var(OS.get_environment("CAI"))
		var t2: int = Time.get_ticks_msec()
		print(p[0], " ms ", t1 - t0, " ", t2 - t1, " gia %.2f" % n.gia_cam, " hở mm ", (n.ban_tay[b] as BanTay).do(h, cam, d), " ", d)
		n.dua_tay(b, n.nguon_vat.bind(o, cam), 0.2)
		n.nam(b, d, 0.2, BanTay.mo(p[3]))
		RenderingServer.render_loop_enabled = false          # chạy với --fixed-fps
		for i in 40: await process_frame
		RenderingServer.render_loop_enabled = true
		print("   cổ tay gập %.0f nghiêng %.0f sấp %.0f" % n.do_tay[b], " lệch mm %.1f" % (n.tay_that(b).origin.distance_to((o.global_transform * cam).origin) * 1000.0))
		var T: Transform3D = n.tay_that(b)
		var tam: Vector3 = T * Vector3(0.08, -0.02, 0)
		var gh: Image = Image.create(1500, 500, false, Image.FORMAT_RGB8)
		for i in 3:
			var s: float = 1.0 if b == "l" else -1.0
			var w: Vector3 = T.basis * ([Vector3(0.75, -0.9, 0.35 * s), Vector3(-0.15, -0.9, 0.55 * s), Vector3(0.25, 0.55, 0.9 * s)][i] as Vector3).normalized()
			may.look_at_from_position(tam + w * 0.55, tam, Vector3.UP if absf(w.y) < 0.9 else Vector3.BACK)
			for k in 3: await process_frame
			await RenderingServer.frame_post_draw
			var im: Image = root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			gh.blit_rect(im, Rect2i(0, 0, 500, 500), Vector2i(500 * i, 0))
		gh.save_png("/tmp/nam_%s%s.png" % [p[0], OS.get_environment("TEN")])
		n.tay[b].nguon = n.nguon_buong.bind(b)
		n.dat_cho(Vector3.ZERO, 0.0)
		n._nam_ngay(b, "tha")
		o.free()
	quit()
