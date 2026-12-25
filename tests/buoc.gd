extends SceneTree
## Cho nhân vật tự bước thật (move_and_slide + bước bậc) qua các đoạn dễ kẹt.
func _initialize() -> void:
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 5: await physics_frame
	var ng: CharacterBody3D = g.nguoi
	ng.set_physics_process(false)
	var P: Dictionary = {}
	for d in g.diem: P[d["ten"]] = Vector3(d["p"][0], d["p"][1], d["p"][2])
	var t0: Vector3 = P["Phòng trọ - giữa phòng"]
	var ch: Array = [["đường -> vào phòng trọ", P["Ngã tư nhà trọ"], [P["Trước nhà trọ"] , t0]], ["thang nhà bà Năm", P["Nhà bà Năm - phòng khách"], []], ["đường -> quán phở", Vector3(-25.5, 0, P["Quán phở - ngoài cửa"].z), [P["Quán phở - ngoài cửa"], P["Quán phở - phòng ăn"], P["Quán phở - bếp"]]], ["đường -> quán photo -> kho", Vector3(-25.5, 0, P["Quán photo - ngoài cửa"].z if P.has("Quán photo - ngoài cửa") else P["Quán photocopy anh Thắng - ngoài cửa"].z), []]]
	# thang nhà bà Năm: u = 3.7 -> z, đi vào (-x) từ v 4.6 tới 10.6
	var z: float = 35.25 - 3.68
	ch[1][1] = Vector3(-32.25 - 4.6, 0.3, z)
	ch[1][2] = [Vector3(-32.25 - 10.7, 3.6, z)]
	var pz: Vector3 = P["Quán photocopy anh Thắng - ngoài cửa"]
	ch[3][2] = [pz, Vector3(-33.9, 0.3, 13.8), Vector3(-35.3, 0.3, 13.8), P["Quán photo - quầy, máy photo"], P["Quán photo - bàn cắt giấy"], Vector3(-39.1, 0.3, 14.4), Vector3(-40.6, 0.3, 14.45), P["Quán photo - kho"]]
	for c in ch:
		ng.dat(c[1], c[1] + Vector3(-1, 0, 0))
		var ok: bool = true
		for m in c[2]:
			var t: int = 0
			while Vector2(ng.global_position.x - m.x, ng.global_position.z - m.z).length() > 0.25 and t < 900:
				await physics_frame
				ng.di(Vector3(m.x - ng.global_position.x, 0, m.z - ng.global_position.z).normalized(), 2.2, 1.0 / 60.0)
				t += 1
			if t >= 900 or absf(ng.global_position.y - m.y) > 0.3:
				ok = false
				print("KHONG qua: ", c[0], " kẹt tại ", ng.global_position, " đích ", m)
				break
		if ok: print("XONG_DT ", c[0])
	quit()
