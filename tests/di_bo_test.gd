extends Node3D
func _ready() -> void:
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.3, 0.3, 0.32)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.6, 0.6, 0.6)
	env.environment = e; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, 30, 0); add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(10, 10); fl.mesh = pm; add_child(fl)
	var n: Node3D = (load("res://models/nguoi/linh.glb") as PackedScene).instantiate(); add_child(n)
	var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
	var cam := Camera3D.new(); add_child(cam); cam.fov = 35
	cam.position = Vector3(3.2, 0.9, 0.0); cam.look_at(Vector3(0, 0.8, 0)); cam.current = true
	ap.play("di_bo"); ap.pause()
	for i in 8:
		ap.seek(i / 8.0, true)
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("/tmp/shots/dibo_%d.png" % i)
	get_tree().quit()
