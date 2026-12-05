extends Node
## Phòng trọ + người ngoài phố (MPFB) — chụp ảnh kiểm tra.
func _dir() -> String:
	if DirAccess.dir_exists_absolute("/tmp/shots"):
		return "/tmp/shots/"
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

func cam_at(pos: Vector3, at: Vector3, fov: float = 62.0) -> void:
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
	GameState.minutes = 19.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._enter_room(false)
	await wait(1.0)
	var o: Vector3 = m.OLD_ORIGIN
	# góc người chơi: đứng giữa phòng nhìn bàn máy tính
	m.player.teleport(o + Vector3(0.6, 1.0, 0.8), 0.35)
	m.player.set_pitch(-0.15)
	m.player.cam.current = true
	await wait(0.8)
	shot("pt1_nhin_ban_may")
	cam_at(o + Vector3(2.6, 2.3, 2.3), o + Vector3(-1.2, 0.6, -1.2))
	await wait(0.5)
	shot("pt2_toan_canh")
	cam_at(o + Vector3(-1.6, 1.9, 2.2), o + Vector3(0.8, 0.7, -1.8))
	await wait(0.5)
	shot("pt3_goc_bep_giuong")
	cam_at(o + Vector3(1.6, 1.25, -1.2), o + Vector3(1.7, 0.95, -2.4), 55)
	await wait(0.5)
	shot("pt4_dan_may")
	cam_at(o + Vector3(0.8, 1.6, -0.6), o + Vector3(-1.5, 0.9, 1.8))
	await wait(0.5)
	shot("pt5_cua_ra_vao")
	# vợ ngủ trên giường (23h)
	GameState.minutes = 23.5 * 60.0
	m._update_world_force()
	cam_at(o + Vector3(-0.6, 1.7, -0.6), o + Vector3(-2.1, 0.5, -1.6))
	await wait(1.0)
	shot("pt6_vo_ngu")
	# ra phố ban ngày
	GameState.minutes = 9.5 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	m.player.cam.current = true
	await wait(6.0)
	var sp: Vector3 = m.door_spots["door_old"]["pos"]
	m.player.teleport(sp, float(m.door_spots["door_old"]["yaw"]) + PI)
	await wait(1.0)
	shot("ph1_truoc_nha")
	# tìm vài người đi đường để chụp gần
	var k: int = 0
	for wk in m.walkers:
		var n: Node3D = wk["node"]
		if not n.visible:
			continue
		var p: Vector3 = n.global_position
		var f: Vector3 = -n.global_transform.basis.z
		cam_at(p + f * 3.2 + Vector3(0.8, 1.5, 0), p + Vector3(0, 1.0, 0), 50)
		await wait(0.35)
		shot("ph2_nguoi_%d" % k)
		k += 1
		if k >= 6:
			break
	for g in m.groups:
		var c: Vector3 = Vector3.ZERO
		for n in g:
			c += (n as Node3D).global_position
		c /= float(g.size())
		cam_at(c + Vector3(3.0, 1.7, 3.0), c + Vector3(0, 1.0, 0), 50)
		await wait(0.35)
		shot("ph3_nhom")
		break
	if m.junk_npc != null:
		var jp: Vector3 = m.junk_npc.global_position
		cam_at(jp + Vector3(1.0, 0.9, 2.6), jp + Vector3(0, 0.3, 0), 50)
		m._set_active(m.junk_npc, true)
		await wait(0.4)
		shot("ph4_chu_tu")
	m.creditor_npc.visible = true
	var cp: Vector3 = m.creditor_npc.global_position
	cam_at(cp + Vector3(1.2, 0.9, 2.4), cp + Vector3(0, 0.3, 0), 50)
	var ap: AnimationPlayer = (m.creditor_npc.get_meta("npc") as Node3D).get_meta("anim")
	ap.play("dung_noi")
	await wait(1.2)
	shot("ph5_chu_no")
	get_tree().quit()
