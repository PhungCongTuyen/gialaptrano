extends SkeletonModifier3D
## Người đi đường che ô khi trời mưa.
## Chạy SAU hoạt ảnh (đi bộ, đứng, nói chuyện): đưa tay phải lên trước ngực, nắm cán ô, ô dựng gần thẳng đứng,
## hơi ngả về sau để tán ô che đúng đầu. Tán ô mở dần khi tay đã nâng lên, gập lại trước khi tay hạ xuống.
## - bat: main bật/tắt theo cơn mưa; mỗi người có độ trễ riêng nên không ai mở ô cùng một lúc.
## - o: cây ô (Node3D, tạo bằng tao_o()), main gắn vào người; modifier đặt vị trí ô theo bàn tay mỗi khung hình.

var bat: bool = false
var o: Node3D
var tan: Node3D            # tán ô (co giãn khi mở / gập)
var toc_do: float = 0.9    # tốc độ nâng tay (1/giây)
var _tre: float = 0.0      # chờ một lúc rồi mới mở / gập (mỗi người một khác)
var _bat_truoc: bool = false
var _w: float = 0.0
var _last_ms: int = 0
var _ua: int = -1
var _la: int = -1
var _ha: int = -1
var _s: Vector3 = Vector3.LEFT     # phía tay phải trong không gian khung xương
var _y_loc: Vector3 = Vector3.UP   # trục xương bàn tay (cổ tay -> đốt ngón)
var _a_loc: Vector3 = Vector3.RIGHT  # ngang lòng bàn tay (ngón út -> ngón trỏ)
var _n_loc: Vector3 = Vector3.FORWARD  # pháp tuyến lòng bàn tay
var _ngon: Array = []   # [[xương, góc], ...] theo thứ tự cha -> con

const F: Vector3 = Vector3.BACK      # nhân vật nhìn về +Z trong không gian khung xương (glTF)
const U: Vector3 = Vector3.UP


