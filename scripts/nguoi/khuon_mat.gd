class_name KhuonMat
extends Node3D
## Đầu người có cử động: chớp mắt, đảo mắt, nhìn theo một điểm, cảm xúc, nhép miệng tiếng Việt.
## Các hình cử động nướng từ bộ cơ mặt MetaHuman (tools/nguoi/xuat_mat.py). Dùng: nap("ba_tra"); nhin = Vector3(...); cam_xuc("vui"); noi("Cháu uống trà không?")

const CAM: Dictionary = {
	"thuong": {},
	"vui": {"cuoi": 0.62, "cuoi_mat": 0.55, "may_ngoai": 0.12},
	"cuoi_to": {"cuoi": 0.95, "cuoi_mat": 0.9, "ha": 0.22, "moi_tren": 0.30, "may_ngoai": 0.15},
	"buon": {"may_trong": 0.8, "meu": 0.55, "cam_len": 0.25, "nhin_xuong_them": 0.25},
	"gian": {"may_xuong": 0.95, "nheo": 0.45, "bam_moi": 0.5, "nhan_mui": 0.25},
	"ngac_nhien": {"may_trong": 0.9, "may_ngoai": 0.9, "trung": 0.6, "ha": 0.28},
	"lo": {"may_trong": 0.7, "may_xuong": 0.25, "cang": 0.25, "bam_moi": 0.2},
	"nghi_ngo": {"may_ngoaiL": 0.8, "may_xuongR": 0.5, "nheoR": 0.35, "meuR": 0.35},
}
const NGUYEN: Dictionary = {"a": ["k_a", 1.0], "ă": ["k_a", 0.9], "â": ["k_a", 0.55], "ơ": ["k_a", 0.5], "e": ["k_e", 1.0], "ê": ["k_e", 0.75], "i": ["k_i", 0.95], "y": ["k_i", 0.95], "o": ["k_o", 1.0], "ô": ["k_o", 0.9], "u": ["k_u", 1.0], "ư": ["k_i", 0.45]}
const DAU: Dictionary = {"b": "k_m", "m": "k_m", "p": "k_m", "v": "k_v", "ph": "k_v", "l": "k_l", "n": "k_l", "nh": "k_l", "t": "k_l", "th": "k_l", "đ": "k_l", "d": "k_s", "gi": "k_s", "s": "k_s", "x": "k_s", "ch": "k_s", "tr": "k_s", "r": "k_s", "q": "k_u", "qu": "k_u"}
const BO_DAU: Dictionary = {"àáảãạ": "a", "ằắẳẵặ": "ă", "ầấẩẫậ": "â", "èéẻẽẹ": "e", "ềếểễệ": "ê", "ìíỉĩị": "i", "òóỏõọ": "o", "ồốổỗộ": "ô", "ờớởỡợ": "ơ", "ùúủũụ": "u", "ừứửữự": "ư", "ỳýỷỹỵ": "y"}

var da: MeshInstance3D
var may: MeshInstance3D
var mat_l: Node3D
var luoi: Node3D
var he: Node3D                           ## nút mang hướng của đầu (đầu rời: chính nó; cả người: gắn vào xương đầu)
var mat_r: Node3D
var nhin: Vector3 = Vector3.INF          ## điểm đang nhìn (toạ độ thế giới); INF = nhìn thẳng
var dang_noi: bool = false
var tu_song: bool = true                 ## tự chớp, tự đảo mắt
var _so: Dictionary = {}                 ## tên hình -> chỉ số ở lưới da
var _sm: Dictionary = {}
var _sua: Array = []
var _w: Dictionary = {}
var _cx: Dictionary = {}                 ## trọng số cảm xúc hiện tại
var _cx_dich: Dictionary = {}
var _phim: Array = []                    ## [thời điểm, hình, độ mạnh, nửa bề rộng]
var _tn: float = 0.0
var _het: float = 0.0
var _t: float = 0.0
var _chop_luc: float = 1.5
var _chop: float = -1.0
var _goc: Vector2 = Vector2.ZERO         ## hướng mắt (ngang trái +, xuống +), độ
var _lac: Vector2 = Vector2.ZERO
var _lac_luc: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func nap(ten: String, bac: float = 0.30, hat: int = 1, tep: String = "dau") -> void:
	_rng.seed = hat
	var g: Node3D = (load("res://models/nguoi/%s/%s.glb" % [ten, tep]) as PackedScene).instantiate()
	luoi = g
	he = self
	add_child(g)
	da = g.find_child("Da", true, false)
	may = g.find_child("LongMay", true, false)
	mat_l = g.find_child("MatL", true, false)
	mat_r = g.find_child("MatR", true, false)
	for i in da.mesh.get_blend_shape_count():
		var n: String = da.mesh.get_blend_shape_name(i)
		_so[n] = i
		if n.contains("+"):
			_sua.append([n, n.get_slice("+", 0), n.get_slice("+", 1)])
	for i in may.mesh.get_blend_shape_count():
		_sm[may.mesh.get_blend_shape_name(i)] = i
	_vat_lieu(g, "res://textures/nguoi/%s/" % ten, bac)


