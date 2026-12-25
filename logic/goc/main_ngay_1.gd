# ---------------------------------------------------------------------- NGÀY 1
# Độc thoại về khoản nợ -> chuyển cảnh đến máy tính ở góc phòng -> quyết định
# ở nhà lướt web tìm việc vặt -> hiện giao diện chơi, thẻ "NGÀY 1", bắt đầu chơi bình thường.

func _day1_opening() -> void:
	hud.show_panels(false)
	for w in wives:
		(w as Node3D).visible = false
	_say("Tôi (độc thoại)", "Bị đuổi việc rồi... Phải làm gì để trả hết số nợ này đây?", _day1_to_pc, "day1_01")


func _day1_to_pc() -> void:
	hud.transition(_day1_at_pc, 0.8)


func _day1_at_pc() -> void:
	var origin: Vector3 = NEW_ORIGIN if GameState.new_house else OLD_ORIGIN
	var sz: Vector3 = NEW_SIZE if GameState.new_house else OLD_SIZE
	if not GameState.new_house and pt_root != null:
		player.teleport(_pt_g(Vector3(0.85, 1.0, 0.4)), _pt_yaw(-PI / 2.0))     # trước bàn máy (tường bên trái)
	else:
		player.teleport(origin + Vector3(sz.x / 2.0 - 1.2, 1.0, -sz.z / 2.0 + 2.0), 0.0)
	player.set_pitch(-0.3)
	_say("Tôi (độc thoại)", "Chắc mình ở nhà lướt web để tìm việc vặt trong lúc tìm công việc mới vậy.", _day1_begin, "day1_02b")


func _day1_begin() -> void:
	hud.transition(_day1_wife_home, 0.8)


## Vợ đi làm về: đứng ngoài mở cửa, bước vào, quay lại khép cửa, đi tới đứng trước mặt (cách ~1,5 m) rồi mới nói
func _day1_wife_home() -> void:
	var w: Node3D = wives[0]
	var d: float = OLD_SIZE.z
	player.teleport(_pt_g(Vector3(-0.2, 1.0, 0.4)), _pt_yaw(PI))      # giữa phòng, nhìn ra cửa
	player.set_pitch(-0.05)
	var co_cua: bool = not cua_tro.is_empty()
	if co_cua:
		cua_tro["mo"] = false
		(cua_tro["node"] as Node3D).rotation.y = 0.0
	w.visible = true
	w.position = Vector3(-0.55, 0.8, d / 2.0 + 0.75 if co_cua else d / 2.0 - 0.45)     # đứng ngoài bậc cửa
	w.rotation = Vector3.ZERO      # mặt hướng vào phòng (-Z)
	var npc = w.get_meta("npc") if w.has_meta("npc") else null
	_npc_nhin(npc, false)
	var vao_noi: Callable = func():
		_npc_di(w, [Vector3(-0.45, 0.8, 1.7), Vector3(-0.3, 0.8, 1.25)], 1.05, func():
			_npc_quay_ve(w, player.global_position)
			_npc_nhin(npc, true)
			_say("Vợ", "Tiền nhà tháng này sắp phải đóng rồi, mà giờ không có tiền thì chúng mình làm sao đây?", _day1_knock, "day1_03"))
	if not co_cua:
		vao_noi.call()
		return
	await get_tree().create_timer(0.5).timeout
	cua_tro["mo"] = true                      # vợ đẩy cửa vào
	await get_tree().create_timer(0.7).timeout
	_npc_di(w, [Vector3(-0.5, 0.8, d / 2.0 - 0.75)], 1.0, func():
		# quay lại khép cửa sau lưng
		_npc_quay_ve(w, _pt_g(Vector3(-0.55, 1.0, d / 2.0 + 1.0)))
		await get_tree().create_timer(0.5).timeout
		cua_tro["mo"] = false
		await get_tree().create_timer(0.8).timeout
		vao_noi.call())


## Có người đập cửa: vợ giật mình quay ra cửa, lùi sang một bên; mình cũng nhìn ra cửa
func _day1_knock() -> void:
	var w: Node3D = wives[0]
	hud.play_sfx("res://sfx/knock.wav")
	_npc_nhin(w.get_meta("npc") if w.has_meta("npc") else null, false)
	var cua: Vector3 = _pt_g(Vector3(-0.55, 1.5, OLD_SIZE.z / 2.0))
	_npc_di(w, [Vector3(0.35, 0.8, 1.4)], 1.2, func(): _npc_quay_ve(w, cua))
	player._look_at_point(cua, 0.6)
	_say("Tôi (nghĩ thầm)", "Ai mà đập cửa mạnh thế này?", _day1_door, "day1_04")


