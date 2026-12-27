extends CanvasLayer
## Người chơi ở quán trà đá: ngồi xuống ghế, gọi nước, uống, đứng dậy. Phụ đề lời bà nói.

const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
const MAT_NGOI: float = 1.02
var bd: Node3D
var q: QuanTra
var cho: int = -1                 ## ghế đang ngồi, -1 = đang đứng
var nhac: Label
var phu: Label
var _phu_het: float = 0.0
var _ban: bool = false            ## đang trong một cử động
var _bo: Dictionary = {}          ## ghế khách đã bỏ đi trước khi có nước
var _ve: Vector3


func dung(b: Node3D) -> void:
	bd = b
	q = bd.quan_tra
	layer = 4
	nhac = _nhan(20, -118.0)
	phu = _nhan(26, -64.0)
	q.loi.connect(func(c: String) -> void:
		if bd.nguoi.global_position.distance_to(q.ba.global_position) < 9.0:
			phu.text = "Bà bán nước: " + c
			_phu_het = 1.2 + c.length() * 0.065)
	q.da_dat.connect(func(c: int) -> void:
		if _bo.has(c):
			_bo.erase(c)
			q.uong_xong(c))


func _nhan(co: int, y: float) -> Label:
	var l: Label = K.nhan("", co, Color.WHITE, 600)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_top = y
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return l


func _ghe_gan() -> int:
	if q.trang != "mo":
		return -1
	var p: Vector3 = bd.nguoi.global_position
	var n: Vector3 = -bd.nguoi.cam.global_basis.z
	var tot: int = -1
	var d0: float = 1.25
	for i in QuanTra.GHE.size():
		if q.khach[i]["tt"] != "" or _bo.has(i):
			continue
		var g: Vector3 = QuanTra.GHE[i][1]
		var d: float = Vector2(g.x - p.x, g.z - p.z).length()
		var h: Vector3 = (g + Vector3(0, 0.25, 0) - bd.nguoi.cam.global_position).normalized()
		if d < d0 and h.dot(n) > 0.55:
			d0 = d
			tot = i
	return tot


func _process(dt: float) -> void:
	for i in _bo.keys():
		if q.khach[i]["tt"] == "":          # quán đã dọn mà chưa kịp phục vụ
			_bo.erase(i)
	if _phu_het > 0.0:
		_phu_het -= dt
		if _phu_het <= 0.0:
			phu.text = ""
	var t: String = ""
	if bd.nguoi.is_processing_unhandled_input() and not _ban:
		if cho < 0:
			if _ghe_gan() >= 0:
				t = "[E]  Ngồi xuống"
		else:
			match String(q.khach[cho]["tt"]):
				"": t = "[1]  Trà đá      [2]  Nước ngọt      [E]  Đứng dậy" if q.trang == "mo" else "[E]  Đứng dậy"
				"goi": t = "Đang chờ bà làm nước...      [E]  Đứng dậy"
				"co": t = "[Chuột trái]  Uống      [E]  Đứng dậy"
				"xong": t = "[E]  Đứng dậy"
	nhac.text = t


func _unhandled_input(ev: InputEvent) -> void:
	if _ban or not bd.nguoi.is_processing_unhandled_input():
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_E:
				if cho >= 0:
					dung_day()
				else:
					var g: int = _ghe_gan()
					if g >= 0:
						ngoi(g)
			KEY_1:
				_goi("tra")
			KEY_2:
				_goi("ngot")
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and cho >= 0 and q.khach[cho]["tt"] == "co":
		uong()


func _goi(m: String) -> void:
	if cho >= 0:
		q.goi(cho, m)


func ngoi(i: int) -> void:
	_ban = true
	cho = i
	var n: CharacterBody3D = bd.nguoi
	_ve = n.global_position
	n.set_physics_process(false)
	n.velocity = Vector3.ZERO
	var g: Vector3 = QuanTra.GHE[i][1]
	var b: Vector3 = QuanTra.BAN[QuanTra.GHE[i][0]][0]
	var h: float = atan2(-(b.x - g.x), -(b.z - g.z))
	var tw: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "global_position", Vector3(g.x, QuanTra.D0, g.z), 0.8)
	tw.tween_property(n, "rotation:y", n.rotation.y + angle_difference(n.rotation.y, h), 0.8)
	tw.tween_property(n.cam, "position:y", MAT_NGOI, 0.9)
	tw.tween_property(n.cam, "rotation:x", -0.16, 0.9)
	await tw.finished
	_ban = false
	if q.trang == "mo" and not q.viec:
		q._noi("moi")


func dung_day() -> void:
	_ban = true
	var c: int = cho
	match String(q.khach[c]["tt"]):
		"co": q.uong_xong(c)
		"goi": _bo[c] = true
	var n: CharacterBody3D = bd.nguoi
	var tw: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "global_position", _ve, 0.7)
	tw.tween_property(n.cam, "position:y", n.MAT, 0.7)
	await tw.finished
	cho = -1
	n.set_physics_process(true)
	_ban = false


## Nhấc cốc / chai lên miệng, uống một ngụm, đặt lại chỗ cũ
func uong() -> void:
	_ban = true
	var v: Dictionary = q.khach[cho]["vat"]
	var n: Node3D = v["n"]
	var cam: Camera3D = bd.nguoi.cam
	var cu: Transform3D = n.global_transform
	var chai: bool = v.has("nap")
	var k: Array = [0.0]
	var gan: Callable = func(x: float) -> void:
		var a: float = smoothstep(0.0, 1.0, minf(x, 1.0))
		var nghieng: float = clampf(x - 1.0, 0.0, 1.0) * lerpf(0.75, 1.35, 1.0 - v["muc"])
		var g: Transform3D = cam.global_transform
		var mieng: Vector3 = g * Vector3(0.0, -0.115, -0.115)
		var qd: Basis = Basis(Vector3.UP, cam.global_rotation.y) * Basis(Vector3.RIGHT, 0.12 + nghieng)
		var cao: float = 0.215 if chai else 0.092
		var d: Transform3D = Transform3D(qd, mieng - qd * Vector3(0, cao, 0.0 if chai else 0.028))
		n.global_transform = Transform3D(Basis(cu.basis.get_rotation_quaternion().slerp(d.basis.get_rotation_quaternion(), a)), cu.origin.lerp(d.origin, a) + Vector3(0, 0.05 * sin(PI * a), 0))
		k[0] = x
	var tw: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_method(gan, 0.0, 1.0, 0.65)
	tw.tween_method(gan, 1.0, 2.0, 0.35)
	var m0: float = v["muc"]
	tw.tween_method(func(x: float) -> void: q.muc(v, x), m0, maxf(0.0, m0 - 0.23), 0.75)
	tw.tween_method(gan, 2.0, 1.0, 0.30)
	tw.tween_method(gan, 1.0, 0.0, 0.60)
	await tw.finished
	n.global_transform = cu
	_ban = false
	if v["muc"] < 0.06 and cho >= 0:
		q.uong_xong(cho)
