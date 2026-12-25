extends SceneTree
## Chụp và bấm thử toàn bộ menu: -- <thư mục ảnh>. Giả lập phím, không đụng tới cài đặt thật (khôi phục khi xong).
var a: String
var n: int = 0
func cho(k: int) -> void:
	for i in k: await process_frame
func chup(ten: String) -> void:
	await cho(3)
	root.get_texture().get_image().save_png("%s/mn_%02d_%s.png" % [a, n, ten])
	n += 1
func phim(k: Key) -> void:
	for p in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = p
		Input.parse_input_event(e)
		await cho(2)
func _initialize() -> void:
	a = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1600, 900)
	var cd: Node = root.get_node("CaiDat")
	var cu: Dictionary = cd.gt.duplicate()
	cd.gt["man_hinh"] = 0
	cd.gt["phan_giai"] = 3
	cd.luu()
	var co_luu: bool = FileAccess.file_exists("user://luu.json")
	var luu_cu: String = FileAccess.get_file_as_string("user://luu.json") if co_luu else ""
	var g: Node = load("res://scenes/khoi_dong.tscn").instantiate()
	root.add_child(g)
	cd.cho_doi_cua_so = false
	await cho(6)
	await chup("tai")
	var t0: int = Time.get_ticks_msec()
	while g.trang == 0 and Time.get_ticks_msec() - t0 < 60000: await process_frame
	print("XONG_DT tai xong sau %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	await cho(230)
	await chup("chinh")
	await phim(KEY_DOWN)
	if co_luu: await phim(KEY_DOWN)
	await cho(20)
	await chup("chinh_tro")
	await phim(KEY_ENTER)
	await cho(40)
	await chup("do_hoa")
	for i in 6: await phim(KEY_DOWN)
	await phim(KEY_LEFT)
	await cho(30)
	print("XONG_DT muc=%d bong=%d gi=%d" % [cd.gt["muc"], cd.gt["bong"], cd.gt["gi"]])
	await chup("do_hoa_2")
	for i in 7: await phim(KEY_DOWN)
	await cho(20)
	await chup("do_hoa_3")
	await phim(KEY_E)
	await cho(30)
	await phim(KEY_DOWN)
	await cho(20)
	await chup("am_thanh")
	await phim(KEY_E)
	await cho(30)
	await chup("dieu_khien")
	await phim(KEY_E)
	await cho(30)
	await chup("chuot")
	await phim(KEY_R)
	await cho(20)
	await chup("hoi")
	await phim(KEY_ESCAPE)
	await cho(6)
	await phim(KEY_F)
	await cho(6)
	await phim(KEY_ESCAPE)
	await cho(20)
	print("XONG_DT ve chinh, tieu diem: ", root.gui_get_focus_owner().chu)
	g._choi_moi()
	await cho(150)
	print("XONG_DT trang choi=%d nguoi=%s cam=%s" % [g.trang, g.bd.nguoi.global_position, root.get_camera_3d() == g.bd.nguoi.cam])
	await chup("choi")
	await phim(KEY_ESCAPE)
	await cho(30)
	await chup("tam_dung")
	print("XONG_DT tam dung=%s" % paused)
	await phim(KEY_DOWN)
	await phim(KEY_ENTER)
	await cho(6)
	print("XONG_DT da luu=%s" % FileAccess.file_exists("user://luu.json"))
	await phim(KEY_ESCAPE)
	await cho(10)
	print("XONG_DT choi tiep: dung=%s trang=%d" % [paused, g.trang])
	for k in cu:
		cd.gt[k] = cu[k]
	cd.luu()
	if co_luu:
		FileAccess.open("user://luu.json", FileAccess.WRITE).store_string(luu_cu)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://luu.json"))
	quit()
