extends SceneTree
## Chụp theo giờ: -- <thư mục> "giờ:tên điểm;..."
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 10: await process_frame
	g.nhan.visible = false
	var n: int = 0
	for x in a[1].split(";"):
		var q: PackedStringArray = x.split(":")
		g.dat_gio(float(q[0]))
		if q[1].contains(","):
			var v: PackedStringArray = q[1].split(",")
			g.nguoi.dat(Vector3(float(v[0]), 0.15, float(v[1])), Vector3(float(v[2]), 0.15, float(v[3])))
			g.nguoi.cam.rotation.x = 0.1
		else:
			g.toi(q[1])
		for i in 150: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/dem_%02d.png" % n)
		n += 1
	print("FPS ", Engine.get_frames_per_second())
	quit()
