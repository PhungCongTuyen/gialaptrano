class_name BanTay
extends RefCounted
## Khép ngón tay quanh đồ thật: từng đốt gập dần tới khi da chạm bề mặt món đồ thì dừng, đốt sau gập tiếp.
## Món đồ được mô tả bằng vài khối đơn giản (HINH của quan_tra.gd), khoảng cách tính chính xác tới mặt khối.
## Hệ bàn tay: X theo ngón, Y mu bàn tay, Z = X x Y (phía ngón cái là +Z ở tay trái, -Z ở tay phải).
## Một dáng tay = [trỏ, giữa, nhẫn, út, cái]; ngón: [gốc, giữa, đầu, dạng]; cái: [đối, gập gốc, dạng, đốt 2, đốt 1] (độ, so với dáng gốc).

const TEN: Array = ["index", "middle", "ring", "pinky", "thumb"]
const HO: float = 0.0004                  ## da coi là chạm khi cách mặt đồ dưới chừng này

var d: Dictionary
var s: float
var _q: Array = []                        ## [gốc khớp của đốt trong hệ đốt trước, điểm da]


func _init(j: Dictionary, b: String) -> void:
	d = j[b]
	s = 1.0 if b == "l" else -1.0
	for t in TEN:
		var a: Array = []
		var tr: Vector3 = Vector3.ZERO
		for k in 3:
			var x: Dictionary = d["%s_0%d" % [t, k + 1]]
			var o: Vector3 = _v(x["o"])
			var p: PackedVector3Array = PackedVector3Array()
			for e in x["p"]:
				p.append(_v(e))
			var tam: Vector3 = Vector3.ZERO
			for e in p:
				tam += e / p.size()
			var R: float = 0.0
			for e in p:
				R = maxf(R, e.distance_to(tam))
			a.append([o - tr, p, tam, R])
			tr = o
		_q.append(a)


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## Khoảng cách từ p tới món đồ (âm = nằm trong). Khối: ["tru", a, b, ra, rb] | ["hop", Transform3D, nửa cạnh, bo] | ["ong", [điểm...], r]
static func cach(h: Array, p: Vector3) -> float:
	var m: float = 9.0
	for k in h:
		match k[0]:
			"tru":
				var a: Vector3 = k[1]
				var u: Vector3 = k[2] - a
				var l: float = u.length()
				u /= l
				var x: float = (p - a).dot(u)
				var r: float = lerpf(k[3], k[4], clampf(x / l, 0.0, 1.0))
				var e: float = (p - a - u * x).length() - r
				var f: float = absf(x - l * 0.5) - l * 0.5
				m = minf(m, minf(maxf(e, f), 0.0) + Vector2(maxf(e, 0.0), maxf(f, 0.0)).length())
			"hop":
				var q: Vector3 = p * (k[1] as Transform3D)
				var g: Vector3 = q.abs() - (k[2] as Vector3) + Vector3.ONE * float(k[3])
				m = minf(m, Vector3(maxf(g.x, 0.0), maxf(g.y, 0.0), maxf(g.z, 0.0)).length() + minf(maxf(g.x, maxf(g.y, g.z)), 0.0) - float(k[3]))
			"ong":
				var ds: Array = k[1]
				for i in ds.size() - 1:
					var a: Vector3 = ds[i]
					var u: Vector3 = ds[i + 1] - a
					m = minf(m, (p - a - u * clampf((p - a).dot(u) / u.length_squared(), 0.0, 1.0)).length() - float(k[2]))
	return m


## Xoay của ba đốt ngón i với các góc g, trong hệ bàn tay gốc (đốt j so với đốt trước)
func xoay(i: int, j: int, g: Array) -> Quaternion:
	if i < 4:
		var q: Quaternion = Quaternion(Vector3(0, 0, -1), deg_to_rad(g[j]))
		return Quaternion(Vector3.UP, deg_to_rad(g[3]) * s) * q if j == 0 else q
	if j == 0:          # khớp gốc ngón cái: đưa sang đối diện lòng bàn tay, gập vào, dạng ra
		return Quaternion(Vector3.RIGHT, deg_to_rad(g[0]) * s) * Quaternion(Vector3(0, 0, -1), deg_to_rad(g[1])) * Quaternion(Vector3.UP, -deg_to_rad(g[2]) * s)
	var t: Vector3 = (_q[4][2][0] as Vector3).normalized()
	return Quaternion(t.cross(Vector3(0, 0, -s)).normalized(), deg_to_rad(g[2 + j]))


