extends SceneTree
## Soi động tác: 4 góc máy một lúc. -- <thư mục> <việc> <cách khung> [từ khung] [tới khung]
var bd: Node3D
var q: QuanTra
var may: Array = []
var vp: Array = []
var k: int = 0
var thu: String
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	thu = a[0]
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1280, 960)
	bd = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(bd)
	await process_frame
	bd.dat_gio(9.0 if a[1] != "toi" else 21.0)
	bd.nhan.visible = false
	bd.khach_choi.visible = false
	bd.nguoi.set_physics_process(false)
	bd.nguoi.global_position = Vector3(-23.5, 0.15, -13.5)
	q = bd.quan_tra
	var l: CanvasLayer = CanvasLayer.new()
	l.layer = 50
	root.add_child(l)
	for i in 4:
		var c: SubViewportContainer = SubViewportContainer.new()
		c.position = Vector2(640 * (i % 2), 480 * (i / 2))
		c.size = Vector2(640, 480)
		c.stretch = true
		l.add_child(c)
		var v: SubViewport = SubViewport.new()
		v.world_3d = root.world_3d
		v.msaa_3d = Viewport.MSAA_4X
		c.add_child(v)
		var m: Camera3D = Camera3D.new()
		m.fov = 38.0 if i < 2 else 30.0
		m.near = 0.02
		m.attributes = bd.mt.camera_attributes
		v.add_child(m)
		m.make_current()
		may.append(m)
		vp.append(v)
	process_frame.connect(_theo)
	for i in 30: await process_frame
	var cach: int = int(a[2])
	var tu: int = int(a[3]) if a.size() > 3 else 0
	var toi: int = int(a[4]) if a.size() > 4 else 100000
	var viec: String = a[1]
	var xong: Callable
	match viec:
		"tra", "ngot":
			q.goi(0, viec)
			xong = func() -> bool: return q.khach[0]["tt"] == "co" and not q.viec
		"dontra", "donngot":
			q.goi(0, viec.substr(3))
			while q.khach[0]["tt"] != "co" or q.viec: await process_frame
			q.muc(q.khach[0]["vat"], 0.04)
			q.uong_xong(0)
			await process_frame
			await process_frame
			xong = func() -> bool: return q.hang_doi.size() == 0 and not q.viec
		"sang":
			bd.dat_gio(4.9)
			for i in 5: await process_frame
			bd.dat_gio(6.4)
			xong = func() -> bool: return q.trang == "mo"
		"toi":
			bd.dat_gio(21.6)
			xong = func() -> bool: return q.trang == "dong"
	var n: int = 0
	while n < toi and not xong.call():
		if n >= tu and n % cach == 0:
			await RenderingServer.frame_post_draw
			_anh().save_jpg("%s/s_%05d.jpg" % [thu, n], 0.88)
			k += 1
		await process_frame
		n += 1
	print("XONG_SOI ", k, " khung=", n)
	quit()
func _theo() -> void:
	var b: NguoiDong = q.ba
	var p: Vector3 = b.global_position
	var ng: bool = b.ngoi_w > 0.5
	var B: Basis = b.global_basis
	var tam: Vector3 = p + Vector3(0, 0.62 if ng else 0.78, 0)
	var xa: float = 2.0 if ng else 2.7
	may[0].look_at_from_position(tam + B * Vector3(0.55, 0.35, 0.85).normalized() * xa, tam + B * Vector3(0, 0, 0.15))
	may[1].look_at_from_position(tam + B * Vector3(-1.0, 0.12, 0.1).normalized() * xa, tam + B * Vector3(0, 0, 0.15))
	if ng or b.toc < 0.05:
		for i in 2:
			var h: Vector3 = b.global_transform * (b._P["hand_" + ("r" if i == 0 else "l")] as Vector3)
			may[2 + i].look_at_from_position(h + B * Vector3(-0.10 if i == 0 else 0.10, 0.42, 0.62), h + B * Vector3(0, 0, 0.05))
	else:
		may[2].look_at_from_position(p + B * Vector3(-0.9, 0.35, 1.1), p + Vector3(0, 0.25, 0))
		may[3].look_at_from_position(p + Vector3(0.01, 3.6, 0), p, B.z)
func _anh() -> Image:
	var a: Image = Image.create(1280, 960, false, Image.FORMAT_RGB8)
	for i in 4:
		var x: Image = vp[i].get_texture().get_image()
		x.convert(Image.FORMAT_RGB8)
		a.blit_rect(x, Rect2i(0, 0, 640, 480), Vector2i(640 * (i % 2), 480 * (i / 2)))
	return a
