extends SceneTree
func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	var bd: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(bd)
	await process_frame
	bd.dat_gio(10.0)
	bd.nhan.visible = false
	bd.nguoi.set_physics_process(false)
	var c: Camera3D = Camera3D.new()
	root.add_child(c)
	c.fov = 60.0
	c.attributes = bd.mt.camera_attributes
	c.make_current()
	var k: Array = [[Vector3(-19.0, 2.6, -17.5), Vector3(-18.3, 1.0, -10.5)], [Vector3(-17.2, 1.7, -13.6), Vector3(-17.0, 1.2, -10.0)], [Vector3(-23.0, 2.2, -11.0), Vector3(-18.4, 1.0, -8.5)], [Vector3(-17.0, 1.7, -9.4), Vector3(-16.2, 1.0, -3.0)], [Vector3(-19.0, 7.0, -12.0), Vector3(-19.0, 0.0, -11.9)], [Vector3(-16.4, 1.7, -6.2), Vector3(-17.4, 1.2, -10.2)]]
	for i in k.size():
		c.look_at_from_position(k[i][0], k[i][1])
		bd.nguoi.global_position = k[i][0] + Vector3(0, -1.5, 0)
		for f in 60: await process_frame
		root.get_texture().get_image().save_png("res://_tam/anh/ng_%d.png" % i)
	for b in bd.find_children("*", "StaticBody3D", true, false):
		print("SB ", b.get_path(), " ", b.get_child_count())
	print("XONG")
	quit()
