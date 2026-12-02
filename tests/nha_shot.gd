extends Node
## Nhà bà chủ trọ (bên trái nhà trọ) + bà chủ đứng trước cửa; đếm người ngoài phố và đo FPS.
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
		cam.far = 300.0
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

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
	GameState.minutes = 8.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	await wait(1.0)
	var n_nguoi: int = m.walkers.size()
	for g in m.groups:
		n_nguoi += g.size()
	print("NGUOI 8h: %d (đi %d, đứng %d nhóm)" % [n_nguoi, m.walkers.size(), m.groups.size()])
	var sp: Dictionary = m.door_spots.get("nha_chu_tro", {})
	if sp.is_empty():
		print("LOI: không có nhà bà chủ trọ")
		get_tree().quit()
		return
	var p: Vector3 = sp["pos"]
	var yaw: float = float(sp["yaw"])
	var f: Vector3 = Vector3(-sin(yaw), 0, -cos(yaw))      # hướng ra phố
	var side: Vector3 = Vector3(f.z, 0, -f.x)
	var nha: Vector3 = Vector3(p.x, 0, p.z) - f * 1.1     # chân mặt tiền
	cam_at(nha + f * 11.0 + Vector3(0, 1.7, 0), nha + Vector3(0, 6.0, 0), 62)
	await wait(0.8)
	shot("nha1_chinh_dien")
	cam_at(nha + f * 6.0 + side * 5.0 + Vector3(0, 1.6, 0), nha + Vector3(0, 5.0, 0), 60)
	await wait(0.4)
	shot("nha2_cheo")
	cam_at(nha + f * 3.2 - side * 0.6 + Vector3(0, 1.6, 0), nha + Vector3(0, 1.6, 0), 60)
	await wait(0.4)
	shot("nha3_tang_tret")
	for g in m.groups:
		for nd in g:
			if str(nd.get_meta("cu_dan", "")) == "nam":
				var q: Vector3 = (nd as Node3D).global_position
				cam_at(q + f * 1.4 + side * 0.3 + Vector3(0, 1.45, 0), q + Vector3(0, 1.35, 0), 40)
				await wait(0.4)
				shot("nha7_ba_chu_tro")
				cam_at(q + f * 2.6 + side * 1.2 + Vector3(0, 1.2, 0), q + Vector3(0, 0.9, 0), 50)
				await wait(0.3)
				shot("nha8_ba_chu_tro_ca_nguoi")
	cam_at(nha + f * 4.0 + Vector3(0, 6.5, 0), nha + Vector3(0, 8.0, -0.5), 60)
	await wait(0.4)
	shot("nha4_tang_tren")
	cam_at(nha + f * 9.0 + side * 2.0 + Vector3(0, 16.0, 0), nha + Vector3(0, 9.0, -3.0), 60)
	await wait(0.4)
	shot("nha5_mai")
	GameState.minutes = 19.5 * 60.0
	m._apply_time()
	m._update_world_force()
	await wait(0.8)
	cam_at(nha + f * 9.0 + side * 1.5 + Vector3(0, 1.7, 0), nha + Vector3(0, 4.0, 0), 62)
	await wait(0.6)
	shot("nha6_toi")
	# FPS: góc nhìn người chơi ngoài phố đông người
	cam.current = false
	m.player.cam.current = true
	GameState.minutes = 17.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m.player.teleport(m._m(255, 240) + Vector3(0, 0.9, 6.0), 0.0)
	m.game_live = true
	await wait(1.5)
	var t0: int = Time.get_ticks_msec()
	var fr: int = 0
	while Time.get_ticks_msec() - t0 < 4000:
		await get_tree().process_frame
		fr += 1
	n_nguoi = m.walkers.size()
	for g in m.groups:
		n_nguoi += g.size()
	print("FPS 17h quán trà đá: %.1f với %d người" % [fr / 4.0, n_nguoi])
	get_tree().quit()
