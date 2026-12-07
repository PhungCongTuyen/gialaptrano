extends Node
## Giám đốc cầm giấy nghỉ việc lên, chìa tay đưa; mình cầm lấy từ tay ông. Đo khe hở hai bàn tay lúc đặt hờ.
func _dir() -> String:
	if DirAccess.dir_exists_absolute("/tmp/shots"):
		return "/tmp/shots/"
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func cam(m, pos: Vector3, at: Vector3, n: String) -> void:
	var c: Camera3D = Camera3D.new()
	m.add_child(c)
	c.fov = 72
	c.global_position = m.BOSS_ORIGIN + pos
	c.look_at(m.BOSS_ORIGIN + at)
	c.current = true
	await get_tree().create_timer(0.4).timeout
	shot(n)
	c.queue_free()

func _ready() -> void:
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(2.0).timeout
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	await get_tree().create_timer(1.0).timeout
	m.hud.hide_menu()
	m._intro_boss_enter()
	await get_tree().create_timer(1.0).timeout
	m.hud.hide_menu()
	m._intro_boss_1()
	await get_tree().create_timer(2.0).timeout
	m.hud.hide_menu()
	m._intro_ngoi_xuong()
	await get_tree().create_timer(1.5).timeout
	# khe hở hai bàn tay (đặt hờ trên bàn) đo bằng xương
	var sk: Skeleton3D = m.boss_npc.find_children("*", "Skeleton3D", true, false)[0]
	var gan: float = 99.0
	for a in ["hand_l", "index_03_l", "middle_03_l", "thumb_03_l"]:
		for b in ["hand_r", "index_03_r", "middle_03_r", "thumb_03_r"]:
			var pa: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(a)).origin
			var pb: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin
			gan = minf(gan, pa.distance_to(pb))
	print("KHE HO hai ban tay (xuong gan nhat): %.3f m" % gan)
	await cam(m, Vector3(0.0, 1.05, -1.25), Vector3(0.0, 0.8, -2.0), "dg0_tay_dat_ho")
	m.hud.hide_menu()
	m._intro_boss_4()
	await get_tree().create_timer(0.9).timeout
	shot("dg1_voi_giay")
	await get_tree().create_timer(1.0).timeout
	shot("dg2_nhac_giay")
	await get_tree().create_timer(2.0).timeout
	shot("dg3_chia_giay")
	var skb: Skeleton3D = m.boss_npc.find_children("*", "Skeleton3D", true, false)[0]
	var kep: Vector3 = (skb.global_transform * skb.get_bone_global_pose(skb.find_bone("thumb_03_r")).origin + skb.global_transform * skb.get_bone_global_pose(skb.find_bone("index_02_r")).origin) * 0.5
	print("giay gan vao: ", m.boss_paper.get_parent().name, "  tam giay cach ke ngon: %.3f m" % m.boss_paper.global_position.distance_to(kep))
	await cam(m, Vector3(0.6, 1.25, -1.0), Vector3(-0.1, 1.0, -1.85), "dg3b_can_tay")
	await cam(m, Vector3(1.3, 1.2, -0.9), Vector3(0.0, 0.9, -1.7), "dg4_nghieng")
	await get_tree().create_timer(2.0).timeout
	shot("dg5_van_giu")
	m.hud.hide_menu()
	m._intro_paper_task()
	print("sau khi noi xong: ngoi=", m.player.seated, " khoa=", m.player.locked, " busy=", m.player.busy)
	# _intro_paper_task cho mình đứng dậy bước lên sát mép bàn; chụp giữa lúc đứng dậy để xem có giật không
	var y0: float = m.player.cam.global_position.y
	var nhay: float = 0.0
	var tr: Vector3 = m.player.global_position
	for i in 60:
		await get_tree().physics_frame
		var p2: Vector3 = m.player.global_position
		nhay = maxf(nhay, p2.distance_to(tr))
		tr = p2
	print("dung day: buoc lon nhat moi khung %.3f m, mat tu %.2f len %.2f" % [nhay, y0, m.player.cam.global_position.y])
	m.player._look_at_point(m.boss_paper.global_position, 0.4)
	await get_tree().create_timer(0.6).timeout
	shot("dg5b_dung_gan")
	m._intro_take_paper(m.boss_paper)
	await get_tree().create_timer(0.5).timeout
	shot("dg6_dang_cam")
	await get_tree().create_timer(1.5).timeout
	shot("dg7_da_cam")
	get_tree().quit()
