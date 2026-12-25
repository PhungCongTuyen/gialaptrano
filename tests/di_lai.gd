extends SceneTree
## Kiểm tra đi lại: loang từ phòng trọ trên lưới 0,2 m bằng hình trụ người thật, xem tới được mọi điểm trong khu_vuc.json không.
const B: float = 0.2
func _initialize() -> void:
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 5: await physics_frame
	(g.nguoi as Node).process_mode = Node.PROCESS_MODE_DISABLED
	g.nguoi.global_position = Vector3(0, -50, 0)
	for i in 2: await physics_frame
	var sp: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var hinh: CapsuleShape3D = CapsuleShape3D.new()
	hinh.radius = 0.22
	hinh.height = 1.4
	var q: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	q.shape = hinh
	var d0: Array = []
	for d in g.diem:
		if d["ten"] == "Phòng trọ - giữa phòng": d0 = d["p"]
	var tham: Dictionary = {}
	var k0: Vector3i = Vector3i(roundi(d0[0] / B), roundi(d0[1] / B), roundi(d0[2] / B))
	tham[k0] = float(d0[1])
	var hang: Array = [k0]
	var n: int = 0
	while n < hang.size() and n < 400000:
		var c: Vector3i = hang[n]
		n += 1
		var y: float = tham[c]
		for h in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			var x2: float = (c.x + h.x) * B
			var z2: float = (c.z + h.z) * B
			var r: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x2, y + 0.45, z2), Vector3(x2, y - 0.45, z2)))
			if r.is_empty() or r["normal"].y < 0.6: continue
			var y2: float = r["position"].y
			var kk: Vector3i = Vector3i(c.x + h.x, roundi(y2 / 0.4), c.z + h.z)
			if tham.has(kk): continue
			q.transform = Transform3D(Basis(), Vector3(x2, y2 + 0.36 + 0.7, z2))
			if not sp.intersect_shape(q, 1).is_empty(): continue
			tham[kk] = y2
			hang.append(kk)
	var kq: Array = []
	for d in g.diem:
		var ok: bool = false
		for kk in tham:
			if absf(kk.x * B - d["p"][0]) < 0.35 and absf(kk.z * B - d["p"][2]) < 0.35 and absf(tham[kk] - d["p"][1]) < 0.4:
				ok = true
				break
		if not ok: kq.append(d["ten"])
	var xa: Vector4 = Vector4(999, -999, 999, -999)
	for kk in tham: xa = Vector4(minf(xa.x, kk.x * B), maxf(xa.y, kk.x * B), minf(xa.z, kk.z * B), maxf(xa.w, kk.z * B))
	print("XONG_DT bien ", xa)
	print("XONG_DT o=%d m2=%.0f diem=%d KHONG_TOI=%s" % [tham.size(), tham.size() * B * B, g.diem.size(), str(kq)])
	quit()
