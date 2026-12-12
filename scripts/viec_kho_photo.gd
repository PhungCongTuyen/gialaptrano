extends Node
## Việc "Bưng bê, sắp kho" ở quán photo anh Thắng (data/viec_lam.json: photo_kho).
##   Xe hàng đổ một đống thùng carton trên vỉa hè (bên trái cửa). Mỗi thùng in tên hàng và vạch màu đúng
##   màu biển kệ. Bê từng thùng vào kho sau rèm, đến đúng kệ bấm E: hàng trong thùng được xếp lên kệ,
##   số % trên kệ tăng dần. Thùng nặng thì đi chậm, không chạy được. Sai kệ thì không đặt được (không trừ tiền).
##   Đầy hết các kệ là xong việc (anh Thắng trả tiền luôn); đến 17:00 chưa xong thì trả theo phần đã làm.
##   Việc nặng nên đói / khát nhanh gấp rưỡi; xuống 40 anh Thắng nhắc ăn uống (tuỳ giờ), dưới 20 đi chậm
##   hơn, dưới 10 phải đi ăn uống mới được làm tiếp.

const LOAI: Dictionary = {
	"giay": {"ten": "thùng giấy A4", "nhan": "GIẤY A4", "kieu": "om", "he_so": 0.62, "cam_chay": true, "moi_thung": 4, "co": Vector3(0.46, 0.3, 0.32)},
	"muc": {"ten": "thùng mực in", "nhan": "MỰC IN", "kieu": "om", "he_so": 0.78, "cam_chay": true, "moi_thung": 4, "co": Vector3(0.42, 0.26, 0.3)},
	"ghim": {"ten": "thùng ghim", "nhan": "GHIM BẤM", "kieu": "om", "he_so": 0.92, "cam_chay": false, "moi_thung": 8, "co": Vector3(0.32, 0.2, 0.24)},
	"bang_dinh": {"ten": "thùng băng dính", "nhan": "BĂNG DÍNH", "kieu": "om", "he_so": 0.9, "cam_chay": false, "moi_thung": 4, "co": Vector3(0.38, 0.24, 0.3)},
	"banner": {"ten": "thùng banner", "nhan": "BANNER", "kieu": "vai", "he_so": 0.72, "cam_chay": true, "moi_thung": 3, "co": Vector3(1.15, 0.18, 0.18)},
}
const TON_TU: float = 0.2            # kệ lúc đầu còn 20-35% hàng
const TON_DEN: float = 0.35
const TOC_DO_GIO: float = 0.667     # đồng hồ chạy ~1 phút game / giây trong lúc làm
const XEP_MOT_MON: float = 0.16      # giây thật để xếp một món từ thùng lên kệ

var m                       # main.gd
var info: Dictionary = {}
var qp: Dictionary = {}     # main.quan_photo
var goc: Node3D = null      # chứa mọi đồ của việc này (con của gốc quán)
var dang_lam: bool = false
var dong: Array = []        # thùng còn trên vỉa hè: [{loai, node, chong}]
var chong: Array = []       # các chồng thùng: [{x, y, nodes: []}]
var tong_hang: int = 0      # số thùng
var da_xep: int = 0
var loi: int = 0           # (không dùng để trừ tiền nữa)
var dang_xep: int = 0       # số thùng đang được dỡ lên kệ
var mang_loai: String = ""
var ke: Dictionary = {}     # id -> {body, cho: [Transform3D], do: [Node3D], bang: {nhan, thanh, rong}}
var _nhac_an: bool = false
var _phut_cu: float = 0.0
var _mats: Dictionary = {}


func bat_dau(main_node, job: Dictionary) -> void:
	m = main_node
	info = job
	qp = m.quan_photo
	if qp.is_empty():
		return
	_don_dep()
	goc = Node3D.new()
	goc.name = "ViecKhoPhoto"
	(qp["root"] as Node3D).add_child(goc)
	dang_lam = true
	da_xep = 0
	loi = 0
	dang_xep = 0
	mang_loai = ""
	_nhac_an = false
	_phut_cu = GameState.minutes
	GameState.toc_do_gio = TOC_DO_GIO
	_dung_ke()
	_dung_dong_thung()
	_dat_muc_tieu()
	var t: String = "Xe chú Hải vừa đổ hàng ngoài vỉa hè bên trái cửa kia. Em bê từng thùng vào kho sau rèm, thùng nào màu gì thì lên kệ có biển màu đấy, xếp đến khi kệ đầy. Thùng giấy nặng lắm, ôm từ từ thôi."
	m.hud.show_menu("Anh Thắng", t, [{"label": "Vâng ạ", "cb": m._xong_chu_photo}], t, "")


