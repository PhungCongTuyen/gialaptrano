extends Node
## Giao diện: menu chính, HUD mới (ngày, tiền/nợ, đồng hồ chỉ số), viền trắng khi trỏ, menu ESC (đo thời gian mở).
var m

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	get_viewport().get_texture().get_image().save_png(d + n + ".png")
	print("saved ", n)

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(3.0)
	await shot("gd1_menu_chinh")
	m.title_menu._open_saves()
	await wait(0.5)
	await shot("gd2_ban_luu")
	m.title_menu._close_overlay()
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	m.game_live = true
	m.hud.show_panels(true)
	GameState.thirst = 18.0
	GameState.hunger = 63.0
	GameState.minutes = 10 * 60.0
	m._apply_time()
	GameState.changed.emit()
	await wait(1.0)
	# đứng trước chú Tư ve chai
	var tu: Node3D = m.junk_npc
	var p: Vector3 = tu.global_position + Vector3(0, 0, 2.2)
	m.player.teleport(Vector3(p.x, tu.global_position.y + 0.2, p.z), 0.0)
	m.player.set_pitch(-0.12)
	await wait(1.2)
	print("TARGET ", m.player.target, " vien=", m._vien_t)
	await shot("gd3_hud_vien")
	m.hud.show_menu("Chú Tư ve chai", "Ve chai, đồng nát chú mua hết. Vàng bạc thì cháu mang sang tiệm vàng cạnh quán ăn ấy.", [{"label": "Mua lockpick", "cb": func(): pass}, {"label": "Bán ve chai", "cb": func(): pass}, {"label": "Thôi ạ", "cb": func(): pass}], "-")
	m.hud.stop_voice()
	m.hud._reveal()
	await wait(0.3)
	await shot("gd7_hoi_thoai")
	m.hud.hide_menu()
	m.hud.show_day_card(GameState.day, GameState.TOTAL_DAYS, GameState.ngay_duong() + "  ·  Trời nắng")
	await wait(0.7)
	await shot("gd8_the_ngay")
	var t0: int = Time.get_ticks_usec()
	m._menu_pause()
	print("ESC_MO_MS ", (Time.get_ticks_usec() - t0) / 1000.0)
	await wait(0.4)
	await shot("gd4_menu_esc")
	m.pause_menu._trang_luu()
	await wait(0.3)
	await shot("gd5_esc_luu")
	m.pause_menu._xac_nhan("to_title", func(): pass)
	await wait(0.3)
	await shot("gd6_xac_nhan")
	m.pause_menu._tiep()
	await wait(0.5)
	print("PAUSED_SAU ", get_tree().paused)
	print("XONG_GD")
	get_tree().quit()
