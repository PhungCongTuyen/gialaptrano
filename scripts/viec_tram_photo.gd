extends Node
## Ba việc ngồi máy ở quán photo anh Thắng (data/viec_lam.json): scan hồ sơ, dán banner lên khung, cắt giấy.
## Mỗi việc có một "trạm" dựng thêm trong quán (máy scan trên bàn máy tính góc trái, bàn gỗ dán banner giữa
## quán, bàn máy xén giấy cạnh kệ). Đến trạm bấm E mở minigame 2D (mg_scan / mg_banner / mg_cat); Esc để nghỉ
## tay (đi ăn uống), tiến độ giữ nguyên trong ngày. Xong đủ số là anh Thắng trả tiền luôn; đến giờ kết thúc
## (ket_thuc, 18:00) chưa xong thì trả theo phần đã làm.
##   Scan:   2tr x (phần đã xong) x (0,55 + 0,45 x tỉ lệ tờ đạt ngay lần đầu)
##   Banner: 2tr x (phần đã xong) x (0,5 + 0,5 x chất lượng trung bình)
##   Cắt:    2tr x (phần đã xong) - 50k mỗi tập cắt hỏng

const KIEU: Dictionary = {
	"photo_scan": {"tong": 20, "toc": 0.8, "game": "res://scripts/mg_scan.gd", "nhan": "Máy scan",
		"noi": "máy scan trên bàn máy tính góc trong bên trái",
		"mo_dau": "Hôm nay có 20 bộ hồ sơ khách gửi scan, anh để ở bàn máy tính góc trong kia. Đặt từng tờ lên kính, đèn quét chạy qua vạch trắng nào thì bấm đúng lúc đấy. Lệch là bản scan bị mờ, phải quét lại. Xong hết anh tính tiền."},
	"photo_banner": {"tong": 10, "toc": 0.35, "game": "res://scripts/mg_banner.gd", "nhan": "Bàn dán banner",
		"noi": "bàn gỗ giữa quán",
		"mo_dau": "Khách đặt 10 cái banner căng khung, khung với banner anh để trên bàn gỗ giữa quán rồi. Bôi keo kín khung, căng banner cho thẳng, rồi bắn ghim cho chặt. Khung mỗi cái một kiểu đấy, làm cẩn thận nhé."},
	"photo_cat": {"tong": 10, "toc": 0.6, "game": "res://scripts/mg_cat.gd", "nhan": "Máy xén giấy",
		"noi": "máy xén giấy ở bàn cạnh kệ trong cùng",
		"mo_dau": "Khách đặt cắt 10 tập giấy theo kích thước, máy xén ở bàn cạnh kệ trong cùng. Máy cũ, thước số mờ hết rồi, em căn vạch đỏ bằng mắt cho đúng phần khách cần rồi kéo dao. Lệch là hỏng cả tập đấy, mỗi tập hỏng anh trừ 50 nghìn tiền giấy."},
}

var m                       # main.gd
var info: Dictionary = {}
var qp: Dictionary = {}
var id: String = ""
var goc: Node3D = null
var dang_lam: bool = false
var dang_mo: bool = false
var da_lam: int = 0
var tong: int = 1
var lan_dau: int = 0        # scan: số tờ đạt ngay lần đầu
var tong_q: float = 0.0     # banner: tổng chất lượng
var hong: int = 0           # cắt: số tập hỏng
var _lop: CanvasLayer = null
var _game = null            # mg_*.gd (Control)
var _nhac_an: bool = false
var _da_hd: bool = false        # đã xem bảng hướng dẫn của việc này chưa
var _phut_cu: float = 0.0
var _mats: Dictionary = {}


func bat_dau(main_node, job: Dictionary) -> void:
	m = main_node
	info = job
	qp = m.quan_photo
	id = str(job["id"])
	if qp.is_empty() or not KIEU.has(id):
		return
	_don_dep()
	goc = Node3D.new()
	goc.name = "ViecTramPhoto"
	(qp["root"] as Node3D).add_child(goc)
	dang_lam = true
	da_lam = 0
	tong = int(KIEU[id]["tong"])
	lan_dau = 0
	tong_q = 0.0
	hong = 0
	_da_hd = false
	_nhac_an = false
	_phut_cu = GameState.minutes
	GameState.toc_do_gio = float(KIEU[id]["toc"])
	_dung_tram()
	_dat_muc_tieu()
	var t: String = str(KIEU[id]["mo_dau"])
	m.hud.show_menu("Anh Thắng", t, [{"label": "Vâng ạ", "cb": m._xong_chu_photo}], t, "")


func _don_dep() -> void:
	dong_game()
	if goc != null and is_instance_valid(goc):
		goc.queue_free()
	goc = null


func _cuc(x: float, y: float, z: float) -> Vector3:
	return Vector3(float(qp["cx"]) + x, z, float(qp["f"]) - y)


