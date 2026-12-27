extends SceneTree
## Kiểm tra quán trà đá trong bản đồ thật: -- <thư mục> <bài> [cách khung]   (chạy kèm --fixed-fps 30) -> qt_000.png ...
var bd: Node3D
var q: QuanTra
var c: Camera3D
var thu: String
var k: int = 0
var may: Callable
var theo: bool = true
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	thu = a[0]
	root.size = Vector2i(800, 450)
	bd = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(bd)
	await process_frame
	bd.dat_gio(9.0)
	bd.nhan.visible = false
	bd.nguoi.set_physics_process(false)
	q = bd.quan_tra
	c = Camera3D.new()
	c.near = 0.03
	c.fov = 42.0
	root.add_child(c)
	c.attributes = bd.mt.camera_attributes
	c.make_current()
	may = func() -> Array: return [Vector3(-22.4, 1.5, -14.1), Vector3(-20.2, 0.6, -12.2)]
	process_frame.connect(func() -> void:
		if not theo: return
		var v: Array = may.call()
		c.look_at_from_position(v[0], v[1])
		bd.nguoi.global_position = Vector3(v[0].x, 0.0, v[0].z))
	for i in 40: await process_frame
	await call("bai_" + a[1])
	print("XONG_QT ", k, " trang=", q.trang)
	quit()
func chup() -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/qt_%03d.png" % [thu, k])
	k += 1
func ghi(cach: int, dk: Callable, toi_da: int) -> void:
	var n: int = 0
	while dk.call() and n < toi_da:
		if n % cach == 0: await chup()
		else: await process_frame
		n += 1
func bai_tra() -> void:
	q.goi(0, "tra")
	may = func() -> Array: return [Vector3(-21.1, 1.35, -13.5), Vector3(-20.2, 0.65, -12.2)] if q.ba.ngoi_w > 0.5 else [q.ba.global_position + Vector3(-1.6, 1.4, -2.2), q.ba.global_position + Vector3(0, 0.75, 0)]
	await ghi(18, func() -> bool: return q.khach[0]["tt"] != "co", 1500)
	await ghi(20, func() -> bool: return true, 60)
func bai_can() -> void:          ## cận cảnh hai tay lúc pha
	root.size = Vector2i(1280, 720)
	c.fov = 30.0
	q.goi(0, "tra")
	may = func() -> Array: return [Vector3(-20.62, 1.50, -13.30), Vector3(-20.16, 0.66, -12.35)] if q.ba.ngoi_w > 0.5 else [q.ba.global_position + Vector3(-1.0, 1.4, -1.3), q.ba.global_position + Vector3(0, 0.85, 0)]
	await ghi(14, func() -> bool: return q.khach[0]["tt"] != "co", 1500)
	await ghi(20, func() -> bool: return true, 30)
func bai_don() -> void:
	q.goi(0, "tra")
	Engine.time_scale = 1.0
	while q.khach[0]["tt"] != "co": await process_frame
	q.muc(q.khach[0]["vat"], 0.05)
	for i in 60: await process_frame
	q.uong_xong(0)
	may = func() -> Array: return [Vector3(-19.7, 1.35, -13.4), Vector3(-20.5, 0.6, -12.1)] if q.ba.ngoi_w > 0.5 else [q.ba.global_position + Vector3(-1.6, 1.4, -2.2), q.ba.global_position + Vector3(0, 0.75, 0)]
	await ghi(24, func() -> bool: return q.hang_doi.size() > 0 or q.viec, 1500)
func bai_ngot() -> void:
	q.goi(5, "ngot")
	may = func() -> Array: return [Vector3(-21.0, 1.1, -11.2), Vector3(-20.2, 0.5, -12.3)] if q.ba.ngoi_w > 0.5 else [q.ba.global_position + Vector3(-1.7, 1.3, 1.6), q.ba.global_position + Vector3(0, 0.75, 0)]
	await ghi(18, func() -> bool: return q.khach[5]["tt"] != "co", 1500)
	for i in 50: await process_frame
	q.uong_xong(5)
	await ghi(24, func() -> bool: return q.hang_doi.size() > 0 or q.viec, 1500)
