extends SceneTree
## Chụp cận cảnh đồ ngay trong bản đồ: -- <thư mục> "ten,thứ tự,góc độ (0 = chính diện),khoảng cách,cao máy,cao nhìn[,giờ];..."
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 10: await process_frame
	g.nhan.visible = false
	var c: Camera3D = Camera3D.new()
	g.add_child(c)
	c.fov = 50
	c.near = 0.03
	c.attributes = g.nguoi.cam.attributes
	var k: int = 0
	for s in a[1].split(";"):
		var t: PackedStringArray = s.split(",")
		var ds: Array = g.get_children().filter(func(n): return n is MeshInstance3D and String(n.name).begins_with(t[0] + "_"))
		if ds.is_empty():
			print("KHONG co ", t[0])
			continue
		if t.size() > 6: g.dat_gio(float(t[6]))
		var d: Node3D = ds[int(t[1]) % ds.size()]
		var h: Vector3 = d.global_basis.orthonormalized() * Vector3(sin(deg_to_rad(float(t[2]))), 0, cos(deg_to_rad(float(t[2]))))
		c.global_position = d.global_position + h * float(t[3]) + Vector3(0, float(t[4]), 0)
		c.look_at(d.global_position + Vector3(0, float(t[5]), 0))
		g.nguoi.global_position = Vector3(c.global_position.x, d.global_position.y + 0.05, c.global_position.z)
		c.make_current()
		for i in 60: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/cc_%02d.png" % k)
		print("XONG_DT %02d %s %d tam giac, %d lenh ve" % [k, t[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		k += 1
	quit()
