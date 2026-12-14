extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/phong_lien_mach/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/phong_lien_mach/")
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

func nhin_n(o: Node3D, p: Vector3, t: Vector3) -> void:
	var pp: Vector3 = o.to_global(p)
	var tt: Vector3 = o.to_global(t)
	var d: Vector3 = tt - (pp + Vector3(0, 1.6, 0))
	m.player.teleport(pp + Vector3(0, 0.9, 0), atan2(-d.x, -d.z))
	m.player.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))
	await wait(0.6)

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
	g.day = 12
	gio(10.0)
	await wait(1.0)
	var n: Node3D = m.nha_minh
	var r: Node3D = m.pt_root
	print("pt_root=", r != null, " cua=", not m.cua_tro.is_empty())
	# 1) đứng trên vỉa hè trước cửa, nhìn mặt tiền
	await nhin_n(n, Vector3(-0.3, 0, 3.2), Vector3(-0.3, 1.6, 0.0))
	await shot("1_mat_tien_cua_dong")
	m._dong_mo_cua_tro()
	await wait(1.5)
	await shot("2_mo_cua")
	# 2) đi thẳng vào nhà
	await nhin_n(n, Vector3(-0.55, 0, 1.6), Vector3(-0.55, 1.4, -4.0))
	phim(KEY_S, true)
	await wait(0.1)
	phim(KEY_S, false)
	await di(2.5)
	print("sau khi di vao: local=", r.to_local(m.player.global_position), " in_room=", m.in_room, " trong=", m._trong_phong_tro())
	await shot("3_vua_vao")
	# 3) trong phòng nhìn các phía
	await nhin_g(Vector3(-0.3, 0, -2.6), Vector3(0.2, 1.2, 3.0))
	await shot("4_nhin_ra_cua")
	await nhin_g(Vector3(-1.2, 0, 2.2), Vector3(0.6, 0.8, -2.5))
	await shot("5_toan_canh_trong")
	await nhin_g(Vector3(1.0, 0, 1.7), Vector3(1.0, 1.6, 3.2))
	await shot("6_cua_so")
	# 4) đi ra phố
	await nhin_g(Vector3(-0.55, 0, 1.6), Vector3(-0.55, 1.4, 6.0))
	phim(KEY_S, true)
	await wait(0.1)
	phim(KEY_S, false)
	await di(2.5)
	print("sau khi di ra: local=", r.to_local(m.player.global_position), " in_room=", m.in_room)
	await shot("7_ra_pho")
	print("XONG")
	get_tree().quit()
