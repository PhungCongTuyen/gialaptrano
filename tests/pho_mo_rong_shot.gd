extends Node
## Khu phố mở rộng: ảnh trên cao + mặt đất, và kiểm tra không ai đứng lọt vào tường nhà.
func _dir() -> String:
	if DirAccess.dir_exists_absolute("/tmp/shots"):
		return "/tmp/shots/"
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

func cam_at(pos: Vector3, at: Vector3, fov: float = 62.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
		cam.far = 400.0
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func kiem_tra(tag: String) -> void:
	var bad: int = 0
	var tot: int = 0
	var nodes: Array = []
	for wk in m.walkers:
		nodes.append(wk["node"])
	for g in m.groups:
		for n in g:
			nodes.append(n)
	for n in nodes:
		var p: Vector3 = (n as Node3D).global_position
		tot += 1
		var inside: bool = false
		for b in m.BUILDINGS:
			var rr: Array = b["r"]
			var a: Vector3 = m._m(rr[0], rr[1])
			var c: Vector3 = m._m(rr[2], rr[3])
			if p.x > a.x - 0.3 and p.x < c.x + 0.3 and p.z > a.z - 0.3 and p.z < c.z + 0.3:
				inside = true
		if inside:
			bad += 1
	print("KIEMTRA %s: %d/%d người lọt vào nhà" % [tag, bad, tot])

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
	await wait(1.0)
	kiem_tra("luc_sinh")
	cam_at(Vector3(0, 95, 55), Vector3(0, 0, 0), 60)
	await wait(0.6)
	shot("mr1_tren_cao")
	var e: Vector3 = m._m(668, 360)
	cam_at(e + Vector3(0, 1.7, 30), e + Vector3(0, 1.5, 0), 62)
	await wait(0.6)
	shot("mr2_duong_moi")
	cam_at(e + Vector3(-1.5, 1.7, -25), e + Vector3(0, 2.0, 5), 62)
	await wait(0.6)
	shot("mr3_duong_moi_nguoc")
	var j: Vector3 = m._m(668, 198)
	cam_at(j + Vector3(-25, 1.7, 2), j + Vector3(0, 1.5, 0), 62)
	await wait(0.6)
	shot("mr4_nga_tu")
	# cho người đi lại 25 giây rồi kiểm tra lại
	for i in 25:
		await wait(1.0)
	kiem_tra("sau_25s")
	for g in m.groups:
		var c: Vector3 = Vector3.ZERO
		for n in g:
			c += (n as Node3D).global_position
		c /= float(g.size())
		cam_at(c + Vector3(2.5, 1.8, 2.5), c + Vector3(0, 1.0, 0), 55)
		await wait(0.4)
		shot("mr5_nhom_%d" % m.groups.find(g))
	get_tree().quit()
