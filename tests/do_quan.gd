extends SceneTree
## Đo toàn bộ một việc ở quán (không dựng phố): cổ tay vượt tầm, đầu cúi, thân, chân / vật bưng chạm đồ đạc.
## -- <việc: tra0 ngot0 dontra0 donngot0 sang toi> [tệp ghi khung hình json]
var q: QuanTra
var ba: NguoiDong
var ds: Dictionary = {}
var t: int = 0
var _vt: Dictionary = {}
var a_in: PackedStringArray = PackedStringArray() ## "in"
var _dc: String = ""
var ghi: Array = []
const HOP: Dictionary = {"ban": [0.525, 0.30, 0.38, 0.46], "ban_0": [0.265, 0.265, 0.36, 0.42], "ban_1": [0.265, 0.265, 0.36, 0.42], "thau": [0.20, 0.20, 0.0, 0.115], "gio": [0.15, 0.13, 0.0, 0.18], "xo_da": [0.15, 0.146, 0.0, 0.22], "hang": [0.315, 0.135, 0.0, 0.20], "khay": [0.18, 0.12, 0.0, 0.09], "ket": [0.18, 0.14, 0.0, 0.22], "o_de": [0.20, 0.20, 0.0, 0.35]}
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	q = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	ba = q.ba
	ba.ngam = "ngam" in OS.get_cmdline_user_args()
	ba.soi = true
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var viec: String = a[0]
	if a.size() > 3: a_in = PackedStringArray([a[2], a[3]])
	var het: Callable
	var cho: int = int(viec.substr(viec.length() - 1)) if viec.substr(viec.length() - 1).is_valid_int() else 0
	if viec.begins_with("tra") or viec.begins_with("ngot"):
		q.goi(cho, viec.substr(0, viec.length() - 1))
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
	elif viec == "toi":
		q.dat_gio(21.6, false)
		het = func() -> bool: return q.trang == "dong"
	while t < 30000 and not het.call():
		await process_frame
		t += 1
		if q.dang != _dc:
			_dc = q.dang
			print("@%d %s" % [t, _dc])
		do()
	print("XONG ", viec, " khung=", t, " giay=", t / 30.0, " trang=", q.trang)
	for d in ds:
		var x: Dictionary = ds[d]
		var s: String = "%-9s %4d |" % [d, x["n"]]
		for k in ["gap+", "gap-", "cai+", "cai-", "sap+", "sap-", "dau", "than", "cui", "xa", "hở", "nhảy"]:
			if x.has(k): s += " %s %s@%d" % [k, snappedf(x[k][0], 0.01) if k in ["cui", "xa"] else roundi(x[k][0]), x[k][1]]
		print(s)
		for k in x:
			if k.begins_with("!"): print("        ", k, " sâu %.3f x%d @%d" % [x[k][0], x[k][2], x[k][1]])
	if a.size() > 1 and a[1] != "-":
		FileAccess.open(a[1], FileAccess.WRITE).store_string(JSON.stringify(ghi))
	quit()
func mx(x: Dictionary, k: String, v: float) -> void:
	if not x.has(k) or v > x[k][0]: x[k] = [v, t]
func cham(x: Dictionary, k: String, v: float) -> void:
	if not x.has(k): x[k] = [v, t, 0]
	x[k][2] += 1
	if v > x[k][0]:
		x[k][0] = v
		x[k][1] = t
