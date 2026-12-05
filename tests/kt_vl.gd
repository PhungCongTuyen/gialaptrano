extends SceneTree
func _init() -> void:
	var p: String = "res://models/nguoi/" + (OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "tripo_nam_1") + ".glb"
	var st: GLTFState = GLTFState.new()
	var doc: GLTFDocument = GLTFDocument.new()
	var e: int = doc.append_from_file(ProjectSettings.globalize_path(p), st)
	print("append ", e, " images=", st.get_images().size(), " tex=", st.get_textures().size())
	for im in st.get_images():
		print("  img ", im)
	for m in st.get_materials():
		print("  mat ", m.resource_name, " alb=", m.albedo_texture if m is BaseMaterial3D else null)
	var s: Node = (load(p) as PackedScene).instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m = mi.mesh.surface_get_material(i)
			print(mi.name, " ", i, " ", m.resource_name if m else "", " tex=", m.albedo_texture if m is BaseMaterial3D else "")
	quit()