func theo_sat() -> Array:
	var p: Vector3 = q.ba.global_position
	return [Vector3(p.x - 2.0, 1.75, minf(p.z, -11.0) - 2.7), Vector3(p.x, 0.75, p.z)]
func bai_toi() -> void:
	may = theo_sat
	bd.dat_gio(21.0)
	for i in 10: await process_frame
	bd.dat_gio(21.6)
	await ghi(60, func() -> bool: return q.trang != "dong", 14000)
	await chup()
func bai_sang() -> void:
	may = theo_sat
	bd.dat_gio(4.9)
	for i in 10: await process_frame
	await chup()
	bd.dat_gio(5.9)
	await ghi(60, func() -> bool: return q.trang != "mo", 14000)
	await chup()
func phim(ma: Key) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = ma
	e.pressed = true
	bd.khach_choi._unhandled_input(e)
func bai_khach() -> void:          ## người chơi tự ngồi, gọi, uống, đứng dậy (mắt người chơi)
	root.size = Vector2i(1280, 720)
	theo = false
	var u: CanvasLayer = bd.khach_choi
	var n: CharacterBody3D = bd.nguoi
	n.set_physics_process(true)
	n.cam.make_current()
	n.global_position = Vector3(-18.6, 0.16, -13.75)
	var g: Vector3 = QuanTra.GHE[2][1]
	n.rotation.y = atan2(-(g.x + 18.6), -(g.z + 13.75))
	n.cam.rotation.x = -0.75
	for i in 30: await process_frame
	await chup()
	print("GHE_GAN ", u._ghe_gan(), " ", u.nhac.text)
	if u._ghe_gan() < 0:
		n.global_position = Vector3(g.x + 0.5, 0.16, g.z - 0.6)
		await process_frame
	phim(KEY_E)
	if u.cho < 0:
		u.ngoi(2)
	await ghi(12, func() -> bool: return u._ban, 60)
	await chup()
	phim(KEY_1 if OS.get_cmdline_user_args().size() < 3 else KEY_2)
	var c0: int = u.cho
	var nhin: Callable = func() -> void:
		if u.cho >= 0 and not u._ban:
			var d: Vector3 = (q.ba.global_position + Vector3(0, 0.95, 0) - n.cam.global_position).normalized()
			n.rotation.y = lerp_angle(n.rotation.y, atan2(-d.x, -d.z), 0.08)
			n.cam.rotation.x = lerpf(n.cam.rotation.x, asin(d.y) - 0.12, 0.08)
	process_frame.connect(nhin)
	await ghi(30, func() -> bool: return q.khach[c0]["tt"] != "co", 1800)
	process_frame.disconnect(nhin)
	var b: Vector3 = q._cho_vat(c0) - n.cam.global_position
	n.rotation.y = atan2(-b.x, -b.z)
	n.cam.rotation.x = -0.5
	await ghi(15, func() -> bool: return true, 45)
	for i in 5:
		if q.khach[c0]["tt"] != "co": break
		u.uong()
		await ghi(8, func() -> bool: return u._ban, 120)
	print("SAU_UONG ", q.khach[c0]["tt"])
	phim(KEY_E)
	await ghi(10, func() -> bool: return u.cho >= 0, 60)
	print("DUNG ", n.global_position, " cho=", u.cho)
	for i in 40: await process_frame
	await ghi(40, func() -> bool: return q.hang_doi.size() > 0 or q.viec, 1800)
	print("HET ", q.khach[c0]["tt"])
## ---- quay phim: ảnh jpg liên tiếp, máy quay đi theo êm
var _cv: Vector3
var _cn: Vector3
func quay(cach: int, dk: Callable, toi_da: int, muot: float = 0.07) -> void:
	var f: Callable = may
	var v: Array = f.call()
	if _cv == Vector3.ZERO or muot >= 1.0:
		_cv = v[0]
		_cn = v[1]
	may = func() -> Array:
		var w: Array = f.call()
		_cv = _cv.lerp(w[0], minf(1.0, muot))
		_cn = _cn.lerp(w[1], minf(1.0, muot * 1.5))
		return [_cv, _cn]
	var n: int = 0
	while dk.call() and n < toi_da:
		await RenderingServer.frame_post_draw
		if n % cach == 0:
			root.get_texture().get_image().save_jpg("%s/p_%05d.jpg" % [thu, k], 0.9)
			k += 1
		await process_frame
		n += 1
	may = f
