extends Node
## Mặt đường thấp hơn vỉa hè, bó vỉa, ngã tư; xe máy mới.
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
	await wait(0.5)
	var R: float = m.town.ROAD_Y
	print("ROAD rects=", m.town.road_rects.size())
	# 1. ngã ba đường dọc tây + đường ngang trên, nhìn từ vỉa hè
	var ng: Vector3 = m._m(196, 198)
	cam_at(ng + Vector3(-4.5, 1.65, 7.5), ng + Vector3(0, 0, -2), 70)
	await wait(0.5)
	shot("d_nga_ba")
	# 2. bó vỉa cận cảnh
	var mep: Vector3 = m._m(221, 300)
	cam_at(mep + Vector3(-1.6, 0.55, 1.8), mep + Vector3(0.3, -0.1, -0.6), 60)
	await wait(0.3)
	shot("d_bo_via")
	# 3. dọc đường dọc tây từ giữa lòng đường
	var g: Vector3 = m._m(196, 420)
	cam_at(g + Vector3(0, 1.6 + R, 0), g + Vector3(0, R + 0.6, -14), 72)
	await wait(0.3)
	shot("d_doc_duong")
	# 4. người chơi đi từ lòng đường lên vỉa hè và xuống lại
	# dọn người đứng quanh chỗ thử để không bị ai chắn
	for gg in m.groups:
		for nn in gg:
			if is_instance_valid(nn) and m._flat_dist(nn.global_position, m._m(215, 300)) < 4.0:
				(nn as Node3D).global_position += Vector3(0, -50, 0)
	for wk in m.walkers:
		if m._flat_dist(wk["node"].global_position, m._m(215, 300)) < 4.0:
			(wk["node"] as Node3D).global_position += Vector3(0, -50, 0)
	var p0: Vector3 = m._m(200, 300)
	m.player.teleport(Vector3(p0.x, R + 0.05, p0.z), -PI / 2.0)
	await wait(0.6)
	var y_duong: float = m.player.global_position.y
	var t0: int = Time.get_ticks_msec()
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = KEY_W
	ev.pressed = true
	Input.parse_input_event(ev)
	var y_max: float = -9.0
	while Time.get_ticks_msec() - t0 < 2600:
		await get_tree().physics_frame
		y_max = maxf(y_max, m.player.global_position.y)
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await wait(0.3)
	print("BUOC y_max=%.3f" % y_max)
	var y_via: float = m.player.global_position.y
	print("BUOC y_duong=%.3f y_via=%.3f x0=%.2f x1=%.2f" % [y_duong, y_via, p0.x, m.player.global_position.x])
	# 5. xe máy
	var xe: Array = []
	for n in m.town.get_children():
		if n is Node3D and n.get_child_count() > 0 and str(n.get_child(0).scene_file_path).contains("xe_may"):
			xe.append(n)
	print("XE so luong=", xe.size())
	var k: int = 0
	for n in xe:
		if k >= 3:
			break
		var nn: Node3D = n
		var f: Vector3 = nn.global_basis.z
		var r: Vector3 = nn.global_basis.x
		cam_at(nn.global_position - f * 1.2 + r * 2.0 + Vector3(0, 1.25, 0), nn.global_position + Vector3(0, 0.55, 0), 55)
		await wait(0.3)
		shot("d_xe_%d" % k)
		if k == 0:
			cam_at(nn.global_position - f * 2.2 - r * 0.7 + Vector3(0, 1.0, 0), nn.global_position + Vector3(0, 0.55, 0), 50)
			await wait(0.3)
			shot("d_xe_sau")
		k += 1
	# dốc vỉa hè ở góc ngã ba + song chắn rác + nắp hố ga
	var goc: Vector3 = m._m(221, 223)
	cam_at(goc + Vector3(-2.2, 0.9, -2.6), goc + Vector3(0.4, -0.15, 0.4), 60)
	await wait(0.3)
	shot("d_doc_goc")
	var dai_nhat: int = 0
	for i in m.town.doc_via.size():
		var d0: Dictionary = m.town.doc_via[i]
		if (d0["p0"] as Vector2).distance_to(d0["p1"]) > (m.town.doc_via[dai_nhat]["p0"] as Vector2).distance_to(m.town.doc_via[dai_nhat]["p1"]):
			dai_nhat = i
	if not m.town.doc_via.is_empty():
		var dv: Dictionary = m.town.doc_via[dai_nhat]
		var L: float = (dv["p0"] as Vector2).distance_to(dv["p1"])
		var kc: int = int(floor(L / 16.0))
		var pg: Vector2 = (dv["p0"] as Vector2).lerp(dv["p1"], 0.5 / float(maxi(kc, 1))) - (dv["n"] as Vector2) * 0.24
		var tg: Vector3 = Vector3(pg.x, R, pg.y)
		cam_at(tg + Vector3(0.9, 1.0, 0.9), tg, 50)
		await wait(0.3)
		shot("d_song_chan_rac")
		var pm: Vector2 = (dv["p0"] as Vector2).lerp(dv["p1"], 0.5)
		var nv: Vector2 = dv["n"]
		var tam: Vector3 = Vector3(pm.x, R, pm.y)
		cam_at(tam - Vector3(nv.x, 0, nv.y) * 2.0 + Vector3(0, 1.3, 0) + Vector3(nv.y, 0, -nv.x) * 1.5, tam, 55)
		await wait(0.3)
		shot("d_doc_canh")
	for c in m.town.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh is PlaneMesh:
			var hp: Vector3 = (c as Node3D).global_position
			cam_at(hp + Vector3(0.9, 1.1, 0.9), hp, 50)
			await wait(0.3)
			shot("d_ho_ga")
			break
	# người dân không đứng / đi xuyên xe máy
	for lan in 3:
		var vi_pham: int = 0
		var ds: Array = []
		for wk in m.walkers:
			ds.append(wk["node"])
		for gg in m.groups:
			ds.append_array(gg)
		for nn in ds:
			if not is_instance_valid(nn):
				continue
			for xm2 in m.xe_may:
				var l: Vector3 = (xm2 as Node3D).global_transform.affine_inverse() * (nn as Node3D).global_position
				if absf(l.x) < 0.5 and absf(l.z) < 1.1:
					vi_pham += 1
		print("XUYEN_XE lan %d: %d nguoi trong xe (tong %d)" % [lan, vi_pham, ds.size()])
		await wait(3.0)
	# biển cho thuê trọ nhà bà chủ (trước đây nhấp nháy): nhìn chéo từ vỉa hè, xa và gần
	if not m.nha_ba.is_empty():
		var h: Node3D = m.nha_ba["node"]
		var bien: Vector3 = h.to_global(Vector3(1.32, 0.9, 1.6))
		var ra: Vector3 = h.global_basis.z
		var ngang: Vector3 = h.global_basis.x
		cam_at(bien + ra * 3.5 + ngang * 3.0 + Vector3(0, 0.75, 0), bien + Vector3(0, 0.2, 0), 55)
		await wait(0.3)
		shot("d_bien_xa")
		cam_at(bien + ngang * 1.6 + ra * 0.6 + Vector3(0, 0.7, 0), bien, 55)
		await wait(0.3)
		shot("d_bien_gan")
		cam_at(bien - ngang * 1.8 + ra * 0.9 + Vector3(0, 0.7, 0), bien, 55)
		await wait(0.3)
		shot("d_bien_trai")
		GameState.minutes = 21.0 * 60.0
		m._apply_time()
		await wait(0.6)
		cam_at(bien + ra * 3.5 + ngang * 3.0 + Vector3(0, 0.75, 0), bien + Vector3(0, 0.2, 0), 55)
		await wait(0.3)
		shot("d_bien_dem")
		GameState.minutes = 10.0 * 60.0
		m._apply_time()
		await wait(0.4)
	# bánh xe so với mặt đất (dò tia dưới bánh trước / sau)
	var space: PhysicsDirectSpaceState3D = m.get_world_3d().direct_space_state
	for n in m.xe_may:
		var t: String = ""
		for dz in [0.66, -0.67]:
			var q: Vector3 = n.global_position + n.global_basis.z * dz
			var rq: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(q + Vector3(0, 1.2, 0), q - Vector3(0, 0.3, 0))
			rq.exclude = [(n.get_meta("than") as CollisionObject3D).get_rid()]
			var hit: Dictionary = space.intersect_ray(rq)
			t += " %.3f" % ((hit["position"] as Vector3).y if not hit.is_empty() else -9.0)
		print("BANH xe y=%.3f dat:%s" % [n.global_position.y, t])
	# xe mẫu đặt giữa đường để chụp kỹ (giống ảnh tham khảo: 3/4 trước bên trái)
	var xm: Vector3 = m._m(196, 380)
	xm.y = R
	m.town.build_motorbike(xm, 0.0)
	await wait(0.3)
	var F: Vector3 = Vector3(0, 0, 1)
	var L: Vector3 = Vector3(1, 0, 0)
	for v in [["d_mau_truoc", F * 1.9 + L * 1.3 + Vector3(0, 1.0, 0)], ["d_mau_ngang", L * 2.4 + Vector3(0, 0.75, 0)],
			["d_mau_sau", -F * 1.9 - L * 1.1 + Vector3(0, 1.05, 0)], ["d_mau_tren", F * 0.6 + Vector3(0.3, 1.9, 0)]]:
		cam_at(xm + v[1], xm + Vector3(0, 0.5, 0), 45)
		await wait(0.3)
		shot(v[0])
	print("FPS ", Engine.get_frames_per_second())
	get_tree().quit()
