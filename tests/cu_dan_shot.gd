extends Node
## 30 cư dân: ai ra phố giờ nào, làm gì, nói gì; ảnh khu phố buổi sáng / chiều / tối.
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

func liet_ke(tag: String) -> void:
	var di: Array = []
	for wk in m.walkers:
		di.append(str(wk.get("id", "?")) + ("(về)" if wk.has("roi_di") else ""))
	var dung: Array = []
	for g in m.groups:
		var t: Array = []
		for n in g:
			t.append(str(n.get_meta("cu_dan", "?")))
		dung.append("[" + ",".join(t) + "]")
	print("GIO %s: đi %d: %s | đứng: %s" % [tag, di.size(), ",".join(di), " ".join(dung)])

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
	var pl = m.player
	for h in [8, 13, 17, 20]:
		GameState.minutes = float(h) * 60.0
		m._apply_time()
		m._update_world_force()
		if h == 8:
			m._exit_room()
		await wait(0.6)
		liet_ke(str(h))
	# giới tính model khớp tên
	var sai: int = 0
	for c in m.cu_dan:
		var nu: bool = str(c["gioi"]) == "nu"
		var mnu: bool = str(c["model"]).begins_with("pho_nu")
		if nu != mnu:
			sai += 1
			print("SAI GIOI ", c["id"])
	print("KIEMTRA gioi: %d sai / %d" % [sai, m.cu_dan.size()])
	# nói chuyện với vài người đang ở ngoài
	GameState.minutes = 17.0 * 60.0
	m._apply_time()
	m._update_world_force()
	await wait(0.5)
	var nguoi: Array = []
	for wk in m.walkers:
		nguoi.append(wk["node"])
	for g in m.groups:
		nguoi.append_array(g)
	for n in nguoi.slice(0, 6):
		for k in 3:
			var c: Dictionary = m._cu_dan_by_id[str(n.get_meta("cu_dan"))]
			print("THOAI %s (%s): %s" % [c["ten"], c["nghe"], m._cau_cu_dan(c, false)])
	# ảnh: đứng gần một nhóm
	if not m.groups.is_empty():
		var g0: Array = m.groups[0]
		var c0: Vector3 = (g0[0] as Node3D).global_position
		pl.teleport(c0 + Vector3(0, 0.9, 3.0), 0.0)
		pl.set_pitch(-0.05)
		await wait(0.8)
		shot("cd1_nhom")
	pl.teleport(m._m(255, 240) + Vector3(0, 0.9, 5.0), 0.0)
	await wait(0.8)
	shot("cd2_tra_da")
	pl.teleport(m._m(668, 360) + Vector3(0, 0.9, 12.0), 0.0)
	await wait(0.8)
	shot("cd3_duong")
	get_tree().quit()
