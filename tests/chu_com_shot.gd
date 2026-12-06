extends Node
## Chú Hưng (tripo_chu_com) đứng bán ở quán cơm: toàn cảnh + cận mặt, và dáng đi bộ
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
	GameState.minutes = 11.0 * 60.0
	m._apply_time()
	var c: Vector3 = m.door_spots["food"]["pos"]
	c.y = 0.0
	cam_at(c + Vector3(0, 60, 0), c + Vector3(0, 0, 0.1), 60)   # nhìn đi chỗ khác cho người bán bày hàng
	await wait(3.0)
	var hung: Node3D = null
	for gr in m.groups:
		for n in gr:
			if is_instance_valid(n) and str(n.get_meta("don_vi", "")) == "ban:food":
				hung = n
	print("chu_hung: ", hung)
	if hung != null:
		var p: Vector3 = hung.global_position
		var f: Vector3 = Vector3(-sin(hung.rotation.y), 0, -cos(hung.rotation.y))
		cam_at(p + f * 6.0 + Vector3(0, 1.8, 0), p + Vector3(0, 1.2, 0), 60)
		await wait(0.5)
		shot("chu_com_xa")
		cam_at(p + f * 1.6 + Vector3(0, 1.6, 0), p + Vector3(0, 1.45, 0), 45)
		await wait(0.5)
		shot("chu_com_gan")
		cam_at(p + f.rotated(Vector3.UP, 1.2) * 2.4 + Vector3(0, 1.3, 0), p + Vector3(0, 1.0, 0), 50)
		await wait(0.5)
		shot("chu_com_cheo")
	var o: Node3D = m._npc(m, "tripo_chu_com", m._m(196, 300) + Vector3(0, m.town.ROAD_Y, 0), PI / 2.0, "di_bo")
	await wait(0.6)
	cam_at(o.global_position + Vector3(0, 1.0, 3.2), o.global_position + Vector3(0, 0.9, 0), 50)
	await wait(0.2)
	shot("chu_com_di")
	get_tree().quit()
