extends Node
## Người đi đường né vật cản: đặt nhân vật chính chắn ngay trên đường đi của từng người, đo xem
## nhân vật chính có bị đẩy dịch không, người đi có vòng qua được không; rồi thả phố chạy 60 s đo số người kẹt.
func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

var m

func _ready() -> void:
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
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	m.player.teleport(m._m(240, 250) + Vector3(0, 0.9, 0), 0.0)
	await wait(3.0)
	var bi_day: int = 0
	var qua_duoc: int = 0
	var thu: int = 0
	var day_max: float = 0.0
	for wk in m.walkers:
		if thu >= 8:
			break
		var n: Node3D = wk["node"]
		var path: Array = wk["path"]
		if not is_instance_valid(n) or not n.visible or path.is_empty() or float(wk["wait"]) > 0.0:
			continue
		var d: Vector3 = path[0] - n.global_position
		d.y = 0.0
		if d.length() < 3.5:
			continue
		thu += 1
		var cho: Vector3 = n.global_position + d.normalized() * 2.2
		m.player.teleport(cho + Vector3(0, 0.9, 0), 0.0)
		await wait(0.4)
		var goc: Vector3 = m.player.global_position
		var n0: Vector3 = n.global_position
		var gan: float = 99.0
		var t: float = 0.0
		while t < 6.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			var p: Vector3 = m.player.global_position
			day_max = maxf(day_max, Vector2(p.x - goc.x, p.z - goc.z).length())
			gan = minf(gan, Vector2(p.x - n.global_position.x, p.z - n.global_position.z).length())
		var dich: float = Vector2(m.player.global_position.x - goc.x, m.player.global_position.z - goc.z).length()
		if dich > 0.05:
			bi_day += 1
		var di: float = Vector2(n.global_position.x - n0.x, n.global_position.z - n0.z).length()
		if di > 3.0:
			qua_duoc += 1
		print("thu %d: nhan vat chinh dich %.3f m, gan nhat %.2f m, nguoi di %.1f m" % [thu, dich, gan, di])
	print("KET QUA chan duong: %d lan thu, bi day %d, nguoi vong qua %d, dich toi da %.3f m" % [thu, bi_day, qua_duoc, day_max])
	# phố chạy 60 s: ai đang đi (không chờ / không trong quán) mà 15 s nhích chưa tới 1 m là kẹt
	m.player.teleport(m._m(120, 120) + Vector3(0, 0.9, 0), 0.0)
	var vet: Dictionary = {}
	var ket: Dictionary = {}
	var t2: float = 0.0
	var moc: float = 0.0
	while t2 < 60.0:
		await get_tree().process_frame
		t2 += get_process_delta_time()
		if t2 - moc < 15.0:
			continue
		moc = t2
		for wk in m.walkers:
			var n: Node3D = wk["node"]
			if not is_instance_valid(n):
				continue
			var k: int = n.get_instance_id()
			if vet.has(k) and n.visible and float(wk["wait"]) <= 0.0 and float(wk.get("noi_chuyen", 0.0)) <= 0.0:
				if n.global_position.distance_to(vet[k]) < 1.0:
					ket[k] = n.global_position
			vet[k] = n.global_position
	print("KET QUA pho: %d nguoi di, %d lan kẹt (>15 s dung yen giua duong): %s" % [m.walkers.size(), ket.size(), str(ket.values())])
	get_tree().quit()
