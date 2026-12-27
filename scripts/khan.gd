class_name Khan
extends MeshInstance3D
## Khăn lau: tấm vải mô phỏng bằng hạt và ràng buộc khoảng cách (position based dynamics, nhiều bước con).
## Tay nắm chỗ nào thì đúng mấy hạt chỗ đó dính theo tay, phần còn lại tự rũ, đung đưa, vắt qua mép bàn. Nằm yên thì ngủ, không tốn máy.

const NU: int = 13
const NV: int = 11
const DAI: float = 0.230
const RONG: float = 0.190
const H: float = 1.0 / 300.0                 ## bước con
const DAY: float = 0.0042                    ## nửa bề dày + khe hở với mặt bàn

enum {THA, LAU, NAM}
var kieu: int = THA
var tay: Callable                            ## () -> Transform3D: bàn tay thật (X theo ngón, Y mu)
var mat: Array = []                          ## [Node3D, nửa cạnh x, nửa cạnh z, cao độ mặt trong hệ của nút]
var chan: Callable                           ## () -> [[a, b, r]...]: đùi, ống chân (thế giới)
var san: float = 0.15
var bam: Node3D                              ## lúc ngủ thì nằm theo nút này (chậu bưng đi thì khăn đi theo)

var _p: PackedVector3Array = PackedVector3Array()
var _c: PackedVector3Array = PackedVector3Array()          ## chỗ ở bước trước
var _uv: PackedVector2Array = PackedVector2Array()         ## chỗ của hạt trên tấm khăn trải phẳng (mét)
var _ra: PackedInt32Array = PackedInt32Array()             ## ràng buộc: a, b
var _rl: PackedFloat32Array = PackedFloat32Array()         ## dài nghỉ
var _rk: PackedFloat32Array = PackedFloat32Array()         ## độ cứng
var _dinh: Dictionary = {}                                 ## hạt -> [chỗ lúc bắt đầu (hệ tay), chỗ trải phẳng, chỗ vo trong nắm]
var _tron: float = 1.0                                     ## đã vo / trải được bao nhiêu
var _T: float = 0.35
var _t_cu: Transform3D
var _yen: float = 0.0
var _ngu: bool = false
var _goc: Transform3D
var _du: float = 0.0
var _chi: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	top_level = true
	process_priority = 20                    # sau khi người đã đặt xong bàn tay
	for j in NV:
		for i in NU:
			_uv.append(Vector2((float(i) / (NU - 1) - 0.5) * DAI, (float(j) / (NV - 1) - 0.5) * RONG))
	_p.resize(NU * NV)
	_c.resize(NU * NV)
	for j in NV:
		for i in NU:
			var a: int = j * NU + i
			for e in [[1, 0, 1.0], [0, 1, 1.0], [1, 1, 0.35], [-1, 1, 0.35], [2, 0, 0.10], [0, 2, 0.10]]:
				var x: int = i + e[0]
				var y: int = j + e[1]
				if x < 0 or x >= NU or y >= NV:
					continue
				_ra.append(a)
				_ra.append(y * NU + x)
				_rl.append(_uv[a].distance_to(_uv[y * NU + x]))
				_rk.append(e[2])
	var m: int = (NU - 1) * 2 + 1
	var n: int = (NV - 1) * 2 + 1
	for j in n - 1:
		for i in m - 1:
			var a: int = j * m + i
			_chi.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
	mesh = ArrayMesh.new()
	extra_cull_margin = 0.3


## Trải phẳng ngay lập tức tại chỗ t (hơi nhàu tự nhiên)
func dat_phang(t: Transform3D, nut: Node3D = null) -> void:
	kieu = THA
	_dinh.clear()
	global_transform = Transform3D.IDENTITY
	for i in _p.size():
		var u: Vector2 = _uv[i]
		var nhau: float = 0.0035 * (1.0 + sin(u.x * 41.0 + u.y * 23.0) * 0.6 + sin(u.y * 57.0 - u.x * 19.0) * 0.4)
		_p[i] = t * Vector3(u.x + 0.004 * sin(u.y * 37.0), DAY + nhau, u.y + 0.004 * sin(u.x * 31.0))
		_c[i] = _p[i]
	bam = nut
	_ve()
	_ngu_di()


func _thuc() -> void:
	if _ngu:
		var t: Transform3D = global_transform
		for i in _p.size():
			_p[i] = t * _p[i]
			_c[i] = _p[i]
		global_transform = Transform3D.IDENTITY
		_ngu = false
	_yen = 0.0


func _ngu_di() -> void:
	_ngu = true
	if is_instance_valid(bam):
		_goc = bam.global_transform.affine_inverse()


