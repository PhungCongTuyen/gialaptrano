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
	m._intro_cho_ngoi()
	print("ghe co the bam: ", m.boss_ghe.get_meta("interact", ""))
	# đứng sau lưng ghế rồi bấm E: phải đi vòng qua hông ghế tới trước mặt ghế, không xuyên ghế
	m.player.teleport(m.BOSS_ORIGIN + m.GHE_KHACH + Vector3(0.1, 1.0, 1.0), 0.0)
	await get_tree().create_timer(0.3).timeout
	m.player._look_at_point(m.BOSS_ORIGIN + m.GHE_KHACH + Vector3(0, 0.45, 0), 0.2)
	await get_tree().create_timer(0.5).timeout
	print("tro vao ghe: target=", m.player.target, " vien=", m._vien_t)
	shot("vien_ghe")
	m._on_interact(m.boss_ghe)
	var xa_ghe: float = 99.0
	var ghe_p: Vector3 = m.BOSS_ORIGIN + m.GHE_KHACH
	var yaw_truoc: float = m.player.rotation.y
	var dao_chieu: int = 0
	var chieu: float = 0.0
	for i in 40:
		await get_tree().create_timer(0.1).timeout
		var dy: float = wrapf(m.player.rotation.y - yaw_truoc, -PI, PI)
		yaw_truoc = m.player.rotation.y
		if absf(dy) > 0.002:
			if chieu != 0.0 and signf(dy) != chieu:
				dao_chieu += 1
			chieu = signf(dy)
		if not m.player.seated:
			xa_ghe = minf(xa_ghe, Vector2(m.player.global_position.x - ghe_p.x, m.player.global_position.z - ghe_p.z).length())
		if i == 12:
			await cam(m, Vector3(1.8, 1.6, 1.4), Vector3(0.5, 0.6, 0.1), "dg_ngoi_dang_di")
	print("di toi ghe: gan tam ghe nhat (luc chua ngoi) %.2f m, da ngoi=%s, camera doi chieu xoay %d lan" % [xa_ghe, m.player.seated, dao_chieu])
	await cam(m, Vector3(1.8, 1.6, 1.4), Vector3(0.5, 0.6, 0.1), "dg_ngoi_xong")
	m.hud.hide_menu()
	# đang ngồi bấm E (không nhắm vào gì) -> đứng dậy; bấm E vào ghế -> ngồi lại (giám đốc không nói lại từ đầu)
	m.player.target = null
	m.player.stand_requested.emit()
	await get_tree().create_timer(1.2).timeout
	print("bam E de dung: ngoi=%s, ghe bam lai duoc=%s" % [m.player.seated, m.boss_ghe.get_meta("interact", "")])
	m._on_interact(m.boss_ghe)
	await get_tree().create_timer(3.0).timeout
	print("ngoi lai: ngoi=%s" % m.player.seated)
	m.hud.hide_menu()
	await get_tree().create_timer(0.5).timeout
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
	var t_f: int = Time.get_ticks_msec()
	m._intro_boss_4()
	print("  goi _intro_boss_4 mat %d ms" % (Time.get_ticks_msec() - t_f))
	var khung_max: float = 0.0
	var tk: int = Time.get_ticks_msec()
	var da: Array = [false, false]
	while Time.get_ticks_msec() - t_f < 4200:
		await get_tree().process_frame
		khung_max = maxf(khung_max, Time.get_ticks_msec() - tk)
		if Time.get_ticks_msec() - tk > 40:
			print("  khung cham: luc %d ms, mat %d ms" % [tk - t_f, Time.get_ticks_msec() - tk])
		tk = Time.get_ticks_msec()
		if not da[0] and Time.get_ticks_msec() - t_f > 1150:
			da[0] = true
			shot("dg1_voi_giay")
			print("giay luc nhon: tam giay y=%.3f (mat da 0.763)" % m.boss_paper.global_position.y)
		if not da[1] and Time.get_ticks_msec() - t_f > 1900:
			da[1] = true
			shot("dg2_nhac_giay")
	print("dua giay: khung hinh lau nhat %d ms trong 4 s dau; ngoi=%s" % [khung_max, m.player.seated])
	shot("dg3_chia_giay")
	var skb: Skeleton3D = m.boss_npc.find_children("*", "Skeleton3D", true, false)[0]
	var kep: Vector3 = (skb.global_transform * skb.get_bone_global_pose(skb.find_bone("thumb_03_r")).origin + skb.global_transform * skb.get_bone_global_pose(skb.find_bone("index_02_r")).origin) * 0.5
	print("giay gan vao: ", m.boss_paper.get_parent().name, "  tam giay cach ke ngon: %.3f m" % m.boss_paper.global_position.distance_to(kep))
	await cam(m, Vector3(0.6, 1.25, -1.0), Vector3(-0.1, 1.0, -1.85), "dg3b_can_tay")
	await cam(m, Vector3(1.3, 1.2, -0.9), Vector3(0.0, 0.9, -1.7), "dg4_nghieng")
	await cam(m, Vector3(0.12, 1.3, -1.95), Vector3(-0.06, 0.95, -1.55), "dg4b_mat_giam_doc")   # nhìn từ mắt giám đốc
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
	for k in 3:
		m.player._look_at_point(m.boss_paper.global_position, 0.25)
		await get_tree().create_timer(0.4).timeout
	shot("dg5b_dung_gan")
	var skc: Skeleton3D = m.boss_npc.find_children("*", "Skeleton3D", true, false)[0]
	var P = func(b: String) -> Vector3:
		return skc.global_transform * skc.get_bone_global_pose(skc.find_bone(b)).origin
	var cai_dau: Vector3 = P.call("thumb_03_r") + (P.call("thumb_03_r") - P.call("thumb_02_r")) * 0.9
	var tro_dau: Vector3 = P.call("index_03_r") + (P.call("index_03_r") - P.call("index_02_r")) * 0.9
	print("kep: dau ngon cai - dot giua ngon tro %.3f m, dau cai - dau tro %.3f m, dau cai - mat giay %.3f m, ngon tro - mat giay %.3f m" % [cai_dau.distance_to(P.call("index_03_r")), cai_dau.distance_to(tro_dau),
		absf((cai_dau - m.boss_paper.global_position).dot(m.boss_paper.global_transform.basis.y.normalized())), absf((P.call("index_03_r") - m.boss_paper.global_position).dot(m.boss_paper.global_transform.basis.y.normalized()))])
	m._dat_vien(m.boss_paper, true)
	await get_tree().create_timer(0.1).timeout
	shot("vien_giay")
	m._dat_vien(m.boss_paper, false)
	print("tro vao giay: target=", m.player.target, " vien=", m._vien_t, " khoa=", m.player.locked, " menu=", m.hud.menu_open, " fading=", m.hud.fading, " ray=", m.player.ray.get_collider(), " cha=", (m.player.ray.get_collider() as Node).get_parent().name if m.player.ray.get_collider() else "", " meta=", (m.player.ray.get_collider() as Node).get_meta_list() if m.player.ray.get_collider() else [], " diem=", m.player.ray.get_collision_point(), " giay_o=", m.boss_paper.global_position, " cam=", m.player.cam.global_position, " giay=", m.boss_paper, " layer=", m.boss_paper.collision_layer)
	m._intro_take_paper(m.boss_paper)
	await get_tree().create_timer(0.5).timeout
	shot("dg6_dang_cam")
	await get_tree().create_timer(1.5).timeout
	shot("dg7_da_cam")
	get_tree().quit()