func _sh(ten: String, ts: Dictionary) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = load("res://shaders/nguoi/%s.gdshader" % ten)
	for k in ts:
		m.set_shader_parameter(k, ts[k])
	return m


func _vat_lieu(g: Node3D, d: String, bac: float) -> void:
	var toc: Dictionary = {"ti_bac": bac}
	var vl: Dictionary = {
		"Da": _sh("da", {"mau": load(d + "da_mau.jpg"), "phap": load(d + "da_nor.jpg"), "srm": load(d + "da_srm.jpg"), "chan_toc": load(d + "chan_toc.png"), "mau_toc": Color(0.10, 0.09, 0.085).lerp(Color(0.36, 0.34, 0.32), bac * 0.6)}),
		"NhanCau": _sh("mat", {"mau": load(d + "mat_mau.jpg"), "phap": load(d + "mat_nor.jpg")}),
		"Toc0": _sh("toc", toc.merged({"anh": load(d + "toc.png"), "tu_da": true})),
		"Toc1": _sh("toc", toc.merged({"anh": load(d + "toc.png")})),
		"LongMay": _sh("toc", {"anh": load(d + "may.png"), "ti_bac": bac * 0.4, "bong": 0.1, "dam": 0.62, "nen": Vector3(0.030, 0.023, 0.018), "bac": Vector3(0.20, 0.19, 0.18)}),
		"Mi": _sh("toc", {"anh": load(d + "mi.png"), "bong": 0.1, "dam": 0.55, "nen": Vector3(0.02, 0.015, 0.012)}),
	}
	vl["Rang"] = _sh("rang", {"mau": load(d + "rang_mau.jpg"), "phap": load(d + "rang_nor.jpg")})
	var k: StandardMaterial3D = StandardMaterial3D.new()
	k.albedo_color = Color(0.52, 0.25, 0.22)
	k.roughness = 0.2
	vl["Khoe"] = k
	var n: StandardMaterial3D = StandardMaterial3D.new()
	n.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	n.albedo_color = Color(0.9, 0.85, 0.85, 0.06)
	n.roughness = 0.03
	vl["NuocMat"] = n
	if ResourceLoader.exists(d + "vai_bo.jpg"):
		vl["DaThan"] = _sh("da", {"mau": load(d + "than_mau.jpg"), "phap": load(d + "than_nor.jpg"), "srm": load(d + "than_srm.jpg"), "moi_sang": 0.0, "vien_mi": 0.0, "kin": 1.0, "phap_manh": 0.5})
		vl["Ao"] = _sh("vai", {"hoa": load(d + "vai_bo.jpg"), "phap": load(d + "ao_nor.jpg"), "orm": load(d + "ao_orm.jpg"), "vien": load(d + "ao_vien.jpg"), "lap": 4.0})
		vl["Quan"] = _sh("vai", {"hoa": load(d + "vai_bo.jpg"), "phap": load(d + "quan_nor.jpg"), "orm": load(d + "quan_orm.jpg"), "lap": 5.2})
		var dp: StandardMaterial3D = StandardMaterial3D.new()
		dp.albedo_color = Color(0.20, 0.115, 0.075)
		dp.roughness = 0.62
		dp.normal_enabled = true
		dp.normal_texture = load(d + "dep_nor.jpg")
		dp.ao_enabled = true
		dp.ao_texture = load(d + "dep_orm.jpg")
		dp.ao_light_affect = 0.3
		vl["Dep"] = dp
	var ao: StandardMaterial3D = StandardMaterial3D.new()
	ao.albedo_color = Color(0.36, 0.20, 0.23)
	ao.roughness = 0.9
	ao.cull_mode = BaseMaterial3D.CULL_DISABLED
	vl["AoTam"] = ao
	for c in g.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = c
		for i in mi.mesh.get_surface_count():
			var t: String = mi.mesh.surface_get_material(i).resource_name
			if vl.has(t):
				mi.set_surface_override_material(i, vl[t])


