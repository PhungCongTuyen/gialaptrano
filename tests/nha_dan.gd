extends SceneTree
## Kiểm nhà dân: (1) không cánh cửa nào lún vào tường, (2) mọi điểm sinh hoạt đứng được và nối được với nhau trong nhà, kể cả cầu thang.
## -- <thư mục ảnh> <nhà,tầng,phòng;...>  (chụp trong phòng)
const R: float = 0.18
func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	var g: Node3D = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 20: await process_frame
	# ---- 1. cánh cửa so với mặt tường
	var ds: Array = JSON.parse_string(FileAccess.get_file_as_string("res://map/cua_so.json"))
	var k: int = 0
	var te: float = 9.0
	var loi: Array = []
	for d in ds:
		var n: Vector3 = Basis(Vector3.UP, float(d["g"])) * Vector3.BACK
		var u: Vector3 = Basis(Vector3.UP, float(d["g"])) * Vector3.RIGHT
		var t: Vector3 = Vector3(d["p"][0], 0, d["p"][2]) + n * 0.198          # điểm trên mặt tường ngoài
		for c in d["canh"]:
			var x: Dictionary = g.cua.cua[k_tim(g, c, d)]
			k += 1
			for goc in [float(c["mo"]), float(c["dem"])]:
				var cu: float = x["nay"]
				x["nay"] = goc
				g.cua._dat(x)
				var xf: Transform3D = (x["mm"] as MultiMesh).get_instance_transform(x["i"])
				var hop: AABB = (x["mm"] as MultiMesh).mesh.get_aabb()
				var mesh: Mesh = (x["mm"] as MultiMesh).mesh
				for s in mesh.get_surface_count():
					for v in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
						var p: Vector3 = xf * v - t
						if absf(p.dot(u)) > float(d["w"]) * 0.5 + 0.002:
							var v_: float = p.dot(n)
							te = minf(te, v_)
							if v_ < 0.0005 and (loi.is_empty() or loi[-1][0] != k):
								loi.append([k, c["m"], snappedf(v_, 0.001), snappedf(rad_to_deg(goc), 0.1)])
				x["nay"] = cu
				g.cua._dat(x)
	print("XONG_DT canh cua: %d, gan tuong nhat %.3f m, lun tuong: %d %s" % [k, te, loi.size(), str(loi.slice(0, 6))])
	# ---- 2. đi lại trong nhà: loang trên lưới 12 cm từ phòng khách
	await physics_frame
	await physics_frame
	var kg: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var nha: Array = JSON.parse_string(FileAccess.get_file_as_string("res://map/nha_dan.json"))
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = R
	cap.height = 1.5
	var tong: int = 0
	var hong: Array = []
	for h in nha:
		var goc: Vector3
		var f0: Dictionary = h["tang"][0]["phong"][0]
		for d in f0["diem"]:
			if d["viec"].begins_with("dung"): goc = Vector3(snappedf(d["p"][0], 0.12), h["tang"][0]["h"], snappedf(d["p"][2], 0.12))
		var da: Dictionary = {}
		var q: Array = [goc]
		da[_o(goc)] = goc
		while not q.is_empty() and da.size() < 40000:
			var p: Vector3 = q.pop_back()
			for b in [Vector3(0.12, 0, 0), Vector3(-0.12, 0, 0), Vector3(0, 0, 0.12), Vector3(0, 0, -0.12)]:
				var a: Vector3 = p + b
				var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.45, a - Vector3.UP * 0.45)
				var r: Dictionary = kg.intersect_ray(ray)
				if r.is_empty() or r["normal"].y < 0.6: continue
				a.y = r["position"].y
				if da.has(_o(a)): continue
				var qs: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
				qs.shape = cap
				qs.transform.origin = a + Vector3.UP * (0.75 + 0.28)
				if not kg.intersect_shape(qs, 1).is_empty(): continue
				da[_o(a)] = a
				q.append(a)
		if OS.has_environment("SOI") and h["ma"] in OS.get_environment("SOI").split(","):
			for t in h["tang"]:
				var cc: Array = da.values().filter(func(v): return absf(v.y - float(t["h"])) < 0.3)
				var b: Rect2 = Rect2()
				for i in cc.size(): b = Rect2(cc[i].x, cc[i].z, 0, 0) if i == 0 else b.expand(Vector2(cc[i].x, cc[i].z))
				print("XONG_DT SOI %s h=%.1f o=%d x %.2f..%.2f z %.2f..%.2f" % [h["ma"], t["h"], cc.size(), b.position.x, b.end.x, b.position.y, b.end.y])
			var cao: Array = da.values().map(func(v): return v.y)
			print("XONG_DT SOI cao nhat ", cao.max(), " thang ", h["thang"], " tang0 ", h["tang"][0]["phong"][0]["o"])
		if da.size() < 900: print("XONG_DT it o: ", h["ma"], " ", da.size(), " goc ", goc)
		for t in h["tang"]:
			for ph in t["phong"]:
				for d in ph["diem"]:
					tong += 1
					var m: Vector3 = Vector3(d["p"][0], t["h"], d["p"][2])
					var ok: bool = false
					var xa: float = 1.55 if d["viec"] == "nam" else 0.95 if d["viec"] in ["ngoi", "xem_tv", "hoc", "ve_sinh"] else 0.4
					for v in da.values():
						if absf(v.y - m.y) < 0.3 and Vector2(v.x - m.x, v.z - m.z).length() < xa:
							ok = true
							break
					if not ok: hong.append("%s/%.1f/%s/%s" % [h["ma"], t["h"], ph["loai"], d["viec"]])
	print("XONG_DT nha: %d, diem sinh hoat: %d, KHONG_TOI %d: %s" % [nha.size(), tong, hong.size(), str(hong.slice(0, 60))])
	# ---- 3. ảnh
	var a_: PackedStringArray = OS.get_cmdline_user_args()
	if a_.size() > 1:
		g.nhan.visible = false
		var c: Camera3D = Camera3D.new()
		g.add_child(c)
		c.attributes = g.nguoi.cam.attributes
		c.fov = 78.0
		c.make_current()
		var j: int = 0
		for s in a_[1].split(";"):
			var v: PackedStringArray = s.split(",")
			var ph: Dictionary = nha[int(v[0])]["tang"][int(v[1])]["phong"][int(v[2])]
			if v.size() > 3: g.dat_gio(float(v[3]))
			var o: Array = ph["o"]
			var p0: Vector3 = Vector3(o[0][0], float(nha[int(v[0])]["tang"][int(v[1])]["h"]) + 1.6, o[0][2])
			var p1: Vector3 = Vector3(o[1][0], p0.y - 0.75, o[1][2])
			if v.size() > 4 and v[4] == "n":
				var tam: Vector3 = Vector3(p0.x, p0.y, p1.z)
				p1 = Vector3(p1.x, p1.y, p0.z)
				p0 = tam
			c.global_position = p0.lerp(p1, 0.09)
			c.global_position.y = p0.y
			c.look_at(p0.lerp(p1, 0.72))
			g.nguoi.global_position = c.global_position - Vector3.UP * 1.5
			for i in 50: await process_frame
			root.get_texture().get_image().save_png(a_[0] + "/nd_%02d.png" % j)
			j += 1
	quit()
func _o(p: Vector3) -> Vector3i: return Vector3i(roundi(p.x / 0.12), roundi(p.y / 0.5), roundi(p.z / 0.12))
var _bang: Dictionary = {}
func k_tim(g: Node3D, c: Dictionary, _d: Dictionary) -> int:
	if _bang.is_empty():
		for i in g.cua.cua.size():
			var x: Dictionary = g.cua.cua[i]
			_bang["%.3f|%.3f|%.3f" % [x["p"].x, x["p"].y, x["p"].z]] = i
	return _bang["%.3f|%.3f|%.3f" % [float(c["p"][0]), float(c["p"][1]), float(c["p"][2])]]
