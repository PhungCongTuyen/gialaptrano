class_name NguoiDong
extends KhuonMat
## Người đi lại, đứng ngồi, cầm nắm được. Không phát hoạt cảnh có sẵn mà tính từng khung hình:
## bàn chân đặt xuống là đứng yên tới lúc nhấc (không trượt), tay bám đúng vật đang cầm, thân tự cúi vừa đủ để với tới.
## Hệ trục người: X trái, Y lên, Z trước. Gốc = mặt đất giữa hai chân (lúc ngồi: tâm ghế).

const BEN: Array = ["l", "r"]
const NGON: Array = ["index", "middle", "ring", "pinky"]
## dáng tay không cầm gì; dáng cầm đồ do BanTay tính theo đúng hình món đồ. Ngón: [gốc, giữa, đầu, dạng]; ngón cái: [đối, gập gốc, dạng, đốt 2, đốt 1]
const NAM: Dictionary = {
	"tha": [[8, 14, 8, 0], [11, 17, 10, 0], [14, 20, 11, 0], [17, 22, 12, 0], [8, 0, -4, 8, 8]],
	"xoe": [[0, 4, 2, -3], [0, 4, 2, 0], [1, 5, 3, 3], [2, 6, 4, 6], [4, -6, 8, 0, 0]],
	"goi": [],
}
const DE: float = 0.0188                  ## đế dép dày bằng này: cả người đứng cao lên cho đế chạm đất, không lún

class Kenh:
	## Một mục tiêu chuyển động (tay hoặc vật): đi từ chỗ đang đứng tới nguồn mới, khởi êm, dừng êm.
	## qua: các điểm phải đi qua (thế giới), cả quãng là MỘT cử động liền, không khựng ở từng điểm.
	## tiep: hướng áp vào đích (hệ của đích), để bàn tay lách tới từ phía hở của ngón chứ không đâm xuyên món đồ.
	## tre: đứng yên thêm chừng này giây (mở ngón xong mới rút tay).
	var nguon: Callable
	var cu: Transform3D = Transform3D.IDENTITY      ## vị trí lúc bắt đầu, theo hệ của `goc`
	var goc: Node3D
	var t: float = 1.0
	var T: float = 1.0
	var cong: Vector3 = Vector3.ZERO                 ## độ võng của đường đi (theo thế giới)
	var tiep: Vector3 = Vector3.ZERO
	var tre: float = 0.0
	var qua: Array = []
	var _truoc: Callable
	var _tg: Transform3D
	var nay: Transform3D = Transform3D.IDENTITY
	var v: Vector3 = Vector3.ZERO                    ## đang trôi nhanh chậm ra sao (hệ của `goc`): đổi đích giữa chừng thì vẫn giữ đà
	var w: Vector3 = Vector3.ZERO
	var _v0: Vector3 = Vector3.ZERO
	var _w0: Vector3 = Vector3.ZERO
	var _cu_nay: Transform3D
	var _co_cu: bool = false
	func dat(n: Callable, thoi: float = 0.6, vong: Vector3 = Vector3.ZERO, ap: Vector3 = Vector3.ZERO, cham: float = 0.0, cac: Array = []) -> void:
		cu = goc.global_transform.affine_inverse() * nay
		_tg = nay
		_truoc = nguon if xong() else Callable()
		nguon = n
		T = maxf(thoi, 0.001)
		tre = cham
		t = -cham
		cong = vong
		tiep = ap
		qua = cac
		_v0 = v if thoi > 0.05 and cham <= 0.0 else Vector3.ZERO
		_w0 = w if thoi > 0.05 and cham <= 0.0 else Vector3.ZERO
	func xong() -> bool:
		return t >= T
	func buoc(dt: float) -> Transform3D:
		var r: Transform3D = _buoc(dt)
		var x: Transform3D = goc.global_transform.affine_inverse() * r
		if dt > 0.0:
			if _co_cu:
				v = ((x.origin - _cu_nay.origin) / dt).limit_length(2.5)
				var q: Quaternion = (x.basis.get_rotation_quaternion() * _cu_nay.basis.get_rotation_quaternion().inverse()).normalized()
				if q.w < 0.0:
					q = -q
				w = Vector3(q.x, q.y, q.z).limit_length(1.0) * 2.0 / dt
				w = w.limit_length(9.0)
			_cu_nay = x
			_co_cu = true
		return r
	func _buoc(dt: float) -> Transform3D:
		t = minf(t + dt, T)
		if t < 0.0:          # còn đang buông ngón: tay nằm nguyên chỗ cũ
			nay = _truoc.call() if _truoc.is_valid() else _tg
			cu = goc.global_transform.affine_inverse() * nay
			return nay
		var d: Transform3D = nguon.call()
		if t >= T:
			nay = d
			return nay
		var s: float = t / T
		var k: float = NguoiDong.khoi(s, 3.0, 0.0 if tiep != Vector3.ZERO else 1.5)          # khởi dứt khoát, không ì ở đầu quãng
		var c0: Transform3D = cu
		if _v0 != Vector3.ZERO or _w0 != Vector3.ZERO:
			var h: float = NguoiDong.da_cu(t, T)
			c0.origin += _v0 * h
			var g: Vector3 = _w0 * h
			if g.length() > 0.0001:
				c0.basis = Basis(g.normalized(), g.length()) * c0.basis
		var a: Transform3D = goc.global_transform * c0
		var qa: Quaternion = a.basis.get_rotation_quaternion()
		var qd: Quaternion = d.basis.get_rotation_quaternion()
		if qua.size() > 0:
			nay = _duong(a, qa, d, qd, k)
			nay.origin += cong * sin(PI * k)
			return nay
		var o: Vector3 = a.origin.lerp(d.origin, k)
		if tiep != Vector3.ZERO:
			var C: Vector3 = d.origin + d.basis * tiep
			o = a.origin * (1.0 - k) * (1.0 - k) + C * 2.0 * k * (1.0 - k) + d.origin * k * k
		nay = Transform3D(Basis(qa.slerp(qd, k)), o + cong * sin(PI * k))
		return nay
	func _duong(a: Transform3D, qa: Quaternion, d: Transform3D, qd: Quaternion, k: float) -> Transform3D:
		var P: Array = [a.origin]
		var Q: Array = [qa]
		for x in qua:
			P.append((x as Transform3D).origin)
			Q.append((x as Transform3D).basis.orthonormalized().get_rotation_quaternion())
		P.append(d.origin)
		Q.append(qd)
		var U: Array = [0.0]
		for i in P.size() - 1:
			U.append(U[i] + maxf(0.015, (P[i] as Vector3).distance_to(P[i + 1]) + 0.10 * (Q[i] as Quaternion).angle_to(Q[i + 1])))
		var x: float = k * U[U.size() - 1]
		var i: int = 0
		while i < P.size() - 2 and x > U[i + 1]:
			i += 1
		var L: float = U[i + 1] - U[i]
		var f: float = (x - U[i]) / L
		var m0: Vector3 = (P[i + 1] - P[i]) / L if i == 0 else (P[i + 1] - P[i - 1]) / (U[i + 1] - U[i - 1])
		var m1: Vector3 = (P[i + 1] - P[i]) / L if i == P.size() - 2 else (P[i + 2] - P[i]) / (U[i + 2] - U[i])
		var f2: float = f * f
		var f3: float = f2 * f
		var o: Vector3 = P[i] * (2.0 * f3 - 3.0 * f2 + 1.0) + m0 * L * (f3 - 2.0 * f2 + f) + P[i + 1] * (3.0 * f2 - 2.0 * f3) + m1 * L * (f3 - f2)
		var G: Array = []
		for q in Q:
			var g: Vector4 = Vector4(q.x, q.y, q.z, q.w)
			G.append(-g if G.size() > 0 and g.dot(G[-1]) < 0.0 else g)
		var n0: Vector4 = (G[i + 1] - G[i]) / L if i == 0 else (G[i + 1] - G[i - 1]) / (U[i + 1] - U[i - 1])
		var n1: Vector4 = (G[i + 1] - G[i]) / L if i == P.size() - 2 else (G[i + 2] - G[i]) / (U[i + 2] - U[i])
		var h: Vector4 = G[i] * (2.0 * f3 - 3.0 * f2 + 1.0) + n0 * L * (f3 - 2.0 * f2 + f) + G[i + 1] * (3.0 * f2 - 2.0 * f3) + n1 * L * (f3 - f2)
		return Transform3D(Basis(Quaternion(h.x, h.y, h.z, h.w).normalized()), o)

var xuong: Skeleton3D
var J: Dictionary = {}                    ## khớp ở dáng gốc
var _i: Dictionary = {}
var _cha: Dictionary = {}
var _G: Basis                             ## hướng gốc chung của mọi xương
var _D: Dictionary = {}                   ## xoay so với dáng gốc, trong hệ người
var _P: Dictionary = {}                   ## vị trí khớp hiện tại
var _H0: Dictionary = {}                  ## khung bàn tay gốc: X theo ngón, Y mu bàn tay
var _co: Dictionary = {}
var _di: Dictionary = {}                  ## số đo nhịp đi
var dang_ngoi: Dictionary = {}
var ao: MeshInstance3D
var quan: MeshInstance3D
var da_than: MeshInstance3D

# di chuyển
var toc: float = 0.0
var pha: float = 0.0
var _lt: Dictionary = {}                  ## lộ trình đã tính sẵn: {t, T, p, y, v, b: các bước chân}
var _tai: float = 0.5                     ## phần trọng lượng dồn lên chân trái
var ne_mep: Callable = func(p: Vector3, _y: float) -> Vector3: return p          ## dịch chỗ đặt bàn chân cho khỏi vắt ngang mép bậc
var cao_dat: Callable = func(_p: Vector3) -> float: return 0.0
var chan: Dictionary = {}
var _dw: float = 0.0                      ## mức đi bộ 0..1
# dáng
var ngoi_w: float = 0.0                   ## 0 đứng, 1 ngồi
var ghe: Transform3D
var _dung: Transform3D
var _ns: float = 0.0
var _nT: float = 0.0                      ## >0 đang đứng lên, <0 đang ngồi xuống
var _nt: float = 0.0
var cui: float = 0.0                      ## 0..1 cúi người với đồ
var xoay: float = 0.0
var _tw: Dictionary = {}                  ## các số đang trượt: tên -> [từ, tới, t, T]
var tay: Dictionary = {}
var kieu_tay: Dictionary = {"l": "tha", "r": "tha"}
var _ngon: Dictionary = {}                ## b -> {"moc": [[lúc 0..1, dáng]...], "t", "T"}
var ban_tay: Dictionary = {}              ## b -> BanTay
var ngon_song: Dictionary = {}            ## b -> Callable trả về cả dáng ngón của khoảnh khắc này (vê nắp, kỳ cốc)
var khoa_khuyu: Dictionary = {"l": false, "r": false}      ## giữ yên khuỷu (lúc vặn, vê bằng cổ tay và ngón)
const LOI_CO: Vector3 = Vector3(0.0, 1.255, -0.004)
var _giu_vai: Dictionary = {"l": 0.0, "r": 0.0}
# nhìn
var chu_y: Node3D
var nhin_vat: Callable                    ## trả về điểm cần nhìn khi làm việc; rỗng = tự do
var nen_cx: Array = ["thuong", 1.0]
var _g: Vector3 = Vector3.ZERO
var _ngo: Vector3 = Vector3(0, 0, 5)
var _ngo_luc: float = 0.0
var _gan: bool = false
var tam_xa: float = 45.0
var vat_theo: Array = []                  ## [vật, Kenh]: vật đang cầm, tay bám theo vật
var _tay_dang: Dictionary = {}           ## hướng cánh tay (so với ngực) ở từng dáng vải


static func _truc(v: Array) -> Quaternion:
	return Quaternion(v[0], v[1], v[2], v[3]).normalized()


func dung(ten: String, bac: float = 0.30, hat: int = 1) -> void:
	nap(ten, bac, hat, "dong")
	xuong = luoi.find_child("Skeleton3D", true, false)
	var tr: Transform3D = Transform3D.IDENTITY
	var n: Node = xuong
	while n != self:
		tr = (n as Node3D).transform * tr
		n = n.get_parent()
	for i in xuong.get_bone_count():
		var t: String = xuong.get_bone_name(i)
		_i[t] = i
		var g: Transform3D = tr * xuong.get_bone_global_rest(i)
		J[t] = g.origin + Vector3(0, DE, 0)
		if t == "pelvis":
			_G = g.basis.orthonormalized()
		var c: int = xuong.get_bone_parent(i)
		_cha[t] = xuong.get_bone_name(c) if c >= 0 else ""
		_D[t] = Quaternion.IDENTITY
		_P[t] = J[t]
	for m in luoi.find_children("*", "MeshInstance3D", true, false):
		match String(m.name):
			"Ao": ao = m
			"Quan": quan = m
			"Than": da_than = m
		(m as MeshInstance3D).custom_aabb = AABB(Vector3(-1, -0.2, -1), Vector3(2, 2.2, 2))
	for b in BEN:
		var f: Vector3 = (J["middle_01_" + b] - J["hand_" + b]).normalized()
		var ngang: Vector3 = (J["index_01_" + b] - J["pinky_01_" + b]).normalized()
		var mu: Vector3 = (f.cross(ngang) if b == "l" else ngang.cross(f)).normalized() * -1.0
		_H0[b] = _khung(f, mu)
		var k: Kenh = Kenh.new()
		k.goc = self
		k.nguon = nguon_buong.bind(b)
		tay[b] = k
		_ngon[b] = {"moc": [[0.0, "tha"], [1.0, "tha"]], "t": 1.0, "T": 1.0}
		chan[b] = {"p": Vector3.ZERO, "y": 0.0, "bay": false, "t": 0.0, "T": 0.4, "p0": Vector3.ZERO, "y0": 0.0, "p1": Vector3.ZERO, "y1": 0.0, "goc": 0.0, "g0": 0.0, "cao": 0.0, "buoc": 0.0}
	var jt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/nguoi/%s/tay.json" % ten))
	for b in BEN:
		ban_tay[b] = BanTay.new(jt, b)
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/nguoi/%s/dang.json" % ten))
	for t in j["ngoi"]["q"]:
		dang_ngoi[t] = _truc(j["ngoi"]["q"][t])
	dang_ngoi["_p"] = Vector3(j["ngoi"]["p"][0], j["ngoi"]["p"][1], j["ngoi"]["p"][2])
	dang_ngoi["_ghe_z"] = float(j["ngoi"]["ghe_z"])
	for b in BEN:
		for t in ["foot_", "ball_", "hand_", "thigh_", "calf_"]:
			dang_ngoi["_" + t + b] = Vector3(j["ngoi"]["k"][t + b][0], j["ngoi"]["k"][t + b][1], j["ngoi"]["k"][t + b][2])
	for d in j["tay"]:
		_tay_dang[d] = {}
		for b in BEN:
			_tay_dang[d][b] = Vector3(j["tay"][d][b][0], j["tay"][d][b][1], j["tay"][d][b][2])
	_di = JSON.parse_string(FileAccess.get_file_as_string("res://models/nguoi/dong_tac/di.json"))
	_nap_nep("res://models/nguoi/%s/vai.json" % ten)
	_co = {"t1": J["upperarm_l"].distance_to(J["lowerarm_l"]), "t2": J["lowerarm_l"].distance_to(J["hand_l"]), "tay": J["upperarm_l"].distance_to(J["lowerarm_l"]) + J["lowerarm_l"].distance_to(J["hand_l"]), "chan": J["thigh_l"].distance_to(J["calf_l"]) + J["calf_l"].distance_to(J["foot_l"])}
	# đầu, mắt, tóc gắn vào xương đầu
	var g: BoneAttachment3D = BoneAttachment3D.new()
	xuong.add_child(g)
	g.bone_name = "head"
	var dg: Node3D = luoi.find_child("DauGan", true, false)
	var t2: Transform3D = Transform3D.IDENTITY
	n = dg
	while n != self:
		t2 = (n as Node3D).transform * t2
		n = n.get_parent()
	dg.get_parent().remove_child(dg)
	dg.owner = null
	g.add_child(dg)
	dg.transform = (tr * xuong.get_bone_global_rest(_i["head"])).affine_inverse() * t2
	he = dg
	# lõi cổ màu da: da dưới cổ áo đã cắt bớt, khi ngoái đầu không được nhìn thấy khoảng rỗng bên trong
	var lc: BoneAttachment3D = BoneAttachment3D.new()
	xuong.add_child(lc)
	lc.bone_name = "neck_01"
	var lo: MeshInstance3D = MeshInstance3D.new()
	var tru: CylinderMesh = CylinderMesh.new()
	tru.top_radius = 0.036
	tru.bottom_radius = 0.050
	tru.height = 0.13
	var ml: StandardMaterial3D = StandardMaterial3D.new()
	ml.albedo_color = Color(0.50, 0.30, 0.21)
	ml.roughness = 0.6
	lo.mesh = tru
	lo.material_override = ml
	lo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lc.add_child(lo)
	lo.transform = (tr * xuong.get_bone_global_rest(_i["neck_01"])).affine_inverse() * Transform3D(Basis(Vector3.RIGHT, 0.16), LOI_CO)
	dat_cho(global_position, global_rotation.y)


