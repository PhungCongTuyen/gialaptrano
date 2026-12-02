extends Node
## Kiểm tra: gương, cổ áo khi cúi, vợ về (đi từ cửa vào), chủ nợ đối mặt, bước lên đống gạch.
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m

func giu(key: Key, on: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.pressed = on
	Input.parse_input_event(ev)

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(1.0)
	var pl = m.player
	# --- vợ về
	m._day1_wife_home()
	for i in 5:
		await wait(0.9)
		shot("s1_vo_ve_%d" % i)
	m._day1_knock()
	await wait(0.4)
	shot("s2_dap_cua_0")
	await wait(1.2)
	shot("s2_dap_cua_1")
	# --- chủ nợ
	m.hud.hide_menu()
	m._day1_door_mid()
	await wait(1.5)
	shot("s3_chu_no")
	m.hud.hide_menu()
	m.hud.visible = false
	# --- gương
	m._enter_room(false)
	await wait(0.5)
	m.hud.hide_menu()
	for w in m.wives:
		(w as Node3D).visible = false
	pl.teleport(m.OLD_ORIGIN + Vector3(-0.85, 1.0, 1.25), PI)
	pl.set_pitch(0.0)
	await wait(0.8)
	shot("s4_guong")
	pl.teleport(m.OLD_ORIGIN + Vector3(-1.3, 1.0, 1.0), PI - 0.5)
	await wait(0.5)
	shot("s4_guong_cheo")
	# --- cúi nhìn cổ áo
	pl.set_pitch(-1.25)
	await wait(0.5)
	shot("s5_cui_co_ao")
	# --- đống gạch
	m._exit_room()
	m.game_live = false
	await wait(0.5)
	var pile: Node3D = null
	for b in m.town.find_children("*", "StaticBody3D", true, false):
		if b.has_meta("model") and str(b.get_meta("model")).begins_with("gach_"):
			pile = b
			break
	if pile != null:
		var pp: Vector3 = pile.global_position
		var start: Vector3 = pp + Vector3(1.6, 0, 0)
		pl.teleport(Vector3(start.x, 0.9, start.z), PI / 2.0)   # nhìn về -X (về phía đống gạch)
		pl.set_pitch(-0.5)
		await wait(0.5)
		shot("s6_gach_truoc")
		var y0: float = pl.global_position.y
		var ymax: float = y0
		giu(KEY_W, true)
		var t: float = 0.0
		var chup: bool = false
		while t < 2.6:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			ymax = maxf(ymax, pl.global_position.y)
			if not chup and pl.global_position.y > y0 + 0.08:
				chup = true
				shot("s6_gach_tren")
		giu(KEY_W, false)
		print("GACH: đống gạch ở %s, cao nhất nhân vật lên %.3f m, đi được %.2f m" % [str(pp), ymax - y0, Vector2(pl.global_position.x - start.x, pl.global_position.z - start.z).length()])
	get_tree().quit()