var _rua: bool = false
func _may_phim() -> Array:
	var p: Vector3 = q.ba.global_position
	if q.ba.ngoi_w > 0.5:
		if _rua:
			return [Vector3(-21.95, 1.40, -12.95), Vector3(-20.45, 0.62, -12.05)]
		return [Vector3(-19.72, 1.38, -13.80), Vector3(-20.18, 0.70, -12.2)]
	return [Vector3(-17.75, 1.5, -14.5), Vector3(lerpf(p.x, -18.75, 0.35), 0.80, p.z)]
func _phim(cho: int, mon: String) -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.nhac.visible = false
	c.fov = 40.0
	may = _may_phim
	for i in 20: await process_frame
	q.goi(cho, mon)
	await quay(1, func() -> bool: return q.khach[cho]["tt"] != "co", 2400)
	await quay(1, func() -> bool: return true, 45)
	while q.viec or q.ba.ngoi_w < 0.99: await process_frame
	q.muc(q.khach[cho]["vat"], 0.04)
	q.uong_xong(cho)
	_rua = mon == "tra"
	await quay(1, func() -> bool: return q.hang_doi.size() > 0 or q.viec, 2700)
	await quay(1, func() -> bool: return true, 30)
func bai_phimtra() -> void:
	await _phim(0, "tra")
func bai_phimngot() -> void:
	await _phim(0, "ngot")
func _may_rong() -> Array:
	return [Vector3(-23.6, 2.5, -18.4), Vector3(-18.4, 0.75, -11.6)]
func bai_phimsang() -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 46.0
	may = _may_rong
	bd.dat_gio(4.9)
	for i in 10: await process_frame
	bd.dat_gio(6.4)
	await quay(8, func() -> bool: return q.trang != "mo", 20000)
	await quay(4, func() -> bool: return true, 120)
func bai_phimtoi() -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 46.0
	may = _may_rong
	bd.dat_gio(21.0)
	for i in 10: await process_frame
	bd.dat_gio(21.6)
	await quay(8, func() -> bool: return q.trang != "dong", 20000)
	await quay(4, func() -> bool: return true, 120)
## Cận cảnh lúc mở / khép cửa và bê bàn gỗ, đúng tốc độ thật
func bai_phimcan() -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 40.0
	bd.dat_gio(4.9)
	for i in 10: await process_frame
	bd.dat_gio(6.4)
	for sang in [true, false]:
		if not sang:
			bd.dat_gio(21.0)
			for i in 10: await process_frame
			bd.dat_gio(21.6)
		while (q.trang != "mo") if sang else (q.trang != "dong"):
			var d: String = q.dang
			var p: Vector3 = q.ba.global_position
			var gan: bool = p.distance_to(Vector3(-17.35, 0.2, -10.2)) < 1.25
			if (d == "cua" and gan) or (d == "ve" and gan) or (d.ends_with("_ban") and (sang or d != "nhac_ban") and not (d == "nhac_ban" and q.ba.toc > 0.05)):
				if d in ["cua", "ve"]:
					may = func() -> Array: return [Vector3(-18.75, 1.55, -12.75), Vector3(-17.30, 1.12, -10.15)]
				else:
					may = func() -> Array:
						var g: Vector3 = q.ba.global_position + q.ba.global_basis.z * 0.4
						return [g + Vector3(-1.55, 1.30, -2.15), g + Vector3(0, 0.72, 0)]
				await quay(1, func() -> bool: return q.dang == d, 400, 1.0 if _cv == Vector3.ZERO or _cv.distance_to(may.call()[0]) > 2.0 else 0.07)
			else:
				await process_frame


