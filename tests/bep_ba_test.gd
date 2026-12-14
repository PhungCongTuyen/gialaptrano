extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/bep_ba/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/bep_ba/")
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
	n = m.nha_ba["node"]
	# 1) 10h: bà xem tivi; tranh ảnh tường trái, lịch bloc
	gio(10.0)
	await wait(1.5)
	print("10h: ", m._lich_ba_nam(), " ba: ", ba())
	await nhin(0.9, 3.0, -1.75, 2.7, 1.6)
	await shot("1_anh_gia_dinh")
	await nhin(0.6, 4.4, -1.75, 4.6, 1.8)
	await shot("2_lich_bloc")
	# 2) cửa bếp đóng, nhìn từ phòng khách; bấm mở
	await nhin(0.45, 4.6, 0.45, 6.4, 1.2)
	await shot("3_cua_bep_dong")
	m._dong_mo_cua_bep()
	await wait(1.2)
	await shot("4_cua_bep_mo")
	# 3) 10h50: bà nấu ăn
	await nhin(1.2, 9.3, 1.3, 10.0, 1.0)      # đứng góc bếp nhìn vào tường: bà rời ghế tivi, vào bếp
	gio(10.9)
	await wait(2.5)
	print("10h54: ", m._lich_ba_nam(), " ba: ", ba(), " cua mo=", m.nha_ba["cua_bep_mo"])
	await nhin(0.45, 5.4, -0.6, 8.3, 1.0)
	await shot("5_nhin_vao_bep")
	await di(2.0)
	print("sau khi di vao bep: ", m._vi_tri_nha_ba(), " trong nha=", m._trong_nha_ba())
	await shot("6_trong_bep")
	await nhin(1.3, 9.3, -1.0, 8.0, 1.0)
	await shot("7_ba_nau_an")
	await nhin(0.8, 7.2, -1.4, 9.4, 1.2)
	await shot("8_bon_rua_chan_bat")
	await nhin(-0.5, 7.0, 1.0, 9.6, 0.8)
	await shot("9_ban_an_cua_wc")
	# 4) 11h50: bà ngồi ăn
	m.player.teleport(n.to_global(Vector3(0.4, 0, 1.6)) + Vector3(0, 0.9, 0), 0.0)
	await wait(0.5)
	gio(11.85)
	await wait(2.5)
	print("11h51: ", m._lich_ba_nam(), " ba: ", ba())
	await nhin(0.4, 7.0, 0.35, 9.2, 0.9)
	await shot("10_ba_an_com")
	# 5) 8h40: bà đi chợ, người chơi đang trong nhà -> bà mời ra, khoá cửa
	gio(8.7)
	await wait(1.5)
	print("8h42: ", m._lich_ba_nam(), " ba: ", ba(), " menu=", m.hud.menu_open, " trong nha=", m._trong_nha_ba())
	await shot("11_ba_di_cho")
	m.hud.hide_menu()
	await wait(1.0)
	m.player.face(m._yaw_nha_ba(true))
	m.player.set_pitch(0.0)
	await wait(0.4)
	await shot("12_cua_khoa")
	# 6) 18h30: tối, đèn sáng, bà xem tivi
	m.player.face(m._yaw_nha_ba(false))
	gio(18.5)
	await wait(2.0)
	print("18h30: ", m._lich_ba_nam(), " ba: ", ba())
	await nhin(0.5, -2.5, 0.0, 3.0, 1.2)
	await shot("13_toi_den_sang")
	await nhin(1.0, 0.8, -1.0, 3.6, 1.5)
	await shot("14_toi_trong_nha")
	# 7) tranh phong cảnh chiếu nghỉ
	m._cau_thang_cho = 999.0
	await nhin(1.55, 7.0, 0.85, 6.95, 5.1, 3.5)
	await shot("15_tranh_chieu_nghi")
	print("XONG")
	get_tree().quit()
