extends Node
## Xem thử các phương án tạo hình bà chủ trọ (models/pv/*.glb) đứng cạnh nhau ngoài phố.
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.hud.visible = false
	GameState.minutes = 9.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	await wait(0.8)
	var base: Vector3 = m._m(255, 300)
	base.y = 0.0
	var tp: Dictionary = {"ao": [Color(0.78, 0.42, 0.45), 0.25], "quan": [Color(0.07, 0.07, 0.08), 0.3]}
	var i: int = 0
	for nm in ["pv_a", "pv_b", "pv_c"]:
		var n: Node3D = (load("res://models/pv/%s.glb" % nm) as PackedScene).instantiate()
		m.add_child(n)
		n.global_position = base + Vector3(-1.2 + i * 1.2, 0, 0)
		m._npc_mats(n, "chu_tro", tp, "pv_" + nm)
		for ap in n.find_children("*", "AnimationPlayer", true, false):
			if (ap as AnimationPlayer).has_animation("dung"):
				(ap as AnimationPlayer).play("dung")
		i += 1
	var cam: Camera3D = Camera3D.new()
	m.add_child(cam)
	cam.fov = 40
	cam.global_position = base + Vector3(0, 1.25, 4.2)
	cam.look_at(base + Vector3(0, 1.0, 0))
	cam.current = true
	await wait(0.8)
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://_tam/shots/pv_ba.png"))
	cam.fov = 18
	cam.look_at(base + Vector3(0, 1.45, 0))
	await wait(0.3)
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://_tam/shots/pv_ba_mat.png"))
	print("saved pv")
	get_tree().quit()
