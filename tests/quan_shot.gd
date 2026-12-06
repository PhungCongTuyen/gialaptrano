extends Node
## Quán phở (A2+A3) và quán cơm (A5+A6) nhìn từ bên kia đường, ngày và tối
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m
var cam: Camera3D

func cam_at(pos: Vector3, at: Vector3, fov: float = 60.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func dem_cua_so() -> int:
	var n: int = 0
	for mt in m.town.window_mats:
		if (mt as StandardMaterial3D).emission_energy_multiplier > 0.01:
			n += 1
	return n

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.hud.visible = false
	m._exit_room()
	m.game_live = true
	for d in range(1, 61):
		if GameState.thoi_tiet(d)["kieu"] == "nang":
			GameState.day = d
			break
	for gio in [["ngay", 9.0], ["toi", 19.5]]:
		GameState.minutes = float(gio[1]) * 60.0
		m._apply_time()
		await wait(1.0)
		for k in ["pho", "food"]:
			var c: Vector3 = m.door_spots[k]["pos"]
			c.y = 0.0
			cam_at(c + Vector3(8.5, 1.7, 0.0), c + Vector3(-1.0, 2.6, 0.0), 68)
			await wait(0.4)
			shot("quan_%s_%s" % [k, gio[0]])
	get_tree().quit()
