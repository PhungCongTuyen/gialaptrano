extends Node
## Nhà bà chủ trọ: bà ngồi xem tivi (ngày thường), ra cửa (gần ngày đóng tiền), 20h đóng cửa; bụi thứ hai.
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

func ngo(f: Callable, ten: String, n: int) -> void:
	for i in n:
		f.call()
		print("%s lần %d: %s" % [ten, i + 1, m.hud.body_label.text])
		m.hud.hide_menu()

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
	print("NGAY 15")
	ngo(m._ngo_bui_cay2, "BUI2", 1)
	ngo(m._ngo_bui_cay, "BUI1", 4)
	GameState.day = 16
	gio(9.0)
	await wait(0.4)
	print("NGAY 16 nguoi1 hien=", m.bui_nguoi.get_parent().visible, " nguoi2 hien=", m.bui_nguoi2.get_parent().visible)
	ngo(m._ngo_bui_cay, "BUI1", 1)
	# đi bộ từ miệng khe vào cuối khe
	var mieng: Vector3 = m._m(134.0, 587.0)
	m.player.teleport(Vector3(mieng.x, 0.2, mieng.z), PI / 2.0)
	m.player.locked = false
	m.hud.visible = true
	await wait(0.5)
	shot("bui2_mieng_khe")
	phim(KEY_W, true)
	await wait(9.0)
	phim(KEY_W, false)
	await wait(0.5)
	var b2: Vector3 = m.bui_nguoi2.global_position
	print("CACH_BUI2 ", m.player.global_position.distance_to(b2), " pos ", m.player.global_position)
	shot("bui2_trong_khe")
	m.hud.visible = false
	var tt: Dictionary = {}
	ngo(m._ngo_bui_cay2, "BUI2", 5)
	GameState.day = 17
	gio(9.0)
	ngo(m._ngo_bui_cay2, "BUI2 ngay17", 2)
	GameState.day = 18
	gio(9.0)
	await wait(0.3)
	print("NGAY 18 nguoi1 hien=", m.bui_nguoi.get_parent().visible, " nguoi2 hien=", m.bui_nguoi2.get_parent().visible)
	ngo(m._ngo_bui_cay2, "BUI2 ngay18", 2)
	ngo(m._ngo_bui_cay, "BUI1 ngay18", 1)
	cam_at(b2 + Vector3(4.5, 1.7, 0.3), b2 + Vector3(0, 0.6, 0), 55)
	await wait(0.4)
	shot("bui2_ngoai")
	print("XONG_BUI2")
	get_tree().quit()
