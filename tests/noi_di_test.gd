extends Node
## Khi đang nói chuyện với một người đi đường, những người khác vẫn đi lại; người đang nói thì đứng lại.
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	m.game_live = true
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	await wait(3.0)
	var muc: Node3D = null
	for wk in m.walkers:
		if float(wk["wait"]) <= 0.0 and not (wk["path"] as Array).is_empty():
			muc = wk["node"]
			break
	if muc == null:
		muc = m.walkers[0]["node"]
	m.player.teleport(muc.global_position + Vector3(0, 0.9, 1.5), 0.0)
	await wait(0.2)
	var truoc: Dictionary = {}
	for wk in m.walkers:
		truoc[wk["node"]] = (wk["node"] as Node3D).global_position
	var p_muc: Vector3 = muc.global_position
	await wait(2.0)
	var di0: int = 0
	for wk in m.walkers:
		var n0: Node3D = wk["node"]
		if truoc.has(n0) and n0.global_position.distance_to(truoc[n0]) > 0.3:
			di0 += 1
	print("THOAI truoc khi noi: di chuyen=%d live=%s fading=%s paused=%s title=%s finished=%s" % [di0, m.game_live, m.hud.fading, get_tree().paused, m.title_menu, GameState.finished])
	for wk in m.walkers:
		truoc[wk["node"]] = (wk["node"] as Node3D).global_position
	p_muc = muc.global_position
	m._talk_npc(muc)
	print("THOAI mo=%s live=%s fading=%s paused=%s" % [m.hud.menu_open, m.game_live, m.hud.fading, get_tree().paused])
	await wait(4.0)
	var di: int = 0
	for wk in m.walkers:
		var n: Node3D = wk["node"]
		if n != muc and truoc.has(n) and n.global_position.distance_to(truoc[n]) > 0.3:
			di += 1
	print("THOAI van mo=%s  nguoi khac di chuyen=%d/%d  nguoi dang noi dich chuyen=%.2f m" % [m.hud.menu_open, di, m.walkers.size() - 1, muc.global_position.distance_to(p_muc)])
	get_tree().quit()