## [gốc, xoay] của ba đốt
func dang(i: int, g: Array) -> Array:
	var r: Array = []
	var o: Vector3 = Vector3.ZERO
	var q: Quaternion = Quaternion.IDENTITY
	for j in 3:
		o += q * (_q[i][j][0] as Vector3)
		q = q * xoay(i, j, g)
		r.append([o, q])
	return r


func _hut(h: Array, X: Transform3D, o: Vector3, q: Quaternion, i: int, j: int) -> float:
	var xa: float = cach(h, X * (o + q * (_q[i][j][2] as Vector3))) - float(_q[i][j][3])          # đốt ngón còn ở xa: khỏi xét từng điểm
	if xa > 0.004:
		return xa
	var m: float = 9.0
	for p in _q[i][j][1]:
		m = minf(m, cach(h, X * (o + q * p)))
	return m


## Lòng bàn tay (và đốt gốc bốn ngón ở dáng `mo`) cách món đồ bao nhiêu (âm = lún vào)
func long_ban_tay(h: Array, X: Transform3D, mo_: Array = []) -> float:
	var m: float = 9.0
	for k in ["hand", "index_metacarpal", "middle_metacarpal", "ring_metacarpal", "pinky_metacarpal"]:
		var o: Vector3 = _v(d[k]["o"])
		for p in d[k]["p"]:
			m = minf(m, cach(h, X * (o + _v(p))))
	for i in mini(4, mo_.size()):
		var D: Array = dang(i, mo_[i])
		m = minf(m, _hut(h, X, D[0][0], D[0][1], i, 0))
	return m


## X: bàn tay (khung X ngón, Y mu) trong hệ món đồ. k: {"mo": dáng lúc bắt đầu khép, "toc": tốc độ ba đốt, "dau": chỉ dùng đầu ngón, "bo": các ngón không khép, "cai": [dáng mong muốn của ngón cái], "tran": giới hạn}
func khep(h: Array, X: Transform3D, k: Dictionary) -> Array:
	var kq: Array = []
	for i in 4:
		var g: Array = (k["mo"][i] as Array).duplicate()
		if i in k.get("bo", []):
			kq.append(g)
			continue
		var toc: Array = k.get("toc", [1.0, 1.25, 0.7])
		var tran: Array = k.get("tran", [78.0, 88.0, 52.0])
		for lan in 12:          # chưa khép đã vướng: ngửa ngón ra thêm
			var D0: Array = dang(i, g)
			var e: float = 9.0
			for j in 3:
				e = minf(e, _hut(h, X, D0[j][0], D0[j][1], i, j))
			if e > -0.0008:
				break
			for j in 3:
				g[j] = maxf(-14.0, g[j] - 3.0 * toc[j])
		var khoa: Array = [false, false, false]
		var buoc: float = 4.0
		var lan: int = 0
		while lan < 70:
			lan += 1
			var n: Array = g.duplicate()
			var doi: bool = false
			for j in 3:
				if not khoa[j] and g[j] < tran[j]:
					n[j] = minf(tran[j], g[j] + buoc * toc[j])
					doi = true
			if not doi:
				break
			var D: Array = dang(i, n)
			var cham: int = -1
			for j in range(2, -1, -1):
				if khoa[j] and j < 2 and khoa[j + 1]:
					continue
				if not khoa[j] and _hut(h, X, D[j][0], D[j][1], i, j) < HO:
					cham = j
					break
			if cham < 0:
				g = n
			elif buoc > 0.6:
				buoc *= 0.5
			else:
				for j in (3 if k.get("dau", false) else cham + 1):
					khoa[j] = true
				buoc = 4.0
		if i > 0 and not (khoa[0] or khoa[1] or khoa[2]) and kq.size() > 0:          # ngón chìa ra ngoài món đồ: cong theo ngón bên cạnh
			g = [kq[i - 1][0] + 3.0, kq[i - 1][1] + 3.0, kq[i - 1][2], g[3]]
		kq.append(g)
	kq.append(_cai(h, X, k, kq))
	return kq