static func _khung(f: Vector3, mu: Vector3) -> Basis:
	var x: Vector3 = f.normalized()
	var z: Vector3 = x.cross(mu).normalized()
	return Basis(x, z.cross(x), z)


## Đặt ngay vào chỗ, đứng thẳng
func dat_cho(p: Vector3, y: float) -> void:
	global_position = p
	global_rotation = Vector3(0, y, 0)
	toc = 0.0
	_lt = {}
	_tai = 0.5
	_dw = 0.0
	ngoi_w = 0.0
	_nT = 0.0
	cui = 0.0
	xoay = 0.0
	_tw.clear()
	for b in BEN:                # đang ngồi mà đặt sang chỗ đứng: tay rời đùi, buông theo người
		if tay.has(b) and tay[b].nguon.is_valid() and tay[b].nguon.get_method() == "nguon_goi":
			tay[b].nguon = nguon_buong.bind(b)
			tay[b].t = tay[b].T
			_nam_ngay(b, "tha")
			_khuyu[b] = 0.0
	for b in BEN:
		var c: Dictionary = chan[b]
		var h: Array = _nha_chan(b, global_transform)
		c["p"] = h[0]
		c["y"] = h[1]
		c["bay"] = false
		c["goc"] = 0.0
		c["cao"] = 0.0
	tinh(0.0)
	for b in BEN:
		tay[b].t = tay[b].T
		tay[b].nay = tay[b].nguon.call()
	tinh(0.0)


## Đặt ngay vào ghế
func dat_ngoi(g: Transform3D) -> void:
	ghe = g
	dat_cho(g.origin, g.basis.get_euler().y)
	ngoi_w = 1.0
	_dung = _cho_dung(g)
	for b in BEN:
		var c: Dictionary = chan[b]
		c["p"] = g * Vector3(dang_ngoi["_ball_" + b].x, 0.0, dang_ngoi["_ball_" + b].z)
		c["y"] = g.basis.get_euler().y + _choai(b)
		tay[b].nguon = nguon_goi.bind(b)
		_nam_ngay(b, "goi")
	tinh(0.0)
	for b in BEN:
		tay[b].t = tay[b].T
		tay[b].nay = tay[b].nguon.call()
	tinh(0.0)


func _choai(b: String) -> float:
	return 0.14 if b == "l" else -0.14


const LUI_CHAN: float = -0.115             ## trước khi đứng lên người ta rụt chân về sát ghế


## Đang ngồi: nhích hai bàn chân ra trước / rụt về sau dz so với dáng ngồi thường
func nhich_chan(dz: float, T: float = 0.55) -> void:
	await xong_di()
	var y: float = ghe.basis.get_euler().y
	var L: Dictionary = {"t": 0.0, "T": T, "p": PackedVector3Array([ghe.origin, ghe.origin]), "y": PackedFloat32Array([y, y]), "v": PackedFloat32Array([0.0, 0.0]), "b": [], "ngoi": true}
	var i: int = 0
	for b in BEN:
		var p1: Vector3 = ghe * Vector3(dang_ngoi["_ball_" + b].x, 0.0, dang_ngoi["_ball_" + b].z + dz)
		var y1: float = chan[b]["y"] + angle_difference(chan[b]["y"], y + _choai(b))
		if p1.distance_to(chan[b]["p"]) > 0.02 or absf(y1 - chan[b]["y"]) > 0.06:
			L["b"].append({"b": b, "t0": i * T * 0.42, "t1": i * T * 0.42 + T * 0.55, "p0": chan[b]["p"], "y0": chan[b]["y"], "p1": p1, "y1": y1, "dai": 0.10})
		i += 1
	if L["b"].size() == 0:
		return
	_lt = L
	await xong_di()


func _cho_dung(g: Transform3D) -> Transform3D:
	return Transform3D(g.basis, g * Vector3(0, 0, dang_ngoi["_foot_l"].z - 0.02 + LUI_CHAN))


# ================================================================ lệnh từ ngoài (đều chờ được bằng await)
func di(ds: Array, huong: float = NAN, v: float = 0.86, chan_cuoi: Dictionary = {}, giu_mat: bool = false, som: float = 0.0) -> void:          ## som: trả về trước khi đặt xong bước cuối chừng này giây, để tay làm gối đầu
	await xong_di()
	_lt = _lap_lo_trinh(ds, huong, v, chan_cuoi, giu_mat)
	if som > 0.0:
		var L: Dictionary = _lt
		var t1: float = minf(L["T"], float(L.get("buoc_cuoi", 1e9))) - som
		var cuoi: Array = _the_luc(L, 1e6)
		for i in range(L["p"].size() - 1, -1, -1):          # người đã tới (còn dưới 7 cm, lệch hướng dưới 12 độ) thì tay bắt đầu với
			if (L["p"][i] as Vector3).distance_to(cuoi[0]) > 0.07 or absf(angle_difference(L["y"][i], cuoi[1])) > 0.21:
				t1 = minf(t1, i * FT + 0.05)
				break
		while _lt.size() > 0 and is_same(_lt, L) and L["t"] < t1:
			await get_tree().process_frame
		return
	await xong_di()


## Chờ tới lúc bước chân cuối đã đặt xuống, bỏ qua đoạn đứng lấy thăng bằng (để ngồi xuống liền mạch)
func xong_buoc() -> void:
	var t1: float = 0.0
	for x in _lt.get("b", []):
		t1 = maxf(t1, x["t1"])
	while _lt.size() > 0 and _lt["t"] < t1 + 0.02:
		await get_tree().process_frame
	if _lt.size() > 0:
		for x in _lt["b"]:
			chan[x["b"]]["p"] = x["p1"]
			chan[x["b"]]["y"] = x["y1"]
			chan[x["b"]]["bay"] = false
	_lt = {}
	toc = 0.0


## Đã đi được mấy phần quãng đường (0..1)
func tien() -> float:
	return 1.0 if _lt.size() == 0 else clampf(_lt["t"] / _lt["T"], 0.0, 1.0)


func xong_di() -> void:
	while _lt.size() > 0:
		await get_tree().process_frame


func quay_ve(p: Vector3) -> void:
	var d: Vector3 = p - global_position
	await di([], atan2(d.x, d.z))


## Đang ngồi: nhích chân xoay cả người trên ghế về hướng y
func quay_ghe(y: float, T: float = 0.95, dz: float = 0.0) -> void:          ## dz: chân đặt lùi về sát ghế bấy nhiêu (sắp đứng lên)
	if _lt.size() > 0 and not _lt.has("ngoi"):
		await xong_di()
	var y0: float = ghe.basis.get_euler().y
	var e: float = angle_difference(y0, y)
	var vy: float = 0.0
	var cao: Dictionary = {}
	if _lt.size() > 0:          # đang xoay dở: đổi hướng luôn, giữ đà, không đợi xoay xong mới xoay tiếp
		vy = (_the_luc(_lt, _lt["t"] + FT)[1] - _the_luc(_lt, _lt["t"])[1]) / FT
		for b in BEN:
			cao[b] = chan[b]["cao"]
	if absf(e) < 0.04 and absf(vy) < 0.05 and dz == 0.0:
		return
	T *= clampf(0.55 + absf(e) / 1.1, 0.6, 1.5)
	var L: Dictionary = {"t": 0.0, "T": T, "p": PackedVector3Array(), "y": PackedFloat32Array(), "v": PackedFloat32Array(), "b": [], "ngoi": true, "cao0": cao}
	var n: int = int(T / FT) + 2
	for i in n:
		L["p"].append(ghe.origin)
		L["y"].append(y0 + e * khoi(float(i) / (n - 1), 2.5, 1.0) + vy * da_cu(float(i) / (n - 1) * T, T))
		L["v"].append(0.0)
	var so: int = 1 + int(absf(e) > 1.05)                 # quay nhiều thì mỗi chân nhích hai lần
	var truoc: Array = ["l", "r"] if e > 0.0 else ["r", "l"]
	if _lt.size() > 0 and chan[truoc[1]]["bay"]:
		truoc.reverse()
	var nay: Dictionary = {"l": [chan["l"]["p"], chan["l"]["y"]], "r": [chan["r"]["p"], chan["r"]["y"]]}
	var TB: float = T / (so * 2.0 + 0.35)
	for i in so * 2:
		var b: String = truoc[i % 2]
		var y1: float = y0 + e * float(i / 2 + 1) / so
		var p1: Vector3 = Transform3D(Basis(Vector3.UP, y1), ghe.origin) * Vector3(dang_ngoi["_ball_" + b].x, 0.0, dang_ngoi["_ball_" + b].z + dz)
		var yc: float = nay[b][1] + angle_difference(nay[b][1], y1 + _choai(b))
		if p1.distance_to(nay[b][0]) > 0.015 or absf(yc - nay[b][1]) > 0.05:
			L["b"].append({"b": b, "t0": i * TB, "t1": i * TB + TB * 1.25, "p0": nay[b][0], "y0": nay[b][1], "p1": p1, "y1": yc, "dai": 0.12})
			nay[b] = [p1, yc]
	_lt = L
	await xong_di()


func truot(ten: String, toi_: float, T: float, tre: float = 0.0) -> void:
	var v: float = 0.0
	if _tw.has(ten):          # đang trượt dở: đổi đích mà không mất đà
		v = _tw[ten][5]
	_tw[ten] = [get(ten), toi_, -tre, maxf(T, 0.001), v, v, tre]


func ngoi_xuong(g: Transform3D, T: float = 2.1) -> void:
	ghe = g
	await xong_di()
	_dung = global_transform
	_nT = -T
	_nt = 0.0
	var da_tha: bool = false
	while _nT != 0.0:
		await get_tree().process_frame
		if not da_tha and _nt > T * 0.30:          # đưa tay chống lên đùi
			da_tha = true
			for b in BEN:
				if tay[b].nguon.get_method() == "nguon_buong":
					tay[b].dat(nguon_goi.bind(b), 0.9)
					nam(b, "goi", 0.8)


func dung_day(T: float = 1.9) -> void:
	if _lt.size() == 0 and absf(chan["l"]["p"].distance_to(ghe * Vector3(dang_ngoi["_ball_l"].x, 0.0, dang_ngoi["_ball_l"].z + LUI_CHAN))) > 0.03:
		truot("cui", 0.18, 0.5)
	await nhich_chan(LUI_CHAN)
	truot("cui", 0.0, T * 0.6)
	_dung = _cho_dung(ghe)
	_nT = T
	_nt = 0.0
	var da_tha: bool = false
	while _nT != 0.0:
		await get_tree().process_frame
		if not da_tha and _nt > T * 0.33:          # rời đùi, buông tay theo người
			da_tha = true
			for b in BEN:
				if tay[b].nguon.get_method() == "nguon_goi":
					tay[b].dat(nguon_buong.bind(b), 0.8)
					nam(b, "tha", 0.7)


## Ngón tay chuyển sang dáng `kieu` (tên trong NAM hoặc dáng tính bởi BanTay). Có `mo`: xoè ra vừa đủ rộng ở khoảng 2/3 quãng với rồi mới khép
func nam(b: String, kieu: Variant, T: float = 0.35, mo: Variant = null) -> void:
	var m: Array = [[0.0, _dang_nay(b)]]
	if mo != null and _vua.has(b) and _t - float(_vua[b][0]) < 0.12:          # vừa buông món trước đã với món sau: ngón mở ra ngay khỏi món cũ
		m.append([clampf(0.15 / maxf(T, 0.3), 0.1, 0.4), _vua[b][1]])
	if mo != null:
		m.append([0.62, mo])
	m.append([1.0, kieu])
	_ngon[b] = {"moc": m, "t": 0.0, "T": maxf(T, 0.001)}


var _vua: Dictionary = {}


func _nam_ngay(b: String, kieu: Variant) -> void:
	_ngon[b] = {"moc": [[0.0, kieu], [1.0, kieu]], "t": 1.0, "T": 1.0}


## Dáng ngón ngay lúc này (để cử động mới nối tiếp êm, không giật)
func _dang_nay(b: String) -> Array:
	var r: Array = []
	var qh: Quaternion = _D["hand_" + b]
	for i in 5:
		var q: Quaternion = qh
		var a: Array = []
		for j in 3:
			var x: Quaternion = _D["%s_0%d_%s" % [BanTay.TEN[i], j + 1, b]]
			a.append(q.inverse() * x)
			q = x
		r.append(a)
	return r


## Tính dáng ngón ôm món đồ `hinh` khi bàn tay đặt ở `cam` (hệ món đồ)
func khep_tay(b: String, hinh: Array, cam: Transform3D, kieu: String) -> Array:
	var c: Transform3D = cam.orthonormalized()
	var k: String = "%s %s %d %s %s %s" % [b, kieu, hinh.hash(), c.origin.snappedf(0.0004), c.basis.x.snappedf(0.006), c.basis.y.snappedf(0.006)]
	if not _luu_khep.has(k):          # cùng một món, cùng chỗ nắm thì dùng lại, khỏi tính
		if _luu_khep.size() > 300:
			_luu_khep.clear()
		_luu_khep[k] = (ban_tay[b] as BanTay).khep(hinh, c, BanTay.KIEU[kieu])
	return (_luu_khep[k] as Array).duplicate(true)


var _luu_khep: Dictionary = {}


## Áp lòng bàn tay vào món đồ, cách `ho` mét
func ap_long(b: String, hinh: Array, cam: Transform3D, ho: float = 0.0, kieu: String = "") -> Transform3D:
	var c: Transform3D = cam.orthonormalized()
	for lan in 5:
		var e: float = (ban_tay[b] as BanTay).long_ban_tay(hinh, c, [] if kieu == "" else BanTay.KIEU[kieu]["mo"]) - ho
		if absf(e) < 0.0003:
			break
		c.origin -= c.basis.y * clampf(e, -0.02, 0.02)
	return c


## Đưa tay tới nguồn n trong T giây; người tự cúi và xoay vừa đủ. Trả về ngay; chờ bằng cho_tay().
func dua_tay(b: String, n: Callable, T: float = 0.7, vong: Vector3 = Vector3.ZERO, tu_cui: bool = true, tiep: Vector3 = Vector3.ZERO) -> void:
	tay[b].dat(n, T, vong, tiep)
	if tu_cui:
		can_nguoi(T)


