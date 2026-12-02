extends Node
## Thân thể nhân vật chính: góc thứ nhất cúi xuống, góc ngoài nhìn cả người (đứng / đi / chạy / ngồi / xổm), so chiều cao.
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
var cam: Camera3D

func cam_at(pos: Vector3, at: Vector3, fov: float = 50.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func mat_cao(tag: String) -> void:
	var pl = m.player
	for sk in pl.than_bong.find_children("*", "Skeleton3D", true, false):
		var s: Skeleton3D = sk
		var h: int = s.find_bone("head")
		var p: Vector3 = s.global_transform * s.get_bone_global_pose(h).origin
		var san: float = pl.global_position.y - pl.STAND_Y
		print("CAO %s: gốc đầu %.3f m (mắt ~%.3f), camera %.3f m" % [tag, p.y - san, p.y - san + 0.1, pl.cam.global_position.y - san])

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
	m.hud.visible = false
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	await wait(1.0)
	var pl = m.player
	for mi in pl.than.find_children("*", "MeshInstance3D", true, false):
		print("MESH ", mi.name, " visible=", mi.visible, " aabb=", (mi as MeshInstance3D).mesh.get_aabb().size)
	var p0: Vector3 = pl.global_position
	for nd in [pl.than, pl.than_bong]:
		for sk in nd.find_children("*", "Skeleton3D", true, false):
			var s2: Skeleton3D = sk
			print("CAONV player %s: đầu %.3f, chân %.3f" % [nd.name, (s2.global_transform * s2.get_bone_global_pose(s2.find_bone("head")).origin).y, (s2.global_transform * s2.get_bone_global_pose(s2.find_bone("foot_l")).origin).y])
	for wk in m.walkers:
		var nd2: Node3D = wk["node"]
		for sk in nd2.find_children("*", "Skeleton3D", true, false):
			var s3: Skeleton3D = sk
			var hy: float = (s3.global_transform * s3.get_bone_global_pose(s3.find_bone("head")).origin).y
			var fy: float = (s3.global_transform * s3.get_bone_global_pose(s3.find_bone("foot_l")).origin).y
			print("CAONV %s: đầu-chân %.3f (đầu %.3f, sàn %.3f)" % [sk.get_parent().get_parent().scene_file_path if sk.get_parent().get_parent() else "?", hy - fy, hy, nd2.global_position.y])
	# góc thứ nhất: nhìn thẳng, cúi xuống
	pl.set_pitch(0.0)
	await wait(0.5)
	shot("than1_nhin_thang")
	pl.set_pitch(-1.1)
	await wait(0.5)
	shot("than2_cui_xuong")
	mat_cao("dung")
	# đi bộ khi cúi nhìn
	pl.velocity = Vector3.ZERO
	pl.set_physics_process(false)
	pl._cap_nhat_than(1.4)
	await wait(0.45)
	pl.set_pitch(-0.75)
	await wait(0.3)
	shot("than3_di_cui")
	# ngồi ghế, nhìn xuống (góc thứ nhất)
	pl.seated = true
	pl._cap_nhat_than(0.0)
	pl.cam.position.y = pl.SEAT_CAM_Y
	pl.set_pitch(-0.9)
	await wait(0.7)
	shot("than3b_ngoi_cui")
	pl.seated = false
	pl.cam.position.y = 0.7
	pl._cap_nhat_than(0.0)
	await wait(0.4)
	# góc ngoài: hiện bản đổ bóng (đủ đầu, tay) để nhìn cả người
	pl.than.visible = false
	for g in pl.than_bong.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	pl.viewmodel.visible = false
	var f: Vector3 = -pl.global_transform.basis.z
	var r: Vector3 = pl.global_transform.basis.x
	for a in [["dung", 0.0], ["di_bo", 1.4], ["chay", 3.2]]:
		pl._cap_nhat_than(a[1])
		await wait(0.6)
		mat_cao(a[0])
		cam_at(p0 + r * 3.2 + f * 1.2 + Vector3(0, 0.3, 0), p0 + Vector3(0, -0.1, 0))
		await wait(0.1)
		shot("than4_ngoai_" + a[0])
		cam.current = false
		pl.cam.current = true
	pl.crouching = true
	pl._cap_nhat_than(0.0)
	await wait(0.6)
	mat_cao("ngoi_xom")
	cam_at(p0 + r * 3.0 + f * 1.0 + Vector3(0, 0.2, 0), p0 + Vector3(0, -0.4, 0))
	await wait(0.1)
	shot("than5_ngoi_xom")
	pl.crouching = false
	pl.seated = true
	pl._cap_nhat_than(0.0)
	await wait(0.6)
	mat_cao("ngoi_yen")
	shot("than6_ngoi_ngoai")
	pl.seated = false
	pl._cap_nhat_than(0.0)
	# đứng cạnh người đi đường để so chiều cao
	var gan: Node3D = null
	for wk in m.walkers:
		gan = wk["node"]
		break
	if gan != null:
		m.walkers.clear()
		gan.global_position = p0 + r * 0.9 + Vector3(0, gan.global_position.y - p0.y, 0)
		gan.rotation.y = pl.rotation.y
		await wait(0.5)
		cam_at(p0 + f * 3.5 + Vector3(0, 0.0, 0), p0 + r * 0.45 + Vector3(0, -0.1, 0))
		await wait(0.1)
		shot("than7_so_cao")
	get_tree().quit()
