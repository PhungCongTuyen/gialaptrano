extends SkeletonModifier3D
## Tư thế đứng nấu bếp (chạy SAU hoạt ảnh "dung"): hơi cúi người nhìn xuống bếp, tay trái giữ quai nồi,
## tay phải cầm đũa / muôi khuấy vòng tròn, thỉnh thoảng dừng tay. Khung MPFB / UE (upperarm_l, lowerarm_r...).
## Nhân vật nhìn về +Z trong không gian khung xương; nâng tay ra trước = xoay quanh trục X một góc âm.

var bat: bool = true
var _w: float = 0.0
var _t: float = 0.0
var _nghi: float = 0.0
var _khuay: float = 1.0
var _last_ms: int = 0
var _b: Dictionary = {}


func _ready() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null:
		return
	for n in ["spine_02", "spine_03", "neck_01", "head", "upperarm_l", "lowerarm_l", "hand_l", "upperarm_r", "lowerarm_r", "hand_r"]:
		_b[n] = sk.find_bone(n)
	_last_ms = Time.get_ticks_msec()
	_t = randf() * 10.0


func _xoay(sk: Skeleton3D, ten: String, q: Quaternion) -> void:
	var b: int = int(_b.get(ten, -1))
	if b < 0:
		return
	var g: Basis = sk.get_bone_global_pose(b).basis
	var nb: Basis = Basis(Quaternion.IDENTITY.slerp(q, _w)) * g
	var parent: int = sk.get_bone_parent(b)
	var pg: Basis = sk.get_bone_global_pose(parent).basis if parent >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(b, (pg.inverse() * nb).get_rotation_quaternion())


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null or _b.is_empty():
		return
	var now: int = Time.get_ticks_msec()
	var dt: float = clampf((now - _last_ms) / 1000.0, 0.0, 0.1)
	_last_ms = now
	_w = move_toward(_w, 1.0 if bat else 0.0, dt * 1.5)
	if _w <= 0.001:
		return
	_t += dt
	# khuấy một lúc rồi dừng tay nghỉ (nêm nếm, nhìn nồi)
	_nghi -= dt
	if _nghi <= 0.0:
		_nghi = randf_range(2.5, 6.0)
		_khuay = 0.0 if randf() < 0.3 else 1.0
	var k: float = _khuay
	var X: Vector3 = Vector3.RIGHT
	var Y: Vector3 = Vector3.UP
	var Z: Vector3 = Vector3.BACK
	_xoay(sk, "spine_02", Quaternion(X, deg_to_rad(6.0)))
	_xoay(sk, "spine_03", Quaternion(X, deg_to_rad(6.0)))
	_xoay(sk, "head", Quaternion(X, deg_to_rad(18.0 + 4.0 * sin(_t * 0.7))))
	# tay trái: cánh tay khép trước ngực, cẳng tay đưa ngang giữ quai nồi
	_xoay(sk, "upperarm_l", Quaternion(X, deg_to_rad(-28.0)) * Quaternion(Z, deg_to_rad(-6.0)))
	_xoay(sk, "lowerarm_l", Quaternion(X, deg_to_rad(-62.0)) * Quaternion(Y, deg_to_rad(-20.0)))
	# tay phải: khuấy vòng tròn (cánh tay lắc nhẹ, cẳng tay vẽ vòng)
	var a: float = _t * 3.2
	_xoay(sk, "upperarm_r", Quaternion(X, deg_to_rad(-30.0 + 5.0 * k * cos(a))) * Quaternion(Y, deg_to_rad(8.0 * k * sin(a))))
	_xoay(sk, "lowerarm_r", Quaternion(X, deg_to_rad(-58.0 + 6.0 * k * sin(a))) * Quaternion(Y, deg_to_rad(18.0 + 10.0 * k * cos(a))))
	_xoay(sk, "hand_r", Quaternion(X, deg_to_rad(15.0)))
