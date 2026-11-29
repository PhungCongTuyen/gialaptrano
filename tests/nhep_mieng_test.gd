extends Node
## Giả lập Linh và giám đốc đang nói (giọng máy) rồi kiểm tra miệng mở, cử chỉ tay đổi.
func jaw(n: Node3D) -> float:
	for e in n.get_meta("mat"):
		var mi: MeshInstance3D = e[0]
		if (e[1] as Dictionary).has("jawOpen"):
			return mi.get_blend_shape_value(e[1]["jawOpen"])
	return -1.0

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(2.0).timeout
	m.title_menu.start_game.emit()
	var t0: int = Time.get_ticks_msec()
	while not m.intro_linh_ready and Time.get_ticks_msec() - t0 < 12000:
		await get_tree().process_frame
	m.hud.stop_voice()
	m.hud.vi_voice = "gia_lap"
	var maxj: float = 0.0
	for i in 40:
		m.hud.speaking_who = "Linh (đồng nghiệp)"
		m.hud.line_started_ms = Time.get_ticks_msec()
		await get_tree().process_frame
		maxj = maxf(maxj, jaw(m.linh))
	var ap: AnimationPlayer = m.linh.get_meta("anim")
	print("Linh: jawOpen lon nhat = ", snappedf(maxj, 0.01), "  hoat anh = ", ap.current_animation)
	var cam: Camera3D = Camera3D.new(); m.add_child(cam); cam.fov = 25
	var hp: Vector3 = m.linh.global_position + Vector3(0, 1.5, 0)
	cam.global_position = hp + (m.player.global_position - m.linh.global_position).normalized() * 1.2 + Vector3(0, 0.05, 0)
	cam.look_at(hp); cam.current = true
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/shots/nhep_linh.png")
	get_tree().quit()