## Ngón cái: tìm dáng để đầu múp tì đúng mặt đồ, không lún, gần dáng mong muốn
func _cai(h: Array, X: Transform3D, k: Dictionary, ng: Array) -> Array:
	var muon: Array = k["cai"]
	if k.get("cai_yen", false):
		return muon.duplicate()
	var x3: Dictionary = d["thumb_03"]
	var mup: Vector3 = _v(x3["mup"])
	var huong: Vector3 = _v(x3["huong"])
	# chỗ ngón cái phải đối vào: giữa hai đầu múp ngón trỏ và ngón giữa
	var doi: Vector3 = (dau_ngon(0, ng[0]) * 0.5 + dau_ngon(1, ng[1]) * 0.5) if k.get("doi", false) else Vector3.INF
	var g: Array = muon.duplicate()
	var tot: float = _gia_cai(h, X, g, muon, mup, huong, doi)
	for b in [16.0, 8.0, 4.0, 2.0, 1.0]:
		for lan in 5:
			var hon: bool = false
			for j in 5:
				for dau in [1.0, -1.0]:
					var n: Array = g.duplicate()
					n[j] = clampf(n[j] + b * dau, [-15.0, -25.0, -25.0, -20.0, -25.0][j], [75.0, 40.0, 40.0, 55.0, 70.0][j])
					var c: float = _gia_cai(h, X, n, muon, mup, huong, doi)
					if c < tot - 1e-5:
						tot = c
						g = n
						hon = true
			if not hon:
				break
	gia_cai = tot
	return g
var gia_cai: float = 0.0


func _gia_cai(h: Array, X: Transform3D, g: Array, muon: Array, mup: Vector3, huong: Vector3, doi: Vector3 = Vector3.INF) -> float:
	var D: Array = dang(4, g)
	var c: float = 0.0
	for j in 5:
		c += pow((g[j] - muon[j]) / (24.0 if j == 0 else 38.0), 2.0) * 0.6
	var p: Vector3 = X * (D[2][0] + D[2][1] * mup)
	var e: float = cach(h, p)
	c += pow(e / 0.0022, 2.0) if absf(e) < 0.02 else 80.0 + absf(e) * 1000.0
	var gr: Vector3 = Vector3(cach(h, p + Vector3(0.002, 0, 0)) - e, cach(h, p + Vector3(0, 0.002, 0)) - e, cach(h, p + Vector3(0, 0, 0.002)) - e)
	if gr.length() > 1e-5:
		c += 1.6 * (1.0 + gr.normalized().dot(X.basis * (D[2][1] * huong)))
	if doi != Vector3.INF:          # mặt múp ngón cái nhìn thẳng vào các đầu ngón bên kia món đồ
		c += 1.4 * (1.0 - (doi - (D[2][0] + D[2][1] * mup)).normalized().dot(D[2][1] * huong))
	for j in 3:
		c += pow(maxf(0.0, -_hut(h, X, D[j][0], D[j][1], 4, j) - 0.0006) / 0.0014, 2.0)
	return c


## Đầu múp ngón i ở đâu (hệ bàn tay)
func dau_ngon(i: int, g: Array) -> Vector3:
	var D: Array = dang(i, g)
	return D[2][0] + D[2][1] * _v(d[TEN[i] + "_03"]["mup"])


## Đưa đầu múp ngón i tới điểm p (hệ bàn tay), bắt đầu từ dáng g
func toi_diem(i: int, g: Array, p: Vector3) -> Array:
	var r: Array = g.duplicate()
	var n: int = 4 if i < 4 else 5
	var f: Callable = func(a: Array) -> float:
		var c: float = dau_ngon(i, a).distance_squared_to(p) * 1e6
		for j in n:
			c += pow((a[j] - g[j]) / 60.0, 2.0)
		return c
	var tot: float = f.call(r)
	for b in [6.0, 3.0, 1.5, 0.7]:
		for lan in 8:
			var hon: bool = false
			for j in n:
				for dau in [1.0, -1.0]:
					var a: Array = r.duplicate()
					a[j] += b * dau
					var c: float = f.call(a)
					if c < tot - 1e-6:
						tot = c
						r = a
						hon = true
			if not hon:
				break
	return r