## Buông: ngón mở ra trước, tay lùi khỏi món đồ rồi mới về chỗ nghỉ
func tha_tay(b: String, T: float = 0.8, mo: Variant = "xoe", vong: float = 0.0) -> void:
	var ngoi: bool = ngoi_w > 0.5 and _nT == 0.0
	ngon_song.erase(b)
	khoa_khuyu[b] = false
	tay[b].dat(nguon_goi.bind(b) if ngoi else nguon_buong.bind(b), T, Vector3(0, vong, 0), Vector3.ZERO, 0.10)
	_ngon[b] = {"moc": [[0.0, _dang_nay(b)], [0.17, mo], [0.36, mo], [1.0, "goi" if ngoi else "tha"]], "t": 0.0, "T": T + 0.10}
	_vua[b] = [_t, mo]


func cho(T: float) -> void:
	var t: float = 0.0
	while t < T:
		await get_tree().process_frame
		t += get_process_delta_time()


func cho_tay(b: String = "") -> void:
	while (b != "r" and not tay["l"].xong()) or (b != "l" and not tay["r"].xong()):
		await get_tree().process_frame


## Tính độ cúi cần cho đích cuối của cả hai tay rồi trượt tới đó
func can_nguoi(T: float) -> void:
	var ds: Dictionary = {}
	for b in BEN:
		var ng: Callable = tay[b].nguon
		if not ng.get_method() in ["nguon_buong", "nguon_goi"]:
			ds[b] = ng.call()
	can_cho(ds, T)


## Độ cúi, độ xoay vừa đủ để hai cổ tay tới được các chỗ cho trước (thế giới) mà khuỷu vẫn còn gập
func tinh_cui(ds: Dictionary) -> Array:
	var dich: Array = []
	var gx: float = 0.0
	var inv: Transform3D = the_cuoi().affine_inverse()
	for b in ds:
		var p: Vector3 = inv * (ds[b] as Transform3D).origin
		dich.append([b, p])
		var s: float = 1.0 if b == "l" else -1.0
		gx += atan2(p.x - 0.10 * s, maxf(p.z, 0.22)) * 0.55 - (0.10 * s * smoothstep(0.30, 0.55, p.z) if ds.size() == 1 else 0.0)
	if dich.is_empty():
		return [0.0, 0.0]
	var x: float = clampf(gx / dich.size(), -0.55, 0.55) if ngoi_w < 0.5 else clampf(gx / dich.size(), -0.80, 0.80)
	var c: float = 0.0
	var tran: float = 1.75 if ngoi_w > 0.5 else 1.75
	while c < tran:
		var du: bool = true
		for d in dich:
			if _vai(d[0], c, x).distance_to(d[1]) > _co["tay"] * 0.955:
				du = false
				break
		if du:
			break
		c += 0.025
	return [c, x]


## {} = thẳng người lại
func can_cho(ds: Dictionary, T: float) -> void:
	var r: Array = tinh_cui(ds)
	var tre: float = 0.10 + 0.16 * smoothstep(0.45, 0.90, cui) if ds.is_empty() and cui > 0.35 else 0.0
	truot("cui", r[0], T, tre)
	truot("xoay", r[1], T, tre)


# ================================================================ tính ngầm
var _ban_sao: bool = false
var _the_sao: Transform3D
var ngam: bool = true                      ## false: tính ngay tại chỗ (để đo cho đều)


var _viec_ngam: Dictionary = {}
func _exit_tree() -> void:          # thoát game hay đổi cảnh giữa lúc đang tính: đợi luồng kia xong rồi mới dọn
	for id in _viec_ngam:
		WorkerThreadPool.wait_for_task_completion(id)
		(_viec_ngam[id] as Node).free()
	_viec_ngam.clear()


## Chạy việc tính nặng f(bản sao của người này) ở luồng khác, chờ được bằng await: khung hình không bị khựng
func tinh_ngam(f: Callable) -> Variant:
	if not ngam:
		return f.call(self)
	var m: NguoiDong = NguoiDong.new()
	m._ban_sao = true
	m._the_sao = the_cuoi()
	for k in ["J", "_i", "_cha", "_co", "_di", "_H0", "dang_ngoi", "ban_tay", "ngoi_w", "cui", "xoay", "soi"]:
		m.set(k, get(k))
	m._P = _P.duplicate()
	m._D = _D.duplicate()
	var kq: Array = [null]
	var id: int = WorkerThreadPool.add_task(func() -> void: kq[0] = f.call(m), true)
	_viec_ngam[id] = m
	while not WorkerThreadPool.is_task_completed(id):
		await get_tree().process_frame
		if not _viec_ngam.has(id):          # người đã rời cảnh giữa chừng
			return kq[0]
	WorkerThreadPool.wait_for_task_completion(id)
	_viec_ngam.erase(id)
	gia_cam = m.gia_cam
	for k in m._luu_khep:
		_luu_khep[k] = m._luu_khep[k]
	m.free()
	return kq[0]


# ================================================================ chọn cách cầm
## Độ khó chịu của cánh tay b khi cổ tay ở W với hướng bàn tay hb, khuỷu xoay góc th quanh trục vai - cổ tay.
## Ngưỡng lấy từ số đo sinh hoạt hằng ngày: cổ tay ngửa 38 / gập 20, nghiêng về ngón út 28 / ngón cái 14, cẳng tay sấp ngửa 75 độ.
func _tu_the(b: String, S: Vector3, W: Vector3, hb: Basis, qc: Quaternion, th: float) -> Array:
	var s: float = 1.0 if b == "l" else -1.0
	var l1: float = _co["t1"]
	var l2: float = _co["t2"]
	var v: Vector3 = W - S
	var l: float = clampf(v.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.9985)
	var u: Vector3 = v.normalized()
	var x: float = (l1 * l1 - l2 * l2 + l * l) / (2.0 * l)
	var hh: float = sqrt(maxf(0.0, l1 * l1 - x * x))
	var nen: Vector3 = qc * Vector3(s * 0.42, -0.85, -0.36)
	var e1: Vector3 = (nen - u * nen.dot(u)).normalized()
	var c: Vector3 = e1 * cos(th) + u.cross(e1) * sin(th) * s
	var E: Vector3 = S + u * x + c * hh
	var f: Vector3 = (S + u * l - E).normalized()                      # hướng cẳng tay
	var tr: Vector3 = (E - S).normalized()                             # hướng cánh tay
	var ben: Vector3 = tr.cross(f)                                     # bản lề khuỷu
	ben = ben.normalized() * -s if ben.length() > 0.05 else qc * Vector3(s, 0, 0)
	var tren: Vector3 = f.cross(ben) * s                               # hướng lên khi ngón cái chỉ lên
	var a: float = f.dot(hb.x)
	var gap: float = rad_to_deg(atan2(f.dot(hb.y), a))
	var cai: float = rad_to_deg(atan2(-f.dot(hb.z) * s, a))
	var mu: Vector3 = hb.y - f * hb.y.dot(f)
	var sap: float = rad_to_deg(atan2(mu.dot(tren), mu.dot(ben)))
	var vg: float = maxf(0.0, maxf(-42.0 - gap, gap - 10.0))
	var vc: float = maxf(0.0, maxf(-28.0 - cai, cai - 14.0))
	var vs: float = maxf(0.0, maxf(-75.0 - sap, sap - 75.0))
	var gia: float = pow(vg / 12.0, 2.0) + pow(vc / 9.0, 2.0) + pow(vs / 16.0, 2.0)
	gia += 0.40 * pow((gap + 14.0) / 26.0, 2.0) + 0.25 * pow((cai + 5.0) / 20.0, 2.0) + 0.12 * pow((sap - 12.0) / 60.0, 2.0) + 0.30 * pow(th / 0.9, 2.0) + pow(maxf(0.0, -0.85 - th) / 0.25, 2.0)          # không giơ khuỷu kiểu cánh gà
	var kx: float = khep_xoe(b, qc.inverse() * (E - S), qc.inverse() * (W - S))
	gia += pow(kx / 0.03, 2.0) * smoothstep(-0.10, 0.06, (qc.inverse() * (W - S)).z)                                          # khuỷu nằm ngoài vai, cẳng tay chếch vào giữa
	gia += pow(maxf(0.0, E.y - S.y + 0.045) / 0.05, 2.0)               # khuỷu không giơ quá vai
	var ee: Vector3 = qc.inverse() * (E - _P["spine_03"])
	if absf(ee.z) < 0.15:                                               # khuỷu không chui vào sườn
		gia += pow(maxf(0.0, 0.165 - ee.x * s) / 0.035, 2.0)
	return [gia, c, gap, cai, sap, E]


## Khuỷu bị khép vào trước ngực bao nhiêu mét so với dáng tự nhiên. e, w: khuỷu, cổ tay so với vai, theo hướng ngực.
## Tay làm việc trước mặt: khuỷu ở ngoài đường vai, cẳng tay chếch VÀO; chỉ khi với chéo sang bên kia khuỷu mới theo vào một phần.
static func khep_xoe(b: String, e: Vector3, w: Vector3) -> float:
	var s: float = 1.0 if b == "l" else -1.0
	var ex: float = e.x * s
	var wx: float = w.x * s
	var k: float = maxf(0.0, clampf(wx * 0.35, -0.10, 0.0) + 0.015 - ex)          # khuỷu lọt vào trong vai
	return k + maxf(0.0, wx - ex - maxf(ex, 0.0) - 0.05)                              # cẳng tay bẻ ngược ra ngoài trong khi khuỷu ép vào


## Thân người (đo từ áo): [xương, độ cao ở dáng gốc, nửa bề ngang, phía trước, phía sau]
const THAN: Array = [["pelvis", 0.800, 0.200, 0.165, 0.150], ["spine_01", 0.850, 0.192, 0.168, 0.148], ["spine_02", 0.900, 0.184, 0.165, 0.138], ["spine_04", 0.955, 0.168, 0.156, 0.132], ["spine_04", 1.010, 0.152, 0.140, 0.128], ["spine_05", 1.065, 0.130, 0.120, 0.115]]


## Điểm p (hệ người, bán kính r) lún vào thân bao nhiêu mét
func _lun_diem(p: Vector3, r: float) -> float:
	var sau: float = 0.0
	for k in THAN:
		var g: Vector3 = J[k[0]]
		var l: Vector3 = (_D[k[0]] as Quaternion).inverse() * (p - _P[k[0]]) + g - Vector3(0, k[1] + DE, 0.030)
		if absf(l.y) > 0.034:
			continue
		var q: float = Vector2(l.x / (k[2] + r), l.z / ((k[3] if l.z > 0.0 else k[4]) + r)).length()
		if q < 1.0:
			sau = maxf(sau, minf(Vector2(l.x, l.z).length() * (1.0 / maxf(q, 0.05) - 1.0), 0.12))
	return sau


## Cánh tay (vai S, khuỷu E, cổ tay W) lún vào thân sâu nhất bao nhiêu
func lun_than(_b: String, S: Vector3, E: Vector3, W: Vector3) -> float:
	return maxf(maxf(_lun_diem(S.lerp(E, 0.72), 0.030), _lun_diem(E, 0.034)), maxf(_lun_diem(E.lerp(W, 0.33), 0.034), maxf(_lun_diem(E.lerp(W, 0.67), 0.030), _lun_diem(W, 0.022))))


func _khuyu_tot(b: String, S: Vector3, W: Vector3, hb: Basis, qc: Quaternion) -> float:
	var tot: float = 1e9
	for th in [-1.1, -0.55, 0.0, 0.55, 1.1]:
		tot = minf(tot, _tu_the(b, S, W, hb, qc, th)[0])
	return tot


func _gia_cam(b: String, t: Transform3D, cx: Array) -> float:          ## t: cổ tay ở thế giới; cx: [cúi, xoay]
	var inv: Transform3D = the_cuoi().affine_inverse()
	var S: Vector3 = _vai(b, cx[0], cx[1])
	var W: Vector3 = inv * t.origin
	var xa: float = maxf(0.0, S.distance_to(W) - _co["tay"] * 0.985)
	return _khuyu_tot(b, S, W, (inv.basis * t.basis).orthonormalized(), Quaternion(Vector3.UP, cx[1] * 1.2)) + pow(xa / 0.02, 2.0)


func _cx_toi(b: String, p: Vector3) -> Array:          ## cúi, xoay để bàn tay b với tới điểm p
	return tinh_cui({b: Transform3D(Basis(), p + (the_cuoi().origin + Vector3(0, 0.6, 0) - p).normalized() * 0.09)})


## Tìm cách nắm một thanh tròn (thân cốc, chai, cán, quai) sao cho cổ tay thoải mái ở MỌI tư thế trong `the` (vị trí của vật, thế giới).
## o, truc: điểm và hướng trục trong hệ của vật, ngón cái chỉ theo `truc`. Trả về chỗ cổ tay trong hệ của vật.
func chon_cam(b: String, o: Vector3, truc: Vector3, r: float, the: Array, lui: float = 0.074, nghieng: float = 0.5, duoc: Callable = Callable()) -> Transform3D:
	var s: float = 1.0 if b == "l" else -1.0
	var tr: Vector3 = truc.normalized()
	var e1: Vector3 = tr.cross(Vector3.RIGHT if absf(tr.x) < 0.8 else Vector3.BACK).normalized()
	var cx: Array = []
	var ds: Array = []
	var nw: float = ngoi_w
	var vw: Array = []
	for t in the:              # mỗi tư thế: chỗ của vật, hoặc [chỗ của vật, chỗ của người lúc đó]
		var x: Transform3D = (the_cuoi() * (t[1] as Transform3D).affine_inverse() * (t[0] as Transform3D) if t is Array else t).orthonormalized()
		ds.append(x)
		vw.append(float(t[2]) if t is Array and t.size() > 2 else nw)          # phần tử thứ ba: 0 = lúc đó đang đứng, 1 = ngồi
		ngoi_w = vw[vw.size() - 1]
		cx.append(_cx_toi(b, x * o))
	var tu_do: Array = []
	for t in the:
		tu_do.append(t is Array and t.size() > 3 and t[3])          # phần tử thứ tư: món tròn, lúc đó xoay hướng nào cũng được
	var tot: float = 1e9
	var kq: Transform3D = Transform3D.IDENTITY
	var tam: Vector2 = Vector2.ZERO
	for luot in 2:
		var giu: Vector2 = tam
		for i in (18 if luot == 0 else 5):
			var ph: float = i * TAU / 18.0 if luot == 0 else giu.x + (i - 2) * 0.115
			for j in 5:
				var ng: float = nghieng * (j - 2) * 0.5 if luot == 0 else clampf(giu.y + (j - 2) * nghieng * 0.16, -nghieng, nghieng)
				var f: Vector3 = (e1.rotated(tr, ph) * cos(ng) + tr * sin(ng)).normalized()
				var cai: Vector3 = (tr - f * tr.dot(f)).normalized()
				var cam: Transform3D = cam_tru(o, r, f, f.cross(cai) * s, lui)
				if duoc.is_valid() and not duoc.call(cam):
					continue
				var gia: float = 0.10 * pow(ng / 0.4, 2.0)
				for m in ds.size():
					ngoi_w = vw[m]
					if tu_do[m]:
						var it: float = 1e9
						for y in 14:
							it = minf(it, _gia_cam(b, (ds[m] as Transform3D) * Transform3D(Basis(tr, y * TAU / 14.0), Vector3.ZERO) * cam, cx[m]))
						gia += it
					else:
						gia += _gia_cam(b, (ds[m] as Transform3D) * cam, cx[m])
					if gia > tot:
						break
				if gia < tot:
					tot = gia
					kq = cam
					tam = Vector2(ph, ng)
	gia_cam = tot
	ngoi_w = nw
	if soi:
		print("      cam ", b, " gia %.2f" % tot, " ph %.2f ng %.2f" % [tam.x, tam.y])
	return kq


