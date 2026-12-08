extends Node
## Ghi chuỗi khung hình (làm GIF) một nhân viên nam đang ngồi làm việc và Linh đang đứng nói, xem có tự nhiên không.
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/song/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(2.0).timeout
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	var t0: int = Time.get_ticks_msec()
	while not m.intro_linh_ready and Time.get_ticks_msec() - t0 < 15000:
		await get_tree().process_frame
	var c2: Camera3D = Camera3D.new()
	m.add_child(c2)
	c2.fov = 50
	c2.current = true
	# Linh đứng nói (động tác dung_noi)
	var l: Node3D = m.linh
	var fl: Vector3 = -l.global_transform.basis.z
	c2.global_position = l.global_position + fl.rotated(Vector3.UP, 1.1) * 2.2 + Vector3(0, 1.35, 0)
	c2.look_at(l.global_position + Vector3(0, 1.05, 0))
	for i in 2:
		await get_tree().create_timer(0.2).timeout
		shot("linh_%02d" % i)
	# một nhân viên nam
	var w: Node3D = null
	for d in m.office_workers:
		if d.has("n") and str((d["n"] as Node3D).name).length() > 0:
			w = d["n"]
			break
	var f: Vector3 = -w.global_transform.basis.z
	var ap: AnimationPlayer = w.get_meta("anim")
	ap.play("ngoi_go_phim", 0.0)
	m.office_workers[0]["next"] = 999.0
	for d in m.office_workers:
		if d.has("n") and d["n"] == w:
			d["next"] = 999.0
	# cận bàn tay trên bàn phím, nhìn chéo từ trên
	c2.fov = 35
	c2.global_position = w.global_position + f * 0.83 + Vector3(0.35, 1.25, 0)
	c2.look_at(w.global_position + f * 0.3 + Vector3(0, 0.74, 0))
	for i in 30:
		await get_tree().create_timer(0.1).timeout
		shot("tay_%02d" % i)
	# toàn thân nhân viên nhìn ngang (dáng lưng, bụng) và nhìn chéo trước
	c2.fov = 45
	var ngang: Vector3 = f.cross(Vector3.UP).normalized()
	c2.global_position = w.global_position + ngang * 1.9 + f * 0.2 + Vector3(0, 1.0, 0)
	c2.look_at(w.global_position + f * 0.25 + Vector3(0, 0.8, 0))
	await get_tree().create_timer(0.2).timeout
	shot("nv_ngang")
	c2.global_position = w.global_position + f * 1.6 + ngang * 0.7 + Vector3(0, 1.35, 0)
	c2.look_at(w.global_position + Vector3(0, 0.9, 0))
	await get_tree().create_timer(0.2).timeout
	shot("nv_truoc")
	# nhân viên ngẩng nhìn người chơi: cận đầu cổ nhìn ngang
	for d in m.office_workers:
		if d.has("n") and d["n"] == w:
			d["nhin_t"] = 30.0
	c2.fov = 25
	c2.global_position = w.global_position + ngang * 1.3 + f * 0.1 + Vector3(0, 1.25, 0)
	c2.look_at(w.global_position + Vector3(0, 1.2, 0))
	await get_tree().create_timer(1.5).timeout
	shot("nv_dau")
	c2.global_position = w.global_position + f * 1.2 + ngang * 0.3 + Vector3(0, 1.3, 0)
	c2.look_at(w.global_position + Vector3(0, 1.2, 0))
	await get_tree().create_timer(0.3).timeout
	shot("nv_dau_truoc")
	# đầu, cổ Linh nhìn ngang
	c2.fov = 25
	c2.global_position = l.global_position + fl.rotated(Vector3.UP, 1.4) * 1.4 + Vector3(0, 1.4, 0)
	c2.look_at(l.global_position + Vector3(0, 1.4, 0))
	await get_tree().create_timer(0.2).timeout
	shot("linh_dau")
	# tay Linh lúc nói
	c2.fov = 30
	c2.global_position = l.global_position + fl.rotated(Vector3.UP, 0.9) * 1.3 + Vector3(0, 1.15, 0)
	c2.look_at(l.global_position + fl * 0.15 + Vector3(0, 0.95, 0))
	for i in 20:
		await get_tree().create_timer(0.15).timeout
		shot("tay_linh_%02d" % i)
	print("XONG")
	get_tree().quit()