func _ready() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null:
		return
	_ua = sk.find_bone("upperarm_r")
	_la = sk.find_bone("lowerarm_r")
	_ha = sk.find_bone("hand_r")
	if _ua < 0 or _la < 0 or _ha < 0:
		return
	_s = Vector3(signf(sk.get_bone_global_rest(_ua).origin.x), 0, 0)
	if _s == Vector3.ZERO:
		_s = Vector3.LEFT
	# khung bàn tay lúc nghỉ: trục xương, hướng ngang lòng bàn tay, phía lòng bàn tay (phía ngón cái gập vào)
	var hr: Transform3D = sk.get_bone_global_rest(_ha)
	var inv: Basis = hr.basis.orthonormalized().inverse()
	var i1: int = sk.find_bone("index_01_r")
	var p1: int = sk.find_bone("pinky_01_r")
	var m1: int = sk.find_bone("middle_01_r")
	var t2: int = sk.find_bone("thumb_03_r")
	_y_loc = Vector3.UP
	if m1 >= 0:
		_y_loc = (inv * (sk.get_bone_global_rest(m1).origin - hr.origin)).normalized()
	if i1 >= 0 and p1 >= 0:
		var a: Vector3 = inv * (sk.get_bone_global_rest(i1).origin - sk.get_bone_global_rest(p1).origin)
		_a_loc = (a - _y_loc * a.dot(_y_loc)).normalized()
	_n_loc = _y_loc.cross(_a_loc).normalized()
	if t2 >= 0:
		var tv: Vector3 = inv * (sk.get_bone_global_rest(t2).origin - hr.origin)
		if tv.dot(_n_loc) < 0.0:
			_n_loc = -_n_loc
	# ngón tay nắm quanh cán ô
	for f in ["index", "middle", "ring", "pinky"]:
		for k in [[1, 55.0], [2, 70.0], [3, 45.0]]:
			var b: int = sk.find_bone("%s_0%d_r" % [f, k[0]])
			if b >= 0:
				_ngon.append([b, deg_to_rad(k[1])])
	for k in [[1, 30.0], [2, 45.0], [3, 40.0]]:
		var b: int = sk.find_bone("thumb_0%d_r" % k[0])
		if b >= 0:
			_ngon.append([b, deg_to_rad(k[1])])
	_last_ms = Time.get_ticks_msec()


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null or _ha < 0:
		return
	var now: int = Time.get_ticks_msec()
	var dt: float = clampf((now - _last_ms) / 1000.0, 0.0, 0.1)
	_last_ms = now
	if bat != _bat_truoc:
		_bat_truoc = bat
		_tre = randf_range(0.2, 2.6)
	if _tre > 0.0:
		_tre -= dt
	else:
		_w = move_toward(_w, 1.0 if bat else 0.0, dt * toc_do)
	if o != null:
		o.visible = _w > 0.02
	if _w <= 0.001:
		return
	var w: float = _w * _w * (3.0 - 2.0 * _w)
	var tay: float = clampf(w / 0.65, 0.0, 1.0)       # tay lên trước, ô mở sau
	tay = tay * tay * (3.0 - 2.0 * tay)
	var mo: float = clampf((w - 0.6) / 0.4, 0.0, 1.0)
	mo = mo * mo * (3.0 - 2.0 * mo)
	var s: Vector3 = _s
	var d_ua: Vector3 = (-U * 0.88 + F * 0.30 + s * 0.30).normalized()
	var d_la: Vector3 = (F * 0.80 + U * 0.50 - s * 0.28).normalized()
	var d_ha: Vector3 = (F * 0.45 - s * 0.88 + U * 0.04).normalized()
	var cang: Vector3 = (U - F * 0.17 + s * 0.04).normalized()   # trục cán ô
	_ngam(sk, _ua, d_ua, tay)
	_ngam(sk, _la, d_la, tay)
	# bàn tay: trục xương theo d_ha, ngón trỏ ở trên (nắm cán dựng đứng)
	var g: Transform3D = sk.get_bone_global_pose(_ha)
	var a_w: Vector3 = (cang - d_ha * cang.dot(d_ha)).normalized()
	var want: Basis = Basis(d_ha, a_w, d_ha.cross(a_w)) * Basis(_y_loc, _a_loc, _y_loc.cross(_a_loc)).inverse()
	var q: Quaternion = (want * g.basis.orthonormalized().inverse()).get_rotation_quaternion()
	_dat_global(sk, _ha, Basis(Quaternion.IDENTITY.slerp(q, tay)) * g.basis)
	# nắm ngón quanh cán: quay quanh trục cán ô, về phía lòng bàn tay
	var hb: Basis = sk.get_bone_global_pose(_ha).basis.orthonormalized()
	var dh: Vector3 = (hb * _y_loc).normalized()
	var nh: Vector3 = (hb * _n_loc).normalized()
	var truc: Vector3 = dh.cross(nh).normalized()
	for e in _ngon:
		var b: int = e[0]
		var gb: Transform3D = sk.get_bone_global_pose(b)
		_dat_global(sk, b, Basis(truc, float(e[1]) * tay) * gb.basis)
	# đặt ô vào lòng bàn tay
	if o == null:
		return
	var hg: Transform3D = sk.get_bone_global_pose(_ha)
	var hb2: Basis = hg.basis.orthonormalized()
	var p: Vector3 = hg.origin + (hb2 * _y_loc).normalized() * 0.075 + (hb2 * _n_loc).normalized() * 0.03
	var t: Transform3D = sk.global_transform
	var pw: Vector3 = t * p
	var uw: Vector3 = (t.basis * cang).normalized()
	var fw: Vector3 = (t.basis * F).normalized()
	var xw: Vector3 = uw.cross(fw).normalized()
	o.global_transform = Transform3D(Basis(xw, uw, xw.cross(uw)), pw)
	if tan != null:
		var k: float = lerpf(0.09, 1.0, mo)
		tan.scale = Vector3(k, lerpf(1.25, 1.0, mo), k)


## Quay xương b (theo trọng số w) để trục xương (+Y) chỉ theo hướng d (không gian khung xương).
func _ngam(sk: Skeleton3D, b: int, d: Vector3, w: float) -> void:
	var g: Transform3D = sk.get_bone_global_pose(b)
	var cur: Vector3 = (g.basis * Vector3.UP).normalized()
	var q: Quaternion = Quaternion(cur, d)
	_dat_global(sk, b, Basis(Quaternion.IDENTITY.slerp(q, w)) * g.basis)