func tam() -> Vector3:
	return global_transform * _p[_p.size() / 2]


## Bàn tay úp lên khăn: những hạt dưới lòng tay dính vào tay
func up(T: float = 0.3) -> void:
	_thuc()
	if _dinh.is_empty():
		_bat()
	kieu = LAU
	_doi(T)


## Mấy ngón vo khăn vào nắm tay
func nam(T: float = 0.4) -> void:
	_thuc()
	if _dinh.is_empty():
		_bat()
	kieu = NAM
	_doi(T)


func tha() -> void:
	_thuc()
	_dinh.clear()
	kieu = THA


func _doi(T: float) -> void:
	var inv: Transform3D = (tay.call() as Transform3D).affine_inverse()
	for i in _dinh:
		_dinh[i][0] = inv * _p[i]
	_T = maxf(T, 0.02)
	_tron = 0.0


func _bat() -> void:
	var X: Transform3D = tay.call()
	var inv: Transform3D = X.affine_inverse()
	_t_cu = X
	var g: Vector3 = X * Vector3(0.080, -0.02, 0)
	var k: int = 0
	for i in _p.size():          # hạt nằm ngay dưới giữa lòng bàn tay
		if Vector2(_p[i].x - g.x, _p[i].z - g.z).length() < Vector2(_p[k].x - g.x, _p[k].z - g.z).length():
			k = i
	var ku: int = clampi(k % NU, 1, NU - 2)
	var kv: int = clampi(k / NU, 1, NV - 2)
	k = kv * NU + ku
	var ex: Vector3 = inv.basis * (_p[k + 1] - _p[k - 1])          # chiều dài khăn đang chỉ hướng nào so với bàn tay
	var a: float = atan2(ex.z, ex.x)
	for i in _p.size():
		var d: Vector2 = (_uv[i] - _uv[k]).rotated(a)
		if absf(d.x) > 0.044 or absf(d.y) > 0.040:
			continue
		var r: float = clampf(d.length() / 0.046, 0.0, 1.0)
		var phang: Vector3 = Vector3(0.080 + d.x, 0.0, d.y)
		# vo lại: giữa khăn áp lòng bàn tay, chung quanh túm xuống qua kẽ nắm; hạt so le cho ra nếp
		var le: float = 0.0045 * (1.0 if (i % NU + i / NU) % 2 == 0 else -1.0)
		var vo: Vector3 = Vector3(0.071 + d.x * 0.30 + le, -0.016 - 0.030 * r * r, d.y * 0.62)
		_dinh[i] = [inv * _p[i], phang, vo]


## Mặt đỡ cao nhất ngay dưới điểm q
func _do(q: Vector3) -> float:
	var y: float = san
	for m in _mk:
		var l: Vector3 = (m[0] as Transform3D) * q
		if absf(l.x) < m[1] and absf(l.z) < m[2] and l.y > float(m[3]) - 0.035:
			y = maxf(y, q.y - l.y + float(m[3]))
	return y
var _mk: Array = []


func _process(dt: float) -> void:
	if _ngu:
		if is_instance_valid(bam):
			global_transform = bam.global_transform * _goc
		return
	if dt <= 0.0:
		return
	_mk.clear()
	for m in mat:
		var x: Transform3D = (m[0] as Node3D).global_transform.orthonormalized()
		if x.origin.distance_to(_p[0]) < 1.6:
			_mk.append([x.affine_inverse(), m[1], m[2], m[3]])
	var X1: Transform3D = tay.call() if _dinh.size() > 0 else Transform3D.IDENTITY
	var X0: Transform3D = _t_cu if _dinh.size() > 0 else X1
	var ch: Array = []
	if chan.is_valid() and kieu == NAM:
		for c in chan.call():
			if (c[0] as Vector3).distance_to(X1.origin) < 0.7:
				ch.append(c)
	_du = minf(_du + dt, H * 12.0)
	var n: int = maxi(1, int(_du / H))
	_du = maxf(0.0, _du - n * H)
	for b in n:
		_buoc(X0.interpolate_with(X1, float(b + 1) / n), ch, b == n - 1)
	_t_cu = X1
	_ve()
	if kieu == THA:
		var v: float = 0.0
		for i in range(0, _p.size(), 5):
			v = maxf(v, _p[i].distance_squared_to(_c[i]))
		_yen = _yen + dt if v < pow(0.02 * H, 2.0) else maxf(0.0, _yen - dt * 0.5)
		_lau += dt
		if _yen > 0.3 or _lau > 4.0:
			_ngu_di()
	else:
		_lau = 0.0
var _lau: float = 0.0


