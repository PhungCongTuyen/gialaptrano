extends SceneTree
## Đo dáng đi, tay trong phòng trống (không cần màn hình): trượt chân, hông tụt, gối, khoảng cách hai chân.
var n: NguoiDong
func _initialize() -> void:
	n = NguoiDong.new()
	root.add_child(n)
	await process_frame
	n.dung("ba_tra")
	for goc in [0.0, 45.0, 90.0, 135.0, 180.0, -90.0]:
		n.dat_cho(Vector3.ZERO, 0.0)
		for i in 5: await process_frame
		var d: Vector3 = Vector3(sin(deg_to_rad(goc)), 0, cos(deg_to_rad(goc)))
		n.di([d * 2.4], deg_to_rad(goc) + 1.2)
		await do("di %d" % goc)
	n.dat_cho(Vector3.ZERO, 0.0)
	n.di([Vector3(0, 0, 1.2), Vector3(1.0, 0, 1.6), Vector3(1.4, 0, 0.6), Vector3(0.3, 0, 0.2)], 0.0)
	await do("vong")
	n.dat_cho(Vector3.ZERO, 0.0)
	n.di([Vector3(0.2, 0, 0.05)], 0.0)
	await do("ngang")
	quit()
func do(ten: String) -> void:
	await process_frame
	var hong0: float = 9.0
	var goi1: float = 0.0
	var xoac: float = 0.0
	var truot: float = 0.0
	var gan: float = 9.0
	var giat: float = 0.0
	var cu: Dictionary = {}
	var hc: float = NAN
	var t: int = 0
	while n._lt.size() > 0 and t < 900:
		var h: float = n._P["pelvis"].y
		hong0 = minf(hong0, h)
		if not is_nan(hc): giat = maxf(giat, absf(h - hc))
		hc = h
		for b in ["l", "r"]:
			var k: float = 180.0 - rad_to_deg((n._P["thigh_" + b] - n._P["calf_" + b]).angle_to(n._P["foot_" + b] - n._P["calf_" + b]))
			goi1 = maxf(goi1, k)
			var bl: Vector3 = n.global_transform * n._P["ball_" + b]
			if cu.has(b) and not n.chan[b]["bay"] and cu[b][1]: truot = maxf(truot, Vector2(bl.x - cu[b][0].x, bl.z - cu[b][0].z).length())
			cu[b] = [bl, not n.chan[b]["bay"]]
		var kc: float = n.chan["l"]["p"].distance_to(n.chan["r"]["p"])
		xoac = maxf(xoac, kc)
		gan = minf(gan, kc)
		await process_frame
		t += 1
	print("%-8s t=%.1f hong_min=%.3f giat=%.3f goi_max=%.0f xoac=%.2f gan=%.3f truot=%.4f" % [ten, t / 30.0, hong0, giat, goi1, xoac, gan, truot], " cuoi=", n.global_position, " ", snappedf(n.global_rotation.y, 0.01))
