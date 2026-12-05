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
	await wait(1.0)
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	var goc: Vector3 = m._m(196, 300)
	goc.y = m.town.ROAD_Y
	var ds: Array = []
	var mau: Array = ["tripo_nam_1", "pho_nam_1", "tripo_nam_1", "pho_nu_2"]
	if OS.get_cmdline_user_args().size() > 0:
		mau = OS.get_cmdline_user_args()[0].split(",")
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
	# cận cảnh người đầu tiên: đứng yên và đang đi
	var o0: Node3D = ds[0]
	var ap0: AnimationPlayer = o0.get_meta("anim")
	ap0.play("dung")
	ap0.speed_scale = 1.0
	await wait(0.5)
	cam_at(o0.global_position + Vector3(-2.6, 1.0, 0.3), o0.global_position + Vector3(0, 0.9, 0), 45)
	await wait(0.2)
	shot("dibo_dung_truoc")
	ap0.play("di_bo")
	ap0.seek(0.25, true)
	ap0.speed_scale = 0.0
	await get_tree().process_frame
	cam_at(o0.global_position + Vector3(0, 1.0, -2.6), o0.global_position + Vector3(0, 0.9, 0), 45)
	await wait(0.2)
	shot("dibo_di_ngang")
	# nhìn thẳng mặt lúc đang đi: tay có lút vào áo không
	for k in 2:
		ap0.seek(0.25 + 0.25 * k, true)
		await get_tree().process_frame
		var huong: float = -1.0 if k == 0 else 1.0
		cam_at(o0.global_position + Vector3(3.8 * huong, 1.2, 0.0), o0.global_position + Vector3(0, 0.95, 0), 38)
		await wait(0.2)
		shot("dibo_di_truoc_%d" % k)
	get_tree().quit()