## Chỗ nắm quay quanh thanh đứng đi qua p một góc a
func quanh(cam: Transform3D, p: Vector3, a: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, a), p) * Transform3D(Basis.IDENTITY, -p) * cam


## Nắm thanh đứng gắn trên vật đang xoay (cánh cửa): ở mỗi tư thế bàn tay nên quay quanh thanh bao nhiêu cho cổ tay, khuỷu thoải mái
func xoay_quanh(b: String, cam: Transform3D, p: Vector3, the: Array, duoc: Callable) -> Array:
	var bang: Array = []
	for t in the:
		var x: Transform3D = (the_cuoi() * (t[1] as Transform3D).affine_inverse() * (t[0] as Transform3D)).orthonormalized()
		var cx: Array = _cx_toi(b, x * p)
		var h: Array = []
		for i in 27:
			var c: Transform3D = quanh(cam, p, (i - 13) * 0.12)
			h.append(_gia_cam(b, x * c, cx) if duoc.call(c) else 1e6)
		bang.append(h)
	var g: Array = [{13: [0.0, [0.0]]}]          # bắt đầu đúng chỗ đã nắm; tìm chuỗi góc rẻ nhất mà đổi từ từ
	for m in range(1, bang.size()):
		var r: Dictionary = {}
		for i in 27:
			if bang[m][i] >= 1e6:
				continue
			for j in g[m - 1]:
				var gg: float = g[m - 1][j][0] + bang[m][i] + 1.2 * pow((i - j) * 0.12 / 0.5, 2.0)
				if not r.has(i) or gg < r[i][0]:
					r[i] = [gg, (g[m - 1][j][1] as Array) + [(i - 13) * 0.12]]
		if r.is_empty():
			r = {13: [0.0, (g[m - 1].values()[0][1] as Array) + [0.0]]}
		g.append(r)
	var tot: Array = [1e18, []]
	for i in g[-1]:
		if g[-1][i][0] < tot[0]:
			tot = g[-1][i]
	if soi:
		print("      quanh ", b, " ", tot)
	return tot[1]


func noi_goc(a: Array, u: float) -> float:          ## nội suy trơn dãy góc theo u 0..1
	var x: float = clampf(u, 0.0, 1.0) * (a.size() - 1)
	var i: int = mini(int(x), a.size() - 2)
	return cubic_interpolate(a[i], a[i + 1], a[maxi(i - 1, 0)], a[mini(i + 2, a.size() - 1)], x - i)


var soi: bool = false
var gia_cam: float = 0.0


## Vật tròn xoay quanh trục đứng kiểu gì cũng như nhau: chọn góc xoay để cổ tay thoải mái nhất. nen: nghiêng thêm (thế giới)
## Kẹp một núm tròn nhỏ (nắp chai) bằng ba đầu ngón, bàn tay chúc xuống từ trên. Trả về [chỗ cổ tay (hệ của vật), dáng lúc vê ngược, giữa, vê xuôi, dáng nới ngón]
## ve: mỗi nhịp đầu ngón vê được chừng này (rad) so với bàn tay
func chon_kep(b: String, o: Vector3, r: float, the: Array, ve: float = 0.38) -> Array:
	var bt: BanTay = ban_tay[b]
	var g0: Array = [[36, 26, 12, 3], [38, 28, 14, -1], [52, 48, 24, 0], [58, 56, 30, 0], [44, 0, 6, 8, 12]]
	var tam: Vector3 = ((bt.dau_ngon(0, g0[0]) + bt.dau_ngon(1, g0[1])) * 0.5 + bt.dau_ngon(4, g0[4])) * 0.5
	var tot: float = 1e9
	var cam: Transform3D
	for i in 36:
		var ng: Vector3 = Vector3(sin(i * TAU / 36.0), 0, cos(i * TAU / 36.0))
		for e in [0.05, 0.2, 0.35, 0.6, 0.85]:
			var B: Basis = _khung(ng * cos(e) + Vector3.DOWN * sin(e), ng * sin(e) + Vector3.UP * cos(e))
			var c: Transform3D = Transform3D(B, o - B * tam)
			var g: float = 0.0
			for x in the:
				g += _gia_cam(b, (x as Transform3D).orthonormalized() * c, _cx_toi(b, x * o))
			if g < tot:
				tot = g
				cam = c
	gia_cam = tot
	var kq: Array = [cam]
	var inv: Transform3D = cam.affine_inverse()
	for s in [-1.0, 0.0, 1.0]:
		var d: Array = g0.duplicate(true)
		for i in [0, 1, 4]:
			var h: Vector3 = cam * bt.dau_ngon(i, g0[i]) - o
			var a: float = atan2(h.x, h.z) + s * ve
			d[i] = bt.toi_diem(i, g0[i], inv * (o + Vector3(sin(a), 0, cos(a)) * (r + 0.0004)))
		kq.append(d)
	var mo: Array = (kq[2] as Array).duplicate(true)
	for i in [0, 1]:
		mo[i][0] -= 11.0
		mo[i][1] -= 6.0
	mo[4][2] += 9.0
	mo[4][1] -= 6.0
	kq.append(mo)
	return kq


static func pha_dang(a: Array, b: Array, k: float) -> Array:          ## trộn hai dáng tay
	var r: Array = []
	for i in a.size():
		var x: Array = []
		for j in a[i].size():
			x.append(lerpf(a[i][j], b[i][j], k))
		r.append(x)
	return r


## Bàn tay vướng vào những món khác đang đứng trên bàn (các điểm trong tranh) bao nhiêu
func _vuong(t: Transform3D, tranh: Array) -> float:
	var g: float = 0.0
	for x in tranh:
		for s in [-0.06, 0.0, 0.06, 0.12, 0.17]:
			var l: Vector3 = t * Vector3(s, 0, 0) - x
			g += pow(maxf(0.0, 0.075 - Vector2(l.x, l.z).length()) / 0.02, 2.0) * (1.0 - smoothstep(0.12, 0.24, l.y))
	return g


func xoay_hop(b: String, cam: Transform3D, p: Vector3, nen: Basis = Basis.IDENTITY, gan: float = NAN, tranh: Array = []) -> Transform3D:          ## gan: hướng đang có của vật, chọn gần đó để tay không phải vặn đường dài
	var cx: Array = _cx_toi(b, p)
	var tot: float = 1e9
	var y1: float = 0.0
	for i in 24:
		var g: float = _gia_cam(b, Transform3D(nen * Basis(Vector3.UP, i * TAU / 24.0), p) * cam, cx) + (0.0 if is_nan(gan) else 0.8 * pow(angle_difference(gan, i * TAU / 24.0), 2.0)) + _vuong(Transform3D(nen * Basis(Vector3.UP, i * TAU / 24.0), p) * cam, tranh)
		if g < tot:
			tot = g
			y1 = i * TAU / 24.0
	var y2: float = y1
	for d in [-0.14, -0.07, 0.07, 0.14]:
		var g: float = _gia_cam(b, Transform3D(nen * Basis(Vector3.UP, y1 + d), p) * cam, cx) + (0.0 if is_nan(gan) else 0.8 * pow(angle_difference(gan, y1 + d), 2.0)) + _vuong(Transform3D(nen * Basis(Vector3.UP, y1 + d), p) * cam, tranh)
		if g < tot:
			tot = g
			y2 = y1 + d
	gia_cam = tot
	if soi:
		print("      xoay ", b, " gia %.2f" % tot)
	return Transform3D(nen * Basis(Vector3.UP, y2), p)


# ================================================================ nguồn cho tay
func nguon_buong(b: String) -> Transform3D:
	var s: float = 1.0 if b == "l" else -1.0
	var v: Vector3 = Vector3(0.27 * s, -0.935, 0.10)
	var bien: float = _dw * clampf(toc / 0.86, 0.0, 1.0) * 0.62
	var a: Vector3 = _mau(_di["co_tay_" + b], pha)
	v += Vector3(0, (a.y + 0.90) * bien * 0.7, (a.z - 0.10) * bien)
	v += Vector3(0.0, 0.0, 0.012 * sin(_t * 0.9 + s))
	var vai: Vector3 = _P["upperarm_" + b]
	var q: Quaternion = Quaternion(Vector3.UP, _D["spine_05"].get_euler().y * 0.6)
	var o: Vector3 = vai + q * v * _co["tay"]
	var f: Vector3 = (q * Vector3(-0.02 * s, -0.93, 0.30 + a.z * bien * 0.5)).normalized()
	return global_transform * Transform3D(_khung(f, q * Vector3(0.86 * s, 0.08, 0.42)), o)


var _goi_k: float = 0.0
func nguon_goi(b: String) -> Transform3D:          ## bàn tay đặt trên đùi, đúng như dáng ngồi đã tính
	var q: Quaternion = dang_ngoi["hand_" + b]
	var dt: Quaternion = _D["thigh_" + b] * (dang_ngoi["thigh_" + b] as Quaternion).inverse()
	var o: Vector3 = _P["thigh_" + b] + dt * (dang_ngoi["_hand_" + b] - dang_ngoi["_thigh_" + b])
	# càng cúi sâu bàn tay càng trượt ra gần đầu gối để chống, khuỷu không bị dồn ngược vào sườn
	var d: Vector3 = _P["calf_" + b] - _P["thigh_" + b]
	var k: float = _goi_k
	if b == "l":          # chậu kê ngay trên gối trái: tay trái để lui về phía hông
		o -= d.normalized() * 0.038
		k = 0.0
	o += (d.normalized() * 0.14 + Vector3.UP.cross(d).normalized() * -(1.0 if b == "l" else -1.0) * 0.040 + Vector3(0, -0.010, 0)) * k
	# và xoay ngón vào trong để khuỷu mở ra ngoài, như người chống tay lên gối (quay quanh giữa lòng bàn tay)
	var h: Basis = Basis(dt * q) * _H0[b]
	var qv: Basis = Basis(Vector3.UP, (-1.0 if b == "l" else 1.0) * 0.8 * k)
	var giua: Vector3 = o + h.x * 0.075
	return global_transform * Transform3D(qv * h, giua + qv * (o - giua))


func nguon_vat(vat: Node3D, cam: Transform3D) -> Transform3D:
	return vat.global_transform.orthonormalized() * cam


## Vật giữ trước ngực, đi theo người (cao thấp theo ngực, không nghiêng theo thân)
func nguon_nguc(t: Transform3D) -> Transform3D:
	# người đang gập (ngồi xuống, đứng lên) thì tay vẫn giữ đồ ngang tầm bụng, không chúi theo ngực
	var thang: Vector3 = _P["pelvis"] + (J["spine_05"] - J["pelvis"]) * Vector3(1, 0.985, 1) + Vector3(0, 0, 0.03)
	return global_transform * Transform3D(t.basis, (_P["spine_05"] as Vector3).lerp(thang, 0.7 * (1.0 - smoothstep(0.05, 0.45, cui))) + t.origin)


## Vật bắt đầu đi tới nguồn n; tay nào nắm vật (nguon_vat) thì đi theo
func cam_vat(v: Node3D, n: Callable, T: float = 0.6, vong: Vector3 = Vector3.ZERO, qua: Array = []) -> void:
	dat_dung.erase(v)
	for x in vat_theo:
		if x[0] == v:
			x[1].dat(n, T, vong, Vector3.ZERO, 0.0, qua)
			return
	var k: Kenh = Kenh.new()
	k.goc = self
	k.nay = v.global_transform.orthonormalized()
	k.dat(n, T, vong, Vector3.ZERO, 0.0, qua)
	vat_theo.append([v, k])


var dat_dung: Dictionary = {}          ## vật -> true: đang được đặt xuống chỗ chính xác


func tha_vat(v: Node3D) -> void:
	dat_dung.erase(v)
	for i in range(vat_theo.size() - 1, -1, -1):
		if vat_theo[i][0] == v:
			vat_theo.remove_at(i)


func bo_vat() -> void:
	dat_dung.clear()
	vat_theo.clear()
	nhin_vat = Callable()


func _vi_nguc() -> Vector3:          ## chỗ của ngực khi đứng / ngồi thẳng (hệ người)
	return _vai("l", 0.0, 0.0).lerp(_vai("r", 0.0, 0.0), 0.5) + (J["spine_05"] - (J["upperarm_l"] + J["upperarm_r"]) * 0.5)


func nguon_co_dinh(t: Transform3D) -> Transform3D:
	return t


func nguon_nguoi(t: Transform3D) -> Transform3D:
	return global_transform * t


## Chỗ đặt cổ tay để nắm một hình trụ bán kính r: f = hướng ngón, vao = từ lòng bàn tay vào trục, o = điểm trên trục
static func cam_tru(o: Vector3, r: float, f: Vector3, vao: Vector3, lui: float = 0.078) -> Transform3D:
	var ff: Vector3 = f.normalized()
	var v: Vector3 = (vao - ff * vao.dot(ff)).normalized()
	return Transform3D(_khung(ff, -v), o - v * (r + 0.020) - ff * lui)


# ================================================================ mỗi khung hình
func _process(dt: float) -> void:
	if da == null or xuong == null:
		return
	_di_chuyen(dt)
	var may_quay: Camera3D = get_viewport().get_camera_3d()
	var xa: float = may_quay.global_position.distance_to(global_position) if may_quay != null else 0.0
	_de_y()
	if xa < 16.0:
		super(dt)
	else:
		_t += dt
	tinh(dt, xa < tam_xa)


func _mau(ds: Array, p: float) -> Vector3:
	var n: int = ds.size()
	var x: float = fposmod(p, 1.0) * n
	var i: int = int(x) % n
	var a: Array = ds[i]
	var b: Array = ds[(i + 1) % n]
	return Vector3(a[0], a[1], a[2]).lerp(Vector3(b[0], b[1], b[2]), x - floorf(x))


func _mau_q(ds: Array, p: float) -> Quaternion:
	var n: int = ds.size()
	var x: float = fposmod(p, 1.0) * n
	var i: int = int(x) % n
	return _truc(ds[i]).slerp(_truc(ds[(i + 1) % n]), x - floorf(x))


# ================================================================ lộ trình và bước chân
## Thân người chạy ĐÚNG trên đường đã vạch (không cắt góc). Từ quỹ đạo thân suy ra từng bước chân:
## chân đáp xuống đúng chỗ thân sẽ đi qua ở giữa nhịp chống, nên không trượt và không bị bỏ lại phía sau.
const FT: float = 1.0 / 60.0


func _rai(ds: Array) -> PackedVector3Array:
	var tho: Array = [Vector3(global_position.x, 0, global_position.z)]
	for p in ds:
		var q: Vector3 = Vector3(p.x, 0, p.z)
		if q.distance_to(tho[tho.size() - 1]) > 0.004:
			tho.append(q)
	var r: PackedVector3Array = PackedVector3Array([tho[0]])
	var du: float = 0.0
	for i in tho.size() - 1:
		var a: Vector3 = tho[i]
		var b: Vector3 = tho[i + 1]
		var l: float = a.distance_to(b)
		var x: float = 0.04 - du
		while x < l:
			r.append(a.lerp(b, x / l))
			x += 0.04
		du = l - (x - 0.04)
	if tho.size() > 1:
		var c: Vector3 = tho[tho.size() - 1]
		if r.size() > 1 and r[r.size() - 1].distance_to(c) < 0.015:
			r[r.size() - 1] = c
		else:
			r.append(c)
	return r