## NPC (thân StaticBody có meta "npc") tự đi qua các điểm (toạ độ trong node cha), quay mặt theo hướng đi.
func _npc_di(n: Node3D, pts: Array, speed: float = 1.1, cb: Callable = Callable()) -> void:
	if n.has_meta("di_tw"):
		var old: Tween = n.get_meta("di_tw")
		if old != null and old.is_valid():
			old.kill()
	var tw: Tween = create_tween()
	n.set_meta("di_tw", tw)
	var cur: Vector3 = n.position
	var yaw: float = n.rotation.y
	_walk_anim(n, true, speed)
	var mx: bool = n.has_meta("anim_map")
	for p in pts:
		var q: Vector3 = p
		var dv: Vector3 = q - cur
		var want: float = atan2(-dv.x, -dv.z)
		var goc: float = wrapf(want - yaw, -PI, PI)
		var to_yaw: float = yaw + goc
		if mx:
			# người có động tác Mixamo: bước chân tại chỗ khi đổi hướng (góc càng lớn quay càng lâu),
			# lên / xuống cầu thang thì đổi sang động tác bước bậc
			var buoc: String = "mx/len_thang" if dv.y > 0.3 else ("mx/xuong_thang" if dv.y < -0.3 else "")
			# rẽ: góc lớn (> 130°) dùng bước quay ngược khi đang đi, góc vừa dùng bước rẽ trái / phải,
			# thời gian xoay theo độ dài động tác để chân bước khớp với thân
			var re: String = ""
			var t_re: float = maxf(0.25, absf(goc) / 2.4)
			if absf(goc) > 2.3:
				re = "mx/quay_lai_di"
			elif absf(goc) > 0.6:
				re = "mx/re_trai" if goc > 0.0 else "mx/re_phai"
			var ap_n: AnimationPlayer = null
			if n.has_meta("npc") and (n.get_meta("npc") as Node3D).has_meta("anim"):
				ap_n = (n.get_meta("npc") as Node3D).get_meta("anim")
			if re != "" and ap_n != null and ap_n.has_animation(re):
				var dai: float = ap_n.get_animation(re).length
				t_re = clampf(dai * (absf(goc) / (PI if re == "mx/quay_lai_di" else PI / 2.0)), 0.5, dai * 1.3)
			else:
				re = ""
			var re_c: String = re
			tw.tween_callback(func():
				var m: Dictionary = n.get_meta("anim_map", {})
				m["di_bo"] = re_c if re_c != "" else str(m.get("di_bo_goc", m.get("di_bo", "")))
				n.set_meta("anim_map", m)
				_walk_anim(n, true, speed))
			tw.tween_property(n, "rotation:y", to_yaw, t_re).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func():
				var m2: Dictionary = n.get_meta("anim_map", {})
				m2["di_bo"] = buoc if buoc != "" else str(m2.get("di_bo_goc", ""))
				n.set_meta("anim_map", m2)
				_walk_anim(n, true, speed))
		else:
			tw.tween_property(n, "rotation:y", to_yaw, 0.3).set_trans(Tween.TRANS_SINE)
		tw.tween_property(n, "position", q, (Vector2(dv.x, dv.z).length() + absf(dv.y) * 0.6) / speed)
		cur = q
		yaw = to_yaw
	tw.tween_callback(func():
		_walk_anim(n, false)
		if cb.is_valid():
			cb.call())


## Quay thân NPC (mặt nhìn về -Z khi yaw = 0) về phía một điểm thế giới, xoay mượt.
func _npc_quay_ve(n: Node3D, p: Vector3) -> void:
	var dv: Vector3 = p - n.global_position
	var want: float = atan2(-dv.x, -dv.z) - (n.get_parent() as Node3D).global_rotation.y
	var tw: Tween = create_tween()
	tw.tween_property(n, "rotation:y", n.rotation.y + wrapf(want - n.rotation.y, -PI, PI), 0.45).set_trans(Tween.TRANS_SINE)


func _day1_door() -> void:
	hud.transition(_day1_door_mid, 0.6)


