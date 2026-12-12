extends Node
## Ba minigame ở quán photo (scan hồ sơ, dán banner, cắt giấy): trạm trong quán, chơi tự động vài lượt
## (có cả lượt cố tình sai), tua nhanh phần còn lại, chụp màn hình tính tiền. Ảnh ở _tam/shots/photo_game/.
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/photo_game/")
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
var C: Callable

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
	g.day = 6
	g.hunger = 90.0
	g.thirst = 90.0
	var qp: Dictionary = m.quan_photo
	var root: Node3D = qp["root"]
	var cx: float = float(qp["cx"])
	var f: float = float(qp["f"])
	C = func(x: float, y: float, z: float) -> Vector3: return root.to_global(Vector3(cx + x, z, f - y))
	await _lam("photo_scan", "1", Vector3(-0.7, 4.6, 0.0), Vector3(-1.62, 4.85, 1.0))
	await _lam("photo_banner", "2", Vector3(-0.15, 4.4, 0.0), Vector3(-0.15, 5.7, 0.8))
	await _lam("photo_cat", "3", Vector3(0.9, 5.4, 0.0), Vector3(1.62, 6.15, 0.95))
	print("XONG")
	get_tree().quit()


func _lam(id: String, so: String, dung: Vector3, nhin_vao: Vector3) -> void:
	var v: Dictionary = g.viec()
	v["dang"] = id
	v["bat_dau_ngay"] = g.day
	v["dang_lam"] = false
	v["xong_ngay"] = -1
	gio(8.2)
	await dung_o(C.call(0.6, 1.2, 0.0), C.call(-1.25, 2.3, 1.5))
	m._nhiem_vu_photo()
	await wait(0.5)
	m.hud.hide_menu()
	m._bat_dau_viec(g.viec_dang())
	await wait(0.8)
	await shot(so + "0_thang_giao_viec")
	m.hud.hide_menu()
	await dung_o(C.call(dung.x, dung.y, dung.z), C.call(nhin_vao.x, nhin_vao.y, nhin_vao.z))
	await shot(so + "1_tram")
	var vt = m.viec_tram
	vt.tuong_tac(null)
	await wait(0.3)
	var gm = vt._game
	print(id, " mo game: ", gm != null, " locked=", m.player.locked)
	await wait(0.2)
	await shot(so + "1b_huong_dan")
	gm._bat_dau_choi()
	await wait(0.2)
	match id:
		"photo_scan":
			await _choi_scan(gm, so)
		"photo_banner":
			await _choi_banner(gm, so)
		"photo_cat":
			await _choi_cat(gm, so)
	# tua nhanh phần còn lại
	vt.dong_game()
	await wait(0.2)
	var tien_truoc: int = g.money
	var lan: int = 0
	while vt.dang_lam and vt.da_lam < vt.tong and lan < 40:
		lan += 1
		match id:
			"photo_scan":
				vt._xong_mot({"lan": 1})
			"photo_banner":
				vt._xong_mot({"q": 0.9})
			"photo_cat":
				vt._xong_mot({"ok": true})
	await wait(2.2)
	await shot(so + "9_tinh_tien")
	print(id, " tien +%d, da_lam %d/%d, trang thai=%s, toc_do_gio=%.2f" % [g.money - tien_truoc, vt.da_lam, vt.tong, g.viec_trang_thai(), g.toc_do_gio])
	m.hud.hide_menu()
	await wait(0.3)


func _choi_scan(gm, so: String) -> void:
	# tờ 1: cố tình bỏ sót một vạch -> MỜ, quét lại
	var bo_v = null
	var dem: int = 0
	var chup_giua: bool = false
	while gm.da_lam < 3 and dem < 4000:
		dem += 1
		await get_tree().process_frame
		if gm.pha != "quet":
			continue
		if not chup_giua and gm.con_tro > 0.55 and gm.i_hs == 1:
			chup_giua = true
			await shot(so + "2_scan_dang_quet")
		for v in gm.vach:
			var giua: float = (float(v["a"]) + float(v["b"])) / 2.0
			if int(v["tt"]) == 0 and gm.con_tro >= giua and gm.con_tro <= float(v["b"]):
				if gm.i_hs == 0 and gm.lan == 1 and (bo_v == null or bo_v == v):
					bo_v = v
					continue
				gm._bam()
				break
		if gm.pha == "kq" and gm.pha_t < 0.05:
			pass
		if gm.i_hs == 0 and gm.lan == 1 and gm.con_tro > 0.995:
			while gm.pha != "kq":
				await get_tree().process_frame
			await wait(0.3)
			await shot(so + "3_scan_mo_quet_lai")
	await wait(0.4)
	await shot(so + "4_scan_dat")
	print("scan: da_lam=", gm.da_lam, " lan_dau=", m.viec_tram.lan_dau)