func _huong_tai(P: PackedVector3Array, i: int, xa: int) -> float:
	var d: Vector3 = P[mini(i + xa, P.size() - 1)] - P[mini(i, P.size() - 2)]
	return atan2(d.x, d.z)


func _lap_lo_trinh(ds: Array, yc: float, v: float, chan_cuoi: Dictionary, giu_mat: bool = false) -> Dictionary:
	var P: PackedVector3Array = _rai(ds)
	var kc: PackedFloat32Array = PackedFloat32Array([0.0])
	for j in P.size() - 1:
		kc.append(kc[j] + P[j].distance_to(P[j + 1]))
	var L: float = kc[kc.size() - 1]
	var ngan: bool = L < 0.32                 # nhích vài phân: bước ngang / lùi, không xoay người theo đường
	var y: float = global_rotation.y
	var s: float = 0.0
	var u: float = 0.0
	var w: float = 0.0
	var i: int = 0
	var R: Dictionary = {"t": 0.0, "T": 0.0, "p": PackedVector3Array(), "y": PackedFloat32Array(), "v": PackedFloat32Array(), "b": [], "lui": giu_mat}
	for j in 4:                               # dồn trọng tâm trước khi nhấc chân
		R["p"].append(P[0])
		R["y"].append(y)
		R["v"].append(0.0)
	for lan in 60 * 60:
		var con: float = L - s
		var h: float = y if is_nan(yc) else yc
		var lech_duong: float = 0.0
		if con > 0.012 and not ngan:
			while i < P.size() - 2 and kc[i + 1] <= s:
				i += 1
			var ht: float = _huong_tai(P, i, 7)
			lech_duong = angle_difference(y, ht)
			h = ht
			if not is_nan(yc) and absf(angle_difference(ht, yc)) < 1.75:
				h = lerp_angle(ht, yc, smoothstep(0.80, 0.16, con))
				lech_duong = angle_difference(y, h) * smoothstep(0.02, 0.35, con)
		if giu_mat:
			h = yc
			lech_duong = 0.0
		var e: float = angle_difference(y, h)
		w = move_toward(w, clampf(e * 3.4, -1.7, 1.7), 7.0 * FT)
		y += w * FT
		var ut: float = (minf(v, 0.34) if ngan else v) * clampf(1.30 - absf(lech_duong) / 0.75, 0.0, 1.0)
		if not ngan and i < P.size() - 8:
			var k: float = absf(angle_difference(_huong_tai(P, i, 4), _huong_tai(P, i + 4, 4))) / 0.16
			ut = minf(ut, 1.35 / maxf(k, 0.1))
		ut = minf(ut, sqrt(2.0 * 0.95 * maxf(con - 0.002, 0.0)))
		u = move_toward(u, ut, (1.15 if ut > u else 1.5) * FT)
		s = minf(L, s + maxf(u, 0.03 if con > 0.0 and absf(lech_duong) < 0.9 else 0.0) * FT)
		var a: int = i
		while a < P.size() - 2 and kc[a + 1] < s:
			a += 1
		var a1: int = mini(a + 1, P.size() - 1)
		R["p"].append(P[a].lerp(P[a1], clampf((s - kc[a]) / maxf(0.0001, kc[a1] - kc[a]), 0.0, 1.0)))
		R["y"].append(y)
		R["v"].append(u)
		if s >= L - 0.0005 and (is_nan(yc) or absf(angle_difference(y, yc)) < 0.006) and absf(w) < 0.05:
			break
	R["T"] = R["p"].size() * FT
	_dat_buoc(R, chan_cuoi)
	return R


func _the_luc(R: Dictionary, t: float) -> Array:          ## [vị trí, hướng, tốc độ] tại giây t
	var n: int = R["p"].size()
	var x: float = clampf(t / FT, 0.0, n - 1.0)
	var i: int = mini(int(x), n - 1)
	var j: int = mini(i + 1, n - 1)
	var f: float = x - i
	return [(R["p"][i] as Vector3).lerp(R["p"][j], f), lerpf(R["y"][i], R["y"][j], f), lerpf(R["v"][i], R["v"][j], f)]


func the_cuoi() -> Transform3D:          ## chỗ người sẽ đứng / ngồi khi xong lộ trình đang chạy
	if _ban_sao:
		return _the_sao
	if _lt.size() == 0:
		return global_transform
	var g: Array = _the_luc(_lt, 1e6)
	return Transform3D(Basis(Vector3.UP, g[1]), Vector3(g[0].x, cao_dat.call(g[0]), g[0].z))


func _nha_chan(b: String, g: Transform3D, v: float = 0.0) -> Array:
	var s: float = 1.0 if b == "l" else -1.0
	var o: Vector3 = ne_mep.call(g * Vector3(lerpf(0.092, 0.066, clampf(v / 0.8, 0.0, 1.0)) * s, 0.0, J["ball_" + b].z), g.basis.get_euler().y)
	return [Vector3(o.x, cao_dat.call(o), o.z), g.basis.get_euler().y + _choai(b)]


func _dat_buoc(R: Dictionary, chan_cuoi: Dictionary) -> void:
	var nay: Dictionary = {"l": [chan["l"]["p"], chan["l"]["y"]], "r": [chan["r"]["p"], chan["r"]["y"]]}
	var T: float = R["T"]
	var dau: Array = _the_luc(R, 0.0)
	var sau: Array = _the_luc(R, 0.8)
	var xoay_dau: float = sau[1] - dau[1]
	var b: String = "l"
	if absf(xoay_dau) > 0.22:
		b = "l" if xoay_dau > 0.0 else "r"           # quay bên nào chân bên ấy mở trước
	else:
		var inv: Basis = Basis(Vector3.UP, dau[1]).inverse()
		var huong: Vector3 = inv * ((sau[0] as Vector3) - (dau[0] as Vector3))
		if huong.length() > 0.02 and absf(huong.x) > absf(huong.z):
			b = "l" if huong.x > 0.0 else "r"
		else:
			var zl: float = (inv * (nay["l"][0] - nay["r"][0])).z * (signf(huong.z) if absf(huong.z) > 0.01 else 1.0)
			b = "l" if zl <= 0.0 else "r"
	var t: float = 0.10
	var bo: int = 0
	for lan in 400:
		var v: float = _the_luc(R, t + 0.35)[2]
		var ts: float = 1.0 / (1.66 + 0.24 * v)
		var bay: float = ts * 0.76
		var giua: float = t + bay + ts * 0.55
		var g: Array = _the_luc(R, giua)
		var dich: Array = _nha_chan(b, Transform3D(Basis(Vector3.UP, g[1]), g[0]), g[2])
		var k: String = "r" if b == "l" else "l"
		if giua >= T - 0.02 and chan_cuoi.has(b):
			dich = [chan_cuoi[b][0], chan_cuoi[b][1]]
		else:
			var s: float = 1.0 if b == "l" else -1.0           # không bắt chéo chân, không xoạc
			var kh: Vector3 = dich[0] - nay[k][0]
			kh.y = 0.0
			var ngang: Vector3 = Basis(Vector3.UP, g[1]) * Vector3(s, 0, 0)
			var x: float = kh.dot(ngang)
			if x < 0.085:
				kh += ngang * (0.085 - x)
			kh = kh.limit_length(0.60)
			var o: Vector3 = Vector3(nay[k][0].x + kh.x, 0.0, nay[k][0].z + kh.z)
			o = ne_mep.call(o, dich[1] - _choai(b))
			dich[0] = Vector3(o.x, cao_dat.call(o), o.z)
			var yk: float = nay[k][1] - _choai(k)
			dich[1] = yk + clampf(angle_difference(yk, dich[1] - _choai(b)) * s, -0.30, 1.15) * s + _choai(b)
		var dx: float = Vector2(dich[0].x - nay[b][0].x, dich[0].z - nay[b][0].z).length()
		if dx > 0.022 or absf(angle_difference(nay[b][1], dich[1])) > 0.09:
			R["b"].append({"b": b, "t0": t, "t1": t + bay, "p0": nay[b][0], "y0": nay[b][1], "p1": dich[0], "y1": nay[b][1] + angle_difference(nay[b][1], dich[1]), "dai": clampf(dx / 0.95, 0.10, 0.14 if R.get("lui", false) else 1.0)})
			nay[b] = [dich[0], dich[1]]
			t += ts
			bo = 0
		else:
			bo += 1
			if bo >= 2:
				if giua >= T:
					break
				t += 0.10
		b = k
	if R["b"].size() > 0:
		R["T"] = maxf(T, R["b"][R["b"].size() - 1]["t1"] + 0.06)
	_cao_hong(R)
	R["buoc_cuoi"] = 1e9 if R["b"].is_empty() else R["b"][R["b"].size() - 1]["t1"] + 0.03


## Độ cao hông suốt quãng đường: cao nhất khi một chân trụ thẳng dưới người, thấp nhất lúc hai chân cùng chạm đất (như người thật),
## tính trước từ các bước chân rồi làm mượt nên không nhún, gối chân trụ gần thẳng.
func _cao_hong(R: Dictionary) -> void:
	var n: int = int(ceilf(R["T"] / FT)) + 2
	var L: float = _co["chan"] * 0.9945
	var tran: float = J["pelvis"].y - 0.012
	var A: PackedFloat32Array = PackedFloat32Array()
	var nen: PackedFloat32Array = PackedFloat32Array()
	var luu: Dictionary = {}
	for b in BEN:
		luu[b] = (chan[b] as Dictionary).duplicate()
	for i in n:
		var t: float = i * FT
		var g: Array = _the_luc(R, t)
		var y: Quaternion = Quaternion(Vector3.UP, g[1])
		var m: float = 9.0
		for b in BEN:
			var c: Dictionary = luu[b]
			_chan_luc(R, b, t, c, luu["r" if b == "l" else "l"]["p"], g[1])
			if c["bay"]:
				continue
			var h: Vector3 = g[0] + y * (J["thigh_" + b] * Vector3(1, 0, 1))
			var a: Vector3 = _mat_ca(b, c["p"], c["y"], c["goc"], c["cao"])[0]
			m = minf(m, a.y + sqrt(maxf(0.02, L * L - pow(Vector2(a.x - h.x, a.z - h.z).length(), 2.0))) - (J["thigh_" + b].y - J["pelvis"].y))
		var san: float = cao_dat.call(g[0])
		nen.append(san)
		A.append(minf(m, san + tran))
	var B: PackedFloat32Array = PackedFloat32Array()
	for i in n:
		var m: float = 9.0
		for k in range(-4, 5):
			m = minf(m, A[clampi(i + k, 0, n - 1)])
		B.append(m)
	var H: PackedFloat32Array = PackedFloat32Array()
	for i in n:
		var tg: float = 0.0
		var w: float = 0.0
		for k in range(-10, 11):
			var e: float = exp(-0.5 * pow(k / 4.2, 2.0))
			tg += B[clampi(i + k, 0, n - 1)] * e
			w += e
		var x: float = tg / w - tran
		H.append(x)
	R["h"] = H


## Chỗ mắt cá khi bàn chân đặt ở p, hướng y, xoay quanh mũi chân góc goc. Trả về [vị trí, xoay cả bàn chân, xoay mũi chân] (thế giới)
func _mat_ca(b: String, p: Vector3, y: float, goc: float, cao: float) -> Array:
	var qy: Quaternion = Quaternion(Vector3.UP, y)
	var qf: Quaternion = qy * Quaternion(Vector3.RIGHT, deg_to_rad(-goc))
	var got: float = maxf(0.0, sin(deg_to_rad(goc))) * 0.165          # chạm gót trước: mũi chân nhấc lên
	var bl: Vector3 = Vector3(p.x, p.y + J["ball_" + b].y + cao + got, p.z)
	var qg: Quaternion = Quaternion(Vector3.UP, -_choai_goc(b))
	return [bl + qf * qg * (J["foot_" + b] - J["ball_" + b]), qf * qg, qy * qg]


func _di_chuyen(dt: float) -> void:
	if _lt.size() == 0 or dt <= 0.0:
		toc = 0.0
		return
	_lt["t"] += dt * (1.0 + 2.2 * smoothstep(-0.25, 0.10, _lt["t"] - float(_lt.get("buoc_cuoi", 1e9))))          # bước cuối đã đặt: dồn nốt trọng tâm rồi làm việc ngay, không đứng đực ra
	var g: Array = _the_luc(_lt, _lt["t"])
	toc = g[2]
	global_rotation = Vector3(0, g[1], 0)
	if _lt.has("ngoi"):
		ghe = Transform3D(Basis(Vector3.UP, g[1]), ghe.origin)
		global_position = ghe.origin
	else:
		var p: Vector3 = g[0]
		global_position = Vector3(p.x, lerpf(global_position.y, cao_dat.call(p), 1.0 - exp(-7.0 * dt)), p.z)


## Bàn chân b ở giây t của lộ trình R, ghi vào c
func _chan_luc(R: Dictionary, b: String, t: float, c: Dictionary, kia: Vector3, yaw: float) -> void:
	var nay: Dictionary = {}
	var sau: Dictionary = {}
	for x in R["b"]:
		if x["b"] != b:
			continue
		if x["t0"] <= t:
			nay = x
		elif sau.is_empty():
			sau = x
	c["bay"] = false
	c["cao"] = 0.0
	var goc: float = 0.0
	var dn: float = 0.0 if sau.is_empty() or R.has("ngoi") else smoothstep(0.12, 0.5, sau["dai"]) * sau["dai"]
	var dg: float = 0.0 if nay.is_empty() or R.has("ngoi") else smoothstep(0.12, 0.5, nay["dai"]) * nay["dai"]
	if not nay.is_empty() and t < nay["t1"]:
		var s: float = (t - nay["t0"]) / (nay["t1"] - nay["t0"])
		var a: Vector3 = nay["p0"]
		var z: Vector3 = nay["p1"]
		c["bay"] = true
		var k: float = lerpf(s * s * (3.0 - 2.0 * s), s * s * s * (10.0 - 15.0 * s + 6.0 * s * s), 0.55)
		var p: Vector3 = a.lerp(z, k)
		p.y = lerpf(a.y, z.y, smoothstep(0.0, 0.55, s) if z.y >= a.y else smoothstep(0.45, 1.0, s)) + maxf(0.0, z.y - a.y) * 0.35 * sin(PI * s)
		# chân đang bước vòng ra ngoài, không quệt chân trụ
		var ra: Vector3 = Basis(Vector3.UP, yaw) * Vector3(1.0 if b == "l" else -1.0, 0, 0)
		var cach: float = (p - kia).dot(ra)
		if absf((p - kia).dot(Basis(Vector3.UP, yaw).z)) < 0.22 and cach < 0.105:
			p += ra * (0.105 - cach) * sin(PI * s)
		c["p"] = p
		c["y"] = nay["y0"] + (nay["y1"] - nay["y0"]) * k
		c["cao"] = (0.022 + 0.030 * nay["dai"]) * pow(sin(PI * s), 1.15)
		goc = lerpf(-40.0 * dg, 0.0, smoothstep(0.0, 0.70, s)) + 13.0 * dg * smoothstep(0.62, 0.97, s)
	else:
		if not nay.is_empty():
			c["p"] = nay["p1"]
			c["y"] = nay["y1"]
			goc = 13.0 * dg * (1.0 - smoothstep(0.0, 0.10, t - nay["t1"]))
		if dn > 0.0:
			goc -= 40.0 * dn * pow(clampf(1.0 - (sau["t0"] - t) / 0.24, 0.0, 1.0), 2.0)
	c["goc"] = goc
	if R.has("cao0") and R["cao0"].has(b):          # chân đang nhấc dở từ lần xoay trước hạ dần, không rơi bộp
		c["cao"] = maxf(c["cao"], float(R["cao0"][b]) * (1.0 - smoothstep(0.0, 0.18, t)))


