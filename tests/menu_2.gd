extends SceneTree
## Kiểm phần còn lại của menu: bấm chuột, lưu rồi tải lại, tùy chọn lúc tạm dừng, về màn hình chính. -- <thư mục ảnh>
var a: String
func cho(k: int) -> void:
	for i in k: await process_frame
func chup(t: String) -> void:
	await cho(3)
	root.get_texture().get_image().save_png("%s/mo_%s.png" % [a, t])
func phim(k: Key) -> void:
	for p in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = p
		Input.parse_input_event(e)
		await cho(2)
func bam(p: Vector2) -> void:
	p = root.get_final_transform() * p
	var m: InputEventMouseMotion = InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	Input.parse_input_event(m)
	await cho(3)
	for x in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.global_position = p
		e.pressed = x
		Input.parse_input_event(e)
		await cho(2)
func tim(goc: Node, t: String) -> Control:
	for n in goc.find_children("*", "Control", true, false):
		if n.is_visible_in_tree() and (("chu" in n and n.chu == t) or ("m" in n and n.m is Dictionary and n.m.get("ten", "") == t)):
			return n
	return null
func _initialize() -> void:
	a = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var cd: Node = root.get_node("CaiDat")
	var cu: Dictionary = cd.gt.duplicate()
	cd.gt["man_hinh"] = 0
	cd.gt["phan_giai"] = 1
	cd.luu()
	var co_luu: bool = FileAccess.file_exists("user://luu.json")
	var luu_cu: String = FileAccess.get_file_as_string("user://luu.json") if co_luu else ""
	var g: Node = load("res://scenes/khoi_dong.tscn").instantiate()
	root.add_child(g)
	cd.cho_doi_cua_so = false
	while g.trang == 0: await process_frame
	await cho(60)
	await bam(tim(g._man, "Chơi mới").get_global_rect().get_center())
	await cho(10)
	if co_luu:
		await phim(KEY_RIGHT)
		await phim(KEY_ENTER)
	await cho(120)
	print("XONG_DT chuot bam choi moi: trang=%d (2)" % g.trang)
	var n: CharacterBody3D = g.bd.nguoi
	n.global_position = Vector3(-24.0, 0.3, -14.0)
	n.rotation.y = 0.8
	g.bd.dat_gio(16.5)
	await cho(20)
	var p0: Vector3 = n.global_position
	await phim(KEY_ESCAPE)
	await cho(20)
	await bam(tim(g._man, "Tùy chọn").get_global_rect().get_center())
	await cho(20)
	var o: Control = tim(g._man, "Góc nhìn")
	var r: Rect2 = o.get_global_rect()
	await bam(Vector2(r.end.x - 16.0 - 66.0 - 40.0, r.get_center().y))
	print("XONG_DT keo goc nhin: %d fov=%.0f" % [cd.gt["tam_mat"], n.cam.fov])
	await bam(tim(g._man, "Chuột").get_global_rect().get_center())
	await cho(5)
	await bam(tim(g._man, "Đảo chiều lên xuống").get_global_rect().get_center())
	print("XONG_DT dao=%s nhay_doc=%.2f" % [cd.gt["dao_y"], n.nhay_doc])
	await cho(20)
	await chup("tuy_chon_dung")
	await phim(KEY_ESCAPE)
	await cho(20)
	await chup("hoi_luu")
	await phim(KEY_LEFT)
	await phim(KEY_ENTER)
	await cho(10)
	print("XONG_DT khong luu -> tra ve: goc=%d fov=%.0f dao=%s" % [cd.gt["tam_mat"], n.cam.fov, cd.gt["dao_y"]])
	await phim(KEY_ENTER)
	await cho(20)
	for i in 5: await phim(KEY_DOWN)
	for i in 5: await phim(KEY_RIGHT)
	await cho(5)
	var tep: ConfigFile = ConfigFile.new()
	tep.load("user://cai_dat.cfg")
	print("XONG_DT truoc luu: chinh=%d tep=%d" % [cd.gt["tam_mat"], tep.get_value("do_hoa", "tam_mat")])
	await phim(KEY_F)
	await cho(5)
	tep.load("user://cai_dat.cfg")
	print("XONG_DT sau luu: tep=%d con doi=%s" % [tep.get_value("do_hoa", "tam_mat"), cd.co_doi()])
	await chup("da_luu")
	# đổi chế độ màn hình thật: chỉ đổi khi lưu, hết 10 giây thì quay về
	cd.cho_doi_cua_so = true
	for i in 5: await phim(KEY_UP)
	await phim(KEY_RIGHT)
	await cho(10)
	print("XONG_DT chua luu: cua so mode=%d (0)" % root.mode)
	await phim(KEY_F)
	await cho(40)
	print("XONG_DT da bam luu: mode=%d (3)" % root.mode)
	await chup("hoi_man_hinh")
	await create_timer(11.0, true).timeout
	print("XONG_DT het gio: mode=%d (0) gt=%d" % [root.mode, cd.gt["man_hinh"]])
	cd.cho_doi_cua_so = false
	await phim(KEY_ESCAPE)
	await cho(10)
	print("XONG_DT van tam dung=%s trang=%d (3)" % [paused, g.trang])
	await bam(tim(g._man, "Về màn hình chính").get_global_rect().get_center())
	await cho(12)
	await chup("hoi_ve")
	await phim(KEY_RIGHT)
	await phim(KEY_ENTER)
	await cho(150)
	print("XONG_DT ve chinh trang=%d (1) dung=%s co Tiep tuc=%s" % [g.trang, paused, tim(g._man, "Tiếp tục") != null])
	await chup("chinh_co_luu")
	g._tc = 15.9
	await cho(150)
	await chup("canh_2")
	g._tc = 15.9
	await cho(150)
	await chup("canh_3")
	g._tc = 15.9
	await cho(150)
	await chup("canh_4")
	await bam(tim(g._man, "Tiếp tục").get_global_rect().get_center())
	await cho(130)
	print("XONG_DT tai lai: lech=%.3f gio=%.2f huong=%.2f trang=%d" % [n.global_position.distance_to(p0), g.bd.gio, n.rotation.y, g.trang])
	await chup("tai_lai")
	for k in cu: cd.gt[k] = cu[k]
	cd.luu()
	if co_luu: FileAccess.open("user://luu.json", FileAccess.WRITE).store_string(luu_cu)
	else: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://luu.json"))
	quit()