func _choi_banner(gm, so: String) -> void:
	await wait(0.3)
	var n: int = gm.mau_vien.size()
	# bôi keo nửa khung + một vệt lem
	gm._quet_keo(gm.TAM + Vector2(0, 40), gm.TAM + Vector2(120, 60))
	for i in range(0, n / 2):
		gm._quet_keo(gm.mau_vien[i], gm.mau_vien[(i + 1) % n])
	gm.chuot = gm.mau_vien[n / 2]
	await wait(0.2)
	await shot(so + "2_banner_boi_keo")
	for i in range(n / 2, n):
		if gm.buoc != "keo":
			break
		gm._quet_keo(gm.mau_vien[i], gm.mau_vien[(i + 1) % n])
	print("banner buoc sau keo: ", gm.buoc)
	gm.chuot = gm.TAM + Vector2(60, -35)
	await wait(0.5)
	await shot(so + "3_banner_cang")
	gm.chuot = gm.TAM
	gm.bn_goc = deg_to_rad(0.6)
	await wait(0.4)
	gm._dat_banner()
	await wait(0.25)
	await shot(so + "4_banner_ghim")
	var dem: int = 0
	while gm.buoc == "ghim" and dem < 3000:
		dem += 1
		await get_tree().process_frame
		var r: float = gm._ban_kinh_vong()
		if r >= 9.0 and r <= 14.0:
			var gp: Vector2 = gm.diem_ghim[gm.thu_ghim[gm.i_ghim]]["p"]
			gm._ban_ghim(gp)
			if gm.i_ghim == 4:
				await wait(0.05)
				await shot(so + "5_banner_dang_ghim")
	await wait(0.3)
	await shot(so + "6_banner_xong")
	print("banner: q=", gm.q_cuoi)
	await wait(1.8)
	# banner 2 (khung khác) chụp lúc bôi keo
	for i in range(0, gm.mau_vien.size() * 2 / 3):
		gm._quet_keo(gm.mau_vien[i], gm.mau_vien[(i + 1) % gm.mau_vien.size()])
	await wait(0.2)
	await shot(so + "7_banner_khung_2")
	for hinh in ["sao", "tam_giac"]:
		gm.thu_tu[gm.i_bn] = hinh
		gm._banner_moi()
		var nn: int = gm.mau_vien.size()
		for i in nn:
			if gm.buoc != "keo":
				break
			gm._quet_keo(gm.mau_vien[i], gm.mau_vien[(i + 1) % nn])
		gm.chuot = gm.TAM
		gm.bn_goc = 0.0
		await wait(0.3)
		gm._dat_banner()
		await wait(0.3)
		await shot(so + "8_banner_" + hinh)


func _choi_cat(gm, so: String) -> void:
	gm.mouse_filter = Control.MOUSE_FILTER_IGNORE    # chuột thật trên máy chạy test không được xen vào
	await wait(0.8)
	# tập 1: căn lệch hẳn -> hỏng
	gm.muc_chuot = clampf(gm.muc_tieu + 0.12, 0.05, 0.95)
	await wait(0.8)
	gm._keo_dao()
	await wait(0.5)
	await shot(so + "4_cat_hong")
	await wait(1.4)
	while gm.da_lam < 3:
		while gm.pha == "tach" or gm.pha == "cat":
			await get_tree().process_frame
		gm.muc_chuot = gm.muc_tieu
		await wait(0.9)
		if gm.da_lam == 1:
			await shot(so + "2_cat_canh")
		gm._keo_dao()
		if gm.da_lam == 2:
			await wait(0.5)
			await shot(so + "3_cat_dat")
		await wait(1.6)
	print("cat: da_lam=", gm.da_lam, " hong=", gm.lan_hong)
