extends Node
## Đo thời gian "Về màn hình chính" (menu tạm dừng): từ lúc bấm tới khi màn hình chính hiện lại.
func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

func _cho_main() -> Node:
	while true:
		await get_tree().process_frame
		var mm: Node = get_tree().current_scene
		if mm != null and mm.get("title_menu") != null:
			return mm
	return null

func _ready() -> void:
	var t0: int = Time.get_ticks_msec()
	await get_tree().process_frame
	var m0: Node = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(m0)
	get_tree().current_scene = m0
	var m: Node = await _cho_main()
	print("LAN DAU mo game -> man hinh chinh: %d ms" % (Time.get_ticks_msec() - t0))
	m.title_menu.start_game.emit()
	await wait(1.5)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	m.game_live = true
	await wait(2.0)
	for lan in 2:
		var t1: int = Time.get_ticks_msec()
		print("[%d] test: bam ve menu" % t1)
		m._to_title()
		await get_tree().process_frame
		while get_tree().current_scene == m or get_tree().current_scene == null:
			await get_tree().process_frame
		var cu: int = Time.get_ticks_msec()
		var dung_hinh: int = 0
		var truoc: int = cu
		print("[%d] test: canh moi da la current_scene" % Time.get_ticks_msec())
		m = await _cho_main()
		print("VE MENU lan %d: %d ms (tu luc bam, gom %d ms chuyen canh mo dan)" % [lan + 1, Time.get_ticks_msec() - t1, cu - t1])
		m.title_menu.start_game.emit()
		await wait(1.5)
		m.hud.hide_menu()
		m._intro_end_mid()
		await wait(0.5)
		m.hud.hide_menu()
		m._exit_room()
		m.game_live = true
		await wait(1.0)
	get_tree().quit()