func _day1_door_mid() -> void:
	var spot: Dictionary = door_spots["door_old"]
	if not cua_tro.is_empty() and not GameState.new_house:
		cua_tro["mo"] = true
	player.teleport(spot["pos"], float(spot["yaw"]))
	player.set_pitch(0.02)
	_chu_no_doi_dien()
	_say("Chủ nợ", "Còn 2 tháng nữa phải đóng hết số tiền 100 triệu. Lo mà trả đi, không thì mày và vợ mày tới công chuyện với tao.", _day1_reply, "day1_05")


## Chủ nợ đứng chắn trước mặt (cách ~1,2 m), mặt hằm hằm nhìn thẳng vào mình, tay chỉ thẳng mặt.
func _chu_no_doi_dien() -> void:
	var f: Vector3 = -player.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var p: Vector3 = player.global_position + f * 1.2
	creditor_npc.global_position = Vector3(p.x, 0.8, p.z)
	var dv: Vector3 = player.global_position - creditor_npc.global_position
	creditor_npc.rotation.y = atan2(-dv.x, -dv.z)
	creditor_npc.visible = true
	for c in creditor_npc.get_children():
		if c is Label3D:
			(c as Label3D).visible = false   # đang đối mặt: không cần bảng tên lơ lửng
	var o: Node3D = creditor_npc.get_meta("npc") if creditor_npc.has_meta("npc") else null
	if o == null:
		return
	_npc_nhin(o, true)
	creditor_npc.set_meta("idle_anim", "dung_noi")
	_npc_play(o, "dung_noi", 0.3)
	if not o.has_meta("mat"):
		# nhíu mày, mắt híp gườm gườm, môi mím trễ xuống, nhếch môi trên (hằm hằm)
		_npc_face(o, "Chủ nợ", {"browDownLeft": 1.0, "browDownRight": 1.0, "eyeSquintLeft": 0.5, "eyeSquintRight": 0.5,
			"mouthFrownLeft": 0.7, "mouthFrownRight": 0.7, "mouthPressLeft": 0.35, "mouthPressRight": 0.35,
			"mouthUpperUpLeft": 0.18, "cheekSquintLeft": 0.25, "cheekSquintRight": 0.15, "eyeWideLeft": 0.0})


func _day1_reply() -> void:
	var t: String = "Bạn trả lời thế nào?"
	hud.show_menu("Tôi", t, [
		{"label": "\"Em biết rồi, anh đi về đi, đừng đập nữa. Em sẽ trả đủ cho anh trong vòng 2 tháng.\"", "cb": _day1_polite},
		{"label": "\"Biến mẹ về đi, tao khắc trả, lèo nhèo.\"", "cb": _day1_rude}])


func _day1_polite() -> void:
	GameState.flags["creditor_polite"] = true
	_say("Chủ nợ", "Mày nên giữ lời hứa thì tốt hơn.", _day1_end, "day1_06")


func _day1_rude() -> void:
	GameState.flags["creditor_rude"] = true
	GameState.debt_total += GameState.RUDE_PENALTY
	GameState.danger = mini(100, GameState.danger + 10)
	GameState.changed.emit()
	_say("Chủ nợ", "Á à, mày thích thái độ với tao à? Nhớ đấy.", _day1_rude_notice, "day1_07")


func _day1_rude_notice() -> void:
	hud.show_menu("NỢ TĂNG", "Chủ nợ cộng thêm 10 triệu tiền lãi vì thái độ của bạn.\nTổng nợ bây giờ: %s." % GameState.fmt_money(GameState.debt_total), [{"label": "Tiếp tục", "cb": _day1_end}])


func _day1_end() -> void:
	hud.transition(_day1_begin_mid, 0.8)


func _day1_begin_mid() -> void:
	creditor_npc.visible = false
	_enter_room(false)
	hud.show_panels(true)
	hud.show_day_card(GameState.day, GameState.TOTAL_DAYS, GameState.ngay_duong() + "  ·  " + str(GameState.thoi_tiet()["ten"]))
	hud.set_hint("Q: đồng hồ  ·  E: tương tác  ·  Tab: túi đồ  ·  1-5: chọn đồ  ·  F: dùng  ·  Ngồi vào bàn máy tính để stream")
	get_tree().create_timer(12.0).timeout.connect(hud.set_hint.bind(""))
	game_live = true


func _start_day() -> void:
	_apply_time()
	_spawn_street_items()
	_enter_room(GameState.new_house)
	if GameState.day == 1:
		_day1_opening()
		return
	game_live = true


func _show_event(ev: Dictionary, head: String) -> void:
	var opts: Array = []