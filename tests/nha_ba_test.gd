extends Node
## Vào nhà bà Năm: đi bộ từ vỉa hè qua cửa xếp vào phòng khách, nói chuyện với bà, lên cầu thang -> bà gọi xuống,
## về chân cầu thang; 20h đóng cửa: không vào được. Ảnh ở _tam/shots/nha_ba/ (hoặc /tmp/shots/nha_ba).
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/nha_ba/")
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

func _ready() -> void:
	g = GameState
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	var cho: float = 0.0
	while (m.hud.fading or not m.intro_trong_nha) and cho < 30.0:     # đợi vào intro xong (máy chậm) rồi mới bỏ qua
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
	gio(10.0)
	await wait(1.0)
	print("trang thai: paused=", get_tree().paused, " in_room=", m.in_room, " fading=", m.hud.fading, " menu=", m.hud.menu_open, " intro=", m.intro_trong_nha, " locked=", m.player.locked)
	var n: Node3D = m.nha_ba["node"]
	# 1) từ vỉa hè đi thẳng vào nhà
	m.player.teleport(n.to_global(Vector3(0.4, 0.0, 2.2)) + Vector3(0, 0.9, 0), m._yaw_nha_ba(true))
	await wait(0.4)
	await shot("1_truoc_cua")
	phim(KEY_S, true)
	await wait(0.1)
	phim(KEY_S, false)
	await wait(0.2)
	print("sau teleport: ", m._vi_tri_nha_ba(), " in_room=", m.in_room, " locked=", m.player.locked, " menu=", m.hud.menu_open)
	await di(5.0)
	print("vi tri sau khi vao: ", m._vi_tri_nha_ba(), " trong nha=", m._trong_nha_ba())
	for i in m.player.get_slide_collision_count():
		var c: KinematicCollision3D = m.player.get_slide_collision(i)
		var o = c.get_collider()
		print("  cham: ", o, " ", o.name if o else "", " meta=", o.get_meta_list() if o else [], " pos=", n.to_local(c.get_position()), " normal=", c.get_normal())
	var col: KinematicCollision3D = KinematicCollision3D.new()
	var fwd: Vector3 = -m.player.global_basis.z * 0.3
	if m.player.test_move(m.player.global_transform, fwd, col):
		var o2 = col.get_collider()
		print("  chan boi: ", o2, " parent=", o2.get_parent().name if o2 else "", " meta=", o2.get_meta_list() if o2 else [], " diem=", n.to_local(col.get_position()), " normal=", col.get_normal())
	await shot("2_trong_phong_khach")
	# nhìn về phía bà + cầu thang
	m.player.face(m._yaw_nha_ba(true) + 0.6)
	await wait(0.3)
	await shot("3_nhin_ba_va_tivi")
	m.player.face(m._yaw_nha_ba(true) - 0.5)
	await wait(0.3)
	await shot("4_nhin_cau_thang")
	m.player.face(m._yaw_nha_ba(true) + 1.2)
	await wait(0.3)
	# tivi + quạt cận cảnh
	var d_tv: Vector3 = n.global_basis * Vector3(1, 0, 0)
	m.player.teleport(n.to_global(Vector3(-0.1, 0.0, -1.3)) + Vector3(0, 0.9, 0), atan2(-d_tv.x, -d_tv.z))
	m.player.set_pitch(-0.12)
	await wait(1.0)
	await shot("4b_tivi")
	var vp: SubViewport = m.nha_ba["tv_vp"]
	vp.get_texture().get_image().save_png(_dir() + "4b_tv_vp.png")
	print("tv vp mode=", vp.render_target_update_mode, " size=", vp.size, " ct=", m.nha_ba["tv_ct"].size)
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		for i in (mi as MeshInstance3D).mesh.get_surface_count():
			var mt: Material = (mi as MeshInstance3D).mesh.surface_get_material(i)
			if mt != null and mt.resource_name == "ManHinhTV":
				var ov = (mi as MeshInstance3D).get_surface_override_material(i)
				print("tv surface override la tv_mat: ", ov == m.nha_ba["tv_mat"], " mesh=", mi.name, " aabb=", (mi as MeshInstance3D).get_aabb())
				var arr: Array = (mi as MeshInstance3D).mesh.surface_get_arrays(i)
				print("tv normals: ", (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).slice(0, 2), " uv: ", (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).slice(0, 4), " verts: ", (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).slice(0, 4))
	await wait(3.0)
	await shot("4c_tivi_sau")
	var d_q: Vector3 = n.global_basis * Vector3(0.2, 0, -1.0).normalized()
	m.player.teleport(n.to_global(Vector3(-0.35, 0.0, -0.9)) + Vector3(0, 0.9, 0), atan2(-d_q.x, -d_q.z))
	await wait(0.6)
	await shot("4d_quat")
	await wait(0.7)
	await shot("4e_quat_sau")
	print("quat toc=", m.nha_ba.get("quat_toc"), " dau yaw=", (m.nha_ba["quat_dau"] as Node3D).rotation.y)
	print("target: ", m.player.target, " label=", m.player.target.get_meta("label", "") if is_instance_valid(m.player.target) else "")
	# 2) từ chân cầu thang đi lên
	m.player.teleport(n.to_global(Vector3(1.3, 0.0, -2.0)) + Vector3(0, 0.9, 0), m._yaw_nha_ba(true))
	await wait(0.3)
	await shot("5_chan_cau_thang")
	phim(KEY_W, true)
	var t: float = 0.0
	var chup: bool = false
	while t < 6.0 and not m.hud.menu_open:
		await wait(0.1)
		t += 0.1
		var b: Vector3 = m._vi_tri_nha_ba()
		if int(t * 10) % 5 == 0:
			print("len: t=%.1f  y=%.2f  z=%.2f" % [t, b.y, b.z])
		if not chup and b.z > 1.2:
			chup = true
			await shot("6_dang_len")
	phim(KEY_W, false)
	print("menu sau khi len: ", m.hud.menu_open, " vi tri: ", m._vi_tri_nha_ba())
	await wait(0.3)
	await shot("7_ba_goi_xuong")
	m.hud._sub_advance()
	await wait(0.4)
	print("sau khi bà gọi: ", m._vi_tri_nha_ba())
	await shot("8_ve_chan_cau_thang")
	# nhìn lên chiếu nghỉ từ giữa cầu thang
	m.player.teleport(n.to_global(Vector3(1.3, 1.6, -4.3)) + Vector3(0, 0.9, 0), m._yaw_nha_ba(true))
	m.player.set_pitch(0.25)
	m._cau_thang_cho = 30.0
	await wait(0.4)
	await shot("9_nhin_len_chieu_nghi")
	# 3) 20h đóng cửa: đang trong nhà thì ra ngoài; cửa xếp chặn
	m.player.teleport(n.to_global(Vector3(-0.2, 0.0, -2.5)) + Vector3(0, 0.9, 0), m._yaw_nha_ba(false))
	await wait(0.3)
	gio(20.05)
	m._cap_nhat_nha_ba(20)
	await wait(0.5)
	print("20h: trong nha=", m._trong_nha_ba(), " menu=", m.hud.menu_open)
	await shot("10_dong_cua")
	m.hud.hide_menu()
	m.player.teleport(n.to_global(Vector3(0.4, 0.0, 2.2)) + Vector3(0, 0.9, 0), m._yaw_nha_ba(true))
	await wait(0.3)
	await di(5.0)
	print("20h di vao: ", m._vi_tri_nha_ba(), " trong nha=", m._trong_nha_ba())
	print("XONG")
	get_tree().quit()
