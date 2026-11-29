extends Node
## Chụp dàn nhân vật MPFB: toàn thân + cận mặt, từng hoạt ảnh (chạy trên máy có Forward+).
func _dir() -> String:
	if DirAccess.dir_exists_absolute("/tmp/shots"):
		return "/tmp/shots/"
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

var m

func cam_at(pos: Vector3, at: Vector3, fov: float = 40.0) -> void:
	var c: Camera3D = Camera3D.new()
	m.add_child(c)
	c.fov = fov
	c.global_position = pos
	c.look_at(at)
	c.current = true

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(2.0).timeout
	m.title_menu.start_game.emit()
	await get_tree().create_timer(1.0).timeout
	m.hud.hide_menu()
	m.hud.visible = false
	var root: Node3D = Node3D.new()
	root.position = Vector3(700, 0, 0)
	m.add_child(root)
	var fl: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(30, 10)
	fl.mesh = pm
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	fm.albedo_color = Color(0.35, 0.36, 0.38)
	fl.material_override = fm
	root.add_child(fl)
	var wall: MeshInstance3D = MeshInstance3D.new()
	var wm: BoxMesh = BoxMesh.new()
	wm.size = Vector3(30, 4, 0.1)
	wall.mesh = wm
	wall.position = Vector3(0, 2, -1.5)
	var wmat: StandardMaterial3D = StandardMaterial3D.new()
	wmat.albedo_color = Color(0.78, 0.76, 0.72)
	wall.material_override = wmat
	root.add_child(wall)
	for x in range(-12, 13, 2):
		m.AnhSang.den_am_tran(root, Vector3(x, 3.0, 1.0), 1.4, Color(1, 0.96, 0.9), 70.0, 5.0, x == 0)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30, 25, 0)
	key.light_energy = 0.6
	root.add_child(key)
	m.world_env.environment = m.env_vp
	m.sun.light_energy = 0.0
	var ten: Array = ["nv_nam_1", "nv_nam_2", "nv_nam_3", "nv_nam_4", "nv_nam_5", "nv_nam_6", "nv_nu_1", "nv_nu_2", "nv_nu_3", "nv_nu_4", "nv_nu_5", "linh", "giam_doc"]
	var ns: Array = []
	for i in ten.size():
		var anim: String = "dung" if ten[i] == "linh" else ("ngoi_ngang" if ten[i] == "giam_doc" else "ngoi_go_phim")
		var n: Node3D = m._npc(root, ten[i], Vector3(-12 + i * 2.0, 0, 0), PI, anim, 0.5)
		ns.append(n)
	await get_tree().create_timer(1.0).timeout
	# toàn thân theo cụm 4 người
	for g in 4:
		var cx: float = 700 - 12 + g * 8.0 + 3.0
		cam_at(Vector3(cx, 1.2, 6.2), Vector3(cx, 0.85, 0), 45)
		await get_tree().create_timer(0.4).timeout
		shot("nv_toan_%d" % g)
	# cận mặt từng người
	for i in ten.size():
		var n: Node3D = ns[i]
		if n == null:
			continue
		var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
		var hb: int = sk.find_bone("head")
		var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(hb).origin + Vector3(0, 0.08, 0)
		cam_at(hp + Vector3(0.12, 0.02, 0.62), hp, 32)
		await get_tree().create_timer(0.25).timeout
		shot("nv_mat_%s" % ten[i])
	# các động tác của nhân viên: nv_nam_1 và nv_nu_1 lần lượt từng hoạt ảnh
	for idx in [0, 6]:
		var n2: Node3D = ns[idx]
		var ap: AnimationPlayer = n2.get_meta("anim")
		var px: Vector3 = n2.global_position
		for a in ["ngoi_go_phim", "ngoi_chuot", "ngoi_doc", "ngoi_nghi", "ngoi_vuon_vai"]:
			ap.play(a, 0.0)
			ap.seek(2.2, true)
			ap.pause()
			cam_at(px + Vector3(1.4, 1.3, 1.6), px + Vector3(0, 0.8, 0), 45)
			await get_tree().create_timer(0.3).timeout
			shot("nv_dt_%s_%s" % [ten[idx], a])
			ap.play()
	# Linh, giám đốc
	for spec in [[11, ["dung", "dung_noi", "di_bo"]], [12, ["ngoi_cui", "ngoi_ngang", "noi", "moi_ngoi", "day_giay"]]]:
		var n3: Node3D = ns[spec[0]]
		var ap3: AnimationPlayer = n3.get_meta("anim")
		var p3: Vector3 = n3.global_position
		for a in spec[1]:
			ap3.play(a, 0.0)
			ap3.seek(1.0 if a != "day_giay" else 1.5, true)
			ap3.pause()
			cam_at(p3 + Vector3(1.3, 1.35, 2.2), p3 + Vector3(0, 0.9, 0), 45)
			await get_tree().create_timer(0.3).timeout
			shot("nv_dt_%s_%s" % [ten[spec[0]], a])
			ap3.play()
	get_tree().quit()
