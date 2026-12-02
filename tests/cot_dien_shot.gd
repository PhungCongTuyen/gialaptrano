extends Node
## Cột điện: kiểm tra đứng trên vỉa hè, xa cửa nhà; chụp ngã ba, dọc phố, ban đêm, nhìn từ trên.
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
	GameState.day = 3
	gio(10.0)
	m._exit_room()
	await wait(1.0)
	var vh: Array = m._sidewalk_rects_world()
	for c in m.COT_DIEN:
		var p: Vector3 = m._m(float(c[0]), float(c[1]))
		var tren_vh: bool = false
		for r in vh:
			if (r as Rect2).abs().grow(0.01).has_point(Vector2(p.x, p.z)):
				tren_vh = true
		var dmin: float = 999.0
		var ten: String = ""
		for k in m.door_spots.keys():
			var d: float = Vector2(p.x, p.z).distance_to(Vector2(m.door_spots[k]["pos"].x, m.door_spots[k]["pos"].z))
			if d < dmin:
				dmin = d
				ten = k
		print("COT ", c, " via_he=", tren_vh, " cua gan nhat ", ten, " %.1f m" % dmin)
	cam_at(m._m(200, 300) + Vector3(0, 1.7, 0), m._m(226, 168) + Vector3(0, 3.0, 0), 65)
	await wait(0.5)
	shot("cd1_doc_tay")
	cam_at(m._m(330, 200) + Vector3(0, 1.7, 0), m._m(226, 168) + Vector3(0, 3.5, 0), 65)
	await wait(0.4)
	shot("cd2_nga_ba")
	cam_at(m._m(250, 598) + Vector3(0, 1.7, 0), m._m(698, 592) + Vector3(0, 3.0, 0), 60)
	await wait(0.4)
	shot("cd3_ngang_duoi")
	cam_at(m._m(430, 380) + Vector3(0, 70.0, 0), m._m(430, 381) , 70)
	await wait(0.4)
	shot("cd4_tren_cao")
	gio(21.0)
	await wait(0.6)
	cam_at(m._m(196, 650) + Vector3(0, 1.7, 0), m._m(196, 300) + Vector3(0, 2.0, 0), 65)
	await wait(0.5)
	shot("cd5_dem")
	print("XONG_CD")
	get_tree().quit()
