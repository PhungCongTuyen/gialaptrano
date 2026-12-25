extends SceneTree
## Chụp từ toạ độ bất kỳ: -- <thư mục> <tiền tố> "x,y,z,nhìn x,y,z[,fov];..."
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 10: await process_frame
	g.nhan.visible = false
	if a.size() > 3:
		g.dat_gio(float(a[3]))
	var c: Camera3D = Camera3D.new()
	g.add_child(c)
	c.attributes = g.nguoi.cam.attributes
	c.make_current()
	var k: int = 0
	for s in a[2].split(";"):
		var v: PackedFloat64Array = s.split_floats(",")
		c.fov = v[6] if v.size() > 6 else 60.0
		c.global_position = Vector3(v[0], v[1], v[2])
		c.look_at(Vector3(v[3], v[4], v[5]))
		g.nguoi.global_position = Vector3(v[0], 0.1, v[2])
		for i in 60: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/" + a[1] + "_%02d.png" % k)
		k += 1
	print("XONG_DT ", k)
	quit()