func _trong_quan() -> bool:
	if m == null or m.player == null:
		return false
	var lp: Vector3 = (qp["root"] as Node3D).to_local(m.player.global_position)
	var bx: float = lp.x - float(qp["cx"])
	var by: float = float(qp["f"]) - lp.z
	return bx > -2.8 and bx < 2.8 and by > -3.5 and by < 12.6


# ---------------------------------------------------------------- trạm làm việc (dựng bằng khối, toạ độ Blender của quán)

func _mat(key: String, c: Color, rough: float = 0.7, metal: float = 0.0) -> StandardMaterial3D:
	if not _mats.has(key):
		var mt: StandardMaterial3D = StandardMaterial3D.new()
		mt.albedo_color = c
		mt.roughness = rough
		mt.metallic = metal
		_mats[key] = mt
	return _mats[key]


## Khối hộp theo toạ độ Blender (tâm x, y, z; kích thước theo x, y, z Blender).
func _khoi(x: float, y: float, z: float, sx: float, sy: float, sz: float, mat: Material, xoay: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(sx, sz, sy)
	mi.mesh = bm
	mi.material_override = mat
	mi.position = _cuc(x, y, z)
	mi.rotation.y = xoay
	goc.add_child(mi)
	return mi


func _than(x: float, y: float, z: float, sx: float, sy: float, sz: float) -> StaticBody3D:
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(sx, sz, sy)
	cs.shape = bs
	b.add_child(cs)
	b.position = _cuc(x, y, z)
	goc.add_child(b)
	return b


func _ban(x: float, y: float, sx: float, sy: float, cao: float) -> void:
	var go: Material = _mat("go", Color(0.45, 0.3, 0.18), 0.6)
	var sat: Material = _mat("sat", Color(0.3, 0.31, 0.33), 0.4, 0.6)
	_khoi(x, y, cao - 0.02, sx, sy, 0.04, go)
	for dx in [-1.0, 1.0]:
		for dy in [-1.0, 1.0]:
			_khoi(x + dx * (sx / 2.0 - 0.05), y + dy * (sy / 2.0 - 0.05), (cao - 0.04) / 2.0, 0.04, 0.04, cao - 0.04, sat)
	_than(x, y, cao / 2.0, sx, sy, cao)


func _dung_tram() -> void:
	var tx: float
	var ty: float
	var tz: float
	match id:
		"photo_scan":
			# máy scan phẳng đặt trên máy in A3 ở bàn máy tính góc trái + chồng hồ sơ
			tx = -1.62
			ty = 4.85
			tz = 1.0
			_khoi(tx, ty, 1.03, 0.46, 0.34, 0.06, _mat("scan", Color(0.82, 0.83, 0.84), 0.35))
			_khoi(tx, ty, 1.065, 0.4, 0.28, 0.01, _mat("kinh", Color(0.12, 0.15, 0.2), 0.1, 0.3))
			var mau_bia: Array = [Color(0.15, 0.35, 0.7), Color(0.75, 0.2, 0.15), Color(0.2, 0.55, 0.3), Color(0.9, 0.75, 0.2)]
			for k in 6:
				_khoi(-1.6, 3.86, 0.775 + k * 0.022, 0.31, 0.23, 0.02, _mat("bia%d" % (k % 4), mau_bia[k % 4], 0.8), 0.05 * float(k % 3 - 1))
		"photo_banner":
			tx = -0.15
			ty = 5.7
			tz = 0.85
			_ban(tx, ty, 1.3, 0.8, 0.78)
			var go2: Material = _mat("khung", Color(0.62, 0.45, 0.26), 0.7)
			_khoi(tx - 0.05, ty, 0.8, 0.9, 0.06, 0.03, go2)
			_khoi(tx - 0.05, ty + 0.5, 0.8, 0.9, 0.06, 0.03, go2)
			_khoi(tx - 0.47, ty + 0.25, 0.8, 0.06, 0.5, 0.03, go2)
			_khoi(tx + 0.37, ty + 0.25, 0.8, 0.06, 0.5, 0.03, go2)
			var cuon: MeshInstance3D = MeshInstance3D.new()
			var cm: CylinderMesh = CylinderMesh.new()
			cm.top_radius = 0.06
			cm.bottom_radius = 0.06
			cm.height = 1.0
			cuon.mesh = cm
			cuon.material_override = _mat("banner", Color(0.85, 0.15, 0.12), 0.6)
			cuon.position = _cuc(tx, ty - 0.25, 0.84)
			cuon.rotation = Vector3(0, 0, PI / 2.0)
			goc.add_child(cuon)
			_khoi(tx + 0.5, ty - 0.2, 0.84, 0.12, 0.05, 0.1, _mat("keo", Color(0.95, 0.95, 0.92), 0.4))
			_khoi(tx + 0.42, ty - 0.05, 0.81, 0.2, 0.06, 0.05, _mat("sung_ghim", Color(0.12, 0.12, 0.14), 0.5))
		"photo_cat":
			tx = 1.62
			ty = 6.15
			tz = 0.9
			_ban(tx, ty, 0.62, 0.72, 0.78)
			_khoi(tx, ty, 0.82, 0.5, 0.42, 0.08, _mat("xen", Color(0.16, 0.32, 0.27), 0.5))
			_khoi(tx, ty - 0.02, 0.865, 0.42, 0.3, 0.01, _mat("tham", Color(0.24, 0.45, 0.37), 0.8))
			_khoi(tx, ty + 0.17, 0.88, 0.44, 0.04, 0.03, _mat("thuoc", Color(0.95, 0.85, 0.35), 0.4, 0.3))
			_khoi(tx - 0.05, ty - 0.05, 0.885, 0.3, 0.21, 0.03, _mat("giay", Color(0.97, 0.97, 0.95), 0.9))
			var tay: MeshInstance3D = _khoi(tx + 0.27, ty - 0.02, 1.0, 0.04, 0.04, 0.34, _mat("sat", Color(0.3, 0.31, 0.33), 0.4, 0.6))
			tay.rotation.x = 0.35
			_khoi(tx + 0.27, ty - 0.08, 1.17, 0.07, 0.14, 0.07, _mat("tay_do", Color(0.85, 0.15, 0.12), 0.5))
	# thân tương tác (to hơn món đồ một chút cho dễ nhắm)
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(0.6, 0.3, 0.5) if id != "photo_banner" else Vector3(1.2, 0.2, 0.75)
	cs.shape = bs
	b.add_child(cs)
	b.position = _cuc(tx, ty, tz)
	b.collision_layer = 1
	goc.add_child(b)
	m._mark(b, "photo_tram", str(KIEU[id]["nhan"]))
	var l: Label3D = Label3D.new()
	l.text = str(KIEU[id]["nhan"])
	l.font = Settings.font(800)
	l.font_size = 48
	l.pixel_size = 0.0015
	l.outline_size = 12
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = _cuc(tx, ty, tz + 0.45)
	goc.add_child(l)
	m._gan_cham_than(l, Vector3(0, 0.2, 0)).visible = true


# ---------------------------------------------------------------- minigame

func tuong_tac(_t: Node) -> void:
	if not dang_lam or dang_mo:
		return
	if GameState.hunger < 10.0 or GameState.thirst < 10.0:
		m._say("Anh Thắng", "Mặt em tái mét rồi kìa. Đi ăn uống gì đã rồi làm tiếp, việc để đấy không ai lấy đâu.", m._noop, "")
		return
	_mo_game()


func _mo_game() -> void:
	_lop = CanvasLayer.new()
	_lop.layer = 25
	add_child(_lop)
	_game = load(str(KIEU[id]["game"])).new()
	_game.tieu_de = str(info.get("ten", ""))
	_game.da_lam = da_lam
	_game.tong = tong
	_game.hien_hd = not _da_hd
	_da_hd = true
	_game.xong_mot.connect(_xong_mot)
	_game.xin_dong.connect(dong_game)
	_lop.add_child(_game)
	dang_mo = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	m.hud.set_objective("")


func dong_game() -> void:
	if _lop != null and is_instance_valid(_lop):
		_lop.queue_free()
	_lop = null
	_game = null
	if dang_mo:
		dang_mo = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_dat_muc_tieu()


func _xong_mot(kq: Dictionary) -> void:
	match id:
		"photo_scan":
			da_lam += 1
			if int(kq.get("lan", 1)) == 1:
				lan_dau += 1
		"photo_banner":
			da_lam += 1
			tong_q += float(kq.get("q", 0.5))
		"photo_cat":
			if bool(kq.get("ok", false)):
				da_lam += 1
			else:
				hong += 1
	if da_lam >= tong:
		dang_lam = false        # chặn tick kết thúc lần nữa; tính tiền sau khi người chơi xem kết quả cuối
		get_tree().create_timer(1.6).timeout.connect(func():
			dang_lam = true
			_ket_thuc())


# ---------------------------------------------------------------- mỗi nửa giây (main._viec_tick)

func tick_nua_giay() -> void:
	if not dang_lam:
		return
	var g = GameState
	var het: float = float(info.get("ket_thuc", 1080))
	var phut: float = g.minutes
	_phut_cu = phut
	if phut >= het or g.day != int(g.viec()["bat_dau_ngay"]):
		_ket_thuc()
		return
	var thap: float = minf(g.hunger, g.thirst)
	if thap <= 40.0 and not _nhac_an and _trong_quan() and not m.hud.menu_open:
		_nhac_an = true
		dong_game()
		var h: float = phut / 60.0
		var t: String
		if h >= 10.5 and h < 13.5:
			t = "Trưa rồi, nghỉ tay đi ăn cơm đi em. Ăn xong về làm tiếp, không ai giành của em đâu."
		elif h < 10.5:
			t = "Ngồi cả buổi chưa uống miếng nước nào à? Ra mua chai nước đi em, khát quá làm hay sai lắm."
		else:
			t = "Chiều rồi mà em chưa ăn gì à? Ra ngoài ăn tạm cái bánh mì rồi làm tiếp em ơi."
		m.hud.show_menu("Anh Thắng", t, [{"label": "Vâng, em đi ngay", "cb": m._noop}, {"label": "Em làm nốt đã", "cb": m._noop}], t, "")
	elif thap > 55.0:
		_nhac_an = false


func _dat_muc_tieu() -> void:
	if not dang_lam or dang_mo:
		return
	var t: String = "%s: %d/%d   ·   Đến %s, bấm E để làm (đến %s)" % [str(info.get("ten", "")), da_lam, tong,
		str(KIEU[id]["noi"]), GameState.clock_of(int(info.get("ket_thuc", 1080)))]
	if id == "photo_cat" and hong > 0:
		t += "   ·   Hỏng %d tập" % hong
	m.hud.set_objective(t)


# ---------------------------------------------------------------- tính tiền

func tinh_tien() -> Dictionary:
	var phan: float = float(da_lam) / float(maxi(tong, 1))
	var tien: float = 0.0
	var q: float = 1.0
	match id:
		"photo_scan":
			q = float(lan_dau) / float(maxi(da_lam, 1))
			tien = 2000000.0 * phan * (0.55 + 0.45 * q)
		"photo_banner":
			q = tong_q / float(maxi(da_lam, 1))
			tien = 2000000.0 * phan * (0.5 + 0.5 * q)
		"photo_cat":
			tien = maxf(0.0, 2000000.0 * phan - 50000.0 * float(hong))
			q = 1.0 if hong == 0 else maxf(0.0, 1.0 - 0.1 * float(hong))
	return {"tien": int(round(tien / 10000.0)) * 10000, "phan": phan, "q": q}


func _ket_thuc() -> void:
	if not dang_lam:
		return
	dang_lam = false
	dong_game()
	GameState.toc_do_gio = 1.0
	var r: Dictionary = tinh_tien()
	var tien: int = int(r["tien"])
	var lines: Array = GameState.viec_xong(tien)
	m.hud.set_objective("")
	var chi_tiet: String = ""
	match id:
		"photo_scan":
			chi_tiet = "Đã scan: %d/%d hồ sơ  ·  Đạt ngay lần đầu: %d" % [da_lam, tong, lan_dau]
		"photo_banner":
			chi_tiet = "Đã dán: %d/%d banner  ·  Chất lượng trung bình: %d%%" % [da_lam, tong, int(float(r["q"]) * 100.0)]
		"photo_cat":
			chi_tiet = "Cắt đạt: %d/%d tập  ·  Hỏng: %d tập (−%s)" % [da_lam, tong, hong, GameState.fmt_money(50000 * hong)]
	var gio: String = GameState.clock_of(int(GameState.minutes))
	var t: String
	if tien <= 0:
		t = "Hôm nay em làm hỏng nhiều hơn làm được. Thôi, coi như hoà, anh không trả được đồng nào đâu."
	elif float(r["phan"]) >= 1.0 and float(r["q"]) >= 0.85:
		t = "Xong hết rồi à, mới %s. Làm đẹp đấy, khách chắc chắn ưng. Tiền công của em đây, %s. Có việc anh lại gọi." % [gio, GameState.fmt_money(tien)]
	elif float(r["phan"]) >= 1.0:
		t = "Xong rồi, nhưng có mấy chỗ chưa ưng lắm, anh phải sửa lại. Tiền công hôm nay %s, lần sau cẩn thận hơn nhé." % GameState.fmt_money(tien)
	else:
		t = "Hết giờ rồi mà việc vẫn còn dở. Anh trả theo phần em làm thôi nhé: %s." % GameState.fmt_money(tien)
	if not _trong_quan():
		t = "(Tin nhắn) Em về đâu rồi? Hết giờ rồi, anh chuyển khoản tiền công hôm nay cho em nhé. " + t
	var dong_kq: String = t + "\n\n" + chi_tiet + "\n" + "\n".join(PackedStringArray(lines))
	m.hud.show_menu("Anh Thắng  ·  " + gio, dong_kq, [{"label": "Cảm ơn anh", "cb": m._xong_chu_photo}], t, "")
	var gn: Node3D = goc
	goc = null
	if gn != null:
		get_tree().create_timer(60.0).timeout.connect(func(): if is_instance_valid(gn): gn.queue_free())
