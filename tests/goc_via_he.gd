extends SceneTree
## Chụp bó vỉa và góc ngã tư: -- <thư mục>; đồng thời cho nhân vật đi qua lại bó vỉa để thử độ dốc.
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 10: await process_frame
	g.nhan.visible = false
	var c: Camera3D = Camera3D.new()
	g.add_child(c)
	c.fov = 60
	c.attributes = g.nguoi.cam.attributes
	var V: Array = [[-27.0, 1.7, -16.0, -21.5, 0.0, -20.5], [-26.5, 1.6, -11.0, -21.5, 0.0, -13.5], [23.5, 1.7, -16.5, 17.5, 0.0, -20.5], [-23.9, 0.7, 2.0, -22.7, 0.05, -1.5], [-28.5, 5.5, -25.5, -21.0, 0.0, -17.0], [15.0, 1.6, 19.0, 18.5, 0.0, 22.8], [-27.0, 1.5, 9.0, -28.9, 0.1, 7.2], [-13.5, 1.6, -11.0, -15.1, 0.1, -13.4]]
	for i in V.size():
		var v: Array = V[i]
		c.global_position = Vector3(v[0], v[1], v[2])
		c.look_at(Vector3(v[3], v[4], v[5]))
		g.nguoi.global_position = Vector3(v[0], 0.1, v[2])
		c.make_current()
		for k in 60: await process_frame
		root.get_texture().get_image().save_png(a[0] + "/vh_%d.png" % i)
	var ng: CharacterBody3D = g.nguoi
	ng.set_physics_process(false)
	for t in [[Vector3(-24, 0, 5), Vector3(-29.5, 0.15, 5)], [Vector3(-29.5, 0.15, 5), Vector3(-24, 0, 5)], [Vector3(-24, 0, -18), Vector3(-20.5, 0.15, -21.5)], [Vector3(-20.5, 0.15, -21.5), Vector3(-24, 0, -18)], [Vector3(21, 0, 20), Vector3(17.6, 0.15, 23.5)], [Vector3(0, 0, -17), Vector3(0, 0.15, -20.5)]]:
		ng.dat(t[0], t[1])
		var n: int = 0
		while Vector2(ng.global_position.x - t[1].x, ng.global_position.z - t[1].z).length() > 0.25 and n < 300:
			await physics_frame
			ng.di(Vector3(t[1].x - ng.global_position.x, 0, t[1].z - ng.global_position.z).normalized(), 2.2, 1.0 / 60.0)
			n += 1
		print("XONG_DT " if n < 300 and absf(ng.global_position.y - t[1].y) < 0.08 else "KHONG qua ", t[0], " -> ", t[1], " ", n, " khung, cao ", snappedf(ng.global_position.y, 0.01))
	quit()