func do() -> void:
	var d: String = q.dang
	if not ds.has(d): ds[d] = {"n": 0}
	var x: Dictionary = ds[d]
	x["n"] += 1
	for b in ["l", "r"]:
		var m: String = ba.tay[b].nguon.get_method()
		if m == "nguon_goi": continue
		var g: Array = ba.do_tay[b]
		mx(x, "gap+", g[0]); mx(x, "gap-", -g[0]); mx(x, "cai+", g[1]); mx(x, "cai-", -g[1]); mx(x, "sap+", g[2]); mx(x, "sap-", -g[2])
		if a_in.size() == 2 and t >= int(a_in[0]) and t <= int(a_in[1]): print(t, " ", b, " ", m, " xong=", ba.tay[b].xong(), " gap %d cai %d sap %d " % g, "xa %.2f" % ba.tay[b].nay.origin.distance_to(ba.global_transform * ba._P["hand_" + b]), " co tay ", (ba.global_transform.affine_inverse() * ba.tay[b].nay.origin).snapped(Vector3.ONE * 0.01), " vai ", ba._P["upperarm_" + b].snapped(Vector3.ONE * 0.01))
		mx(x, "xa", (ba.tay[b].nay.origin.distance_to(ba.global_transform * ba._P["hand_" + b])) * 100.0)
	for b in ["l", "r"]:          # đang nắm mà tay với vật lệch nhau bao nhiêu mm
		var kk: NguoiDong.Kenh = ba.tay[b]
		if kk.xong() and kk.nguon.get_method() == "nguon_vat":
			var ag: Array = kk.nguon.get_bound_arguments()
			var ho: float = ba.tay_that(b).origin.distance_to((ag[0] as Node3D).global_transform.orthonormalized() * (ag[1] as Transform3D).origin) * 1000.0
			mx(x, "hở", ho)
	for n in _vt.keys():          # vật nhảy chỗ giữa hai khung hình
		var kc: float = (n as Node3D).global_position.distance_to(_vt[n]) * 100.0
		if kc > 6.0:
			if kc > 12.0: print("NHAY ", t, " ", n.get_meta("mau", ""), " %.0f cm " % kc, _vt[n], n.global_position)
			mx(x, "nhảy", kc)
	_vt.clear()
	for n in q.mon.values() + q.ghe_do + q.coc.map(func(z: Dictionary) -> Node3D: return z["n"]) + q.chai.map(func(z: Dictionary) -> Node3D: return z["n"]): _vt[n] = n.global_position
	var h: Vector3 = ba._D["head"] * Vector3.BACK
	mx(x, "dau", rad_to_deg(atan2(-h.y, Vector2(h.x, h.z).length())))
	var th: Vector3 = ba._D["spine_05"] * Vector3.UP
	mx(x, "than", rad_to_deg(atan2(Vector2(th.x, th.z).length(), th.y)))
	mx(x, "cui", ba.cui)
	# hộp đồ đạc
	var hop: Array = []
	for n in HOP:
		hop.append([n, q.mon[n].global_transform, HOP[n]])
	for i in q.ghe_do.size():
		hop.append(["ghe_%d" % i, q.ghe_do[i].global_transform, [0.14, 0.14, 0.0, 0.27]])
	var cam: Array = []
	for v in ba.vat_theo: cam.append(v[0])
	# ống chân, đùi, hông
	for b in ["l", "r"]:
		var P: Array = []
		var hg: Vector3 = ba.global_transform * ba._P["thigh_" + b]
		var kn: Vector3 = ba.global_transform * ba._P["calf_" + b]
		var an: Vector3 = ba.global_transform * ba._P["foot_" + b]
		var bl: Vector3 = ba.global_transform * ba._P["ball_" + b]
		for i in 6: P.append([hg.lerp(kn, i / 5.0), 0.065])
		for i in range(1, 6): P.append([kn.lerp(an, i / 5.0), 0.045])
		P.append([bl, 0.035])
		for o in hop:
			if o[0] == "ghe_7" and ba.ngoi_w > 0.0: continue
			var nut: Node3D = q.ghe_do[int(o[0].substr(4))] if o[0].begins_with("ghe") else q.mon[o[0]]
			if nut in cam: continue
			for p in P:
				var s: float = sau(o, p[0], p[1])
				if s > 0.012: cham(x, "!chân-" + o[0], s)
	# vật đang bưng to
	for v in ba.vat_theo:
		var ten: String = ""
		for n in HOP: if q.mon[n] == v[0]: ten = n
		for i in q.ghe_do.size(): if q.ghe_do[i] == v[0]: ten = "ghe_%d" % i
		if ten == "": continue
		var k: Array = HOP.get(ten, [0.14, 0.14, 0.0, 0.27])
		var g: Transform3D = v[0].global_transform
		if v[1].nguon.get_method() == "nguon_co_dinh": continue
		for c in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)]:
			for y in [0.02, k[3] * 0.5, k[3]]:
				var p: Vector3 = g * Vector3(k[0] * c.x, y, k[1] * c.y)
				for o in hop:
					var nut: Node3D = q.ghe_do[int(o[0].substr(4))] if o[0].begins_with("ghe") else q.mon[o[0]]
					if nut in cam or nut.get_parent() in cam: continue
					var s: float = sau(o, p, 0.0)
					if s > 0.012: cham(x, "!%s-%s" % [ten, o[0]], s)
				if q.ho_tuong(p.x, p.z) < -0.02 and p.y < 2.2: cham(x, "!%s-tường" % ten, -q.ho_tuong(p.x, p.z))
	if OS.get_cmdline_user_args().size() > 1 and OS.get_cmdline_user_args()[1] != "-" and t % 2 == 0:
		var f: Dictionary = {"t": t, "d": d}
		for j in ["pelvis", "spine_03", "spine_05", "neck_01", "head", "upperarm_l", "lowerarm_l", "hand_l", "middle_01_l", "upperarm_r", "lowerarm_r", "hand_r", "middle_01_r", "thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]:
			var p: Vector3 = ba.global_transform * ba._P.get(j, Vector3.ZERO)
			f[j] = [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)]
		ghi.append(f)
func sau(o: Array, p: Vector3, r: float) -> float:          ## độ lún của điểm (bán kính r) vào hộp
	var l: Vector3 = (o[1] as Transform3D).affine_inverse() * p
	var k: Array = o[2]
	if l.y < k[2] - r * 0.3 or l.y > k[3] + r * 0.3: return 0.0
	if o[0] == "thau" or o[0] == "xo_da" or o[0] == "o_de": return maxf(0.0, k[0] + r - Vector2(l.x, l.z).length())
	return maxf(0.0, minf(k[0] + r - absf(l.x), k[1] + r - absf(l.z)))
