extends Node
## Thời tiết + trăng: in lịch 60 ngày, chụp trời nắng / âm u / mưa / giông, đêm trăng các pha, đo FPS khi mưa.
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

func cam_at(pos: Vector3, at: Vector3, fov: float = 60.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func gio(h: float) -> void:
	GameState.minutes = h * 60.0
	m._apply_time()
	m._update_world_force()

func tim_ngay(kieu: String) -> int:
	for d in range(1, 61):
		if GameState.thoi_tiet(d)["kieu"] == kieu:
			return d
	return -1

func dat(d: int, h: float) -> void:
	GameState.day = d
	gio(h)
	await wait(0.6)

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
	m._exit_room()
	await wait(1.0)
	var g = GameState
	var dem: Dictionary = {}
	for d in range(1, 61):
		var t: Dictionary = g.thoi_tiet(d)
		dem[t["kieu"]] = int(dem.get(t["kieu"], 0)) + 1
		print("LICH N%d %s am=%d pha=%.2f %s" % [d, g.ngay_duong(d), g.ngay_am(d), g.pha_trang(d, 21 * 60), t["kieu"]])
	print("DEM ", dem)
	var sp: Dictionary = m.door_spots["door_old"]
	var p: Vector3 = sp["pos"]
	var nhin: Vector3 = p + Vector3(8.0, 1.7, -14.0)
	var cam_p: Vector3 = p + Vector3(1.5, 1.7, 6.0)
	# ban ngày các kiểu trời
	for k in ["nang", "it_may", "nhieu_may"]:
		var d: int = tim_ngay(k)
		if d > 0:
			await dat(d, 10.5)
			cam_at(cam_p, cam_p + Vector3(2.0, 6.0, -10.0), 70)
			await wait(1.0)
			shot("tt_%s_n%d" % [k, d])
	# mưa: chọn ngày có đợt mưa, nhảy vào giữa đợt
	for k in ["mua_rao", "giong", "mua"]:
		var d2: int = tim_ngay(k)
		if d2 < 0:
			continue
		var dot: Array = g.thoi_tiet(d2)["mua"][0]
		await dat(d2, (float(dot[0]) + float(dot[1])) / 2.0 / 60.0)
		m.player.teleport(Vector3(p.x, p.y, p.z), float(sp["yaw"]))
		m.tt.uot = 1.0
		await wait(2.0)
		cam_at(cam_p, cam_p + Vector3(2.0, 1.0, -10.0), 70)
		m.player.cam.current = true
		await wait(1.5)
		print("MUA ", k, " cuong do=", m.tt.troi["mua"], " fps=", Engine.get_frames_per_second(), " sound=", m.tt.am_mua.playing, " db=", m.tt.am_mua.volume_db)
		cam.current = true
		await wait(0.3)
		shot("tt_%s_n%d" % [k, d2])
	m.tt.uot = 0.0
	# đêm: trăng ở các pha (tìm ngày có pha gần 0.25 / 0.5 / 0.75 / 0.02), quay máy về phía trăng
	for muc in [0.5, 0.3, 0.75, 0.02]:
		var best: int = 1
		for d3 in range(1, 61):
			if absf(g.pha_trang(d3, 21 * 60) - muc) < absf(g.pha_trang(best, 21 * 60) - muc):
				best = d3
		var ph: float = g.pha_trang(best, 21 * 60)
		# giờ trăng lên cao nhất ~ 12h + pha*24
		var hh: float = fposmod(12.0 + ph * 24.0, 24.0)
		if hh > 5.0 and hh < 19.5:
			hh = 21.0 if ph < 0.5 else 4.5
		await dat(best, hh)
		var td: Vector3 = m.tt._huong(fposmod(hh - ph * 24.0, 24.0))
		cam_at(cam_p + Vector3(0, 8, 0), cam_p + Vector3(0, 8, 0) + td * 10.0, 40)
		await wait(1.0)
		print("TRANG muc=%.2f N%d pha=%.2f gio=%.1f cao=%.2f may=%.2f" % [muc, best, ph, hh, td.y, m.tt.troi["may"]])
		shot("tt_trang_%02d_n%d" % [int(muc * 100), best])
	# phố đêm trăng tròn (ngày 16) và đêm không trăng (ngày 1)
	for dd in [16, 1]:
		await dat(dd, 22.0)
		cam_at(cam_p, cam_p + Vector3(4.0, 5.0, -10.0), 72)
		await wait(1.0)
		shot("tt_dem_pho_n%d" % dd)
	# đồng hồ đeo tay: ngày âm
	print("DONG_HO ", m._ngay_am_str())
	print("XONG_TT")
	get_tree().quit()
