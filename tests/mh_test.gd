extends Node3D
# Thử nhân vật MetaHuman ở 3 khoảng cách (LOD gần / giữa / xa), chụp ảnh rồi thoát.
func _ready():
	var ps: PackedScene = load("res://models/nguoi/ba_nam_mh.glb")
	var n = ps.instantiate()
	add_child(n)
	NpcMh.dat_lod(n)
	var l = DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); add_child(l)
	var e = WorldEnvironment.new(); var env = Environment.new()
	env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.55, 0.6, 0.65)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.6, 0.6, 0.6)
	e.environment = env; add_child(e)
	var cam = Camera3D.new(); add_child(cam)
	var shots = [["toan", Vector3(0, 0.8, 3.0), Vector3(0, 0.8, 0)], ["mat", Vector3(0, 1.38, 0.8), Vector3(0, 1.38, 0)], ["gan", Vector3(0, 1.36, 0.55), Vector3(0, 1.33, 0)], ["giua", Vector3(0, 1.3, 9.0), Vector3(0, 1.0, 0)], ["xa", Vector3(0, 1.3, 25.0), Vector3(0, 1.0, 0)]]
	DirAccess.make_dir_recursive_absolute("res://_tam/mh")
	for s in shots:
		cam.position = s[1]; cam.look_at(s[2])
		await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("res://_tam/mh/%s.png" % s[0])
	var dem = {}
	for m in n.find_children("*", "MeshInstance3D", true, false):
		dem[m.name] = m.mesh.get_surface_count()
	print("MESH ", dem)
	get_tree().quit()