func _don_dep() -> void:
	if goc != null and is_instance_valid(goc):
		goc.queue_free()
	goc = null
	ke = {}
	dong = []
	chong = []


# ---------------------------------------------------------------- toạ độ (Blender của model quán -> thế giới)

func _cuc(x: float, y: float, z: float) -> Vector3:
	return Vector3(float(qp["cx"]) + x, z, float(qp["f"]) - y)


## Hướng "vào trong quán" (Blender +y) trên mặt phẳng thế giới.
func _huong_vao() -> Vector3:
	return ((qp["root"] as Node3D).global_transform.basis * Vector3(0, 0, -1)).normalized()


func _trong_quan() -> bool:
	if m == null or m.player == null:
		return false
	var lp: Vector3 = (qp["root"] as Node3D).to_local(m.player.global_position)
	var bx: float = lp.x - float(qp["cx"])
	var by: float = float(qp["f"]) - lp.z
	return bx > -2.8 and bx < 2.8 and by > -3.5 and by < 12.6


# ---------------------------------------------------------------- hình đồ vật

func _mat(key: String, c: Color, rough: float = 0.7) -> StandardMaterial3D:
	if not _mats.has(key):
		var mt: StandardMaterial3D = StandardMaterial3D.new()
		mt.albedo_color = c
		mt.roughness = rough
		_mats[key] = mt
	return _mats[key]


