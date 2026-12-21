extends Node3D
# Thử động tác đi bộ của nhân vật MetaHuman: chụp ảnh nhiều khung từ bên hông.
func _ready():
	var n = (load("res://models/nguoi/ba_nam_mh.glb") as PackedScene).instantiate()
	add_child(n)
	NpcMh.dat_lod(n)
	var ap: AnimationPlayer = NpcMh.gan_dong_tac(n)
	print("DONG_TAC ", ap.get_animation_list())
	var l = DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); add_child(l)
	var e = WorldEnvironment.new(); var env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.55, 0.6, 0.65)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.6, 0.6, 0.6)
	e.environment = env; add_child(e)
	var cam = Camera3D.new(); cam.fov = 35.0; add_child(cam)
	cam.position = Vector3(0.0, 0.8, 3.6) if OS.get_environment("MH_GOC") == "truoc" else Vector3(3.6, 0.8, 0.0); cam.look_at(Vector3(0, 0.78, 0))
	DirAccess.make_dir_recursive_absolute("res://_tam/mh")
	var ten = OS.get_environment("MH_DT") if OS.get_environment("MH_DT") != "" else "mx/di_gia"
	ap.play(ten if ten.begins_with("mx/") else "mx/" + ten)
	var dai = ap.current_animation_length
	print("DAI ", ten, " ", dai)
	for i in 4:
		ap.seek(dai * i / 4.0, true)
		for k in 3: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("res://_tam/mh/dt_%s%d.png" % [OS.get_environment("MH_GOC"), i])
	get_tree().quit()