func _dat_global(sk: Skeleton3D, b: int, nb: Basis) -> void:
	var parent: int = sk.get_bone_parent(b)
	var pg: Basis = sk.get_bone_global_pose(parent).basis if parent >= 0 else Basis.IDENTITY
	var local: Basis = pg.orthonormalized().inverse() * nb.orthonormalized()
	sk.set_bone_pose_rotation(b, local.get_rotation_quaternion())


# ------------------------------------------------------------------ cây ô
## Màu tán: đen, xanh than, đỏ đô, xanh rêu, nâu, kẻ xen kẽ (múi màu khác nhau).
const MAU_O: Array = [
	[Color(0.06, 0.06, 0.07), Color(0.06, 0.06, 0.07)],
	[Color(0.07, 0.1, 0.22), Color(0.07, 0.1, 0.22)],
	[Color(0.42, 0.06, 0.08), Color(0.42, 0.06, 0.08)],
	[Color(0.1, 0.22, 0.16), Color(0.1, 0.22, 0.16)],
	[Color(0.06, 0.06, 0.07), Color(0.06, 0.06, 0.07)],
	[Color(0.75, 0.12, 0.12), Color(0.92, 0.9, 0.86)],
	[Color(0.12, 0.3, 0.6), Color(0.95, 0.85, 0.2)],
	[Color(0.3, 0.2, 0.14), Color(0.3, 0.2, 0.14)],
]
static var _mesh_tan: Dictionary = {}
static var _mesh_can: ArrayMesh
static var _mat_tan: StandardMaterial3D
static var _mat_kim: StandardMaterial3D
static var _mat_can: StandardMaterial3D

const R_TAN: float = 0.52     # bán kính tán
const SAU: float = 0.25       # độ khum
const CAO: float = 0.86       # từ chỗ nắm tới đỉnh tán
const NAN: int = 8            # số nan


## Tạo một cây ô (gốc toạ độ = chỗ tay nắm, trục +Y = cán ô). kieu: chỉ số màu trong MAU_O.
static func tao_o(kieu: int) -> Node3D:
	kieu = posmod(kieu, MAU_O.size())
	if _mat_tan == null:
		_mat_tan = StandardMaterial3D.new()
		_mat_tan.vertex_color_use_as_albedo = true
		_mat_tan.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mat_tan.roughness = 0.42
		_mat_tan.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		_mat_kim = StandardMaterial3D.new()
		_mat_kim.albedo_color = Color(0.2, 0.2, 0.21)
		_mat_kim.metallic = 0.25
		_mat_kim.roughness = 0.7
		_mat_can = StandardMaterial3D.new()
		_mat_can.albedo_color = Color(0.07, 0.06, 0.06)
		_mat_can.roughness = 0.5
	if not _mesh_tan.has(kieu):
		_mesh_tan[kieu] = _dung_tan(MAU_O[kieu][0], MAU_O[kieu][1])
	if _mesh_can == null:
		_mesh_can = _dung_can()
	var o: Node3D = Node3D.new()
	o.name = "O"
	var can: MeshInstance3D = MeshInstance3D.new()
	can.mesh = _mesh_can
	o.add_child(can)
	var tan: Node3D = Node3D.new()
	tan.name = "Tan"
	tan.position = Vector3(0, CAO, 0)
	o.add_child(tan)
	var mt: MeshInstance3D = MeshInstance3D.new()
	mt.mesh = _mesh_tan[kieu]
	mt.material_override = _mat_tan
	tan.add_child(mt)
	o.visible = false
	return o


