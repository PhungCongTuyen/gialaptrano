extends SkeletonModifier3D
## Thân nhân vật chính nhìn từ góc thứ nhất: thu nhỏ đầu và hai cánh tay về 0 (chạy sau hoạt ảnh)
## để camera không thấy mặt trong của đầu, và tay thật không chồng lên hai tay góc nhìn thứ nhất.

var xuong: PackedStringArray = ["neck_01", "upperarm_l", "upperarm_r"]
var _ids: Array = []


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if sk == null:
		return
	if _ids.is_empty():
		for n in xuong:
			var i: int = sk.find_bone(n)
			if i >= 0:
				_ids.append(i)
	for i in _ids:
		sk.set_bone_pose_scale(i, Vector3.ONE * 0.001)
