extends SkeletonModifier3D
## Thân nhân vật chính nhìn từ góc thứ nhất (chạy sau hoạt ảnh):
## - luôn thu đầu về 0 (giữ cổ để lấp cổ áo) để camera không thấy mặt trong của đầu;
## - thu cánh tay bên nào đang dùng tay góc nhìn thứ nhất (xem đồng hồ, cầm đồ) để không bị hai tay chồng nhau.

var an_trai: bool = false
var an_phai: bool = false
var _co: int = -2
var _trai: int = -1
var _phai: int = -1


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null:
		return
	if _co == -2:
		_co = sk.find_bone("head")
		_trai = sk.find_bone("upperarm_l")
		_phai = sk.find_bone("upperarm_r")
	var nho: Vector3 = Vector3.ONE * 0.001
	if _co >= 0:
		sk.set_bone_pose_scale(_co, nho)
	if an_trai and _trai >= 0:
		sk.set_bone_pose_scale(_trai, nho)
	if an_phai and _phai >= 0:
		sk.set_bone_pose_scale(_phai, nho)