## Hai bàn chân ở thời điểm hiện tại của lộ trình
func _buoc_chan(dt: float) -> void:
	_dw = move_toward(_dw, clampf(toc / 0.75, 0.0, 1.0), dt * 2.6)
	if _lt.size() == 0:
		_tai = lerpf(_tai, 0.5, 1.0 - exp(-4.0 * dt))
		for b in BEN:
			chan[b]["bay"] = false
			chan[b]["cao"] = 0.0
			chan[b]["goc"] = lerpf(chan[b]["goc"], 0.0, 1.0 - exp(-14.0 * dt))
		return
	var t: float = _lt["t"]
	var B: Array = _lt["b"]
	for b in BEN:
		_chan_luc(_lt, b, t, chan[b], chan["r" if b == "l" else "l"]["p"], global_rotation.y)
	# pha nhịp đi (khớp với số đo) và trọng lượng dồn chân nào
	var truoc: Dictionary = {}
	var toi: Dictionary = {}
	for x in B:
		if x["t0"] <= t:
			truoc = x
		elif toi.is_empty():
			toi = x
	var mt: float = 0.5
	if not truoc.is_empty():
		var tk: float = (toi["t0"] - truoc["t0"]) if not toi.is_empty() else 0.55
		var them: float = 0.5 if toi.is_empty() or toi["b"] != truoc["b"] else 1.0
		pha = fposmod((0.62 if truoc["b"] == "l" else 0.12) + them * clampf((t - truoc["t0"]) / tk, 0.0, 1.0), 1.0)
		var tru: float = 0.0 if truoc["b"] == "l" else 1.0
		if t < truoc["t1"]:
			mt = tru
		elif not toi.is_empty():
			mt = lerpf(tru, 0.0 if toi["b"] == "l" else 1.0, smoothstep(truoc["t1"] - 0.02, toi["t0"], t))
	elif not toi.is_empty():
		mt = lerpf(0.5, 0.0 if toi["b"] == "l" else 1.0, smoothstep(0.0, toi["t0"], t))
	_tai = lerpf(_tai, mt, 1.0 - exp(-13.0 * dt))
	if t >= _lt["T"]:
		global_rotation = Vector3(0, _the_luc(_lt, 1e6)[1], 0)
		_lt = {}
		toc = 0.0


## Quãng 0..1 có gia tốc a lúc khởi và b lúc dừng (0, 0 là trơn tuyệt đối nhưng ì ở hai đầu, nhìn như khựng)
static func khoi(s: float, a: float, b: float) -> float:
	s = clampf(s, 0.0, 1.0)
	var s2: float = s * s
	var s3: float = s2 * s
	return s3 * (10.0 - 15.0 * s + 6.0 * s2) + a * 0.5 * s2 * (1.0 - 3.0 * s + 3.0 * s2 - s3) - b * 0.5 * s3 * (1.0 - 2.0 * s + s2)


## Đà còn lại của cử động trước tắt dần trong nửa giây: nhân với vận tốc cũ ra quãng trôi thêm
static func da_cu(t: float, T: float) -> float:
	var tv: float = minf(T, 0.5)
	var u: float = clampf(t / tv, 0.0, 1.0)
	var u3: float = u * u * u
	return tv * (u - 6.0 * u3 + 8.0 * u3 * u - 3.0 * u3 * u * u)


## Bộ giữ êm: nguồn đổi đột ngột (đổi tư thế, chuyển pha) thì phần giật được giữ lại rồi trả dần, lúc bình thường không làm chậm gì
class Em:
	var o: Vector3 = Vector3.ZERO
	var _o: Vector3 = Vector3.ZERO
	var x1: Vector3
	var v1: Vector3
	var co: bool = false
	var a: float = 6.0
	var w: float = 11.0
	var nhay: float = 0.5
	var _vua_nhay: bool = false
	func _init(gia_toc: float, nhay_: float, nhanh: float = 9.0) -> void:
		a = gia_toc
		nhay = nhay_
		w = nhanh
	func lai() -> void:
		co = false
		o = Vector3.ZERO
		_o = Vector3.ZERO
	func buoc(x: Vector3, dt: float) -> Vector3:          ## trả về phần bù cộng vào x
		if dt <= 0.0:
			return o
		if not co:
			co = true
			x1 = x
			v1 = Vector3.ZERO
			return o
		o += _o * dt
		var d: Vector3 = x - x1 - v1 * dt
		var e: Vector3 = d - d.limit_length(a * dt * dt)
		o -= e
		if e.length() > nhay * dt and not _vua_nhay:          # nhảy chỗ: bù chỗ, không coi là vận tốc
			_vua_nhay = true
		else:
			_vua_nhay = false
			_o -= e / dt
			v1 = (x - x1) / dt
		_o += (-w * w * o - 2.0 * w * _o) * dt
		x1 = x
		return o


func _mj(s: float) -> float:
	s = clampf(s, 0.0, 1.0)
	return s * s * s * (10.0 - 15.0 * s + 6.0 * s * s)


## Khớp vai của một bên khi cúi mức c, xoay x (dùng để biết với tới chưa)
func _vai(b: String, c: float, x: float) -> Vector3:
	var h: Array = _hong(c, x)
	var q: Quaternion = h[1]
	var p: Vector3 = h[0]
	var thang: Quaternion = Quaternion.IDENTITY
	var goc_n: Quaternion = (dang_ngoi["pelvis"] as Quaternion).inverse()
	var truoc: String = "pelvis"
	for k in ["spine_01", "spine_02", "spine_03", "spine_04", "spine_05"]:
		p += q * (J[k] - J[truoc])
		q = h[1] * _song(k, c, x) * thang.slerp(goc_n * (dang_ngoi[k] as Quaternion), _ngoi_muot())
		truoc = k
	return p + q * (J["upperarm_" + b] - J["spine_05"])


## Phần gập của từng đốt sống so với hông
const CONG: Dictionary = {"spine_01": 0.12, "spine_02": 0.34, "spine_03": 0.60, "spine_04": 0.82, "spine_05": 1.0}
func _song(k: String, c: float, x: float) -> Quaternion:
	return Quaternion(Vector3.UP, x * CONG[k]) * Quaternion(Vector3.RIGHT, _gap_song(c) * CONG[k])


func _gap_song(c: float) -> float:
	return deg_to_rad(lerpf(24.0 * minf(c, 1.0), 19.0 * c, _ngoi_muot())) + 0.10 * (1.0 - _ngoi_muot()) * (1.0 - minf(c, 1.0))


var _em_p: Em = Em.new(6.0, 0.45)
var _em_q: Em = Em.new(12.0, 0.7)
var _em_l: Em = Em.new(12.0, 0.7)
var _em_t: Dictionary = {"l": Em.new(12.0, 0.8), "r": Em.new(12.0, 0.8)}
var _em_goc: Quaternion = Quaternion(Vector3.RIGHT, 0.4)
var _hy: float = 0.0
var _hdi: float = 0.0


func _ngoi_muot() -> float:
	return clampf(ngoi_w, 0.0, 1.0)


## [vị trí hông, hướng hông] trong hệ người, chưa kể nhịp đi.
## Với đồ thấp: người thật gập ở háng, hông gần như giữ nguyên độ cao, gối chỉ chùng 30-40 độ (đo từ dữ liệu quay người thật); với sát đất gối mới gập thêm.
func _hong(c: float, x: float) -> Array:
	var w: float = _ngoi_muot()
	var c1: float = minf(c, 1.0)
	var c2: float = maxf(0.0, c - 0.75)
	var g: float = deg_to_rad(52.0 * c1 - 6.0 * c2 - 3.0 * (1.0 - c1))
	var pd: Vector3 = J["pelvis"] + Vector3(0, -0.012 - 0.080 * c1 * c1 - 0.52 * pow(c2, 1.15), -0.125 * sin(c1 * PI * 0.5) - 0.04 * c2)
	var qd: Quaternion = Quaternion(Vector3.UP, x * 0.35) * Quaternion(Vector3.RIGHT, g)
	# ngồi: hông trên ghế, nghiêng tới khi với
	var pn: Vector3 = dang_ngoi["_p"]
	var qn: Quaternion = Quaternion(Vector3.UP, x * 0.15) * Quaternion(Vector3.RIGHT, deg_to_rad(20.0) * c) * (dang_ngoi["pelvis"] as Quaternion)
	return [pd.lerp(pn, w), qd.slerp(qn, w)]


func tinh(dt: float, ve: bool = true) -> void:
	for k in _tw.keys():
		var a: Array = _tw[k]
		a[2] = minf(a[2] + dt, a[3])
		var xc: float = get(k)
		var tr: float = 0.0 if a.size() < 7 else a[6]
		var xm: float = lerpf(a[0] + a[4] * da_cu(a[2] + tr, a[3]), a[1], khoi(a[2] / a[3], 2.0, 1.0))
		set(k, xm)
		if dt > 0.0:
			a[5] = (xm - xc) / dt
		if a[2] >= a[3]:
			_tw.erase(k)
	# ---- đứng lên / ngồi xuống (4 pha: gập thân lấy đà, nhấc mông, duỗi, đứng vững)
	var ph: Array = []
	if _nT != 0.0:
		_nt += dt
		var s: float = clampf(_nt / absf(_nT), 0.0, 1.0)
		var r: float = s if _nT > 0.0 else 1.0 - s
		var ngang: float = _mj((r - 0.16) / 0.56)
		var doc: float = _mj((r - 0.30) / 0.70) if _nT < 0.0 else khoi((r - 0.30) / 0.55, 0.0, 2.0)
		var gap: float = khoi(r / 0.38, 5.0 if _nT > 0.0 else 0.0, 0.0) * (1.0 - _mj((r - 0.44) / (0.42 if _nT > 0.0 else 0.56)))
		ph = [ngang, doc, gap, r]
		ngoi_w = 1.0 - ngang
		var m: Transform3D = Transform3D(Basis(Vector3.UP, lerp_angle(ghe.basis.get_euler().y, _dung.basis.get_euler().y, _mj((r - 0.22) / (0.62 if _nT > 0.0 else 0.78)))), ghe.origin.lerp(_dung.origin, ngang))
		m.origin.y = cao_dat.call(m.origin)
		global_transform = m
		if s >= (0.86 if _nT > 0.0 else 0.95):          # phần đuôi gần như đứng yên: chuyển luôn sang việc sau, chênh lệch nhỏ tự tan
			ngoi_w = 0.0 if _nT > 0.0 else 1.0
			_nT = 0.0
			global_transform = _dung if ngoi_w == 0.0 else ghe
			global_position.y = cao_dat.call(global_position)
			ph = []
			if ngoi_w == 0.0:
				for b in BEN:
					chan[b]["t"] = 0.0
	_buoc_chan(dt)
	var inv: Transform3D = global_transform.affine_inverse()
	var y0: float = global_rotation.y
	# ---- hông
	var h: Array = _hong(cui, xoay)
	var hp: Vector3 = h[0]
	var hq: Quaternion = h[1]
	if ph.size() > 0:                        # quỹ đạo hông riêng cho lúc đứng lên
		var a: Vector3 = ghe * dang_ngoi["_p"]
		var b2: Vector3 = _dung * (J["pelvis"] + Vector3(0, -0.012, 0))
		var w: Vector3 = Vector3(lerpf(a.x, b2.x, ph[0]), lerpf(a.y, b2.y, ph[1]), lerpf(a.z, b2.z, ph[0]))
		hp = inv * w
		var qg: Quaternion = Quaternion(Vector3.RIGHT, deg_to_rad(30.0) * ph[2])
		hq = (qg * (dang_ngoi["pelvis"] as Quaternion)).slerp(qg * Quaternion(Vector3.UP, xoay * 0.3) * Quaternion(Vector3.RIGHT, deg_to_rad(52.0) * minf(cui, 1.0) - 0.05), ph[1])
	var bien: float = _dw * clampf(toc / 0.95, 0.0, 1.0)
	var mh: Vector3 = _mau(_di["hong"], pha) * float(_co["chan"])
	hp += Vector3(mh.x * 0.62, 0.0, mh.z * 0.4) * bien
	if _lt.has("h"):
		var hh: PackedFloat32Array = _lt["h"]
		var xh: float = clampf(_lt["t"] / FT, 0.0, hh.size() - 1.001)
		_hdi = lerpf(hh[int(xh)], hh[int(xh) + 1], xh - floorf(xh)) - global_position.y
	else:
		_hdi *= exp(-7.0 * dt)
	hp.y += _hdi * (1.0 - _ngoi_muot())
	var qh: Quaternion = Quaternion.IDENTITY.slerp(_mau_q(_di["q_hong"], pha), bien * 0.60)
	hq = qh * hq
	if ngoi_w <= 0.0:                        # dồn trọng tâm sang chân trụ
		hp.x += (_tai - 0.5) * 2.0 * 0.030 * (1.0 - bien) + 0.006 * sin(_t * 0.42) * (1.0 - _dw) * float(_lt.size() == 0)
	var gk: float = smoothstep(0.70, 1.15, cui)
	_goi_k = lerpf(_goi_k, gk, 1.0 - exp(-10.0 * dt)) if dt > 0.0 else gk          # tay chống trượt theo gối từ tốn
	var lung: float = _gap_song(cui) + (deg_to_rad(20.0) * ph[2] if ph.size() > 0 else 0.0)
	if dt <= 0.0 or (_em_p.co and (global_transform * hp).distance_to(_em_p.x1) > 0.35):
		for x in [_em_p, _em_q, _em_l]: x.lai()
	hp += inv.basis * _em_p.buoc(global_transform * hp, dt)
	var qw: Quaternion = (_em_goc.inverse() * hq).normalized()          # xoay hông so với mốc, đủ nhỏ để cộng như véc tơ
	if qw.w < 0.0: qw = -qw
	var eq: Vector3 = _em_q.buoc(Vector3(qw.x, qw.y, qw.z) * 2.0, dt)
	if eq.length() > 0.00001:
		hq = _em_goc * (Quaternion(eq.normalized(), eq.length()) * qw)
	lung += _em_l.buoc(Vector3(lung, 0, 0), dt).x
	# ---- bàn chân -> mắt cá
	var ca: Dictionary = {}
	var qc: Dictionary = {}
	for b in BEN:
		var c: Dictionary = chan[b]
		var mc: Array = _mat_ca(b, c["p"], c["y"], c["goc"], c["cao"])
		var qv: Quaternion = Quaternion(Vector3.UP, -y0)
		ca[b] = inv * (mc[0] as Vector3)
		qc[b] = [qv * (mc[1] as Quaternion), qv * (mc[2] as Quaternion)]
	# hạ hông nếu chân không đủ dài
	var y1: float = hp.y
	for lan in 3:
		for b in BEN:
			var k: Vector3 = hp + hq * (J["thigh_" + b] - J["pelvis"])
			var l: float = k.distance_to(ca[b])
			var mx: float = _co["chan"] * 0.9975
			if l > mx:
				var ng2: float = Vector2(k.x - ca[b].x, k.z - ca[b].z).length()
				hp.y -= maxf(0.0, k.y - ca[b].y - sqrt(maxf(0.01, mx * mx - ng2 * ng2)))
	if ngoi_w <= 0.0 and dt > 0.0:            # hông lên xuống êm, không giật theo từng bước
		_hy = lerpf(_hy, hp.y - y1, 1.0 - exp(-22.0 * dt))
		hp.y = y1 + _hy
	else:
		_hy = hp.y - y1
	_P["pelvis"] = hp
	_D["pelvis"] = hq
	# ---- cột sống
	var tho: float = 0.5 - 0.5 * cos(_t * 1.45)
	var qn: Quaternion = Quaternion.IDENTITY.slerp(_mau_q(_di["q_nguc"], pha), bien * 0.50)
	var hy: Quaternion = hq
	var goc_n: Quaternion = (dang_ngoi["pelvis"] as Quaternion).inverse()
	var truoc: String = "pelvis"
	for k in ["spine_01", "spine_02", "spine_03", "spine_04", "spine_05"]:
		_P[k] = _P[truoc] + _D[truoc] * (J[k] - J[truoc])
		var f: float = {"spine_01": 0.12, "spine_02": 0.34, "spine_03": 0.60, "spine_04": 0.82, "spine_05": 1.0}[k]
		var thang: Quaternion = Quaternion.IDENTITY.slerp(goc_n * (dang_ngoi[k] as Quaternion), _ngoi_muot())
		var gc2: float = lung
		var q: Quaternion = hy * Quaternion(Vector3.UP, xoay * f) * Quaternion(Vector3.RIGHT, gc2 * f) * thang
		q = Quaternion.IDENTITY.slerp(qh.inverse(), f * 0.85) * q if bien > 0.0 else q       # ngực không lắc theo hông
		q = Quaternion.IDENTITY.slerp(qn, f) * q
		if k in ["spine_04", "spine_05"]:
			q = q * Quaternion(Vector3.RIGHT, -0.0075 * tho) * Quaternion(Vector3.UP, _g.y * 0.05)
		_D[k] = q
		truoc = k
	# ---- chân
	for b in BEN:
		var s: float = 1.0 if b == "l" else -1.0
		_P["thigh_" + b] = hp + hq * (J["thigh_" + b] - J["pelvis"])
		var w: float = _ngoi_muot()
		var cuc: Vector3 = (Quaternion(Vector3.UP, clampf(angle_difference(y0, chan[b]["y"]), -0.9, 0.9) * 0.72) * Vector3(0, 0, 1)).lerp(Vector3(0.40 * s, 0.35, 1.0), w * 0.85).normalized()
		_khop2("thigh_" + b, "calf_" + b, "foot_" + b, _P["thigh_" + b], ca[b], cuc, -1.0)
		_D["foot_" + b] = qc[b][0]
		_P["ball_" + b] = _P["foot_" + b] + _D["foot_" + b] * (J["ball_" + b] - J["foot_" + b])
		_D["ball_" + b] = qc[b][1] if chan[b]["goc"] < 0.0 else qc[b][0]
		_van("thigh_twist_01_" + b, "thigh_" + b, "calf_" + b, _D["pelvis"], _D["thigh_" + b], false)
		_van("thigh_twist_02_" + b, "thigh_" + b, "calf_" + b, _D["pelvis"], _D["thigh_" + b], false)
		_van("calf_twist_01_" + b, "calf_" + b, "foot_" + b, _D["calf_" + b], _D["foot_" + b], true)
		_van("calf_twist_02_" + b, "calf_" + b, "foot_" + b, _D["calf_" + b], _D["foot_" + b], true)
	# ---- cổ, đầu
	_dau(dt, tho)
	for x in vat_theo:
		(x[0] as Node3D).global_transform = x[1].buoc(dt)
	# ---- tay
	for b in BEN:
		var tw: Transform3D = tay[b].buoc(dt)
		if tay[b].nguon.get_method() in ["nguon_buong", "nguon_goi"]:          # tay rảnh: vung, buông, đặt lên đùi không bao giờ giật
			var tl: Vector3 = inv * tw.origin
			if dt <= 0.0 or (_em_t[b].co and tl.distance_to(_em_t[b].x1) > 0.3):
				_em_t[b].lai()
			tw.origin += global_transform.basis * _em_t[b].buoc(tl, dt)
			tay[b].nay = tw
		else:
			_em_t[b].lai()
		_mot_tay(b, tw, inv, dt, tho)
	_vat_theo_tay(inv, dt, tho)
	for b in BEN:
		_ngon_tay(b, dt)
	if ve:
		_ghi()
		_nep_dt = dt
		_vai_ao()


