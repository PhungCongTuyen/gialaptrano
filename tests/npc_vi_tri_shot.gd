extends Node
## Bảo vệ công trường (vị trí người so với vùng bấm) + hướng nhìn của chú Tư ve chai
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m
var cam: Camera3D

func cam_at(pos: Vector3, at: Vector3, fov: float = 60.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func dem_cua_so() -> int:
	var n: int = 0
	for mt in m.town.window_mats:
		if (mt as StandardMaterial3D).emission_energy_multiplier > 0.01:
			n += 1
	return n

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	while m.title_menu == null:
		await get_tree().process_frame
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.hud.visible = false
	m._exit_room()
	m.game_live = true
	GameState.minutes = 15.0 * 60.0
	m._apply_time()
	await wait(1.0)
	for e in [["gac", m.gate_guard], ["tu", m.junk_npc]]:
		var b: Node3D = e[1]
		m._set_active(b, true)
		var sk: Skeleton3D = b.find_children("*", "Skeleton3D", true, false)[0]
		var hong: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin
		var mat_truoc: Vector3 = -b.global_basis.z
		print("NPC ", e[0], " than=", b.global_position, " hong=", hong, " lech=", Vector2(hong.x - b.global_position.x, hong.z - b.global_position.z).length(), " nhin=", mat_truoc)
		cam_at(b.global_position + mat_truoc * 3.2 + Vector3(0.8, 0.9, 0), b.global_position + Vector3(0, 0.2, 0), 55)
		await wait(0.4)
		shot("npc_" + e[0])
	get_tree().quit()
