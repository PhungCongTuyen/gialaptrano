extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/phong_lien_mach/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/ba_di_lai/")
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
	gio(9.9)
	await wait(1.5)
	n = m.nha_ba["node"]
	print("ba: ", m.nha_ba.get("ba_o", "?"), " cua_mo=", m.nha_ba.get("cua_mo"))
	# 1) phòng khách mới: trường kỷ, tivi sát góc, lối cầu thang
	await nhin_n(n, Vector3(0.2, 0, 0.6), Vector3(0.0, 0.9, -4.0))
	await shot("1_phong_khach")
	# 2) tới giờ nấu: bà đứng dậy đi vào bếp
	gio(10.55)
	await wait(1.2)
	await shot("2_dung_day")
	await wait(2.5)
	await shot("3_dang_di")
	await wait(6.0)
	print("ba sau 10s: ", m.nha_ba.get("ba_o", "?"), " den=", m.nha_ba.get("ba_den", ""))
	await nhin_n(n, Vector3(0.45, 0, -6.2), Vector3(-0.8, 1.0, -7.9))
	await shot("4_trong_bep")
	gio(12.5)
	await wait(16.0)
	await nhin_n(n, Vector3(0.6, 0, -1.0), Vector3(-0.9, 0.8, -4.5))
	await shot("4b_ngoi_xem_tv")
	await wait(8.0)
	await nhin_n(n, Vector3(0.3, 0, -4.6), Vector3(-0.95, 0.7, -3.2))
	await shot("4c_ngoi_gan")
	print("ba 12h30: ", m.nha_ba.get("ba_o"), " den=", m.nha_ba.get("ba_den"))
	# 3) 20h: bà ra kéo cửa rồi lên gác
	gio(20.01)
	await nhin_n(n, Vector3(-1.2, 0, -1.2), Vector3(1.3, 1.5, -4.5))
	await wait(8.0)
	await shot("5_keo_cua")
	for k in 8:
		await wait(4.0)
		var b = m.nha_ba.get("ba", null)
		await shot("5_keo_%d" % k)
		print("  20h+%ds: o=%s den=%s ban=%s cua=%s pos=%s" % [4 * (k + 1), m.nha_ba.get("ba_o"), m.nha_ba.get("ba_den"), m.nha_ba.get("ba_ban"), m.nha_ba.get("cua_mo"), n.to_local(b.global_position) if b != null and is_instance_valid(b) else "het"])
	await shot("6_da_dong")
	print("ba luc 20h: ", m.nha_ba.has("ba"), " cua_mo=", m.nha_ba.get("cua_mo"))
	# 4) mặt tiền nhà trọ mới
	var nt: Node3D = m.nha_minh
	gio(10.0)
	await nhin_n(nt, Vector3(1.2, 0, 4.5), Vector3(0.0, 2.0, 0.0))
	await shot("7_mat_tien_tro")
	await nhin_n(nt, Vector3(-0.5, 0, 0.9), Vector3(-0.5, 1.4, -3.0))
	m._dong_mo_cua_tro()
	await wait(1.5)
	await shot("8_cua_tro_mo")
	# 5) đầu game: vợ đi làm về, tự mở cửa bước vào rồi khép cửa
	await wait(0.5)
	m._day1_wife_home()
	for k in 6:
		await wait(1.3)
		print("  vo %d: player=%s locked=%s wife=%s cua=%s" % [k, m.pt_root.to_local(m.player.global_position), m.player.locked, m.wives[0].position, m.cua_tro.get("mo")])
		await shot("9_vo_ve_%d" % k)
	print("cua tro mo=", m.cua_tro.get("mo"))
	print("XONG")
	get_tree().quit()