## Bậc thềm: máy quay đặt thấp nhìn bàn chân lúc bà ra vào; cuối cùng là hai cái đĩa trên bàn khách
func bai_phimbac() -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 34.0
	bd.dat_gio(4.9)
	for i in 10: await process_frame
	bd.dat_gio(6.4)
	while q.trang != "mo":
		if q.ba.visible and k < 1000 and q.ba.global_position.distance_to(Vector3(-17.35, 0.2, -10.35)) < 0.95:
			may = func() -> Array: return [Vector3(-18.75, 0.95, -12.35), Vector3(-17.35, 0.42, -10.35)]
			await quay(1, func() -> bool: return q.ba.global_position.distance_to(Vector3(-17.35, 0.2, -10.35)) < 1.0, 260, 1.0)
		else:
			await process_frame
	for i in 2:
		var d: Vector3 = q.mon["khay_%d" % (i + 1)].global_position
		_cv = Vector3.ZERO
		may = func() -> Array: return [d + Vector3(-0.55, 0.34, -0.75), d + Vector3(0, 0.02, 0)]
		for j in 10: await process_frame
		await quay(1, func() -> bool: return true, 60, 1.0)


## Quán đông: 7 ghế gọi lẫn lộn. Bảng nhỏ trên mỗi ghế: vàng = đã gọi, xanh = nhận đúng, đỏ = nhận sai
func bai_phimdong() -> void:
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 44.0
	var mon_: Array = ["tra", "ngot", "tra", "ngot", "tra", "tra", "ngot"]
	var luot: Array = [4, 1, 6, 0, 3, 5, 2]
	var bang: Array = []
	for i in 7:
		var l: Label3D = Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.font_size = 40
		l.outline_size = 12
		l.pixel_size = 0.0021
		l.modulate = Color(1, 1, 1)
		l.text = ""
		root.add_child(l)
		l.global_position = QuanTra.GHE[i][1] + ((QuanTra.GHE[i][1] as Vector3) - (QuanTra.BAN[QuanTra.GHE[i][0]][0] as Vector3)) * 0.25 + Vector3(0, 0.62, 0)
		bang.append(l)
	q.da_dat.connect(func(x: int) -> void:
		var tra: bool = not q.khach[x]["vat"].has("nap")
		bang[x].modulate = Color(0.35, 1.0, 0.4) if tra == (mon_[x] == "tra") else Color(1, 0.2, 0.15)
		bang[x].text = "đã có %s" % [ "trà đá" if tra else "nước ngọt"])
	may = func() -> Array: return [Vector3(-16.35, 1.72, -15.75), Vector3(-18.55, 0.62, -12.35)]
	for i in 20: await process_frame
	for i in luot.size():
		var x: int = luot[i]
		q.goi(x, mon_[x])
		bang[x].modulate = Color(1, 0.85, 0.2)
		bang[x].text = "%d. gọi %s" % [i + 1, "trà đá" if mon_[x] == "tra" else "nước ngọt"]
		await quay(4, func() -> bool: return true, 24)
	await quay(4, func() -> bool: return q.khach.any(func(z: Dictionary) -> bool: return z["tt"] != "co"), 9000)
	may = func() -> Array: return [Vector3(-17.0, 1.65, -14.7), Vector3(-18.05, 0.50, -12.5)]
	await quay(1, func() -> bool: return true, 150)
	for x in [3, 0, 6]:          # ba người về trước, đồ của người còn lại phải nằm yên
		q.muc(q.khach[x]["vat"], 0.04)
		q.uong_xong(x)
		bang[x].modulate = Color(1, 1, 1)
		bang[x].text = "uống xong"
	may = func() -> Array: return [Vector3(-16.35, 1.72, -15.75), Vector3(-18.55, 0.62, -12.35)]
	await quay(3, func() -> bool: return q.hang_doi.size() > 0 or q.viec, 5000)


func bai_phimdia() -> void:          ## hai cái đĩa trên bàn khách, máy quay vòng quanh sát mặt bàn
	root.size = Vector2i(960, 540)
	bd.khach_choi.visible = false
	c.fov = 34.0
	for i in 2:
		var d: Vector3 = q.mon["khay_%d" % (i + 1)].global_position
		var g: Array = [0.0]
		may = func() -> Array: return [d + Vector3(-0.62 * cos(g[0]), 0.24, -0.62 * sin(g[0])), d + Vector3(0, 0.015, 0)]
		for j in 10: await process_frame
		for j in 90:
			g[0] = 0.55 + j * 0.008
			await quay(1, func() -> bool: return true, 1, 1.0)
