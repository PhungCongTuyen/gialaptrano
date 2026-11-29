extends Node
## Chạy cả intro tự động (nhánh "lên sau": nhặt báo cáo), chụp các khoảnh khắc chính.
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

func burst(prefix: String, n: int, dt: float) -> void:
	for i in n:
		await wait(dt)
		shot("%s_%02d" % [prefix, i])

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(3.0)
	shot("i1_dau")
	var t0: int = Time.get_ticks_msec()
	while not m.intro_linh_ready and Time.get_ticks_msec() - t0 < 12000:
		await get_tree().process_frame
	await wait(2.5)
	shot("i2_linh_noi")
	m.hud.hide_menu()
	m._intro_think()
	await wait(0.2)
	m.hud.hide_menu()
	m._intro_report_task()
	await wait(1.5)
	shot("i3_linh_ve")
	m._intro_take_report(m.office_report)
	await burst("i4_nhat", 12, 0.25)
	await wait(1.0)
	shot("i5_cam_bao_cao")
	m.hud.hide_menu()
	m._intro_boss_enter()
	await wait(1.2)
	shot("i6_vao_phong")
	m.hud.hide_menu()
	m._intro_boss_1()
	await burst("i7_ngoi", 16, 0.4)
	await wait(1.0)
	shot("i8_ngoi_xong")
	m.hud.hide_menu()
	m._intro_boss_4()
	await burst("i9_day_giay", 8, 0.35)
	m.hud.hide_menu()
	m._intro_paper_task()
	await wait(0.5)
	m._intro_take_paper(m.boss_paper)
	await burst("i10_nhan_giay", 8, 0.25)
	await wait(1.0)
	shot("i11_doc_giay")
	get_tree().quit()