# ---------------------------------------------------------------- dùng từ ngoài
func cam_xuc(ten: String, manh: float = 1.0) -> void:
	_cx_dich.clear()
	for k in CAM[ten]:
		for h in ([k] if _so.has(k) or not _so.has(k + "L") else [k + "L", k + "R"]):
			_cx_dich[h] = CAM[ten][k] * manh


func chop_mat() -> void:
	_chop = 0.0


## Nhép miệng theo câu tiếng Việt; dai > 0: ép cho vừa độ dài (giây) của tiếng nói
func noi(cau: String, dai: float = 0.0) -> float:
	_phim.clear()
	var t: float = 0.06
	for tu in cau.to_lower().split(" ", false):
		var nghi: float = 0.0
		var s: String = ""
		for c in tu:
			if c in ",.?!…:;":
				nghi = 0.34 if c != "," else 0.22
			else:
				s += c
		t = _am_tiet(s, t) + nghi
	_het = t + 0.12
	if dai > 0.0:
		var k: float = dai / _het
		for p in _phim:
			p[0] *= k
			p[3] *= k
		_het = dai
	_tn = 0.0
	dang_noi = true
	return _het


func _bo_thanh(c: String) -> String:
	for k in BO_DAU:
		if k.contains(c):
			return BO_DAU[k]
	return c


func _am_tiet(tu: String, t: float) -> float:
	var s: String = ""
	for c in tu:
		s += _bo_thanh(c)
	if s.is_empty():
		return t
	var i: int = 0
	while i < s.length() and not NGUYEN.has(s[i]):
		i += 1
	var dau: String = s.substr(0, i)
	if (dau == "q" or (dau == "g" and s.length() > i + 1 and s[i] == "i" and NGUYEN.has(s[i + 1]))) and i < s.length():
		dau += s[i]
		i += 1
	var ng: Array = []
	while i < s.length() and NGUYEN.has(s[i]):
		ng.append(s[i])
		i += 1
	var cuoi: String = s.substr(i)
	var d: float = 0.0
	if DAU.has(dau):
		_phim.append([t + 0.03, DAU[dau], 1.0 if DAU[dau] in ["k_m", "k_v"] else 0.6, 0.065])
		d = 0.06
	var dn: float = 0.12 / maxf(1.0, ng.size() * 0.7)
	for n in ng:
		_phim.append([t + d + dn * 0.6, NGUYEN[n][0], NGUYEN[n][1] * _rng.randf_range(0.75, 1.0), dn * 0.95])
		d += dn
	if cuoi in ["m", "p"]:
		_phim.append([t + d + 0.03, "k_m", 1.0, 0.065])
		d += 0.05
	elif cuoi != "":
		_phim.append([t + d + 0.02, "k_l", 0.35, 0.05])
		d += 0.03
	return t + d + 0.035


