extends SceneTree
## Chụp ảnh các điểm: -- <thư mục ra> [lọc tên;...]; thêm so_do để chụp từ trên cao.
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 10: await process_frame
	g.nhan.visible = false
	var loc: PackedStringArray = a[1].split(";") if a.size() > 1 else PackedStringArray()
	if loc.has("so_do"):
		var c: Camera3D = Camera3D.new()
		g.add_child(c)
		c.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.size = 78.0
		c.far = 200.0
		c.position = Vector3(-1.7, 90, 0)
		c.rotation_degrees = Vector3(-90, 0, 0)
		c.make_current()
		g.mt.environment.volumetric_fog_enabled = false
		root.size = Vector2i(1880, 1560)
		for cat in [40.0, 3.35]:
			c.position.y = cat + 0.05
			c.near = 0.05
			for i in 60: await process_frame
			root.get_texture().get_image().save_png(a[0] + "/cao_%d.png" % int(cat))
		c.projection = Camera3D.PROJECTION_PERSPECTIVE
		c.fov = 42
		c.position = Vector3(58, 52, 78)
		c.look_at(Vector3(-2, 0, 2))
		root.size = Vector2i(1600, 900)
		for i in 60: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/cheo.png")
		g.mt.environment.volumetric_fog_enabled = true
		g.nguoi.cam.make_current()
	if loc.has("goc_pho"):
		var gp: Array = [[19.4, 4.4, -22.0, 12.0, -30.0], [-24.6, 15.9, -5.0, -14.0, 7.0], [-24.0, -15.5, -4.0, -14.0, -9.5], [-24.2, 18.6, -10.0, -14.0, 28.0], [18.6, 18.6, 5.0, 10.0, 28.0], [-24.6, -14.6, -10.0, -14.0, -26.0], [18.0, -14.6, 5.0, 12.0, -27.0], [-9.0, 19.0, -6.0, -4.5, 26.5]]
		for i in gp.size():
			var c2: Vector3 = Vector3(gp[i][0], 0.15, gp[i][1])
			g.nguoi.dat(c2, Vector3(gp[i][3], 0.15, gp[i][4]))
			g.nguoi.cam.rotation.x = 0.12
			for k in 70: await process_frame
			root.get_texture().get_image().save_png(a[0] + "/goc_%d.png" % i)
	var n: int = 0
	for d in g.diem:
		n += 1
		if loc.size() > 0 and not Array(loc).any(func(s): return s != "" and str(d["ten"]).contains(s)): continue
		g.toi(d["ten"])
		for i in 70: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/%02d.png" % n)
		print("XONG_DT %02d %s" % [n, d["ten"]])
	print("FPS ", Engine.get_frames_per_second())
	quit()
