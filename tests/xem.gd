extends SceneTree
## Soi động tác trong cảnh giả (chạy được bằng máy không có card hình): 4 góc: toàn thân, bên hông, tay phải, tay trái.
## -- <việc như do_quan> <thư mục ra> <từ khung> <tới khung> <cách>
var q: QuanTra
var may: Array = []
var vp: Array = []
func _initialize() -> void:
	BaiGia.that = true
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	var L: DirectionalLight3D = DirectionalLight3D.new()
	root.add_child(L)
	L.rotation = Vector3(-0.9, 2.4, 0)
	var e: WorldEnvironment = WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0.5, 0.55, 0.6)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.75, 0.75, 0.75)
	root.add_child(e)
	for x in [[Vector3(-19, 0.05, -12.2), Vector3(8, 0.2, 4)], [Vector3(-16.5, 0.2, -8.2), Vector3(4, 0.2, 3.95)]]:
		var m: MeshInstance3D = MeshInstance3D.new()
		var h: BoxMesh = BoxMesh.new()
		h.size = x[1]
		m.mesh = h
		var v: StandardMaterial3D = StandardMaterial3D.new()
		v.albedo_color = Color(0.55, 0.5, 0.47)
		m.material_override = v
		root.add_child(m)
		m.position = x[0]
	q = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1200, 900)
	for i in 4:
		var c: SubViewportContainer = SubViewportContainer.new()
		c.position = Vector2(600 * (i % 2), 450 * (i / 2))
		c.size = Vector2(600, 450)
		c.stretch = true
		root.add_child(c)
		var v: SubViewport = SubViewport.new()
		v.world_3d = root.world_3d
		c.add_child(v)
		var m: Camera3D = Camera3D.new()
		m.fov = 38.0 if i < 2 else 26.0
		m.near = 0.02
		v.add_child(m)
		m.make_current()
		may.append(m)
		vp.append(v)
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var viec: String = a[0]
	var cho: int = int(viec.substr(viec.length() - 1)) if viec.substr(viec.length() - 1).is_valid_int() else 0
	RenderingServer.render_loop_enabled = false          # chỉ vẽ khung cần xem; chạy với --fixed-fps
	if viec.begins_with("tra") or viec.begins_with("ngot"):
		q.goi(cho, viec.substr(0, viec.length() - 1))
	elif viec.begins_with("don"):
		q.goi(cho, viec.substr(3, viec.length() - 4))
		while q.khach[cho]["tt"] != "co" or q.viec: await process_frame
		q.uong_xong(cho)
		await process_frame
		await process_frame
	elif viec == "sang":
		q.dat_gio(4.9, true)
		await process_frame
		q.dat_gio(5.9, false)
	elif viec == "toi":
		q.dat_gio(21.6, false)
	var tu: int = int(a[2])
	var cach: int = int(a[4])
	for n in int(a[3]) + 1:
		if n >= tu and (n - tu) % cach == 0:
			_theo()
			RenderingServer.render_loop_enabled = true
			await process_frame
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			RenderingServer.render_loop_enabled = false
			var g: Image = Image.create(1200, 900, false, Image.FORMAT_RGB8)
			for i in 4:
				var x: Image = vp[i].get_texture().get_image()
				x.convert(Image.FORMAT_RGB8)
				g.blit_rect(x, Rect2i(0, 0, 600, 450), Vector2i(600 * (i % 2), 450 * (i / 2)))
			g.save_jpg("%s/x_%05d.jpg" % [a[1], n], 0.88)
			print(n, " ", q.dang)
		else:
			await process_frame
	quit()
func _theo() -> void:
	var b: NguoiDong = q.ba
	var p: Vector3 = b.global_position
	var ng: bool = b.ngoi_w > 0.5
	var B: Basis = b.global_basis
	var tam: Vector3 = p + Vector3(0, 0.62 if ng else 0.80, 0)
	var xa: float = 1.9 if ng else 2.7
	may[0].look_at_from_position(tam + B * Vector3(0.45, 0.40, 0.95).normalized() * xa, tam + B * Vector3(0, 0, 0.15))
	may[1].look_at_from_position(tam + B * Vector3(-1.0, 0.12, 0.15).normalized() * xa, tam + B * Vector3(0, 0, 0.15))
	var a: PackedStringArray = OS.get_cmdline_user_args()
	if a.size() > 10:          # góc máy riêng cho ô thứ nhất
		may[0].look_at_from_position(Vector3(float(a[5]), float(a[6]), float(a[7])), Vector3(float(a[8]), float(a[9]), float(a[10])))
	for i in 2:
		var t: Transform3D = b.tay_that("r" if i == 0 else "l")
		var h: Vector3 = t * Vector3(0.07, -0.02, 0)
		may[2 + i].look_at_from_position(h + B * Vector3(-0.30 if i == 0 else 0.30, 0.42, 0.62).normalized() * 0.75, h)
