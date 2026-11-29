extends Node3D
## Kiểm tra khuôn mặt MPFB: blend shape (nhép miệng, chớp mắt, cau mày) và cử chỉ tay khi nói.
func setv(n: Node, vals: Dictionary) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		for i in m.get_blend_shape_count():
			var k: String = m.get_blend_shape_name(i)
			(mi as MeshInstance3D).set_blend_shape_value(i, vals.get(k, 0.0))

func shot(n: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/shots/%s.png" % n)

func _ready() -> void:
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.25, 0.25, 0.27)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.55, 0.55, 0.55)
	env.environment = e; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-30, 20, 0); add_child(sun)
	var cam := Camera3D.new(); add_child(cam); cam.current = true
	for who in ["giam_doc", "linh"]:
		var n: Node3D = (load("res://models/nguoi/%s.glb" % who) as PackedScene).instantiate(); add_child(n)
		var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
		print(who, " anims: ", ap.get_animation_list())
		var shapes: Array = []
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			shapes.append("%s:%d" % [mi.name, (mi as MeshInstance3D).mesh.get_blend_shape_count()])
		print(who, " shapes: ", shapes)
		ap.play("noi" if who == "giam_doc" else "dung_noi"); ap.seek(0.0, true); ap.pause()
		await get_tree().process_frame
		var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
		var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin + Vector3(0, 0.09, 0)
		var head_y: float = hp.y
		cam.fov = 22
		cam.position = hp + Vector3(0.0, 0.02, 0.9); cam.look_at(hp)
		setv(n, {}); await shot("mat_%s_1_thuong" % who)
		var main_like: Node = load("res://scripts/main.gd").new()
		main_like._npc_mats(n)
		setv(n, {"jawOpen": 0.2, "mouthFunnel": 0.16}); await shot("mat_%s_2_ha_mieng" % who)
		setv(n, {"jawOpen": 0.12, "mouthStretchLeft": 0.07, "mouthStretchRight": 0.07}); await shot("mat_%s_3_nham_mat" % who)
		setv(n, {"mouthSmileLeft": 0.6, "mouthSmileRight": 0.6, "browInnerUp": 0.5}); await shot("mat_%s_4_cuoi" % who)
		setv(n, {})
		cam.fov = 50
		cam.position = Vector3(0.9, head_y - 0.1, 1.9); cam.look_at(Vector3(0, head_y - 0.4, 0))
		for t in [0.0, 0.7, 1.4, 2.1]:
			ap.seek(t, true); await shot("cu_chi_%s_%d" % [who, int(t * 10)])
		n.queue_free()
		await get_tree().process_frame
	get_tree().quit()
