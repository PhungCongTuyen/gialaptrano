extends SceneTree
## Soi quần áo cỡ lớn ở vài khung. -- <việc> <khung,khung,...> [khoảng cách]   -> /tmp/sv_<khung>_<góc>.jpg
func _initialize() -> void:
	BaiGia.that = true
	root.size = Vector2i(900, 1000)
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	var q: QuanTra = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var L: DirectionalLight3D = DirectionalLight3D.new()
	L.rotation = Vector3(-0.75, 0.0, 0)
	L.shadow_enabled = true
	L.light_energy = 1.25
	L.light_color = Color(1.0, 0.95, 0.86)
	L.directional_shadow_max_distance = 6.0
	root.add_child(L)
	var e: WorldEnvironment = WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.50, 0.53, 0.56)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.62, 0.68, 0.78)
	e.environment.ambient_light_energy = 0.42
	e.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	root.add_child(e)
	for x in q.get_children():
		if x is Node3D and x != q.ba and not String(x.name).begins_with("ghe") : x.visible = false
	var c: Camera3D = Camera3D.new()
	c.fov = 30
	root.add_child(c)
	c.make_current()
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(900, 1000)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var don: bool = a[0].begins_with("don")
	var v: String = a[0].trim_prefix("don")
	q.goi(int(v.right(1)), v.left(-1))
	if don:
		while q.khach[int(v.right(1))]["tt"] != "co" or q.viec: await process_frame
		q.uong_xong(int(v.right(1)))
	var n: int = 0
	RenderingServer.render_loop_enabled = false          # chạy với --fixed-fps
	for s in a[1].split(","):
		while n < int(s):
			await process_frame
			n += 1
		RenderingServer.render_loop_enabled = true
		var g: NguoiDong = q.ba
		var xa: float = float(a[2]) if a.size() > 2 else 1.75
		var tam: Vector3 = g.global_position + Vector3(0, 0.62 if g.ngoi_w > 0.5 else 0.72, 0)
		var im: Image
		for k in 3:
			var w: Vector3 = g.global_basis * [Vector3(-0.35, 0.22, 1), Vector3(-1, 0.18, 0.15), Vector3(0.75, 0.25, -0.75)][k].normalized()
			L.rotation = Vector3(-0.72, atan2(w.x, w.z) + 0.95, 0)
			c.look_at_from_position(tam + w * xa * (1.0 if g.ngoi_w > 0.5 else 1.35), tam)
			for r in 3: await RenderingServer.frame_post_draw
			im = root.get_texture().get_image()
			im.save_jpg("/tmp/sv_%s_%d.jpg" % [s, k], 0.9)
		RenderingServer.render_loop_enabled = false
	quit()