## Tán ô: mái vòm 8 múi, vải võng nhẹ giữa hai nan (mép lượn sóng), đầu nan và chóp kim loại.
static func _dung_tan(c1: Color, c2: Color) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vong: int = 7
	var chia: int = 6
	var n_goc: int = NAN * chia
	var pts: Array = []
	for i in vong + 1:
		var t: float = float(i) / float(vong)
		var hang: Array = []
		for j in n_goc + 1:
			var phi: float = float(j % chia) / float(chia)
			var vong_ma: float = sin(PI * phi)            # giữa múi võng vào
			var ang: float = TAU * float(j) / float(n_goc)
			var r: float = R_TAN * t * (1.0 - 0.07 * vong_ma * t * t)
			var y: float = 0.03 - SAU * (0.62 * t * t + 0.38 * t * t * t * t) + 0.03 * vong_ma * t * t
			hang.append(Vector3(cos(ang) * r, y, sin(ang) * r))
		pts.append(hang)
	for i in vong:
		for j in n_goc:
			var mui: int = j / chia
			var c: Color = c1 if mui % 2 == 0 else c2
			# viền tán hơi sẫm (đường may)
			var c_ngoai: Color = c.darkened(0.12) if i == vong - 1 else c
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i][j + 1]
			var cc: Vector3 = pts[i + 1][j + 1]
			var d: Vector3 = pts[i + 1][j]
			for v in [[a, c], [cc, c_ngoai], [b, c], [a, c], [d, c_ngoai], [cc, c_ngoai]]:
				st.set_color(v[1])
				st.add_vertex(v[0])
	st.index()
	st.generate_normals()
	var m: ArrayMesh = st.commit()
	# nan ô (bên dưới tán), đầu nan, chóp
	var st2: SurfaceTool = SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in NAN:
		var ang: float = TAU * float(k) / float(NAN)
		var truoc: Vector3 = Vector3.ZERO
		for i in vong + 1:
			var t: float = float(i) / float(vong)
			var r: float = R_TAN * t
			var y: float = 0.03 - SAU * (0.62 * t * t + 0.38 * t * t * t * t) - 0.016
			var p: Vector3 = Vector3(cos(ang) * r, y, sin(ang) * r)
			if i > 0:
				_ong(st2, truoc, p, 0.0028)
			truoc = p
		_ong(st2, truoc, truoc + Vector3(cos(ang), -0.3, sin(ang)).normalized() * 0.018, 0.0035)
	_ong(st2, Vector3(0, 0.02, 0), Vector3(0, 0.085, 0), 0.006)
	st2.generate_normals()
	st2.commit(m)
	m.surface_set_material(1, _mat_kim)
	return m


## Cán ô: thân kim loại thẳng, tay cầm cong hình chữ J màu sẫm.
static func _dung_can() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ong(st, Vector3(0, 0.05, 0), Vector3(0, CAO + 0.03, 0), 0.0075)
	_ong(st, Vector3(0, CAO * 0.55, 0), Vector3(0, CAO * 0.62, 0), 0.011)   # khoá trượt
	st.generate_normals()
	var m: ArrayMesh = st.commit()
	m.surface_set_material(0, _mat_kim)
	var st2: SurfaceTool = SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ong(st2, Vector3(0, 0.06, 0), Vector3(0, -0.07, 0), 0.014)
	var tam: Vector3 = Vector3(-0.042, -0.07, 0)
	var truoc: Vector3 = Vector3(0, -0.07, 0)
	for i in range(1, 9):
		var a: float = PI * float(i) / 8.0
		var p: Vector3 = tam + Vector3(cos(a) * 0.042, -sin(a) * 0.042, 0)
		_ong(st2, truoc, p, 0.012)
		truoc = p
	st2.generate_normals()
	st2.commit(m)
	m.surface_set_material(1, _mat_can)
	return m


## Ống tròn 6 cạnh từ a tới b.
static func _ong(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void:
	var d: Vector3 = b - a
	if d.length() < 0.0001:
		return
	d = d.normalized()
	var x: Vector3 = d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
	var z: Vector3 = d.cross(x).normalized()
	var n: int = 6
	for i in n:
		var a0: float = TAU * float(i) / float(n)
		var a1: float = TAU * float(i + 1) / float(n)
		var o0: Vector3 = (x * cos(a0) + z * sin(a0)) * r
		var o1: Vector3 = (x * cos(a1) + z * sin(a1)) * r
		for v in [a + o0, b + o0, b + o1, a + o0, b + o1, a + o1]:
			st.add_vertex(v)