# ---------------------------------------------------------------- mỗi khung hình
func _process(dt: float) -> void:
	if da == null:
		return
	_t += dt
	var w: Dictionary = {}
	# cảm xúc: vào nhanh ra chậm như cơ thật
	for k in _cx_dich:
		if not _cx.has(k):
			_cx[k] = 0.0
	for k in _cx.keys():
		var d: float = _cx_dich.get(k, 0.0)
		_cx[k] = lerpf(_cx[k], d, 1.0 - exp(-(7.0 if d > _cx[k] else 3.5) * dt))
		w[k] = _cx[k]
	# nhép miệng
	if dang_noi:
		_tn += dt
		var tong: float = 0.0
		var kh: Dictionary = {}
		for p in _phim:
			var x: float = absf(_tn - p[0]) / p[3]
			if x < 1.0:
				kh[p[1]] = maxf(kh.get(p[1], 0.0), p[2] * (0.5 + 0.5 * cos(PI * x)))
		for k in kh:
			tong += kh[k]
		for k in kh:
			w[k] = w.get(k, 0.0) + kh[k] / maxf(1.0, tong)
		for k in ["ha", "bam_moi", "meuL", "meuR", "cam_len"]:
			if w.has(k):
				w[k] *= 0.45
		for k in ["cuoiL", "cuoiR"]:
			if w.has(k):
				w[k] *= 0.75
		w["may_ngoaiL"] = w.get("may_ngoaiL", 0.0) + 0.10 * maxf(0.0, sin(_tn * 3.1))
		w["may_ngoaiR"] = w.get("may_ngoaiR", 0.0) + 0.10 * maxf(0.0, sin(_tn * 3.1))
		if _tn > _het:
			dang_noi = false
	_mat(dt, w)
	# hơi thở, nuốt nhẹ
	w["ha"] = w.get("ha", 0.0) + 0.012 * (1.0 + sin(_t * 1.5))
	for s in _sua:
		var v: float = clampf(w.get(s[1], 0.0), 0.0, 1.0) * clampf(w.get(s[2], 0.0), 0.0, 1.0)
		if v > 0.0:
			w[s[0]] = v
	for k in _so:
		var v2: float = w.get(k, 0.0)
		if absf(v2 - _w.get(k, 0.0)) > 0.0005 or (v2 == 0.0 and _w.get(k, 0.0) != 0.0):
			da.set_blend_shape_value(_so[k], v2)
			if _sm.has(k):
				may.set_blend_shape_value(_sm[k], v2)
			_w[k] = v2


func _mat(dt: float, w: Dictionary) -> void:
	var dich: Vector2 = Vector2.ZERO
	if nhin.is_finite():
		var p: Vector3 = he.to_local(nhin) - (mat_l.position + mat_r.position) * 0.5
		dich = Vector2(rad_to_deg(atan2(p.x, p.z)), rad_to_deg(atan2(-p.y, Vector2(p.x, p.z).length())))
	dich.x = clampf(dich.x, -32.0, 32.0)
	dich.y = clampf(dich.y, -20.0, 26.0) + w.get("nhin_xuong_them", 0.0) * 30.0
	if tu_song and _t > _lac_luc:            # mắt người không bao giờ đứng yên: giật nhỏ sau mỗi 0,4 đến 1,8 giây
		_lac_luc = _t + _rng.randf_range(0.4, 1.8)
		_lac = Vector2(_rng.randfn(0.0, 1.1), _rng.randfn(0.0, 0.7))
	var muon: Vector2 = dich + (_lac if tu_song else Vector2.ZERO)
	if (muon - _goc).length() > 14.0 and _chop < 0.0 and tu_song:
		_chop = 0.0                            # đảo mắt xa thì chớp
	_goc = _goc.move_toward(muon, maxf(30.0, (muon - _goc).length() * 28.0) * dt)
	for m in [mat_l, mat_r]:
		m.rotation = Vector3(deg_to_rad(_goc.y), deg_to_rad(_goc.x), 0.0)
	w["nhin_trai"] = maxf(0.0, _goc.x) / 40.0
	w["nhin_phai"] = maxf(0.0, -_goc.x) / 40.0
	w["nhin_len"] = maxf(0.0, -_goc.y) / 30.0
	w["nhin_xuong"] = maxf(0.0, _goc.y) / 40.0
	if tu_song and _t > _chop_luc and _chop < 0.0:
		_chop = 0.0
	if _chop >= 0.0:
		_chop += dt
		var n: float = smoothstep(0.0, 0.075, _chop) * (1.0 - smoothstep(0.10, 0.27, _chop))      # nhắm nhanh, mở chậm
		w["nhamL"] = maxf(w.get("nhamL", 0.0), n)
		w["nhamR"] = maxf(w.get("nhamR", 0.0), smoothstep(0.0, 0.08, _chop) * (1.0 - smoothstep(0.105, 0.28, _chop)))
		if _chop > 0.3:
			_chop = -1.0
			_chop_luc = _t + (0.18 if _rng.randf() < 0.12 else _rng.randf_range(2.2, 5.5))
	for s in ["L", "R"]:
		if w.has("nham" + s):
			w["trung" + s] = w.get("trung" + s, 0.0) * (1.0 - w["nham" + s])
