extends Node
## Đèn đường chiếu hình nón (vũng sáng dưới cột, khoảng tối giữa các cột); đèn nhà dân tắt dần 22:30 - 23:30.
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
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.hud.visible = false
	m._exit_room()
	await wait(1.0)
	# chọn ngày trời quang để nhìn rõ ánh đèn
	for d in range(1, 61):
		if GameState.thoi_tiet(d)["kieu"] == "nang":
			GameState.day = d
			break
	print("DEN so den duong=", m.town.lamps.size(), " cua so=", m.town.window_mats.size())
	var R: float = m.town.ROAD_Y
	var g: Vector3 = m._m(196, 640)
	for e in [["den_1830", 18.5], ["den_2100", 21.0], ["den_2245", 22.75], ["den_2340", 23.67]]:
		GameState.minutes = float(e[1]) * 60.0
		m._apply_time()
		await wait(0.6)
		print("DEN %s cua_so_sang=%d" % [e[0], dem_cua_so()])
		cam_at(g + Vector3(1.0, 1.7 + R, 0), g + Vector3(0, R, -30), 70)
		await wait(0.4)
		shot(e[0])
	GameState.minutes = 21.0 * 60.0
	m._apply_time()
	await wait(0.5)
	var c: Vector3 = m._m(196, 380)
	cam_at(c + Vector3(9, 14, 10), c + Vector3(0, 0, -6), 60)
	await wait(0.4)
	shot("den_tren_cao")
	var c2: Vector3 = m._m(420, 198)
	cam_at(c2 + Vector3(-12, 1.7 + R, 1.2), c2 + Vector3(20, R, 0), 70)
	await wait(0.4)
	shot("den_duong_ngang")
	print("FPS ", Engine.get_frames_per_second())
	get_tree().quit()
