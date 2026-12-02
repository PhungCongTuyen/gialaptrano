extends Node
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
func _ready() -> void:
	var ps: PackedScene = load("res://models/nha/nha_chu_tro.glb")
	print("NHA load: ", ps)
	if ps != null:
		var n: Node3D = ps.instantiate()
		add_child(n)
		var c: int = 0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			c += 1
			if c < 6:
				print("  mesh ", mi.name, " aabb ", (mi as MeshInstance3D).get_aabb())
		print("NHA meshes: ", c)
	var b: PackedScene = load("res://models/nguoi/chu_tro.glb")
	var h: Node3D = b.instantiate()
	add_child(h)
	for mi in h.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		for i in m.mesh.get_surface_count():
			var mt: Material = m.mesh.surface_get_material(i)
			var nm: String = mt.resource_name if mt != null else "?"
			var info: String = ""
			if mt is BaseMaterial3D and (mt as BaseMaterial3D).albedo_texture != null:
				var img: Image = (mt as BaseMaterial3D).albedo_texture.get_image()
				if img != null:
					if img.is_compressed():
						img.decompress()
					var sa: float = 0.0
					var k: int = 0
					for y in range(0, img.get_height(), 16):
						for x in range(0, img.get_width(), 16):
							sa += img.get_pixel(x, y).a
							k += 1
					info = "alpha tb %.2f  %dx%d" % [sa / k, img.get_width(), img.get_height()]
			print("BA mat ", m.name, " / ", nm, " ", info, " aabb ", m.get_aabb().size)
	get_tree().quit()