## Vật đang cầm nằm ĐÚNG trong bàn tay: tay với không tới hoặc cổ tay hết tầm thì vật dừng theo tay, không bao giờ tay một nơi vật một nơi
func _vat_theo_tay(inv: Transform3D, dt: float, tho: float) -> void:
	for x in vat_theo:
		var v: Node3D = x[0]
		var ds: Array = []
		for b in BEN:
			var k: Kenh = tay[b]
			if k.xong() and k.nguon.get_method() == "nguon_vat" and k.nguon.get_bound_arguments()[0] == v:
				ds.append([b, k.nguon.get_bound_arguments()[1]])
		if ds.size() == 1 and dat_dung.get(v, false):          # đang đặt xuống bàn: những phân cuối món đồ theo mặt bàn, không chìm, không nghiêng theo cổ tay
			var k: Kenh = x[1]
			var u: float = smoothstep(0.55, 0.96, k.t / k.T)
			var tt: Transform3D = tay_that(ds[0][0]) * (ds[0][1] as Transform3D).affine_inverse()
			v.global_transform = tt.orthonormalized().interpolate_with(k.nay, u)
		elif ds.size() == 1:
			v.global_transform = tay_that(ds[0][0]) * (ds[0][1] as Transform3D).affine_inverse()
		elif ds.size() == 2:
			var g: Transform3D = v.global_transform.orthonormalized()
			for lan in 2:
				var e: Vector3 = Vector3.ZERO
				for d in ds:
					e += (tay_that(d[0]).origin - (g * (d[1] as Transform3D)).origin) * 0.5
				if e.length() < 0.0006:
					break
				g.origin += e * 1.25
				for d in ds:
					_mot_tay(d[0], g * (d[1] as Transform3D), inv, 0.0, tho, true)
			v.global_transform = g


func tay_that(b: String) -> Transform3D:          ## cổ tay ở đâu thật sự, sau khi đã tính tầm khớp (thế giới)
	return global_transform * Transform3D(Basis(_D["hand_" + b]) * (_H0[b] as Basis), _P["hand_" + b])


func _mot_tay(b: String, tw: Transform3D, inv: Transform3D, dt: float, tho: float, lai: bool = false) -> void:
	var s: float = 1.0 if b == "l" else -1.0
	var q5: Quaternion = _D["spine_05"]
	_P["clavicle_" + b] = _P["spine_05"] + q5 * (J["clavicle_" + b] - J["spine_05"])
	var v0: Vector3 = J["upperarm_" + b] - J["clavicle_" + b]
	_P["upperarm_" + b] = _P["clavicle_" + b] + q5 * v0
	var t: Transform3D = inv * tw
	var d: Vector3 = t.origin - _P["upperarm_" + b]
	# xương đòn: vai vươn theo khi với xa, nhấc nhẹ theo nhịp thở
	var xa: float = clampf((d.length() / _co["tay"] - 0.80) / 0.25, 0.0, 1.0)
	var dn: Vector3 = q5.inverse() * d.normalized()
	var qd: Quaternion = Quaternion(Vector3.UP, -s * clampf(dn.z, -0.3, 1.0) * 0.24 * xa) * Quaternion(Vector3.BACK, s * (clampf(dn.y + 0.25, -0.2, 1.0) * 0.30 * xa + 0.012 * tho))
	_D["clavicle_" + b] = q5 * qd
	_P["upperarm_" + b] = _P["clavicle_" + b] + _D["clavicle_" + b] * v0
	var hb: Basis = t.basis.orthonormalized()
	var W: Vector3 = t.origin
	var S: Vector3 = _P["upperarm_" + b]
	var qn5: Quaternion = Quaternion(Vector3.UP, _xoan(q5, Vector3.UP))
	var tot: float = 1e9
	var cu: float = _khuyu[b]
	var moi: float = cu
	if not khoa_khuyu[b]:
		for i in 23:                         # khuỷu xoay chỗ nào cho cổ tay đỡ vặn nhất mà không lún vào người, và không giật
			var th: float = -2.2 + i * 0.2
			var tt: Array = _tu_the(b, S, W, hb, qn5, th)
			var gg: float = tt[0] + (0.35 * pow((th - cu) / 0.5, 2.0) if dt > 0.0 else 0.0)
			if gg >= tot:
				continue
			gg += pow(lun_than(b, S, tt[5], W) / 0.007, 2.0)
			if gg < tot:
				tot = gg
				moi = th
	if not lai:
		_khuyu[b] = lerpf(cu, moi, 1.0 - exp(-(28.0 if lun_than(b, S, _tu_the(b, S, W, hb, qn5, cu)[5], W) > 0.006 else 11.0) * dt)) if dt > 0.0 else moi
	var g2: Array = _tu_the(b, S, W, hb, qn5, _khuyu[b])
	do_tay[b] = [g2[2], g2[3], g2[4]]
	_khop2("upperarm_" + b, "lowerarm_" + b, "hand_" + b, S, W, g2[1], 1.0)
	hb = _nan_co_tay(b, hb, g2)          # cổ tay không bao giờ vượt tầm khớp; vật đang cầm đi theo tay
	_D["hand_" + b] = (hb * (_H0[b] as Basis).inverse()).get_rotation_quaternion()
	_van("upperarm_twist_01_" + b, "upperarm_" + b, "lowerarm_" + b, _D["clavicle_" + b], _D["upperarm_" + b], false)
	_van("upperarm_twist_02_" + b, "upperarm_" + b, "lowerarm_" + b, _D["clavicle_" + b], _D["upperarm_" + b], false)
	_van("lowerarm_twist_01_" + b, "lowerarm_" + b, "hand_" + b, _D["lowerarm_" + b], _D["hand_" + b], true)
	_van("lowerarm_twist_02_" + b, "lowerarm_" + b, "hand_" + b, _D["lowerarm_" + b], _D["hand_" + b], true)


var _khuyu: Dictionary = {"l": 0.0, "r": 0.0}
var do_tay: Dictionary = {"l": [0, 0, 0], "r": [0, 0, 0]}          ## [gập, nghiêng về ngón cái, sấp] của cổ tay, độ


## Đưa hướng bàn tay về trong tầm khớp cổ tay
func _nan_co_tay(b: String, hb: Basis, g: Array) -> Basis:
	var gap: float = clampf(g[2], -48.0, 24.0)
	var cai: float = clampf(g[3], -30.0, 18.0)
	var sap: float = clampf(g[4], -85.0, 85.0)
	if absf(gap - g[2]) + absf(cai - g[3]) + absf(sap - g[4]) < 0.5:
		return hb
	var s: float = 1.0 if b == "l" else -1.0
	var E: Vector3 = _P["lowerarm_" + b]
	var f: Vector3 = (_P["hand_" + b] - E).normalized()
	var ben: Vector3 = (E - _P["upperarm_" + b]).normalized().cross(f)
	if ben.length() < 0.08:
		return hb
	ben = ben.normalized() * -s
	var D: Vector3 = ben * cos(deg_to_rad(sap)) + f.cross(ben) * s * sin(deg_to_rad(sap))
	var uh: Vector3 = Vector3(1.0, tan(deg_to_rad(gap)), -tan(deg_to_rad(cai)) * s).normalized()          # cẳng tay nhìn từ hệ bàn tay
	var y: Vector3 = f * uh.y + D * sqrt(maxf(0.0, 1.0 - uh.y * uh.y))
	var up: Vector3 = f - y * uh.y
	var x: Vector3 = ((up * uh.x - up.cross(y) * uh.z) / maxf(0.0001, uh.x * uh.x + uh.z * uh.z)).normalized()
	return Basis(x, y, x.cross(y)).orthonormalized()


func _nghieng_nhe(q: Quaternion) -> Quaternion:       ## khuỷu theo hướng ngực nhưng không chổng lên trời khi cúi
	return Quaternion(Vector3.UP, _xoan(q, Vector3.UP)).slerp(q, 0.35)


func _choai_goc(b: String) -> float:                ## bàn chân ở dáng gốc đã hơi choãi sẵn
	var d: Vector3 = J["ball_" + b] - J["foot_" + b]
	return atan2(d.x, d.z)


## Hai khúc (đùi + ống chân, cánh tay + cẳng tay): đầu a, đích d, hướng khớp giữa `cuc`
func _khop2(k1: String, k2: String, k3: String, a: Vector3, d: Vector3, cuc: Vector3, _dau_: float) -> void:
	var l1: float = J[k1].distance_to(J[k2])
	var l2: float = J[k2].distance_to(J[k3])
	var v: Vector3 = d - a
	var l: float = clampf(v.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.9985)
	var u: Vector3 = v.normalized()
	var x: float = (l1 * l1 - l2 * l2 + l * l) / (2.0 * l)
	var hh: float = sqrt(maxf(0.0, l1 * l1 - x * x))
	var c: Vector3 = (cuc - u * cuc.dot(u)).normalized()
	var g: Vector3 = a + u * x + c * hh
	var e: Vector3 = a + u * l
	# mặt phẳng gập ở dáng gốc
	var r1: Vector3 = (J[k2] - J[k1]).normalized()
	var r2: Vector3 = (J[k3] - J[k2]).normalized()
	var n0: Vector3 = r1.cross(r2)
	if n0.length() < 0.06:
		n0 = Vector3.RIGHT if k1.begins_with("thigh") else r1.cross(Vector3.BACK)
	n0 = n0.normalized()
	if k1.begins_with("thigh"):
		n0 = (Vector3.RIGHT - r1 * r1.x).normalized()
	var t1: Vector3 = (g - a).normalized()
	var t2: Vector3 = (e - g).normalized()
	var n: Vector3 = -u.cross(c).normalized()
	_D[k1] = _xoay_khung(r1, n0, t1, n)
	_D[k2] = _xoay_khung(r2, n0, t2, n)
	_P[k2] = g
	_P[k3] = e


static func _xoay_khung(a: Vector3, na: Vector3, b: Vector3, nb: Vector3) -> Quaternion:
	var x: Vector3 = (na - a * na.dot(a)).normalized()
	var y: Vector3 = (nb - b * nb.dot(b)).normalized()
	return (Basis(b, y, b.cross(y)) * Basis(a, x, a.cross(x)).inverse()).get_rotation_quaternion()


## Xương vặn: chia đều độ xoắn dọc khúc xương. cuoi = true: xoắn theo xương sau (cẳng tay theo bàn tay)
func _van(t: String, k1: String, k2: String, q1: Quaternion, q2: Quaternion, cuoi: bool) -> void:
	var f: float = clampf(J[k1].distance_to(J[t]) / J[k1].distance_to(J[k2]), 0.0, 1.0)
	var tr: Vector3 = (J[k2] - J[k1]).normalized()
	var chinh: Quaternion = _D[k1]
	var g: float
	if cuoi:
		g = _xoan(chinh.inverse() * q2, tr) * f
	else:
		g = -_xoan(q1.inverse() * chinh, tr) * (1.0 - f) * 0.8
	_D[t] = chinh * Quaternion(tr, g)


static func _xoan(q: Quaternion, tr: Vector3) -> float:
	var d: float = Vector3(q.x, q.y, q.z).dot(tr)
	return wrapf(2.0 * atan2(d, q.w), -PI, PI)


