extends Node
## Mặt tiền nhà trọ (A14) nhìn từ bên kia đường: ngày, chập tối, đêm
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
	await wait(1.0)
	for d in range(1, 61):
		if GameState.thoi_tiet(d)["kieu"] == "nang":
			GameState.day = d
			break
	var cua: Vector3 = m.door_spots["door_old"]["pos"]
	cua.y = 0.0
	for e in [["mt_ngay", 10.0], ["mt_chieu", 18.6], ["mt_dem", 21.5]]:
		GameState.minutes = float(e[1]) * 60.0
		m._apply_time()
		await wait(0.6)
		cam_at(cua + Vector3(7.5, 1.6, 0.6), cua + Vector3(-1.0, 2.0, 0.6), 62)
		await wait(0.4)
		shot(e[0])
		var nm = m.nha_minh
		var info: Array = []
		for node in nm.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = node
			if mi.mesh is BoxMesh:
				var ov = mi.get_surface_override_material(0)
				info.append([mi.global_position, ov.emission_enabled if ov else "no_ov"])
		print("DEN ", e[0], " bat=", nm.get_meta("bat", "?"), " omni=", (nm.get_meta("den") as OmniLight3D).visible, " ong=", info)
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	await wait(0.5)
	cam_at(cua + Vector3(6.0, 2.2, 7.0), cua + Vector3(-1.5, 2.2, -1.0), 62)
	await wait(0.4)
	shot("mt_cheo")
	get_tree().quit()
