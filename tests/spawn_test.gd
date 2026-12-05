extends Node
## Đo việc người ngoài phố xuất hiện / biến mất ngay trước mắt người chơi trong một ngày (6h -> 23h).
func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

var m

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
	m._exit_room()
	m.game_live = true
	GameState.minutes = 6.0 * 60.0
	m._apply_time()
	var dung: Vector3 = m._m(240, 250)
	m.player.teleport(dung + Vector3(0, 0.9, 0), 0.0)
	await wait(1.0)
	var tu: float = float(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() > 0 else 8.0
	Engine.time_scale = tu
	var truoc: Dictionary = {}
	var hien_truoc_mat: int = 0
	var mat_truoc_mat: int = 0
	var tong_hien: int = 0
	var nhom_key: String = m._nhom_key
	var doi_nhom: int = 0
	var gio_in: int = -1
	var dem_mat: Dictionary = {}
	var yaw: float = 0.0
	var gio_tu: Dictionary = {}
	while GameState.minutes < 23.0 * 60.0:
		await get_tree().process_frame
		if m._nhom_key != nhom_key:
			nhom_key = m._nhom_key
			doi_nhom += 1
		var nay: Dictionary = {}
		for n in m.street_items.get_children():
			if n is StaticBody3D and n.has_meta("cu_dan") and n.is_inside_tree() and not n.is_queued_for_deletion():
				nay[n] = (n as Node3D).global_position
				if str(n.get_meta("cu_dan")) == "tu" and (n as Node3D).visible:
					gio_tu[int(GameState.minutes / 60.0)] = true
		for n in nay:
			if not truoc.has(n):
				tong_hien += 1
				if _thay(nay[n]):
					hien_truoc_mat += 1
					var k: String = "hien " + str(n.get_meta("cu_dan"))
					dem_mat[k] = int(dem_mat.get(k, 0)) + 1
			elif (nay[n] as Vector3).distance_to(truoc[n]) > 1.5 and _thay(nay[n]):
				var k3: String = "nhay " + str(n.get_meta("cu_dan"))
				dem_mat[k3] = int(dem_mat.get(k3, 0)) + 1
		for n in truoc:
			if not nay.has(n) and _thay(truoc[n]):
				mat_truoc_mat += 1
				var k2: String = "mat " + (str(n.get_meta("cu_dan")) if is_instance_valid(n) else "?")
				dem_mat[k2] = int(dem_mat.get(k2, 0)) + 1
		truoc = nay
		yaw += 0.0015 * tu
		m.player.teleport(dung + Vector3(0, 0.9, 0), yaw)
		var h: int = int(GameState.minutes / 60.0)
		if h != gio_in:
			gio_in = h
			print("SPAWN %02dh: tren pho %d, walkers %d, nhom %d" % [h, nay.size(), m.walkers.size(), m.groups.size()])
	Engine.time_scale = 1.0
	print("SPAWN Tu (tripo) tren pho cac gio: ", gio_tu.keys())
	print("SPAWN tong xuat hien %d, hien ngay truoc mat %d, bien mat truoc mat %d, dung lai nhom %d lan" % [tong_hien, hien_truoc_mat, mat_truoc_mat, doi_nhom])
	var ks: Array = dem_mat.keys()
	ks.sort_custom(func(a, b): return dem_mat[a] > dem_mat[b])
	for k in ks.slice(0, 12):
		print("SPAWN   ", k, " x", dem_mat[k])
	get_tree().quit()

func _thay(p: Vector3) -> bool:
	return m.player.global_position.distance_to(p) < 22.0 and m.player.cam.is_position_in_frustum(p + Vector3(0, 1.0, 0))
