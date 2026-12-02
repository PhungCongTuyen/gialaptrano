extends Node
## Quét toàn bộ khu phố: tìm chỗ nhân vật đứng vào được nhưng bị kẹt (hầu hết các hướng đều bị chặn).
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m

func ten(o: Object) -> String:
	if o is Node:
		var n: Node = o
		var s: String = str(n.name)
		if n.has_meta("model"):
			s += "[" + str(n.get_meta("model")) + "]"
		var p: Node = n.get_parent()
		if p != null:
			s = str(p.name) + "/" + s
		return s
	return str(o)

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(1.0)
	m.hud.hide_menu()
	GameState.minutes = 12.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	await wait(1.0)
	# tắt va chạm người đi đường để chỉ quét đồ vật tĩnh
	var pl = m.player
	pl.set_physics_process(false)
	var cs: CollisionShape3D = null
	for c in pl.get_children():
		if c is CollisionShape3D:
			cs = c
	print("player shape: ", cs.shape, " r=", cs.shape.get("radius"), " h=", cs.shape.get("height"), " cs_off=", cs.position)
	var ss: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cs.shape
	q.collision_mask = pl.collision_mask
	q.exclude = [pl.get_rid()]
	var diem: Array = []
	var ket: int = 0
	var tong: int = 0
	var step: float = 0.25
	var hw: float = m.MAP_W * m.PX / 2.0
	var hd: float = m.MAP_H * m.PX / 2.0
	var x: float = -hw + 0.5
	while x < hw - 0.5:
		var z: float = -hd + 0.5
		while z < hd - 0.5:
			var t: Transform3D = Transform3D(Basis(), Vector3(x, 0.875 + 0.03, z))
			q.transform = t * cs.transform
			if ss.intersect_shape(q, 1).is_empty():
				tong += 1
				var bi: int = 0
				var who: Dictionary = {}
				for i in 8:
					var a: float = i * PI / 4.0
					var col := KinematicCollision3D.new()
					if pl.test_move(t, Vector3(sin(a), 0, cos(a)) * 0.35, col):
						bi += 1
						who[ten(col.get_collider())] = 1
				if bi >= 6:
					ket += 1
					diem.append(Vector3(x, 0.875, z))
					print("KET (%.2f, %.2f) chặn %d/8: %s" % [x, z, bi, ", ".join(who.keys())])
			z += step
		x += step
	print("XONG: %d điểm trống, %d điểm kẹt" % [tong, ket])
	# thử đi thật: đứng vào chỗ kẹt, giữ W 2,5 giây (lần lượt 4 hướng nhìn)
	pl.set_physics_process(true)
	var ok: int = 0
	var thu: int = 0
	for i in range(0, diem.size(), maxi(1, diem.size() / 10)):
		var p0: Vector3 = diem[i]
		pl.teleport(p0, float(i % 4) * PI / 2.0)
		await wait(0.2)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_W
		ev.pressed = true
		Input.parse_input_event(ev)
		await wait(2.5)
		ev = InputEventKey.new()
		ev.physical_keycode = KEY_W
		ev.pressed = false
		Input.parse_input_event(ev)
		var d: float = Vector2(pl.global_position.x - p0.x, pl.global_position.z - p0.z).length()
		thu += 1
		if d > 0.5:
			ok += 1
		print("THU %s -> đi được %.2f m" % [str(p0), d])
	print("KETQUA: %d/%d chỗ kẹt đã thoát được" % [ok, thu])
	get_tree().quit()
