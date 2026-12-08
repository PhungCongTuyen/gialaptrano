extends SkeletonModifier3D
## Quay đầu (và một phần cổ) nhân vật nhìn về một điểm, chạy SAU hoạt ảnh nên cộng thêm lên động tác.
## - nhin_theo: Node3D cần nhìn (camera người chơi); muc_tieu_bat = true thì nhìn, false thì trả đầu về hoạt ảnh.
## - Giới hạn góc quay ngang/dọc so với hướng ngực, chuyển mượt, có rung nhỏ kiểu đảo mắt.

var nhin_theo: Node3D
var muc_tieu_bat: bool = false
var gioi_han_ngang: float = deg_to_rad(65.0)
var gioi_han_doc: float = deg_to_rad(28.0)
var toc_do: float = 3.0           # tốc độ chuyển trọng số (1/giây)
var _w: float = 0.0
var _head: int = -1
var _neck: int = -1
var _chest: int = -1
var _chuoi: Array = []            # [xương, phần của góc còn lại] từ ngực lên đầu
var _fwd_head: Vector3 = Vector3.BACK
var _fwd_chest: Vector3 = Vector3.BACK
var _jit: Vector3 = Vector3.ZERO
var _jit_t: float = 0.0
var _last_ms: int = 0


func _ready() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null:
		return
	_head = sk.find_bone("head")
	_neck = sk.find_bone("neck_01")
	_chest = sk.find_bone("spine_03")
	var co2: int = sk.find_bone("neck_02")
	var nguc: int = sk.find_bone("spine_05")
	if co2 >= 0 and nguc >= 0:
		# khung Tripo (UE5: 5 đốt sống, 2 đốt cổ): chia góc quay cho ngực + hai đốt cổ + đầu. Dồn hết vào cổ 1 và
		# đầu thì đốt cổ 2 (ôm gần hết lưới cổ) đứng yên -> ngẩng / ngoảnh là cổ gãy, đầu méo
		_chuoi = [[nguc, 0.15], [_neck, 0.3], [co2, 0.4], [_head, 1.0]]
		gioi_han_doc = deg_to_rad(18.0)
		gioi_han_ngang = deg_to_rad(55.0)
	else:
		_chuoi = [[_neck, 0.35], [_head, 1.0]]
	# nhân vật nhìn về +Z trong không gian khung xương (glTF): đổi sang trục cục bộ của xương
	if _head >= 0:
		_fwd_head = (sk.get_bone_global_rest(_head).basis.inverse() * Vector3.BACK).normalized()
	if _chest >= 0:
		_fwd_chest = (sk.get_bone_global_rest(_chest).basis.inverse() * Vector3.BACK).normalized()
	_last_ms = Time.get_ticks_msec()


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null or _head < 0 or _neck < 0:
		return
	var now: int = Time.get_ticks_msec()
	var dt: float = clampf((now - _last_ms) / 1000.0, 0.0, 0.1)
	_last_ms = now
	var on: bool = muc_tieu_bat and is_instance_valid(nhin_theo)
	_w = move_toward(_w, 1.0 if on else 0.0, dt * toc_do)
	if _w <= 0.001 or not is_instance_valid(nhin_theo):
		return
	# rung nhỏ điểm nhìn (người thật không nhìn chằm chằm một điểm)
	_jit_t -= dt
	if _jit_t <= 0.0:
		_jit_t = randf_range(0.6, 2.2)
		_jit = Vector3(randf_range(-0.05, 0.05), randf_range(-0.03, 0.04), 0)
	var to_skel: Transform3D = sk.global_transform.affine_inverse()
	var tgt: Vector3 = to_skel * (nhin_theo.global_position + _jit)
	var hg: Transform3D = sk.get_bone_global_pose(_head)
	var want: Vector3 = (tgt - hg.origin).normalized()
	# giới hạn so với hướng ngực
	var chest_fwd: Vector3 = Vector3.BACK
	if _chest >= 0:
		chest_fwd = (sk.get_bone_global_pose(_chest).basis * _fwd_chest).normalized()
	var flat_c: Vector3 = Vector3(chest_fwd.x, 0, chest_fwd.z).normalized()
	var yaw_c: float = atan2(flat_c.x, flat_c.z)
	var yaw_w: float = atan2(want.x, want.z)
	var dy: float = clampf(wrapf(yaw_w - yaw_c, -PI, PI), -gioi_han_ngang, gioi_han_ngang)
	var pitch_w: float = clampf(asin(clampf(want.y, -1.0, 1.0)), -gioi_han_doc, gioi_han_doc)
	var yaw: float = yaw_c + dy
	want = Vector3(sin(yaw) * cos(pitch_w), sin(pitch_w), cos(yaw) * cos(pitch_w))
	var ww: float = _w * _w * (3.0 - 2.0 * _w)
	# mỗi đốt nhận một phần góc còn lại (khung MPFB: cổ 35%, đầu phần còn lại)
	for e in _chuoi:
		var b: int = e[0]
		var g: Transform3D = sk.get_bone_global_pose(b)
		var cur: Vector3 = (sk.get_bone_global_pose(_head).basis * _fwd_head).normalized()
		var q: Quaternion = Quaternion(cur, want)
		q = Quaternion.IDENTITY.slerp(q, float(e[1]) * ww)
		var nb: Basis = Basis(q) * g.basis
		var parent: int = sk.get_bone_parent(b)
		var pg: Basis = sk.get_bone_global_pose(parent).basis if parent >= 0 else Basis.IDENTITY
		var local: Basis = pg.inverse() * nb
		sk.set_bone_pose_rotation(b, local.get_rotation_quaternion())
