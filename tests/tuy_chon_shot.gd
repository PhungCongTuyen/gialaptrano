extends Node
## Chụp bảng Tùy chọn ở nhiều tỉ lệ cửa sổ + in danh sách độ phân giải theo từng tỉ lệ.
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func chup(ten: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://_tam/shots"))
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://_tam/shots/%s.png" % ten))

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.5)
	print("MAN_HINH ", Settings.kich_thuoc_man_hinh(), " tl ", Settings.ty_le_hieu_luc())
	for mode in [0, 1]:
		Settings.che_do_man_hinh = mode
		for k in ["auto"] + Settings.TY_LE.keys():
			Settings.ty_le = k
			print("DS mode=", mode, " ", k, " -> ", Settings.ds_phan_giai(), " chon ", Settings.phan_giai_hieu_luc())
	Settings.che_do_man_hinh = 0
	Settings.ty_le = "auto"
	var w: Window = get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_size = Vector2i(1280, 720)
	m.title_menu._open_options()
	for sz in [Vector2i(1280, 720), Vector2i(1680, 720), Vector2i(1024, 768), Vector2i(1280, 800)]:
		w.size = sz
		await wait(0.6)
		await chup("tc_%dx%d" % [sz.x, sz.y])
	# menu tạm dừng -> tùy chọn, màn 21:9
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._pause_options()
	await wait(0.6)
	await chup("tc_pause_%dx%d" % [w.size.x, w.size.y])
	w.size = Vector2i(1680, 720)
	await wait(0.6)
	await chup("tc_pause_1680x720")
	print("XONG_TC")
	get_tree().quit()
