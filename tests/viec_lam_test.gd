extends Node
## Ngày 1-3 + việc bưng bê ở quán photo: máy tính (app Việc Quanh Đây, Ops), stream ngày 1, người chỉ đường
## có dấu ! ngày 2, nhận việc ngày 3, làm việc trong kho, đơn khách, nhắc ăn uống, 17:00 tính tiền.
## Ảnh ở _tam/shots/viec/.
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/viec/")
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

func nhin(p: Vector3) -> void:
	var d: Vector3 = p - m.player.cam.global_position
	m.player.face(atan2(-d.x, -d.z))
	m.player.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))

func dung_o(p: Vector3, at: Vector3) -> void:
	m.player.teleport(p + Vector3(0, 0.9, 0), 0.0)
	await wait(0.15)
	nhin(at)
	await wait(0.35)

func _ready() -> void:
	g = GameState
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
	# ---------------- ngày 1
	gio(10.0)
	m._mo_may_tinh()
	await wait(0.5)
	await shot("01_may_tinh_ngay1")
	m.may_tinh._mo_viec()
	await wait(0.3)
	await shot("02_app_ngay1")
	m.may_tinh.tat()
	m._bam_ops()
	await wait(0.6)
	await shot("03_ops_sang_ngay1")
	m.hud.hide_menu()
	gio(20.5)
	var r: Dictionary = g.do_stream("game", 1.0)
	print("stream ngay1: viewers=%d income=%d chat=%s" % [int(r["viewers"]), int(r["income"]), str(r["chat"])])
	m.stream_res = r
	m._play_live(r, func(): pass)
	await wait(3.0)
	await shot("04_live_ngay1")
	m.hud._end_live()
	await wait(0.3)
	m.hud.hide_menu()
	# ---------------- ngày 2: người chỉ đường có dấu !
	g.day = 2
	gio(9.0)
	var bay: Node3D = m._make_cu_dan(m._m(250, 252), m._cu_dan_by_id["bay"])
	await wait(0.6)
	m._viec_tick(1.0)
	await dung_o(m._m(250, 266), bay.global_position + Vector3(0, 1.6, 0))
	await shot("05_cham_than_ngay2")
	m._talk_npc(bay)
	await wait(1.2)
	await shot("06_chi_duong")
	m.hud.hide_menu()
	print("cham than sau khi noi: ", (bay.get_meta("cham_than") as Node3D).visible, " / can_chi_duong: '", m._can_chi_duong("bay"), "'")
	m._noi_chu_photo()
	await wait(0.3)
	m.hud.hide_menu()
	m._nhiem_vu_photo()
	await wait(0.8)
	await shot("07_thang_tu_choi_ngay2")
	m.hud.hide_menu()
	# ---------------- ngày 3: máy tính có tin việc mới
	g.day = 3
	gio(7.05)
	var hg: Array = g.viec()["hang"]
	hg.erase("photo_kho")
	hg.push_front("photo_kho")
	print("trang thai ngay3: ", g.viec_trang_thai(), " tin moi: ", g.viec_co_tin_moi())
	m._go_room(false)
	await wait(1.2)
	m.hud.hide_menu()
	m._viec_tick(1.0)
	var ban: Node3D = m.ban_may_tinh[1] if m.ban_may_tinh.size() > 1 else m.ban_may_tinh[0]
	await dung_o(ban.global_position + Vector3(-1.2, 0, 1.4), ban.global_position + Vector3(0, 0.8, 0))
	await shot("08_cham_than_may_tinh")
	m._mo_may_tinh()
	await wait(0.4)
	await shot("09_man_hinh_co_tin")
	m.may_tinh._mo_viec()
	await wait(0.3)
	await shot("10_app_tin_viec")
	var info: Dictionary = g.viec_nhan()
	m._da_nhan_viec(info)
	m.may_tinh._mo_viec()
	await wait(0.3)
	await shot("11_app_da_nhan")
	m.may_tinh.tat()
	print("da nhan: ", info.get("id"), " bat_dau_ngay=", g.viec()["bat_dau_ngay"], " objective=", m.hud.objective_label.text)
	m._exit_room()
	await wait(0.5)
	# ---------------- đến quán photo, bắt đầu làm
	gio(7.6)
	var qp: Dictionary = m.quan_photo
	var root: Node3D = qp["root"]
	var cx: float = float(qp["cx"])
	var f: float = float(qp["f"])
	var C := func(x: float, y: float, z: float) -> Vector3: return root.to_global(Vector3(cx + x, z, f - y))
	await dung_o(C.call(0.6, -3.2, 0.0), C.call(0.6, 4.0, 1.0))
	await shot("12_truoc_quan")
	m._nhiem_vu_photo()
	await wait(0.6)
	await shot("13_thang_bat_dau")
	m.hud.hide_menu()
	m._bat_dau_viec(g.viec_dang())
	await wait(0.6)
	m.hud.hide_menu()
	var vk = m.viec_kho
	print("dong hang: ", vk.dong.size(), " ke: ", vk.ke.keys(), " toc_do_gio=", g.toc_do_gio)
	await dung_o(C.call(0.2, -3.4, 0.0), C.call(1.2, -1.6, 0.2))
	await shot("14_dong_hang_via_he")
	# bê thùng giấy
	var thung = null
	var cuon = null
	for d in vk.dong:
		if d["loai"] == "giay" and thung == null:
			thung = d["node"]
		if d["loai"] == "banner" and cuon == null:
			cuon = d["node"]
	print("ke % ban dau: ", vk.ke.keys().map(func(k): return "%s=%d" % [k, vk.phan_tram(k)]), " so thung=", vk.tong_hang)
	vk._be_tu_dong(thung)
	print("toc do khi om thung giay: ", m.player.be_he_so)
	await dung_o(C.call(-0.6, -0.6, 0.0), C.call(-0.6, 6.0, 1.2))
	await wait(0.4)
	await shot("15a_om_thung_trong_quan")
	await dung_o(C.call(0.2, 5.5, 0.0), C.call(0.2, 9.0, 1.0))
	await wait(0.5)
	await shot("15_om_thung_giay_vao_kho")
	await dung_o(C.call(0.2, 8.6, 0.0), C.call(-1.9, 9.0, 1.4))
	await shot("16_ke_giay_truoc")
	vk._toi_ke("ghim")
	print("loi sau khi dat nham ke: ", vk.loi)
	vk._toi_ke("giay")
	await wait(1.0)
	await shot("16b_ke_giay_sau")
	vk._be_tu_dong(cuon)
	await dung_o(C.call(0.0, 5.0, 0.0), C.call(0.0, 12.0, 0.9))
	await wait(0.5)
	await shot("17_vac_banner")
	vk._toi_ke("banner")
	await wait(0.8)
	# xếp một nửa rồi chụp kho giữa chừng
	var vong: int = 0
	while vk.dong.size() > vk.tong_hang / 2 and vong < 40:
		vong += 1
		var d1: Dictionary = vk.dong[0]
		vk._be_tu_dong(d1["node"])
		vk._toi_ke(str(d1["loai"]))
		await get_tree().process_frame
	await wait(1.6)
	await dung_o(C.call(0.1, 7.6, 0.0), C.call(0.0, 11.0, 1.2))
	await shot("18_kho_giua_chung")
	await dung_o(C.call(0.2, -3.4, 0.0), C.call(-1.2, -1.6, 0.2))
	await shot("18b_dong_thung_con_lai")
	# nhắc ăn uống
	g.thirst = 39.0
	vk.tick_nua_giay()
	await wait(0.6)
	await shot("20_nhac_an_trua")
	m.hud.hide_menu()
	g.thirst = 80.0
	gio(12.0)
	vk._phut_cu = g.minutes
	var tien_truoc: int = g.money
	vong = 0
	while not vk.dong.is_empty() and vong < 40:
		vong += 1
		var d2: Dictionary = vk.dong[0]
		vk._be_tu_dong(d2["node"])
		vk._toi_ke(str(d2["loai"]))
		await get_tree().process_frame
	await wait(2.0)
	await dung_o(C.call(0.1, 7.6, 0.0), C.call(0.0, 11.0, 1.2))
	await shot("19_kho_day")
	print("da xep %d/%d, dang_lam=%s" % [vk.da_xep, vk.tong_hang, str(vk.dang_lam)])
	await shot("21_tinh_tien")
	print("tien +%d, trang thai=%s, mo_ngay=%d, toc_do_gio=%.2f" % [g.money - tien_truoc, g.viec_trang_thai(), int(g.viec()["mo_ngay"]), g.toc_do_gio])
	m.hud.hide_menu()
	m._mo_may_tinh()
	m.may_tinh._mo_viec()
	await wait(0.3)
	await shot("22_app_sau_khi_lam")
	m.may_tinh.tat()
	# dời lịch: nhận việc (giả lập lượt mới) rồi lỡ giờ, sáng hôm sau được nhắc
	g.flags.erase("viec")
	g.day = 4
	gio(7.0)
	g.viec()["mo_ngay"] = 4
	g.viec_nhan()
	gio(9.0)
	print("tre: ", g.viec_kiem_tra_tre(), " trang thai: ", g.viec_trang_thai(), " bat_dau_ngay=", g.viec()["bat_dau_ngay"])
	m._viec_tick(1.0)
	await wait(0.2)
	await shot("23_lo_gio")
	m._noi_chu_photo()
	await wait(0.2)
	m.hud.hide_menu()
	m._nhiem_vu_photo()
	await wait(0.8)
	await shot("24_thang_hen_mai")
	m.hud.hide_menu()
	g.day = 5
	gio(6.5)
	print("nhac sang: ", g.viec_nhac_sang())
	print("XONG")
	get_tree().quit()
