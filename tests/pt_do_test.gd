extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/phong_tro_tripo/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/pt_do/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

var m
var g

func gio(h: float) -> void:
	GameState.minutes = h * 60.0
	m._apply_time()
	m._update_world_force()

func phim(k: Key, bam: bool) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = bam
	Input.parse_input_event(e)

func di(giay: float) -> void:
	phim(KEY_W, true)
	var t: float = 0.0
	while t < giay:
		await wait(0.25)
		t += 0.25
		if false: print("   di: ", m._vi_tri_nha_ba(), " locked=", m.player.locked, " busy=", m.player.busy, " seated=", m.player.seated, " W=", Input.is_physical_key_pressed(KEY_W))
	phim(KEY_W, false)
	await wait(0.2)


var n: Node3D

## đứng ở điểm Blender (x, y) nhìn về điểm Blender (tx, ty, tz)
func nhin(x: float, y: float, tx: float, ty: float, tz: float, z: float = 0.0) -> void:
	var p: Vector3 = n.to_global(Vector3(x, z, -y))
	var t: Vector3 = n.to_global(Vector3(tx, tz, -ty))
	var d: Vector3 = t - (p + Vector3(0, 1.6, 0))
	m.player.teleport(p + Vector3(0, 0.9, 0), atan2(-d.x, -d.z))
	m.player.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))
	await wait(0.5)

func nhin_g(p: Vector3, t: Vector3) -> void:
	var o: Node3D = m.get_meta("phong_tro_root") if m.has_meta("phong_tro_root") else null
	var pp: Vector3 = o.to_global(p) if o else p
	var tt: Vector3 = o.to_global(t) if o else t
	var d: Vector3 = tt - (pp + Vector3(0, 1.6, 0))
	m.player.teleport(pp + Vector3(0, 0.9, 0), atan2(-d.x, -d.z))
	m.player.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))
	await wait(0.6)

func ba() -> String:
	for gr in m.groups:
		for x in gr:
			if is_instance_valid(x) and str((x as Node).get_meta("cu_dan", "")) == "nam":
				return "%s @ %s" % [(x as Node).get_meta("don_vi", ""), n.to_local((x as Node3D).global_position)]
	for wk in m.walkers:
		if str(wk.get("id", "")) == "nam":
			return "di bo @ %s" % n.to_local((wk["node"] as Node3D).global_position)
	return "khong thay"

func _ready() -> void:
	g = GameState
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	var cho: float = 0.0
	while (m.hud.fading or not m.intro_trong_nha) and cho < 30.0:
		await wait(0.2)
		cho += 0.2
	await wait(0.5)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	m.game_live = true
	g.day = 12
	g.hunger = 90.0
	g.thirst = 90.0
	m._go_room(false)
	await wait(2.5)
	m.hud.hide_menu()
	var r: Node3D = m.player
	print("in_room=", m.in_room)
	for tr in m.trays:
		(tr as Node3D).visible = true
	for e in [["a_ban_may", Vector3(0.55, 0, 0.45), Vector3(1.6, 0.9, 0.4)], ["b_ban_may_rong", Vector3(0.2, 0, 1.4), Vector3(1.6, 0.6, 0.1)],
			["c_bep", Vector3(-0.35, 0, 1.0), Vector3(-1.55, 0.7, 1.2)], ["d_mam_com", Vector3(0.97, 0, 1.75), Vector3(0.97, 0.7, 2.58)], ["f_mam_gan", Vector3(0.97, 0, 2.05), Vector3(0.97, 0.75, 2.58)],
			["g_giuong", Vector3(0.55, 0, -0.9), Vector3(-0.85, 0.4, -2.2)], ["e_binh_nuoc", Vector3(-0.5, 0, 0.0), Vector3(-1.7, 0.6, 0.3)]]:
		await nhin_g(e[1], e[2])
		for tr in m.trays:
			(tr as Node3D).visible = true
		await shot(e[0])
	print("XONG")
	get_tree().quit()
