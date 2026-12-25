extends Node3D
## Toàn bộ cánh cửa sổ / cửa ban công nhìn từ phố (map/cua_so.json): mỗi cửa tự mở buổi sáng, tối thì đóng hoặc để mở,
## mỗi cánh một góc riêng. Vẽ bằng MultiMesh theo kiểu + màu + ô 24 m; phía sau là phòng giả có chiều sâu.

var kho: RefCounted
var cua: Array = []                 ## mỗi cánh: {mm, i, goc, tam, sx, sy, ben, che, mo, hien, dich, cho, tg}
var _dong: Array = []               ## các cánh đang chuyển động
var phong: ShaderMaterial
var _mau_nay: Dictionary = {}


func dung(k: RefCounted) -> void:
	kho = k
	var ds: Array = JSON.parse_string(FileAccess.get_file_as_string("res://map/cua_so.json"))
	var lo: Dictionary = {}
	var ph: Dictionary = {}
	for d in ds:
		var o: String = "%d|%d" % [floori(float(d["p"][0]) / 24.0), floori(float(d["p"][2]) / 24.0)]
		for c in d["canh"]:
			var kk: String = "%s|%s|%s" % [c["m"], d["mau"], o]
			if not lo.has(kk):
				lo[kk] = []
			lo[kk].append([d, c])
		if d["phong"]:
			if not ph.has(o):
				ph[o] = []
			ph[o].append(d)
	for kk in lo:
		var t: PackedStringArray = kk.split("|")
		var mm: MultiMesh = _them_mm(_luoi(t[0], t[1]), lo[kk].size(), false, 70.0, kk)
		for i in lo[kk].size():
			var d: Dictionary = lo[kk][i][0]
			var c: Dictionary = lo[kk][i][1]
			cua.append({"mm": mm, "i": i, "goc": float(d["g"]), "p": Vector3(c["p"][0], c["p"][1], c["p"][2]), "sx": float(c["sx"]), "sy": float(c["sy"]), "ben": float(c["ben"]), "che": c["che"], "mo": float(c["mo"]), "dem": float(c["dem"]), "gm": float(d["gm"]), "gd": float(d["gd"]), "nay": 0.0, "dich": 0.0, "cho": 0.0})
	phong = ShaderMaterial.new()
	phong.shader = preload("res://shaders/trong_nha.gdshader")
	var q: QuadMesh = QuadMesh.new()
	q.material = phong
	for o in ph:
		var mm: MultiMesh = _them_mm(q, ph[o].size(), true, 0.0, "phong|" + o)
		for i in ph[o].size():
			var d: Dictionary = ph[o][i]
			var b: Basis = Basis(Vector3.UP, float(d["g"])) * Basis.from_scale(Vector3(d["w"], d["h"], 1.0))
			mm.set_instance_transform(i, Transform3D(b, Vector3(d["p"][0], float(d["p"][1]) + float(d["h"]) * 0.5, d["p"][2])))
			mm.set_instance_custom_data(i, Color(float(d["hat"]) + (2.0 if d["xa"] else 0.0), d["be"], d["rem"], d["rn"]))


func _them_mm(m: Mesh, n: int, rieng: bool, xa: float, ten: String) -> MultiMesh:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = rieng
	mm.mesh = m
	mm.instance_count = n
	var x: MultiMeshInstance3D = MultiMeshInstance3D.new()
	x.multimesh = mm
	x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	x.name = ten.replace("|", "_")
	if rieng:
		x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(x)
	return mm


## Lưới của một kiểu cánh, thay vật liệu sơn / nhôm theo màu của nhà.
func _luoi(kieu: String, mau: String) -> Mesh:
	var k: String = kieu + "|" + mau
	if _mau_nay.has(k):
		return _mau_nay[k]
	var g: Node = (load("res://models/do/%s.glb" % kieu) as PackedScene).instantiate()
	var m: Mesh = (g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.duplicate()
	g.free()
	for i in m.get_surface_count():
		var t: String = m.surface_get_material(i).resource_name.get_slice(".", 0)
		m.surface_set_material(i, kho.lay("", mau if t in ["son_canh", "nhom_canh"] else t))
	_mau_nay[k] = m
	return m


func _dat(c: Dictionary) -> void:
	var a: float = c["nay"]
	var b: Basis
	var p: Vector3 = c["p"]
	if c["che"] == "truot":          # lùa ngang theo mặt tường
		b = Basis(Vector3.UP, c["goc"])
		p += b * Vector3(a * c["ben"], 0, 0)
	elif c["che"] == "hat":          # hất ra ngoài từ mép trên
		b = Basis(Vector3.UP, c["goc"]) * Basis(Vector3.RIGHT, -a)
	else:
		b = Basis(Vector3.UP, float(c["goc"]) - a * float(c["ben"]))
	(c["mm"] as MultiMesh).set_instance_transform(c["i"], Transform3D(b * Basis.from_scale(Vector3(c["sx"], c["sy"], 1.0)), p))


## gio: giờ trong ngày; ngay = true thì đặt luôn, không diễn hoạt.
func dat_gio(gio: float, toi: float, ngay_: bool = false) -> void:
	for c in cua:
		var ban_ngay: bool = gio >= float(c["gm"]) and gio < float(c["gd"])
		c["dich"] = c["mo"] if ban_ngay else c["dem"]
		if absf(float(c["dich"]) - float(c["nay"])) < 0.001 and not ngay_:
			continue
		if ngay_:
			c["nay"] = c["dich"]
			_dat(c)
		elif not _dong.has(c):
			c["cho"] = fposmod(float(c["gm"]) * 13.7, 1.0) * 2.5
			_dong.append(c)
	var khuya: float = clampf((gio - 21.0) / 3.0, 0.0, 1.0) if gio > 12.0 else 1.0
	phong.set_shader_parameter("toi", toi)
	phong.set_shader_parameter("ti_le", lerpf(0.62, 0.14, khuya))


func _process(dt: float) -> void:
	for i in range(_dong.size() - 1, -1, -1):
		var c: Dictionary = _dong[i]
		c["cho"] -= dt
		if c["cho"] > 0.0:
			continue
		var v: float = 0.45 if c["che"] == "truot" else 1.6
		c["nay"] = move_toward(c["nay"], c["dich"], v * dt)
		_dat(c)
		if is_equal_approx(c["nay"], c["dich"]):
			_dong.remove_at(i)
