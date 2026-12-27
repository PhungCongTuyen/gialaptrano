extends SceneTree
## Đo chỗ khựng của bà: quãng cả hai tay, thân, đầu, chân gần như đứng im giữa một việc; và chỗ đang đi thì mất đà đột ngột.
## -- <việc như do_quan> [đứng im tối thiểu, giây]
var q: QuanTra
var ba: NguoiDong
var t: int = 0
const DT: float = 1.0 / 60.0
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var toi_thieu: float = float(a[1]) if a.size() > 1 else 0.15
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	q = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	ba = q.ba
	ba.ngam = "ngam" in OS.get_cmdline_user_args()
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var viec: String = a[0]
	var cho: int = int(viec.right(1)) if viec.right(1).is_valid_int() else 0
	var het: Callable
	if viec.begins_with("tra") or viec.begins_with("ngot"):
		q.goi(cho, viec.left(-1))
		het = func() -> bool: return q.khach[cho]["tt"] == "co" and not q.viec
	elif viec.begins_with("don"):
		q.goi(cho, viec.substr(3, viec.length() - 4))
		while q.khach[cho]["tt"] != "co" or q.viec: await process_frame
		q.uong_xong(cho)
		await process_frame
		await process_frame
		het = func() -> bool: return q.hang_doi.size() == 0 and not q.viec
	elif viec == "sang":
		q.dat_gio(4.9, true)
		await process_frame
		q.dat_gio(5.9, false)
		het = func() -> bool: return q.trang == "mo"
	else:
		q.dat_gio(21.6, false)
		het = func() -> bool: return q.trang == "dong"
	var P: Array = []
	var V: Array = []
	var im: int = 0
	var tong: float = 0.0
	var dung_im: Array = []
	var mat_da: Array = []
	var giat: int = 0
	while t < 40000 and not het.call():
		await process_frame
		t += 1
		var g: Transform3D = ba.global_transform
		var X: Array = [g * ba._P["hand_l"], g * ba._P["hand_r"], g * ba._P["head"], g * ba._P["pelvis"], g * ba._P["ball_l"], g * ba._P["ball_r"]]
		if P.size() > 0:
			var W: Array = []
			var nhanh: float = 0.0
			for i in 6:
				W.append(((X[i] as Vector3) - P[i]) / DT)
				nhanh = maxf(nhanh, (W[i] as Vector3).length())
			if nhanh < 0.06:
				im += 1
			else:
				if im * DT >= toi_thieu:
					dung_im.append([t - im, im * DT, q.dang])
					tong += im * DT
				im = 0
			if V.size() > 0:
				for i in 4:
					var dv: float = ((W[i] as Vector3) - V[i]).length()
					if dv > 0.10:
						giat += 1
						mat_da.append([t, ["tay_l", "tay_r", "đầu", "hông"][i], dv, (V[i] as Vector3).length(), (W[i] as Vector3).length(), q.dang])
			V = W
		P = X
	if im * DT >= toi_thieu:
		dung_im.append([t - im, im * DT, q.dang]); tong += im * DT
	print("== %s: %.1f giây, đứng im %d lần, tổng %.1f giây; đổi tốc đột ngột %d" % [viec, t * DT, dung_im.size(), tong, giat])
	if "ct" in a:
		for x in dung_im: print("   im @%d %.2fs %s" % x)
		for x in mat_da: print("   đà @%d %s dv=%.2f (%.2f -> %.2f) %s" % x)
	quit()