func _ngon_tay(b: String, dt: float) -> void:
	var a: Dictionary = _ngon[b]
	a["t"] = minf(a["t"] + dt, a["T"])
	var x: float = a["t"] / a["T"]
	var M: Array = a["moc"]
	var qh: Quaternion = _D["hand_" + b]
	var song: Array = (ngon_song[b] as Callable).call() if ngon_song.has(b) and x >= 1.0 else []
	for i in 5:
		if i < 4:
			_D[NGON[i] + "_metacarpal_" + b] = qh
		var q: Quaternion = qh
		for j in 3:
			var ten: String = "%s_0%d_%s" % [BanTay.TEN[i], j + 1, b]
			# đốt giữa đi trước đốt gốc và đốt đầu một chút; các ngón nối nhau, ngón cái khởi trước mà dừng sau
			var le: float = (0.0 if j == 1 else 0.05) + (0.0 if i == 4 else (3 - i) * 0.018)
			var y: float = clampf((x - le * 0.6) / (1.0 - le), 0.0, 1.0) if x < 1.0 else 1.0
			var n: int = 0
			while n < M.size() - 2 and y > M[n + 1][0]:
				n += 1
			var k: float = clampf((y - M[n][0]) / maxf(0.001, M[n + 1][0] - M[n][0]), 0.0, 1.0)
			var r: Quaternion = _gap(M[n][1], b, i, j, ten).slerp(_gap(M[n + 1][1], b, i, j, ten), k * k * (3.0 - 2.0 * k))
			if song.size() > 0:
				r = _xoay_ngon(b, i, j, song[i])
			q = q * r
			_D[ten] = q


func _xoay_ngon(b: String, i: int, j: int, g: Array) -> Quaternion:          ## góc trong hệ bàn tay -> hệ người ở dáng gốc
	var h: Quaternion = (_H0[b] as Basis).get_rotation_quaternion()
	return h * (ban_tay[b] as BanTay).xoay(i, j, g) * h.inverse()


func _gap(kieu: Variant, b: String, i: int, j: int, ten: String) -> Quaternion:
	if kieu is String:
		if kieu == "goi":                 # đúng dáng bàn tay đặt trên đùi
			return (dang_ngoi[_cha[ten]] as Quaternion).inverse() * (dang_ngoi[ten] as Quaternion)
		return _xoay_ngon(b, i, j, NAM[kieu][i])
	if kieu[i][0] is Quaternion:
		return kieu[i][j]
	return _xoay_ngon(b, i, j, kieu[i])


func _dau(dt: float, tho: float) -> void:
	var d: Vector3 = Vector3.ZERO
	var goc: Vector3 = _P["spine_05"] + _D["spine_05"] * (J["head"] - J["spine_05"])
	if nhin.is_finite():
		var l: Vector3 = to_local(nhin) - goc
		var lam: float = 1.0 if nhin_vat.is_valid() else 0.0
		d = Vector3(atan2(-l.y, Vector2(l.x, l.z).length()) * lerpf(0.50, 0.56, lam), atan2(l.x, l.z) * 0.68, 0.0)
		# mặt không cúi gằm: đầu chỉ chúi vừa phải, phần còn lại để mắt nhìn xuống; khi cả người gập thì đầu đi theo thân
		var td: Vector3 = _D["spine_05"] * Vector3.UP
		d.x = clampf(d.x, -0.35, maxf(0.50, atan2(td.z, td.y) * 0.72))
		d.y = clampf(d.y, -1.0, 1.0)
		d.z = -d.y * 0.10
	d += Vector3(sin(_t * 0.61) * 0.010, sin(_t * 0.43 + 1.0) * 0.016, sin(_t * 0.37) * 0.012)
	if dang_noi:
		d += Vector3(sin(_tn * 5.2) * 0.022 + 0.012, sin(_tn * 2.3) * 0.03, sin(_tn * 3.1) * 0.018)
	_g = _g.lerp(d, 1.0 - exp(-4.6 * dt)) if dt > 0.0 else d
	var q5: Quaternion = _D["spine_05"]
	var qd: Quaternion = Quaternion(Vector3.UP, _g.y) * Quaternion(Vector3.RIGHT, _g.x) * Quaternion(Vector3.BACK, _g.z)
	var gioi: float = q5.angle_to(qd)
	if gioi > 1.15:
		qd = q5.slerp(qd, 1.15 / gioi)
	var truoc: String = "spine_05"
	for x in [["neck_01", 0.24], ["neck_02", 0.52], ["head", 1.0]]:
		_P[x[0]] = _P[truoc] + _D[truoc] * (J[x[0]] - J[truoc])
		_D[x[0]] = q5.slerp(qd, x[1])
		truoc = x[0]
	var _u: float = tho


func _ghi() -> void:
	var gi: Quaternion = _G.get_rotation_quaternion()
	var gv: Quaternion = gi.inverse()
	for t in _i:
		var c: String = _cha[t]
		if c == "":
			var x: Transform3D = _ve_xuong()
			xuong.set_bone_pose_position(_i[t], x * _P[t])
			xuong.set_bone_pose_rotation(_i[t], (x.basis.get_rotation_quaternion() * _D[t] * gi).normalized())
		else:
			xuong.set_bone_pose_rotation(_i[t], (gv * _D[c].inverse() * _D[t] * gi).normalized())


var _vx: Transform3D
var _co_vx: bool = false


func _ve_xuong() -> Transform3D:
	if not _co_vx:
		var tr: Transform3D = Transform3D.IDENTITY
		var n: Node = xuong
		while n != self:
			tr = (n as Node3D).transform * tr
			n = n.get_parent()
		_vx = tr.affine_inverse()
		_co_vx = true
	return _vx


## Vải: pha các dáng đã mô phỏng theo góc hông và gối
func _vai_ao() -> void:
	if _nep.size() > 0:
		_nep_vai()
		var gb: float = 0.0
		var gx2: float = 0.0
		for b in BEN:
			var d2: Vector3 = (_D["pelvis"].inverse() * _D["thigh_" + b]) * Vector3.DOWN
			gb += rad_to_deg(atan2(d2.z, -d2.y)) * 0.5
			gx2 += rad_to_deg(_D["thigh_" + b].angle_to(_D["calf_" + b])) * 0.5
		var n2: float = smoothstep(50.0, 86.0, gx2) * smoothstep(38.0, 76.0, gb)
		var t2: Vector3 = _D["spine_03"] * Vector3.UP
		var c2: float = clampf(rad_to_deg(atan2(t2.z, t2.y)) / 44.0, 0.0, 1.0) * (1.0 - n2)
		for i in da_than.mesh.get_surface_count():
			var vl: ShaderMaterial = da_than.get_active_material(i) as ShaderMaterial
			if vl != null:
				vl.set_shader_parameter("bung", (1.0 - n2) * (1.0 - c2))          # da bụng dưới áo xẹp đúng như lúc mô phỏng vải
		return
	var g: Dictionary = {}
	var gx: float = 0.0
	for b in BEN:
		var qh: Quaternion = _D["pelvis"].inverse() * _D["thigh_" + b]
		var dt: Vector3 = qh * Vector3.DOWN
		g[b] = rad_to_deg(atan2(dt.z, -dt.y))
		gx += rad_to_deg(_D["thigh_" + b].angle_to(_D["calf_" + b])) * 0.5
	var hg: float = (g["l"] + g["r"]) * 0.5
	var ng: float = smoothstep(50.0, 86.0, gx) * smoothstep(38.0, 76.0, hg)
	var td: Vector3 = _D["spine_03"] * Vector3.UP
	var cu: float = clampf(rad_to_deg(atan2(td.z, td.y)) / 44.0, 0.0, 1.0) * (1.0 - ng)
	var le: float = clampf((g["l"] - g["r"]) / 38.0, -1.0, 1.0) * (1.0 - ng) * (1.0 - cu)
	var w: Dictionary = {"ngoi": ng, "cui": cu, "buoc_l": maxf(0.0, le), "buoc_r": maxf(0.0, -le)}
	w["dung"] = maxf(0.0, 1.0 - ng - cu - absf(le))
	var bg: float = (1.0 - ng) * (1.0 - cu)
	for m in [ao, quan, da_than]:
		for j in m.mesh.get_surface_count():
			var v: ShaderMaterial = m.get_active_material(j) as ShaderMaterial
			if v != null:
				v.set_shader_parameter("bung", bg)
		if m == da_than:
			continue
		for k in w:
			var i: int = m.find_blend_shape_by_name(k)
			if i >= 0:
				m.set_blend_shape_value(i, w[k])
	for b in BEN:
		var v: Vector3 = _D["spine_05"].inverse() * (_P["lowerarm_" + b] - _P["upperarm_" + b]).normalized()
		for k in w:
			var i: int = ao.find_blend_shape_by_name(k + "_t" + b)
			if i >= 0:
				var a: float = v.angle_to(_tay_dang[k][b])
				ao.set_blend_shape_value(i, w[k] * exp(-pow(a / 0.42, 2.0)))


## Nếp vải học từ mô phỏng thật (tools/nguoi/vai): mỗi vùng áo quần có vài hình nếp, trọng số tính từ dáng người lúc đó.
## Trọng số đi theo dáng qua một lò xo mềm: người dừng rồi vải mới dừng, hơi lắc thêm một nhịp.
var _nep: Array = []
var _nep_dt: float = 0.0


func _nap_nep(f: String) -> void:
	if not FileAccess.file_exists(f):
		return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(f))
	for v in j:
		var r: Dictionary = j[v]
		var m: MeshInstance3D = ao if r["luoi"] == "Ao" else quan
		var n: int = (r["B"][0] as Array).size()
		var nh: int = r["c"].size()
		var nf: int = (r["c"][0] as Array).size()
		var ch: Array = []                       # gói bốn số một cho nhanh
		for c in r["c"]:
			ch.append(_goi(c))
		var b: Array = []
		for c in r["B"]:
			b.append(_goi(c))
		var i0: Array = []
		for i in n:
			i0.append(m.find_blend_shape_by_name("%s_%d" % [v, i]))
		var ds: PackedFloat32Array = PackedFloat32Array()
		ds.resize(nh)
		_nep.append({"m": m, "vung": r["vung"], "k": -0.5 / (float(r["s"]) * float(r["s"])), "c": ch, "B": b, "n": n, "nh": nh, "nf": nf, "i": i0, "x": PackedFloat32Array(), "v": PackedFloat32Array(), "ds": ds, "g": PackedFloat32Array()})


static func _goi(a: Array) -> PackedVector4Array:
	var r: PackedVector4Array = PackedVector4Array()
	for i in range(0, a.size(), 4):
		r.append(Vector4(a[i], a[i + 1] if i + 1 < a.size() else 0.0, a[i + 2] if i + 2 < a.size() else 0.0, a[i + 3] if i + 3 < a.size() else 0.0))
	return r


func _dac_diem() -> Dictionary:
	var f: Dictionary = {}
	var ch: Quaternion = _D["pelvis"].inverse()
	var n5: Quaternion = _D["spine_05"].inverse()
	f["chau"] = ch * Vector3.UP
	f["nguc"] = n5 * Vector3.UP
	for x in [["3", "spine_03"], ["5", "spine_05"]]:
		var q: Quaternion = ch * _D[x[1]]
		f["lung" + x[0] + "_y"] = q * Vector3.UP
		f["lung" + x[0] + "_x"] = q * Vector3.RIGHT
	for b in BEN:
		f["dui_" + b] = ch * _D["thigh_" + b] * (J["calf_" + b] - J["thigh_" + b]).normalized()
		f["ong_" + b] = _D["thigh_" + b].inverse() * _D["calf_" + b] * (J["foot_" + b] - J["calf_" + b]).normalized()
		f["tay_" + b] = n5 * _D["upperarm_" + b] * (J["lowerarm_" + b] - J["upperarm_" + b]).normalized()
		f["cang_" + b] = _D["upperarm_" + b].inverse() * _D["lowerarm_" + b] * (J["hand_" + b] - J["lowerarm_" + b]).normalized()
		f["xoay_" + b] = n5 * _D["upperarm_" + b] * Vector3.BACK
	return f


func _nep_vai() -> void:
	var f: Dictionary = _dac_diem()
	for r in _nep:
		var a: Array = []
		for k in r["vung"]:
			var v: Vector3 = f[k[0]] * float(k[1])
			a.append_array([v.x, v.y, v.z])
		var x: PackedVector4Array = _goi(a)
		var nk: int = x.size()
		var kq: PackedVector4Array = PackedVector4Array()
		var nq: int = (r["n"] + 3) / 4
		kq.resize(nq)
		var hs: float = r["k"]
		var B: Array = r["B"]
		# các dáng mẫu gần nhất góp nếp của mình (chuẩn hoá), cộng một phần tuyến tính theo dáng
		var ds: PackedFloat32Array = r["ds"]
		var nho: float = 1e9
		var cc: Array = r["c"]
		for i in int(r["nh"]):
			var c: PackedVector4Array = cc[i]
			var d: float = x[0].distance_squared_to(c[0])
			for j in range(1, nk):
				d += x[j].distance_squared_to(c[j])
			ds[i] = d
			if d < nho:
				nho = d
		var tw: float = 0.0
		for i in int(r["nh"]):
			var w: float = (ds[i] - nho) * hs
			if w > -6.0:
				w = exp(w)
				tw += w
				var y: PackedVector4Array = B[i]
				for j in nq:
					kq[j] += y[j] * w
		for j in nq:
			kq[j] /= tw
		for i in int(r["nf"]) + 1:
			var w: float = a[i] if i < int(r["nf"]) else 1.0
			var y: PackedVector4Array = B[int(r["nh"]) + i]
			for j in nq:
				kq[j] += y[j] * w
		var lan_dau: bool = (r["x"] as PackedFloat32Array).size() == 0
		if lan_dau:
			r["x"].resize(r["n"])
			r["v"].resize(r["n"])
		var X: PackedFloat32Array = r["x"]
		var V: PackedFloat32Array = r["v"]
		for i in int(r["n"]):
			var g: float = clampf(kq[i / 4][i % 4], -4.0, 4.0)
			if lan_dau or _nep_dt <= 0.0 or _nep_dt > 0.12:
				X[i] = g
				V[i] = 0.0
			else:
				var h: float = _nep_dt * 0.5
				for l in 2:
					V[i] += ((g - X[i]) * 420.0 - V[i] * 26.0) * h
					X[i] += V[i] * h
			if r["i"][i] >= 0:
				(r["m"] as MeshInstance3D).set_blend_shape_value(r["i"][i], X[i])
		r["x"] = X
		r["v"] = V


# ================================================================ để ý, nhìn quanh
func _de_y() -> void:
	if nhin_vat.is_valid():
		nhin = nhin_vat.call()
		return
	var dau: Vector3 = global_transform * (_P["head"] as Vector3)
	if chu_y != null and is_instance_valid(chu_y):
		var m: Camera3D = get_viewport().get_camera_3d()
		var p: Vector3 = m.global_position if m != null and m.global_position.distance_to(chu_y.global_position) < 2.5 else chu_y.global_position + Vector3(0, 1.5, 0)
		var l: Vector3 = to_local(p) - to_local(dau)
		var gan: bool = l.length() < 3.6 * (1.15 if _gan else 1.0) and absf(atan2(l.x, l.z)) < deg_to_rad(100.0)
		if gan != _gan:
			_gan = gan
			cam_xuc("vui" if gan else nen_cx[0], 0.8 if gan else nen_cx[1])
			_ngo_luc = 0.0
		if gan:
			nhin = p
			return
	if toc > 0.15:
		nhin = global_transform * Vector3(sin(_t * 0.5) * 0.5, 0.75, 3.2)
		_ngo_luc = _t
		return
	if _t >= _ngo_luc:
		_ngo_luc = _t + _rng.randf_range(2.0, 6.5)
		var k: float = _rng.randf()
		_ngo = Vector3(_rng.randf_range(-4.5, 4.5), _rng.randf_range(-0.2, 0.5), 5.0) if k < 0.65 else (Vector3(_rng.randf_range(-0.25, 0.25), -0.42, 0.75) if k < 0.85 else Vector3(_rng.randf_range(-3.0, 3.0), 0.0, 1.8))
	nhin = to_global(to_local(dau) + _ngo)
