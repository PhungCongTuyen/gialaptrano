extends Node
## Bàn tay nhân vật Tripo khi đứng và khi đi: lòng bàn tay phải úp vào hông (tham số: danh sách model)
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
	var mau: Array = ["tripo_chu_photo", "tripo_chu_com", "tripo_chu_tu", "tripo_bao_ve"]
	if OS.get_cmdline_user_args().size() > 0:
		mau = OS.get_cmdline_user_args()[0].split(",")
	for i in mau.size():
		var o: Node3D = m._npc(m, mau[i], goc + Vector3(0, 0, float(i) * 30.0), PI / 2.0, "dung")
		var ap: AnimationPlayer = o.get_meta("anim")
		var p: Vector3 = o.global_position
		ap.play("dung", 0.0)
		ap.seek(1.0, true)
		ap.speed_scale = 0.0
		await wait(0.3)
		cam_at(p + Vector3(-2.2, 1.0, 0.0), p + Vector3(0, 0.9, 0), 45)
		await wait(0.2)
		shot("tay_%s_dung" % mau[i])
		cam_at(p + Vector3(0.0, 1.0, -2.0), p + Vector3(0, 0.85, 0), 45)
		await wait(0.2)
		shot("tay_%s_nghieng" % mau[i])
		ap.play("di_bo", 0.0)
		ap.seek(0.25, true)
		await wait(0.2)
		cam_at(p + Vector3(-2.2, 1.0, 0.6), p + Vector3(0, 0.9, 0), 45)
		await wait(0.2)
		shot("tay_%s_di" % mau[i])
		o.queue_free()
	# anh Thắng trong quán photo
	var qp: Node3D = m.chu_photo
	if qp != null:
		GameState.minutes = 10.0 * 60.0
		m._apply_time()
		m._cap_nhat_quan_photo(10)
		await wait(0.5)
		var q: Vector3 = qp.global_position
		var f: Vector3 = -qp.global_transform.basis.z
		cam_at(q + f * 2.6 + Vector3(0, 1.6, 0), q + Vector3(0, 1.3, 0), 55)
		await wait(0.4)
		shot("photo_chu")
	get_tree().quit()
