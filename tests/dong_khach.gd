extends SceneTree
## Quán đông: 7 ghế đều có khách, gọi lẫn lộn trà đá / nước ngọt, xong lẫn lộn. Kiểm tra đúng món, đúng chỗ từng người, không đụng đồ của người khác.
## -- [hạt ngẫu nhiên] [ct]
var q: QuanTra
var loi_: Array = []
var t: int = 0
func bao(s: String) -> void:
	if loi_.size() < 60: loi_.append("LOI @%d %s: %s" % [t, q.dang, s])
func cho_gan(p: Vector3) -> int:
	var k: int = -1
	var m: float = 9.0
	for i in QuanTra.GHE.size():
		var d: float = Vector2(p.x - QuanTra.GHE[i][1].x, p.z - QuanTra.GHE[i][1].z).length()
		if d < m:
			m = d
			k = i
	return k
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = int(a[0]) if a.size() > 0 else 1
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	q = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	q.ba.ngam = false
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var goi: Dictionary = {}          # chỗ -> món đã gọi
	var xong: Dictionary = {}          # chỗ -> lúc uống xong
	var dat: Dictionary = {}          # chỗ -> chỗ đặt lúc bà vừa buông
	var luot: Array = []
	for i in 7: luot.append(i)
	for i in range(6, 0, -1):
		var j: int = r.randi_range(0, i)
		var x: int = luot[i]; luot[i] = luot[j]; luot[j] = x
	luot += [luot[2], luot[0], luot[5]]          # vài khách lượt hai ngồi lại đúng ghế vừa dọn
	var den: int = 0
	var phuc: Array = []
	q.da_dat.connect(func(c: int) -> void:
		var v: Dictionary = q.khach[c]["vat"]
		var tra: bool = not v.has("nap")
		phuc.append(c)
		if (goi[c] == "tra") != tra: bao("ghế %d gọi %s mà nhận %s" % [c, goi[c], "trà" if tra else "nước ngọt"])
		if tra and (not v["co_da"] or v["muc"] < 0.8): bao("cốc của ghế %d thiếu đá / thiếu trà" % c)
		if not tra and v["nap"].visible: bao("chai của ghế %d chưa mở nắp" % c)
		if cho_gan(v["n"].global_position) != c: bao("đồ của ghế %d đặt gần ghế %d hơn" % [c, cho_gan(v["n"].global_position)])
		print("@%d đặt %s cho ghế %d, cách chỗ đúng %.1f cm, cao hơn mặt bàn %.1f mm, nghiêng %.1f độ" % [t, goi[c], c, v["n"].global_position.distance_to(q._cho_vat(c)) * 100.0, (v["n"].global_position.y - 0.5690) * 1000.0, rad_to_deg(v["n"].global_basis.y.angle_to(Vector3.UP))])
		dat[c] = v["n"].global_transform
		xong[c] = t + r.randi_range(300, 2400))
	var lan: Dictionary = {}
	while t < 60000:
		await process_frame
		t += 1
		if den < luot.size() and t % 240 == 1 and q.khach[luot[den]]["tt"] == "" and not goi.has(luot[den]):
			var c: int = luot[den]
			goi[c] = "tra" if r.randf() < 0.6 else "ngot"
			if not q.goi(c, goi[c]): bao("không nhận được món ghế %d" % c)
			print("@%d ghế %d gọi %s" % [t, c, goi[c]])
			den += 1
		for c in xong.keys():
			if t >= xong[c]:
				if q.khach[c]["tt"] != "co": bao("ghế %d uống xong mà trạng thái %s" % [c, q.khach[c]["tt"]])
				q.uong_xong(c)
				xong.erase(c)
		# đồ của khách khác phải nằm yên, không bị tay, khăn, vật khác quệt vào
		for c in goi.keys():
			var kh: Dictionary = q.khach[c]
			if kh["tt"] in ["co", "xong"] and dat.has(c) and (kh["tt"] == "co" or not (q.viec and q._dang_cho == c)):
				var n: Node3D = kh["vat"]["n"]
				if n.global_position.distance_to(dat[c].origin) > 0.002: bao("đồ của ghế %d tự xê dịch %.1f cm" % [c, n.global_position.distance_to(dat[c].origin) * 100.0])
				if q._dang_cho != c:
					for b in ["l", "r"]:
						var tt: Transform3D = q.ba.tay_that(b)
						for s in [0.0, 0.06, 0.12, 0.17]:
							var p: Vector3 = tt * Vector3(s, 0, 0)
							var l: Vector3 = p - n.global_position
							if l.y > -0.01 and l.y < (0.10 if goi[c] == "tra" else 0.21) and Vector2(l.x, l.z).length() < 0.045: lan["tay %s chạm đồ ghế %d (%s)" % [b, c, q.dang]] = lan.get("tay %s chạm đồ ghế %d (%s)" % [b, c, q.dang], 0) + 1
					for i in q.khan._p.size():
						var p: Vector3 = q.khan.global_transform * q.khan._p[i]
						var l: Vector3 = p - n.global_position
						if l.y > -0.01 and l.y < 0.09 and Vector2(l.x, l.z).length() < 0.030:
							lan["khăn chạm đồ ghế %d (%s)" % [c, q.dang]] = lan.get("khăn chạm đồ ghế %d (%s)" % [c, q.dang], 0) + 1
							break
			if kh["tt"] == "" and dat.has(c):          # đã dọn xong
				goi.erase(c)
				dat.erase(c)
		if den >= luot.size() and goi.is_empty() and q.hang_doi.is_empty() and not q.viec: break
	print("XONG %d khung, thứ tự gọi %s, thứ tự phục vụ %s, cốc còn trên khay %d/10, chai đã uống %d" % [t, luot, phuc, q.coc.filter(func(x: Dictionary) -> bool: return x["o"] >= 0).size(), q.chai.filter(func(x: Dictionary) -> bool: return x["het"]).size()])
	var cap: Array = []
	for i in 7:
		for j in i:
			var d: float = q._cho_vat(i).distance_to(q._cho_vat(j)) * 100.0
			if d < 9.0: cap.append("ghế %d-%d %.1f cm" % [j, i, d])
		var dk: float = 99.0
		for b in 2: dk = minf(dk, Vector2(q._cho_vat(i).x - q.mon["khay_%d" % (b + 1)].global_position.x, q._cho_vat(i).z - q.mon["khay_%d" % (b + 1)].global_position.z).length() * 100.0)
		print("  chỗ đặt ghế %d cách tâm đĩa %.1f cm" % [i, dk])
	print("cặp chỗ đặt quá sát: ", cap)
	for x in lan: print("CHAM ", x, " ", lan[x], " khung")
	for x in loi_: print(x)
	quit()
