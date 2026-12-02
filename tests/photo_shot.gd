extends Node
## Quán photocopy: mặt tiền, trong quán, chị Thảo sau quầy, đi bộ thẳng vào quán, ban đêm hạ cửa cuốn.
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

func phim(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)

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
	GameState.day = 3
	gio(10.0)
	m._exit_room()
	m.game_live = true
	await wait(1.0)
	var sp: Dictionary = m.door_spots["photo"]
	var p: Vector3 = sp["pos"]
	var f: Vector3 = -Vector3(-sin(float(sp["yaw"])), 0, -cos(float(sp["yaw"])))   # từ vỉa hè nhìn vào quán
	var side: Vector3 = Vector3(f.z, 0, -f.x)
	var cua: Vector3 = p + f * 1.5
	print("PHOTO cua=", cua, " f=", f, " mo=", m.quan_photo.get("mo"))
	cam_at(cua - f * 10.0 + Vector3(0, 1.7, 0), cua + Vector3(0, 3.5, 0), 66)
	await wait(0.5)
	shot("ph1_mat_tien")
	cam_at(cua - f * 4.0 - side * 4.0 + Vector3(0, 1.7, 0), cua + f * 1.0 + Vector3(0, 2.2, 0), 64)
	await wait(0.4)
	shot("ph2_cheo")
	cam_at(cua + f * 0.3 + Vector3(0, 1.6, 0), cua + f * 6.0 + Vector3(0, 1.0, 0), 75)
	await wait(0.4)
	shot("ph3_trong_quan")
	cam_at(cua + f * 0.9 - side * 0.6 + Vector3(0, 1.6, 0), cua + f * 3.0 + side * 1.2 + Vector3(0, 1.3, 0), 70)
	await wait(0.4)
	shot("ph4_quay_chi_thao")
	cam_at(cua + f * 6.5 + side * 0.3 + Vector3(0, 1.7, 0), cua + Vector3(0, 1.0, 0), 75)
	await wait(0.4)
	shot("ph5_nhin_ra_pho")
	# đi bộ thẳng vào quán (không bấm cửa)
	cam.current = false
	m.player.cam.current = true
	m.player.teleport(Vector3(p.x, p.y + 0.1, p.z) - f * 1.5, float(sp["yaw"]) + PI)
	m.player.locked = false
	await wait(0.4)
	var p0: Vector3 = m.player.global_position
	phim(KEY_W, true)
	await wait(1.0)
	print("TOC_DO %.2f m/s" % ((m.player.global_position - p0).length() / 1.0))
	await wait(5.0)
	phim(KEY_W, false)
	await wait(0.6)
	var sau: float = (m.player.global_position - (cua - f * 0.15)).dot(f)
	print("DI_VAO sau_trong_quan=%.2f m  target=%s" % [sau, str(m.player.target.get_meta("label", "")) if is_instance_valid(m.player.target) else "-"])
	m.hud.visible = true
	await wait(0.3)
	shot("ph6_nguoi_choi_trong_quan")
	m.hud.visible = false
	m._noi_chu_photo()
	print("THOAI ", m.hud.body_label.text)
	m.hud.hide_menu()
	m._noi_chu_photo()
	print("THOAI2 ", m.hud.body_label.text)
	m.hud.hide_menu()
	gio(22.0)
	m._cap_nhat_nha_ba(22)
	await wait(0.5)
	cam.current = true
	cam_at(cua - f * 7.0 + side * 1.0 + Vector3(0, 1.7, 0), cua + Vector3(0, 2.5, 0), 66)
	await wait(0.4)
	print("DEM mo=", m.quan_photo.get("mo"))
	shot("ph7_dem_dong_cua")
	print("XONG_PH")
	get_tree().quit()
