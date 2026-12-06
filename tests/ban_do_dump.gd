extends Node
## Xuất danh sách từng căn nhà (tọa độ pixel bản đồ) + ảnh chụp từ trên cao
func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	var ds: Array = []
	for h in m.town.nha_list:
		var t: Vector3 = h["tam"]
		var f: Vector3 = h["mat"]
		ds.append({"x": t.x / m.PX + m.MAP_W / 2.0, "y": t.z / m.PX + m.MAP_H / 2.0, "fx": f.x / m.PX + m.MAP_W / 2.0, "fy": f.z / m.PX + m.MAP_H / 2.0,
			"rong": h["rong"], "sau": h["sau"], "tang": h["tang"], "kind": h["kind"], "front": h["front"], "sign": h["sign"], "yaw": h["yaw"], "model": h.get("model", "")})
	var f2 := FileAccess.open("res://_tam/nha_list.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(ds, " "))
	f2.close()
	print("NHA ", ds.size())
	# ảnh nhìn thẳng từ trên xuống, giữa trưa
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	GameState.minutes = 12.0 * 60.0
	m._apply_time()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = m.MAP_H * m.PX + 2.0
	get_tree().root.add_child(cam)
	cam.global_position = Vector3(0, 60, 0)
	cam.rotation = Vector3(-PI / 2.0, 0, 0)
	cam.far = 200.0
	cam.current = true
	get_window().size = Vector2i(1806, 1470)
	await wait(1.5)
	get_viewport().get_texture().get_image().save_png("res://_tam/ban_do_tren_cao.png")
	print("saved tren_cao")
	get_tree().quit()
