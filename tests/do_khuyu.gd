extends SceneTree
## Khuỷu và cẳng tay lún vào thân áo sâu nhất bao nhiêu (cm) ở từng việc. -- <việc như do_quan>
func _initialize() -> void:
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	var q: QuanTra = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	q.ba.ngam = false
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var v: String = OS.get_cmdline_user_args()[0]
	var het: Callable
	var c: int = int(v.right(1))
	if v == "sang":
		q.dat_gio(4.9, true)
		await process_frame
		q.dat_gio(5.9, false)
		het = func() -> bool: return q.trang == "mo"
	elif v == "toi":
		q.dat_gio(21.6, false)
		het = func() -> bool: return q.trang == "dong"
	else:
		q.goi(c, v.left(-1))
		while q.khach[c]["tt"] != "co" or q.viec:
			await process_frame
			ghi(q)
		q.uong_xong(c)
		await process_frame
		await process_frame
		ghi(q)
		het = func() -> bool: return q.hang_doi.size() == 0 and not q.viec
	while not het.call() and n < 30000:
		await process_frame
		ghi(q)
	for d in gk: print("GIA %-12s l %.1f @%d (%d/%d khung >3) | r %.1f @%d (%d/%d khung >3)" % [d, gk[d]["l"][0], gk[d]["l"][1], gk[d]["l"][2], gk[d]["l"][3], gk[d]["r"][0], gk[d]["r"][1], gk[d]["r"][2], gk[d]["r"][3]])
	for d in kx: print("KHEP %-12s l %.1f cm @%d (%d khung >2.5) | r %.1f cm @%d (%d khung >2.5)" % [d, kx[d]["l"][0] * 100.0, kx[d]["l"][1], kx[d]["l"][2], kx[d]["r"][0] * 100.0, kx[d]["r"][1], kx[d]["r"][2]])
	for d in ds: print("%-12s l %.1f cm @%d (%d khung >1cm) | r %.1f cm @%d (%d khung >1cm)" % [d, ds[d]["l"][0] * 100.0, ds[d]["l"][1], ds[d]["l"][2], ds[d]["r"][0] * 100.0, ds[d]["r"][1], ds[d]["r"][2]])
	quit()
var ds: Dictionary = {}
var kx: Dictionary = {}
var gk: Dictionary = {}
var n: int = 0
func ghi(q: QuanTra) -> void:
	n += 1
	var d: String = q.dang
	if not ds.has(d): ds[d] = {"l": [0.0, 0, 0], "r": [0.0, 0, 0]}
	for b in ["l", "r"]:
		var e: float = q.ba.lun_than(b, q.ba._P["upperarm_" + b], q.ba._P["lowerarm_" + b], q.ba._P["hand_" + b])
		if e > ds[d][b][0]:
			ds[d][b][0] = e
			ds[d][b][1] = n
		if e > 0.01: ds[d][b][2] += 1
		if not kx.has(d): kx[d] = {"l": [0.0, 0, 0], "r": [0.0, 0, 0]}
		var g: NguoiDong = q.ba
		var qi: Quaternion = Quaternion(Vector3.UP, -g._xoan(g._D["spine_05"], Vector3.UP))
		var x: float = NguoiDong.khep_xoe(b, qi * (g._P["lowerarm_" + b] - g._P["upperarm_" + b]), qi * (g._P["hand_" + b] - g._P["upperarm_" + b]))
		# dáng tay lúc đã cầm yên: độ khó chịu của cổ tay + khuỷu (dưới 1 là tự nhiên)
		if g.tay[b].xong() and g.tay[b].nguon.get_method() != "nguon_buong":
			var qn: Quaternion = qi.inverse()
			var gg: float = g._tu_the(b, g._P["upperarm_" + b], g._P["hand_" + b], Basis(g._D["hand_" + b]) * g._H0[b], qn, g._khuyu[b])[0]
			if not gk.has(d): gk[d] = {"l": [0.0, 0, 0, 0], "r": [0.0, 0, 0, 0]}
			gk[d][b][3] += 1
			if gg > gk[d][b][0]:
				gk[d][b][0] = gg
				gk[d][b][1] = n
			if gg > 3.0: gk[d][b][2] += 1
		if x > kx[d][b][0]:
			kx[d][b][0] = x
			kx[d][b][1] = n
		if x > 0.025 and (qi * (g._P["hand_" + b] - g._P["upperarm_" + b])).z > 0.0: kx[d][b][2] += 1
