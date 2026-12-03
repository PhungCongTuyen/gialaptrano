extends Node
## Dáng đi bộ của người đi đường: chụp nghiêng / chéo ở nhiều thời điểm trong chu kỳ bước.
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
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	var goc: Vector3 = m._m(196, 300)
	goc.y = m.town.ROAD_Y
	var ds: Array = []
	var mau: Array = ["pho_nam_1", "pho_nu_2", "pho_nam_5", "pho_nu_7"]
	for i in mau.size():
		var o: Node3D = m._npc(m, mau[i], goc + Vector3(float(i) * 1.6, 0, 0), PI / 2.0, "di_bo")
		ds.append(o)
	await wait(0.3)
	for k in 6:
		var t: float = float(k) / 6.0
		for o in ds:
			var ap: AnimationPlayer = o.get_meta("anim")
			ap.play("di_bo")
			ap.seek(t * ap.current_animation_length, true)
			ap.speed_scale = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		cam_at(goc + Vector3(2.4, 1.0, -6.0), goc + Vector3(2.4, 0.9, 0), 50)
		await wait(0.15)
		shot("dibo_nghieng_%d" % k)
	cam_at(goc + Vector3(-3.0, 1.5, -3.5), goc + Vector3(1.5, 0.9, 0), 50)
	await wait(0.2)
	shot("dibo_cheo")
	get_tree().quit()