## Dáng xoè trước khi nắm: bốn ngón như lúc bắt đầu khép, ngón cái dạng rộng ra
static func mo(kieu: String) -> Array:
	var k: Dictionary = KIEU[kieu]
	var r: Array = (k["mo"] as Array).duplicate()
	var c: Array = k["cai"]
	r.append([c[0] - 6, c[1] - 10, c[2] + 14, c[3] - 8, c[4] - 10])
	return r


## Đo lại: mỗi ngón cách mặt đồ bao nhiêu mm (âm = lún)
func do(h: Array, X: Transform3D, g: Array) -> Array:
	var r: Array = []
	for i in 5:
		var D: Array = dang(i, g[i])
		var m: float = 9.0
		for j in 3:
			m = minf(m, _hut(h, X, D[j][0], D[j][1], i, j))
		r.append(snappedf(m * 1000.0, 0.1))
	r.append(snappedf(long_ban_tay(h, X) * 1000.0, 0.1))
	return r


## Các kiểu cầm (theo bảng phân loại GRASP: ôm trụ, móc, nắm cán, kẹp ba ngón, kẹp mép, úp phẳng)
const KIEU: Dictionary = {
	"om": {"mo": [[4, 12, 6, -5], [4, 12, 6, 0], [6, 14, 8, 4], [8, 16, 10, 8]], "toc": [1.0, 0.95, 0.55], "cai": [36, 16, 34, 8, 14], "doi": true},
	"quai": {"mo": [[6, 26, 12, 0], [6, 26, 12, 0], [8, 28, 14, 1], [10, 30, 16, 2]], "toc": [0.9, 1.3, 0.8], "tran": [66, 92, 56], "cai": [38, 6, 0, 22, 26]},
	"can": {"mo": [[4, 24, 12, 0], [4, 24, 12, 0], [6, 26, 14, 1], [8, 28, 16, 2]], "toc": [0.9, 1.3, 0.8], "tran": [66, 92, 56], "cai": [42, 4, 0, 20, 22]},
	"muoi": {"mo": [[4, 24, 12, 0], [4, 24, 12, 0], [6, 26, 14, 1], [8, 28, 16, 2]], "toc": [0.9, 1.3, 0.8], "tran": [66, 92, 56], "cai": [22, -4, 0, 4, 6]},
	"kep": {"mo": [[24, 16, 8, 2], [24, 16, 8, 0], [34, 34, 18, 0], [40, 42, 22, 0]], "toc": [1.0, 0.45, 0.25], "dau": true, "cai": [40, 0, 6, 8, 10]},
	"ban": {"mo": [[6, 12, 6, -2], [6, 12, 6, 0], [7, 13, 7, 2], [8, 14, 8, 4]], "toc": [1.0, 0.7, 0.4], "cai": [14, -4, 4, 6, 6]},
	"phang": {"mo": [[-14, -14, -8, -5], [-14, -14, -8, 0], [-14, -14, -8, 5], [-12, -12, -8, 9]], "toc": [1.0, 0.6, 0.4], "cai": [0, -10, 14, 0, 0]},
	"ep": {"mo": [[0, 6, 4, -4], [0, 6, 4, 0], [0, 7, 5, 4], [2, 8, 6, 8]], "toc": [1.0, 0.8, 0.5], "tran": [40, 40, 30], "cai": [8, -10, 10, 10, 10]},
	"khan": {"mo": [[4, 8, 4, 0], [4, 8, 4, 0], [5, 9, 5, 0], [6, 10, 6, 0]], "toc": [1.0, 1.25, 0.8], "tran": [70, 92, 56], "cai": [40, 6, 0, 24, 26]},
}
