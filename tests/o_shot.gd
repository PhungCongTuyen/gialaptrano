extends Node
## Người đi đường che ô khi mưa + mặt trời trôi mượt (bóng không giật).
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

func tim_ngay_mua() -> Array:
	for d in range(1, 61):
		var t: Dictionary = GameState.thoi_tiet(d)
		for dot in t["mua"]:
			if float(dot[2]) > 0.5 and float(dot[0]) > 8.0 * 60.0 and float(dot[1]) < 21.0 * 60.0:
				return [d, (float(dot[0]) + float(dot[1])) / 2.0]
	return [-1, 0.0]

func nguoi_o() -> Array:
	var ds: Array = []
	for wk in m.walkers:
		ds.append(wk["node"])
	for g in m.groups:
		ds.append_array(g)
	return ds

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
	var g = GameState
	# 1. mặt trời trôi đều: đo góc mỗi khung hình trong 2 giây
	g.minutes = 14.0 * 60.0
	m._apply_time()
	await wait(0.5)
	var truoc: Vector3 = m.sun.global_basis.z
	var max_buoc: float = 0.0
	var so_khung: int = 0
	var dung_yen: int = 0
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 2000:
		await get_tree().process_frame
		g.minutes += get_process_delta_time() * g.GAME_MIN_PER_SEC   # đồng hồ chạy như khi chơi
		var z: Vector3 = m.sun.global_basis.z
		var a: float = rad_to_deg(truoc.angle_to(z))
		max_buoc = maxf(max_buoc, a)
		if a < 0.00001:
			dung_yen += 1
		so_khung += 1
		truoc = z
	print("NANG khung=%d buoc_max=%.4f do  khung_dung_yen=%d  phut=%.2f" % [so_khung, max_buoc, dung_yen, g.minutes])
	# 2. ngày mưa: người đi đường giương ô
	var dm: Array = tim_ngay_mua()
	print("NGAY MUA ", dm)
	if int(dm[0]) < 0:
		get_tree().quit()
		return
	g.day = int(dm[0])
	g.minutes = float(dm[1])
	m._apply_time()
	m._update_world_force()
	m.tt.uot = 1.0
	await wait(4.0)
	var co_o: int = 0
	var tong: int = 0
	for n in nguoi_o():
		if not is_instance_valid(n) or not n.has_meta("npc"):
			continue
		tong += 1
		if n.has_meta("o_mod"):
			var bo = n.get_meta("o_mod")
			if bo.o != null and bo.o.visible:
				co_o += 1
	print("MUA cuong do=%.2f  nguoi=%d  dang_che_o=%d" % [float(m.tt.troi["mua"]), tong, co_o])
	# chụp vài người gần nhất đang che ô
	var ds: Array = []
	for n in nguoi_o():
		if is_instance_valid(n) and n.has_meta("o_mod") and n.visible:
			ds.append(n)
	var k: int = 0
	for n in ds:
		if k >= 4:
			break
		var nn: Node3D = n
		var f: Vector3 = -nn.global_basis.z
		var r: Vector3 = nn.global_basis.x
		cam_at(nn.global_position + f * 3.2 + r * 1.2 + Vector3(0, 1.6, 0), nn.global_position + Vector3(0, 1.4, 0), 55)
		await wait(0.4)
		shot("o_%d" % k)
		if k == 0:
			cam_at(nn.global_position + f * 0.9 + r * -0.5 + Vector3(0, 1.35, 0), nn.global_position + f * 0.25 + Vector3(0, 1.25, 0), 50)
			await wait(0.3)
			shot("o_tay")
			cam_at(nn.global_position + r * 2.8 + Vector3(0, 1.7, 0), nn.global_position + Vector3(0, 1.5, 0), 55)
			await wait(0.3)
			shot("o_ngang")
		k += 1
	# cảnh phố mưa từ góc người chơi
	var sp: Dictionary = m.door_spots["door_old"]
	var p: Vector3 = sp["pos"]
	m.player.teleport(Vector3(p.x, p.y, p.z), float(sp["yaw"]))
	await wait(0.5)
	if not ds.is_empty():
		var n0: Node3D = ds[0]
		cam_at(n0.global_position + Vector3(6, 2.2, 6), n0.global_position + Vector3(0, 1.2, 0), 70)
		await wait(0.4)
		shot("o_pho")
	# 3. tạnh mưa: ô gập lại, tay hạ xuống
	g.minutes = float(dm[1]) + 600.0
	m._apply_time()
	await wait(5.0)
	var con: int = 0
	for n in nguoi_o():
		if is_instance_valid(n) and n.has_meta("o_mod") and n.get_meta("o_mod").o.visible:
			con += 1
	print("TANH mua=%.2f con_che_o=%d" % [float(m.tt.troi["mua"]), con])
	print("FPS ", Engine.get_frames_per_second())
	get_tree().quit()
