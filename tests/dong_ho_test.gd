extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/dong_ho/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/dong_ho/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

var m
var g

func gio(h: float) -> void:
	GameState.minutes = h * 60.0
	m._apply_time()
	m._update_world_force()

func phim(k: Key, bam: bool) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = bam
	Input.parse_input_event(e)

func di(giay: float) -> void:
	phim(KEY_W, true)
	var t: float = 0.0
	while t < giay:
		await wait(0.25)
		t += 0.25
		if false: print("   di: ", m._vi_tri_nha_ba(), " locked=", m.player.locked, " busy=", m.player.busy, " seated=", m.player.seated, " W=", Input.is_physical_key_pressed(KEY_W))
	phim(KEY_W, false)
	await wait(0.2)


var n: Node3D

## đứng ở điểm Blender (x, y) nhìn về điểm Blender (tx, ty, tz)
func nhin(x: float, y: float, tx: float, ty: float, tz: float, z: float = 0.0) -> void:
	var p: Vector3 = n.to_global(Vector3(x, z, -y))
	var t: Vector3 = n.to_global(Vector3(tx, tz, -ty))
	var d: Vector3 = t - (p + Vector3(0, 1.6, 0))
	m.player.teleport(p + Vector3(0, 0.9, 0), atan2(-d.x, -d.z))
	m.player.set_pitch(atan2(d.y, Vector2(d.x, d.z).length()))
	await wait(0.5)

func ba() -> String:
	for gr in m.groups:
		for x in gr:
			if is_instance_valid(x) and str((x as Node).get_meta("cu_dan", "")) == "nam":
				return "%s @ %s" % [(x as Node).get_meta("don_vi", ""), n.to_local((x as Node3D).global_position)]
	for wk in m.walkers:
		if str(wk.get("id", "")) == "nam":
			return "di bo @ %s" % n.to_local((wk["node"] as Node3D).global_position)
	return "khong thay"

func _ready() -> void:
	g = GameState
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	var cho: float = 0.0
	while (m.hud.fading or not m.intro_trong_nha) and cho < 30.0:
		await wait(0.2)
		cho += 0.2
	await wait(0.5)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m._exit_room()
	m.game_live = true
	g.day = 12
	g.hunger = 90.0
	g.thirst = 90.0
	n = m.nha_ba["node"]
	m.player.face(m._yaw_nha_ba(false))
	gio(10.0 + 10.0 / 60.0)
	await wait(1.0)
	await nhin(-0.6, 3.9, -1.75, 3.85, 1.95)
	await shot("1_ngay12_10h10")
	print("ngay 12: ", g.ngay_duong(), " am ", g.ngay_am(), " clock ", g.clock_str())
	g.day = 13
	gio(13.0 + 25.0 / 60.0)
	await wait(1.0)
	await nhin(-0.6, 3.9, -1.75, 3.85, 1.95)
	await shot("2_ngay13_13h25")
	print("ngay 13: ", g.ngay_duong(), " am ", g.ngay_am(), " clock ", g.clock_str())
	g.day = 20
	gio(18.75)
	await wait(1.0)
	await nhin(-0.6, 3.9, -1.75, 3.85, 1.95)
	await shot("3_ngay20_18h45")
	print("ngay 20: ", g.ngay_duong(), " clock ", g.clock_str())
	print("XONG")
	get_tree().quit()