func _hop(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _tru(parent: Node3D, r: float, h: float, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 18
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


## Một món hàng xếp trên kệ (gốc ở tâm, trục dài theo X).
func tao_mon(loai: String) -> Node3D:
	var o: Node3D = Node3D.new()
	match loai:
		"giay":
			# chồng 5 ram giấy, giấy gói trắng có băng xanh
			for i in 5:
				_hop(o, Vector3(0.3, 0.048, 0.21), Vector3(0, -0.1 + i * 0.05, 0), _mat("ram", Color(0.95, 0.95, 0.93), 0.8))
				_hop(o, Vector3(0.08, 0.049, 0.212), Vector3(-0.06, -0.1 + i * 0.05, 0), _mat("ram_xanh", Color(0.12, 0.32, 0.72), 0.6))
		"muc":
			_hop(o, Vector3(0.36, 0.13, 0.12), Vector3.ZERO, _mat("muc_den", Color(0.05, 0.05, 0.06), 0.45))
			_hop(o, Vector3(0.362, 0.03, 0.122), Vector3(0, 0.02, 0), _mat("muc_do", Color(0.75, 0.08, 0.06), 0.45))
		"ghim":
			_hop(o, Vector3(0.16, 0.08, 0.11), Vector3.ZERO, _mat("ghim_vang", Color(0.92, 0.74, 0.12), 0.5))
			_hop(o, Vector3(0.161, 0.015, 0.111), Vector3(0, 0.033, 0), _mat("ghim_den", Color(0.08, 0.08, 0.08), 0.5))
		"bang_dinh":
			for k in 3:
				_tru(o, 0.048, 0.048, Vector3(-0.1 + k * 0.1, 0, 0), Vector3(PI / 2.0, 0, 0), _mat("bang_dinh", Color(0.78, 0.6, 0.35), 0.35))
		"banner":
			_tru(o, 0.055, 1.1, Vector3.ZERO, Vector3(0, 0, PI / 2.0), _mat("banner_trang", Color(0.93, 0.93, 0.9), 0.6))
			_tru(o, 0.057, 0.12, Vector3(0.25, 0, 0), Vector3(0, 0, PI / 2.0), _mat("banner_xanh", Color(0.1, 0.35, 0.75), 0.6))
			_tru(o, 0.057, 0.12, Vector3(-0.25, 0, 0), Vector3(0, 0, PI / 2.0), _mats["banner_xanh"])
	return o


func _mau_ke(id: String) -> Color:
	for k in qp.get("ke", []):
		if str(k["id"]) == id:
			return k["mau"]
	return Color.GRAY


## Thùng carton (gốc ở tâm, trục dài theo X): băng keo, vạch màu kệ quanh thân, tên hàng in hai mặt.
func tao_thung(loai: String) -> Node3D:
	var L: Dictionary = LOAI[loai]
	var c: Vector3 = L["co"]
	var o: Node3D = Node3D.new()
	_hop(o, c, Vector3.ZERO, _mat("carton", Color(0.56, 0.41, 0.25), 0.9))
	_hop(o, Vector3(c.x + 0.004, 0.012, c.z * 0.3), Vector3(0, c.y / 2.0, 0), _mat("bang_keo", Color(0.68, 0.55, 0.33), 0.4))
	var mk: Color = _mau_ke(loai)
	_hop(o, Vector3(c.x * 0.22 if loai != "banner" else 0.12, c.y + 0.004, c.z + 0.004), Vector3(-c.x * 0.32, 0, 0), _mat("vach_" + loai, mk, 0.6))
	for mat_z in [1.0, -1.0]:
		var l: Label3D = Label3D.new()
		l.text = str(L["nhan"])
		l.font = Settings.font(800)
		l.font_size = 48
		l.pixel_size = 0.0016 if loai != "ghim" else 0.0012
		l.modulate = Color(0.12, 0.08, 0.05)
		l.outline_size = 0
		l.position = Vector3(c.x * 0.12, 0, (c.z / 2.0 + 0.003) * mat_z)
		if mat_z < 0.0:
			l.rotation.y = PI
		o.add_child(l)
	return o


# ---------------------------------------------------------------- kệ, % trên kệ, đống thùng

func _dung_ke() -> void:
	for k in qp.get("ke", []):
		var id: String = str(k["id"])
		var x0: float = float(k["x0"])
		var x1: float = float(k["x1"])
		var y0: float = float(k["y0"])
		var y1: float = float(k["y1"])
		var cho: Array = []
		if id == "banner":
			for hang in 2:
				for i in 6:
					var t: Transform3D = Transform3D(Basis(Vector3(0, 0, 1), PI / 2.0), _cuc(x0 + 0.15 + i * 0.3, y0 + 0.14 + hang * 0.26, 0.6))
					cho.append(t)
		else:
			var dai: float = {"giay": 0.32, "muc": 0.36, "ghim": 0.16, "bang_dinh": 0.3}[id]
			var cao: float = {"giay": 0.25, "muc": 0.13, "ghim": 0.08, "bang_dinh": 0.1}[id]
			for z in [0.12, 0.57, 1.02, 1.47]:
				var y: float = y0 + 0.08 + dai / 2.0
				while y + dai / 2.0 < y1 - 0.05:
					# trục dài món đồ chạy dọc kệ (Blender +y -> thế giới -z)
					cho.append(Transform3D(Basis(Vector3.UP, PI / 2.0), _cuc((x0 + x1) / 2.0, y, float(z) + cao / 2.0)))
					y += dai + 0.04
		# thân tương tác: tấm mỏng phía lối đi (kệ đã có va chạm riêng)
		var b: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		if id == "banner":
			bs.size = Vector3(x1 - x0, 1.0, 0.08)
			b.position = _cuc((x0 + x1) / 2.0, y0 - 0.05, 0.5)
		else:
			bs.size = Vector3(0.08, 2.0, y1 - y0)
			b.position = _cuc(x1 + 0.05 if x0 < 0.0 else x0 - 0.05, (y0 + y1) / 2.0, 1.0)
		cs.shape = bs
		b.add_child(cs)
		goc.add_child(b)
		m._mark(b, "kho_ke", "Kệ " + str(k["ten"]).to_lower())
		b.set_meta("ke", id)
		# biển: tên kệ + % hàng + thanh tiến độ, quay ra lối đi
		var bien: Node3D = Node3D.new()
		var rong: float = 1.2
		if id == "banner":
			bien.position = _cuc((x0 + x1) / 2.0, y0 - 0.03, 1.12)
		elif x0 < 0.0:
			bien.position = _cuc(x1 + 0.035, (y0 + y1) / 2.0, 1.9)
			bien.rotation.y = PI / 2.0
		else:
			bien.position = _cuc(x0 - 0.035, (y0 + y1) / 2.0, 1.9)
			bien.rotation.y = -PI / 2.0
		goc.add_child(bien)
		var ten: Label3D = Label3D.new()
		ten.text = str(k["ten"])
		ten.font = Settings.font(800)
		ten.font_size = 72
		ten.pixel_size = 0.0022
		ten.modulate = k["chu_mau"]
		ten.outline_size = 0
		ten.position = Vector3(0, 0.18, 0)
		bien.add_child(ten)
		_mieng(bien, Vector3(rong + 0.03, 0.1, 0), Color(0.08, 0.08, 0.09), Vector3(0, 0, 0))
		var thanh: MeshInstance3D = _mieng(bien, Vector3(rong, 0.07, 0), Color(0.2, 0.7, 0.3), Vector3(0, 0, 0.003))
		var nhan: Label3D = Label3D.new()
		nhan.font = Settings.font(800)
		nhan.font_size = 64
		nhan.pixel_size = 0.0021
		nhan.outline_size = 10
		nhan.outline_modulate = Color(0, 0, 0, 0.85)
		nhan.position = Vector3(0, -0.11, 0.004)
		bien.add_child(nhan)
		ke[id] = {"body": b, "cho": cho, "do": [], "bang": {"nhan": nhan, "thanh": thanh, "rong": rong}}
		var ton: int = int(round(cho.size() * GameState.rng.randf_range(TON_TU, TON_DEN)))
		for _i in ton:
			_them_len_ke(id)
		_cap_nhat_bang(id)


## Miếng chữ nhật phẳng không đổ bóng, không chịu ánh sáng (biển %).
func _mieng(parent: Node3D, size: Vector3, c: Color, pos: Vector3) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(size.x, size.y)
	mi.mesh = q
	var mt: StandardMaterial3D = StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color = c
	mi.material_override = mt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	parent.add_child(mi)
	return mi


func phan_tram(id: String) -> int:
	var k: Dictionary = ke[id]
	return int(round(100.0 * float((k["do"] as Array).size()) / float(maxi((k["cho"] as Array).size(), 1))))


func _cap_nhat_bang(id: String) -> void:
	var bg: Dictionary = ke[id]["bang"]
	var p: int = phan_tram(id)
	var c: Color = Color(0.9, 0.25, 0.2) if p < 50 else (Color(0.95, 0.75, 0.15) if p < 100 else Color(0.3, 0.85, 0.35))
	var nhan: Label3D = bg["nhan"]
	nhan.text = "%d%%" % p
	nhan.modulate = c
	var thanh: MeshInstance3D = bg["thanh"]
	var rong: float = float(bg["rong"])
	var w: float = maxf(0.001, rong * float(p) / 100.0)
	(thanh.mesh as QuadMesh).size = Vector2(w, 0.07)
	thanh.position.x = -rong / 2.0 + w / 2.0
	(thanh.material_override as StandardMaterial3D).albedo_color = c


## Thêm một món vào chỗ trống kế tiếp trên kệ. false nếu kệ đầy.
func _them_len_ke(id: String) -> bool:
	var k: Dictionary = ke[id]
	var dsd: Array = k["do"]
	if dsd.size() >= (k["cho"] as Array).size():
		return false
	var h: Node3D = tao_mon(id)
	h.transform = k["cho"][dsd.size()]
	goc.add_child(h)
	dsd.append(h)
	return true


func _dung_dong_thung() -> void:
	# số thùng mỗi loại vừa đủ để làm đầy kệ
	var ds: Array = []
	for id in ke:
		var thieu: int = (ke[id]["cho"] as Array).size() - (ke[id]["do"] as Array).size()
		var n: int = int(ceil(float(thieu) / float(LOAI[id]["moi_thung"])))
		for _i in n:
			ds.append(id)
	ds.shuffle()
	tong_hang = ds.size()
	dong = []
	# 6 chồng thùng trên vỉa hè bên trái cửa; thùng banner dài nằm riêng sát mép
	chong = []
	for xx in [-0.7, -1.2, -1.7]:
		for yy in [-1.35, -1.8]:
			chong.append({"x": xx, "y": yy, "nodes": [], "banner": false})
	chong.append({"x": -2.25, "y": -1.6, "nodes": [], "banner": true})
	var i: int = 0
	for id in ds:
		var cg: Dictionary
		if id == "banner":
			cg = chong[chong.size() - 1]
		else:
			cg = chong[i % 6]
			i += 1
		var b: StaticBody3D = StaticBody3D.new()
		b.add_child(tao_thung(id))
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = LOAI[id]["co"]
		cs.shape = bs
		b.add_child(cs)
		goc.add_child(b)
		m._mark(b, "kho_dong", "Bê " + str(LOAI[id]["ten"]))
		b.set_meta("loai", id)
		(cg["nodes"] as Array).append(b)
		dong.append({"loai": id, "node": b, "chong": cg})
	for cg in chong:
		_xep_chong(cg)


## Đặt lại các thùng trong một chồng (thùng dưới bị lấy thì thùng trên tụt xuống).
func _xep_chong(cg: Dictionary) -> void:
	var z: float = 0.0
	var j: int = 0
	for b in cg["nodes"]:
		var id: String = str((b as Node).get_meta("loai"))
		var c: Vector3 = LOAI[id]["co"]
		var rot: Basis = Basis(Vector3.UP, PI / 2.0 if bool(cg["banner"]) else (0.06 * float(j % 3 - 1)))
		(b as Node3D).transform = Transform3D(rot, _cuc(float(cg["x"]), float(cg["y"]), z + c.y / 2.0))
		z += c.y
		j += 1


# ---------------------------------------------------------------- tương tác

func tuong_tac(t: Node) -> void:
	if not dang_lam:
		return
	var kind: String = str(t.get_meta("interact", ""))
	if GameState.hunger < 10.0 or GameState.thirst < 10.0:
		m._say("Anh Thắng", "Em mệt lả rồi kìa, đi ăn uống gì đã rồi làm tiếp. Bê vác lúc này ngã ra đấy thì khổ.", m._noop, "")
		return
	match kind:
		"kho_dong":
			_be_tu_dong(t)
		"kho_ke":
			_toi_ke(str(t.get_meta("ke", "")))
		"kho_quay":
			pass


func _be_tu_dong(t: Node) -> void:
	if mang_loai != "":
		m.hud.toast("Đang bê %s rồi. Mang vào kho xếp lên kệ đã." % str(LOAI[mang_loai]["ten"]), 2.5)
		return
	var id: String = str(t.get_meta("loai", ""))
	for i in dong.size():
		if dong[i]["node"] == t:
			var cg: Dictionary = dong[i]["chong"]
			(cg["nodes"] as Array).erase(t)
			dong.remove_at(i)
			_xep_chong(cg)
			break
	(t as Node).queue_free()
	_cam(id)


func _toi_ke(id: String) -> void:
	if id == "":
		return
	if mang_loai == "":
		var p: int = phan_tram(id)
		m.hud.toast("Kệ %s: %d%%. %s" % [_ten_ke(id), p, "Đầy rồi." if p >= 100 else "Ra vỉa hè bê thêm thùng vào."], 2.5)
		return
	if mang_loai != id:
		# không cho đặt nhầm, cũng không trừ tiền: chỉ nhắc đúng kệ
		m.hud.toast("Kệ này để %s. %s phải lên kệ %s." % [_ten_ke(id), _hoa_dau(str(LOAI[mang_loai]["ten"])), _ten_ke(mang_loai)], 3.5)
		return
	_tha()
	da_xep += 1
	dang_xep += 1
	_dat_muc_tieu()
	_do_thung(id)


## Dỡ thùng: từng món hiện lên kệ, % tăng dần.
func _do_thung(id: String) -> void:
	for _i in int(LOAI[id]["moi_thung"]):
		if not dang_lam or not ke.has(id):
			return
		if not _them_len_ke(id):
			break
		_cap_nhat_bang(id)
		await get_tree().create_timer(XEP_MOT_MON).timeout
	dang_xep -= 1
	if dang_lam and ke.has(id) and phan_tram(id) >= 100:
		m.hud.toast("Kệ %s đầy rồi." % _ten_ke(id), 2.0)
	_dat_muc_tieu()
	if dang_lam and dong.is_empty() and mang_loai == "" and dang_xep == 0:
		_ket_thuc()


func _cam(id: String) -> void:
	var L: Dictionary = LOAI[id]
	mang_loai = id
	var he_so: float = float(L["he_so"])
	if GameState.hunger < 20.0 or GameState.thirst < 20.0:
		he_so *= 0.8
	m.player.be(tao_thung(id), str(L["kieu"]), he_so, bool(L["cam_chay"]))
	_dat_muc_tieu()


func _tha() -> void:
	mang_loai = ""
	m.player.be_tha()


func _hoa_dau(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1)


func _ten_ke(id: String) -> String:
	for k in qp.get("ke", []):
		if str(k["id"]) == id:
			return str(k["ten"]).to_lower()
	return id


# ---------------------------------------------------------------- mỗi nửa giây (main._viec_tick)

func tick_nua_giay() -> void:
	if not dang_lam:
		return
	var g = GameState
	var het: float = float(info.get("ket_thuc", 1020))
	var phut: float = g.minutes
	var troi: float = maxf(0.0, phut - _phut_cu)
	if phut < _phut_cu - 600.0:
		troi = 0.0      # qua ngày: không tính
	_phut_cu = phut
	if phut >= het or g.day != int(g.viec()["bat_dau_ngay"]):
		_ket_thuc()
		return
	var o_quan: bool = _trong_quan()
	# việc nặng: đói / khát nhanh gấp rưỡi khi đang làm trong quán
	if o_quan and troi > 0.0:
		g.hunger = maxf(0.0, g.hunger - troi * 0.5 * g.HUNGER_PER_HOUR / 60.0)
		g.thirst = maxf(0.0, g.thirst - troi * 0.5 * g.THIRST_PER_HOUR / 60.0)
	# nhắc ăn uống khi xuống 40 (một lần mỗi lần tụt), lời nhắc theo giờ
	var thap: float = minf(g.hunger, g.thirst)
	if thap <= 40.0 and not _nhac_an and o_quan and not m.hud.menu_open:
		_nhac_an = true
		var h: float = phut / 60.0
		var t: String
		if h >= 10.5 and h < 13.5:
			t = "Trưa rồi, em đi ăn cơm đi rồi về làm tiếp. Hàng để đấy không ai lấy đâu, ăn no mới có sức mà bê."
		elif h < 10.5:
			t = "Uống miếng nước đã em, bê vác ra mồ hôi khát lắm. Ra siêu thị hay quán nào mua chai nước đi."
		else:
			t = "Chiều rồi mà em chưa ăn gì à? Ra ngoài ăn tạm cái bánh mì rồi làm tiếp em ơi."
		if g.thirst < g.hunger and h >= 10.5:
			t += " Nhớ uống nước nữa."
		m.hud.show_menu("Anh Thắng", t, [{"label": "Vâng, em đi ngay", "cb": m._noop}, {"label": "Em làm nốt đã", "cb": m._noop}], t, "")
	elif thap > 55.0:
		_nhac_an = false


func _dat_muc_tieu() -> void:
	if not dang_lam:
		return
	var t: String = "Xếp hàng vào kho: %d/%d thùng" % [da_xep, tong_hang]
	if mang_loai != "":
		t += "   ·   Đang bê: %s → kệ %s" % [str(LOAI[mang_loai]["ten"]), _ten_ke(mang_loai)]
	m.hud.set_objective(t)


# ---------------------------------------------------------------- tính tiền (xếp xong, hoặc 17:00)

func tinh_tien() -> Dictionary:
	var phan: float = float(da_xep) / float(maxi(tong_hang, 1))
	var tien: float = 2000000.0 * phan
	return {"tien": int(round(tien / 10000.0)) * 10000, "phan": phan}


func _ket_thuc() -> void:
	if not dang_lam:
		return
	dang_lam = false
	_tha()
	GameState.toc_do_gio = 1.0
	var r: Dictionary = tinh_tien()
	var tien: int = int(r["tien"])
	var lines: Array = GameState.viec_xong(tien)
	m.hud.set_objective("")
	var chi_tiet: String = "Đã xếp: %d/%d thùng" % [da_xep, tong_hang]
	var t: String
	if tien <= 0:
		t = "Hôm nay em có làm được gì đâu. Thôi, coi như anh không thuê nữa nhé."
	elif float(r["phan"]) >= 1.0:
		t = "Xong hết rồi à, mới %s. Nhanh nhẹn, cẩn thận, kệ nào cũng đầy. Tiền công của em đây, %s. Có việc anh lại đăng lên mạng gọi em." % [GameState.clock_of(int(GameState.minutes)), GameState.fmt_money(tien)]
	else:
		t = "Năm giờ rồi mà hàng vẫn còn ngoài vỉa hè. Anh trả theo phần em làm thôi nhé: %s." % GameState.fmt_money(tien)
	if not _trong_quan():
		t = "(Tin nhắn) Em về đâu rồi? 5 giờ rồi, anh chuyển khoản tiền công hôm nay cho em nhé. " + t
	var dong_kq: String = t + "\n\n" + chi_tiet + "\n" + "\n".join(PackedStringArray(lines))
	m.hud.show_menu("Anh Thắng  ·  " + GameState.clock_of(int(GameState.minutes)), dong_kq, [{"label": "Cảm ơn anh", "cb": m._xong_chu_photo}], t, "")
	_don_dep_tre()


func _don_dep_tre() -> void:
	# để hàng trên kệ thêm một lúc cho đẹp
	var gn: Node3D = goc
	goc = null
	ke = {}
	dong = []
	chong = []
	if gn != null:
		get_tree().create_timer(60.0).timeout.connect(func(): if is_instance_valid(gn): gn.queue_free())
