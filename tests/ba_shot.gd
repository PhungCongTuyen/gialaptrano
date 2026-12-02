extends Node
## Nhà bà chủ trọ: bà ngồi xem tivi (ngày thường), ra cửa (gần ngày đóng tiền), 20h đóng cửa; bụi cây + người ỉa bậy.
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

func gio(h: float) -> void:
	GameState.minutes = h * 60.0
	m._apply_time()
	m._update_world_force()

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
	GameState.day = 15
	gio(10.0)
	m._exit_room()
	await wait(1.0)
	var sp: Dictionary = m.door_spots["nha_chu_tro"]
	var p: Vector3 = sp["pos"]
	var yaw: float = float(sp["yaw"])
	var f: Vector3 = Vector3(-sin(yaw), 0, -cos(yaw))
	var side: Vector3 = Vector3(f.z, 0, -f.x)
	var nha: Vector3 = Vector3(p.x, 0, p.z) - f * 1.1
	print("LICH ngày 15, 10h: ", m._lich_ba_nam(10))
	cam_at(nha + f * 3.6 + side * 0.3 + Vector3(0, 1.55, 0), nha - f * 1.5 + Vector3(0, 1.0, 0), 58)
	await wait(0.8)
	shot("ba1_xem_tivi")
	cam_at(nha + f * 0.9 + side * 1.0 + Vector3(0, 1.4, 0), nha - f * 1.6 - side * 0.5 + Vector3(0, 0.9, 0), 55)
	await wait(0.4)
	shot("ba2_trong_nha")
	cam_at(nha + f * 0.8 - side * 0.9 + Vector3(0, 1.5, 0), nha - f * 4.5 + side * 1.2 + Vector3(0, 1.6, 0), 60)
	await wait(0.4)
	shot("ba3_cau_thang")
	cam_at(nha + f * 2.2 + side * 1.4 + Vector3(0, 1.0, 0), nha + side * 1.55 + Vector3(0, 0.4, 0), 50)
	await wait(0.3)
	shot("ba4_chau_cay")
	# gần ngày đóng tiền
	GameState.day = 6
	m._nhom_key = ""
	gio(10.0)
	await wait(0.8)
	print("LICH ngày 6, 10h: ", m._lich_ba_nam(10))
	cam_at(nha + f * 3.0 + side * 0.4 + Vector3(0, 1.5, 0), nha + f * 1.0 + Vector3(0, 1.1, 0), 50)
	await wait(0.4)
	shot("ba5_ra_cua")
	# 20h30 đóng cửa
	GameState.day = 15
	m._nhom_key = ""
	gio(20.5)
	await wait(0.8)
	print("LICH ngày 15, 20h: ", m._lich_ba_nam(20))
	cam_at(nha + f * 6.0 + side * 1.0 + Vector3(0, 1.6, 0), nha + Vector3(0, 2.5, 0), 60)
	await wait(0.4)
	shot("ba6_dong_cua")
	# bụi cây
	gio(10.0)
	await wait(0.5)
	if m.bui_cay_node != null:
		var b: Vector3 = m.bui_cay_node.global_position
		cam_at(b + f * 3.5 + side * 1.5 + Vector3(0, 1.6, 0), b + Vector3(0, 0.7, 0), 55)
		await wait(0.4)
		shot("ba7_bui_cay")
		cam_at(b + f * 1.0 - side * 0.2 + Vector3(0, 1.75, 0), b - f * 0.45 + Vector3(0, 0.7, 0), 55)
		await wait(0.3)
		shot("ba8_ngo_bui")
		for i in 5:
			m._ngo_bui_cay()
			print("BUI lần %d: %s" % [i + 1, m.hud.body_label.text])
			m.hud.hide_menu()
	else:
		print("LOI: không có bụi cây")
	get_tree().quit()