func _buoc(X: Transform3D, ch: Array, cuoi: bool) -> void:
	var g: Vector3 = Vector3(0, -9.8 * H * H, 0)
	for i in _p.size():
		var q: Vector3 = _p[i]
		_p[i] = q + (q - _c[i]) * 0.9945 + g
		_c[i] = q
	if _dinh.size() > 0:
		_tron = minf(1.0, _tron + H / _T)
		var x: float = _tron * _tron * (3.0 - 2.0 * _tron)
		for i in _dinh:
			var e: Array = _dinh[i]
			var q: Vector3 = X * (e[0] as Vector3).lerp(e[1] if kieu == LAU else e[2], x)
			if kieu == LAU:
				q.y = lerpf(q.y, _do(q) + DAY, x)
			else:
				q.y = maxf(q.y, _do(q) + DAY)
			_p[i] = q
	for k in _rl.size():
		var a: int = _ra[k * 2]
		var b: int = _ra[k * 2 + 1]
		var d: Vector3 = _p[b] - _p[a]
		var l: float = d.length()
		if l < 1e-6:
			continue
		var c: float = _rl[k]
		var s: float = _rk[k]
		if s < 0.2 and l > c * 0.72 and l < c:          # vải mềm: chỉ chống gập gắt
			continue
		d *= (l - c) / l * s
		var ga: bool = _dinh.has(a)
		var gb: bool = _dinh.has(b)
		if ga and gb:
			continue
		if ga:
			_p[b] -= d
		elif gb:
			_p[a] += d
		else:
			_p[a] += d * 0.5
			_p[b] -= d * 0.5
	var inv: Transform3D = X.affine_inverse()
	for i in _p.size():
		if _dinh.has(i):
			continue
		var q: Vector3 = _p[i]
		if kieu == NAM:          # không chui qua nắm tay
			var l: Vector3 = (inv * q - Vector3(0.062, -0.014, 0)) / Vector3(0.050, 0.026, 0.046)
			var r: float = l.length()
			if r < 1.0 and r > 0.05:
				q = X * (l / r * Vector3(0.050, 0.026, 0.046) + Vector3(0.062, -0.014, 0))
			for c in ch:
				var u: Vector3 = c[1] - c[0]
				var o: Vector3 = c[0] + u * clampf((q - c[0]).dot(u) / u.length_squared(), 0.0, 1.0)
				var e: float = q.distance_to(o)
				if e < c[2]:
					q = o + (q - o) / maxf(e, 0.001) * float(c[2])
		var y: float = _do(q) + DAY + 0.0012 * float((i * 7) % 3)
		if q.y < y:
			q.y = y
			var tr: Vector3 = _c[i]          # ma sát với mặt bàn
			q.x = lerpf(q.x, tr.x, 0.55)
			q.z = lerpf(q.z, tr.z, 0.55)
			_c[i].y = y
		_p[i] = q


func _ve() -> void:
	var m: int = (NU - 1) * 2 + 1
	var n: int = (NV - 1) * 2 + 1
	var h: PackedVector3Array = PackedVector3Array()
	h.resize(m * NV)
	for j in NV:
		var o: int = j * NU
		for i in NU:
			h[j * m + i * 2] = _p[o + i]
			if i < NU - 1:
				h[j * m + i * 2 + 1] = (_p[o + i] + _p[o + i + 1]) * 0.5625 - (_p[o + maxi(i - 1, 0)] + _p[o + mini(i + 2, NU - 1)]) * 0.0625
	var v: PackedVector3Array = PackedVector3Array()
	v.resize(m * n)
	for i in m:
		for j in NV:
			v[j * 2 * m + i] = h[j * m + i]
			if j < NV - 1:
				v[(j * 2 + 1) * m + i] = (h[j * m + i] + h[(j + 1) * m + i]) * 0.5625 - (h[maxi(j - 1, 0) * m + i] + h[mini(j + 2, NV - 1) * m + i]) * 0.0625
	var nn: PackedVector3Array = PackedVector3Array()
	nn.resize(m * n)
	for j in n:
		for i in m:
			var dx: Vector3 = v[j * m + mini(i + 1, m - 1)] - v[j * m + maxi(i - 1, 0)]
			var dy: Vector3 = v[mini(j + 1, n - 1) * m + i] - v[maxi(j - 1, 0) * m + i]
			nn[j * m + i] = dy.cross(dx).normalized()
	if _uv2.size() == 0:
		for j in n:
			for i in m:
				_uv2.append(Vector2(float(i) / (m - 1), float(j) / (n - 1)))
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nn
	a[Mesh.ARRAY_TEX_UV] = _uv2
	a[Mesh.ARRAY_INDEX] = _chi
	(mesh as ArrayMesh).clear_surfaces()
	(mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
var _uv2: PackedVector2Array = PackedVector2Array()
