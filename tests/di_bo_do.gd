extends Node
## Đo dáng đi trên khung xương: theo pha, vị trí bàn chân so với hông (trước/sau, ngang), độ nghiêng thân.
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _ready() -> void:
	var ten: String = "pho_nam_1"
	if OS.get_cmdline_user_args().size() > 0:
		ten = OS.get_cmdline_user_args()[0]
	var sc: Node3D = (load("res://models/nguoi/%s.glb" % ten) as PackedScene).instantiate()
	add_child(sc)
	var sk: Skeleton3D = sc.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = sc.find_children("*", "AnimationPlayer", true, false)[0]
	ap.play("di_bo")
	ap.speed_scale = 0.0
	var L: float = ap.current_animation_length
	var b: Dictionary = {}
	for n in ["pelvis", "foot_l", "foot_r", "ball_l", "ball_r", "spine_03", "head", "thigh_l", "calf_l", "hand_l"]:
		b[n] = sk.find_bone(n)
	var rest_y: float = sk.get_bone_global_rest(b["pelvis"]).origin.y
	print("DO len=%.2f pelvis_rest_y=%.3f (truoc mat = +Z)" % [L, rest_y])
	for k in 12:
		ap.seek(L * k / 12.0, true)
		await get_tree().process_frame
		var pel: Vector3 = sk.get_bone_global_pose(b["pelvis"]).origin
		var fl: Vector3 = sk.get_bone_global_pose(b["foot_l"]).origin
		var fr: Vector3 = sk.get_bone_global_pose(b["foot_r"]).origin
		var s3: Vector3 = sk.get_bone_global_pose(b["spine_03"]).origin
		var hd: Vector3 = sk.get_bone_global_pose(b["head"]).origin
		var hl: Vector3 = sk.get_bone_global_pose(b["hand_l"]).origin
		var nghieng: float = rad_to_deg(atan2(hd.z - pel.z, hd.y - pel.y))
		print("DO pha %2d  chanT z=%+.2f y=%.2f x=%+.2f | chanP z=%+.2f y=%.2f x=%+.2f | hong y=%.3f | than nghieng %+.1f do | tayT z=%+.2f x=%+.2f" % [
			k, fl.z - pel.z, fl.y, fl.x, fr.z - pel.z, fr.y, fr.x, pel.y, nghieng, hl.z - pel.z, hl.x - pel.x])
	ap.play("dung")
	ap.seek(0.0, true)
	await get_tree().process_frame
	var pel2: Vector3 = sk.get_bone_global_pose(b["pelvis"]).origin
	var hd2: Vector3 = sk.get_bone_global_pose(b["head"]).origin
	print("DO dung yen: than nghieng %+.1f do" % rad_to_deg(atan2(hd2.z - pel2.z, hd2.y - pel2.y)))
	get_tree().quit()
