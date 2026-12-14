extends Node3D
## Dựng khu phố kiểu Việt Nam bằng code: dãy nhà ống, biển hiệu, ban công, cửa cuốn,
## cục nóng điều hòa, bồn nước inox, cột điện dây chằng, xe máy, ghế nhựa, cây xanh.
## Mọi thứ dùng một bộ sinh số ngẫu nhiên cố định (seed) nên lần chơi nào khu phố cũng giống nhau.

const FLOOR_H: float = 3.2

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var mats: Dictionary = {}
var window_mats: Array = []     # kính cửa sổ: sáng đèn vào buổi tối
var sign_mats: Array = []       # biển hiệu: phát sáng buổi tối
var lamps: Array = []           # đèn đường (SpotLight3D chiếu hình nón xuống mặt đường)
var lamp_bulbs: Array = []      # bóng đèn đường (vật liệu phát sáng)
var bike_spots: Array = []
var shutter_tex: ImageTexture
var tile_tex: ImageTexture
var asphalt_tex: ImageTexture

const WALL_COLORS: Array = [
	Color(0.96, 0.87, 0.55), Color(0.93, 0.93, 0.88), Color(0.78, 0.9, 0.82), Color(0.98, 0.8, 0.72),
	Color(0.75, 0.85, 0.95), Color(0.95, 0.75, 0.8), Color(0.9, 0.9, 0.7), Color(0.85, 0.8, 0.72),
	Color(0.97, 0.95, 0.9), Color(0.8, 0.88, 0.7)]
const SHOP_SIGNS: Array = ["TẠP HÓA", "SỬA XE MÁY", "CẮT TÓC NAM", "PHOTO COPY", "NƯỚC MÍA", "THUỐC TÂY",
	"BÁNH MÌ", "ĐIỆN THOẠI", "MAY ĐO", "GẠO - NƯỚC MẮM", "VÁ XE", "CÀ PHÊ"]


func _init() -> void:
	rng.seed = 20261125
	_make_textures()


# ====================================================================== tiện ích

func _make_textures() -> void:
	# cửa cuốn: sọc ngang
	var img: Image = Image.create(4, 16, false, Image.FORMAT_RGB8)
	for y in 16:
		var v: float = 0.62 if y % 2 == 0 else 0.5
		for x in 4:
			img.set_pixel(x, y, Color(v, v, v * 1.02))
	shutter_tex = ImageTexture.create_from_image(img)
	# gạch lát vỉa hè
	var t: Image = Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var edge: bool = x % 16 == 0 or y % 16 == 0
			var base: float = 0.5 + float((x * 7 + y * 13) % 5) * 0.012
			var c: Color = Color(base, base * 0.96, base * 0.9) if not edge else Color(0.36, 0.34, 0.32)
			if (x / 16 + y / 16) % 2 == 1 and not edge:
				c = Color(0.58, 0.38, 0.3)  # gạch đỏ xen kẽ
			t.set_pixel(x, y, c)
	tile_tex = ImageTexture.create_from_image(t)
	# nhựa đường
	var a: Image = Image.create(32, 32, false, Image.FORMAT_RGB8)
	var r2: RandomNumberGenerator = RandomNumberGenerator.new()
	r2.seed = 7
	for y in 32:
		for x in 32:
			var g: float = 0.2 + r2.randf() * 0.06
			a.set_pixel(x, y, Color(g, g, g * 1.05))
	asphalt_tex = ImageTexture.create_from_image(a)


func mat(c: Color, rough: float = 0.9, metal: float = 0.0) -> StandardMaterial3D:
	var key: String = "%s_%.2f_%.2f" % [c.to_html(), rough, metal]
	if mats.has(key):
		return mats[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	mats[key] = m
	return m


## Khối hộp trang trí (không va chạm)
func deco(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


## Khối hộp có va chạm
func solid(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> StaticBody3D:
	var b: StaticBody3D = StaticBody3D.new()
	b.position = pos
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	b.add_child(mi)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	b.add_child(cs)
	parent.add_child(b)
	return b


func cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, m: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


## Thanh nối hai điểm (dây điện)
func beam(parent: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = a.distance_to(b)
	cm.radial_segments = 4
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = m
	parent.add_child(mi)
	mi.global_position = (a + b) / 2.0
	var dir: Vector3 = (b - a).normalized()
	var up: Vector3 = Vector3.UP
	if absf(dir.dot(up)) > 0.99:
		up = Vector3.FORWARD
	mi.global_transform.basis = Basis.looking_at(dir, up) * Basis(Vector3.RIGHT, PI / 2.0)


func text3d(parent: Node3D, txt: String, pos: Vector3, size: float, col: Color, outline: Color = Color(0, 0, 0, 0.6)) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = txt
	l.font_size = 96
	l.pixel_size = size / 96.0
	l.font = Settings.font(700)       # chữ biển hiệu: đậm
	l.modulate = col
	l.outline_modulate = outline
	l.outline_size = 8
	l.position = pos
	l.double_sided = false
	parent.add_child(l)
	return l


# ====================================================================== nền phố

const SIDEWALK_ALBEDO: String = "res://textures/via_he/via_he_albedo.jpg"
const SIDEWALK_NORMAL: String = "res://textures/via_he/via_he_normal.png"
const SIDEWALK_ROUGH: String = "res://textures/via_he/via_he_rough.png"
const SIDEWALK_HEIGHT: String = "res://textures/via_he/via_he_height.png"
const SIDEWALK_REPEAT_M: float = 2.4  # 8 viên x 30 cm
const SIDEWALK_PARALLAX: float = 1.2  # độ sâu parallax (càng lớn kẽ/ô vuông càng lõm)


## Vật liệu mặt đất (gạch vỉa hè, nhựa đường, bó vỉa): [vật liệu, độ nhám khi ướt] để thời tiết làm ướt khi mưa.
var mat_mat_dat: Array = []


func build_ground(size: Vector3, roads: Array, holes: Array = []) -> void:
	var tile: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(SIDEWALK_ALBEDO):
		# gạch bát giác + ô vuông kiểu vỉa hè Hà Nội (textures/via_he, tạo bằng tools/tao_gach_via_he.py)
		tile.albedo_texture = load(SIDEWALK_ALBEDO)
		tile.albedo_color = Color(0.84, 0.84, 0.84)  # giảm chói dưới nắng
		if ResourceLoader.exists(SIDEWALK_NORMAL):
			tile.normal_enabled = true
			tile.normal_texture = load(SIDEWALK_NORMAL)
			tile.normal_scale = 1.4
		if ResourceLoader.exists(SIDEWALK_ROUGH):
			tile.roughness_texture = load(SIDEWALK_ROUGH)
			tile.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		tile.roughness = 1.0
		tile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		# bản cho gạch 3D quanh hố: chiếu texture theo toạ độ thế giới (khớp với lưới UV của mặt vỉa hè)
		var tri: StandardMaterial3D = tile.duplicate()
		tri.uv1_triplanar = true
		tri.uv1_world_triplanar = true
		tri.uv1_scale = Vector3.ONE / SIDEWALK_REPEAT_M
		sidewalk_mat = tri
		# độ cao: bát giác nhô hơn ô vuông, kẽ cát lõm (parallax)
		if ResourceLoader.exists(SIDEWALK_HEIGHT):
			tile.heightmap_enabled = true
			tile.heightmap_texture = load(SIDEWALK_HEIGHT)
			tile.heightmap_scale = SIDEWALK_PARALLAX
			tile.heightmap_deep_parallax = true
			tile.heightmap_min_layers = 8
			tile.heightmap_max_layers = 24
	else:
		tile.albedo_texture = tile_tex
		tile.uv1_triplanar = true
		tile.uv1_world_triplanar = true
		tile.uv1_scale = Vector3.ONE / 1.2
		tile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		tile.roughness = 0.95
	# lòng đường: các ô chữ nhật không chồng lên nhau (trước đây mỗi tuyến một tấm, chỗ giao nhau chồng lên nhau)
	var full: Rect2 = Rect2(-size.x / 2.0, -size.z / 2.0, size.x, size.z)
	var road_rs: Array = []
	for r in roads:
		var c: Vector3 = r["center"]
		var sz: Vector3 = r["size"]
		road_rs.append(Rect2(c.x - sz.x / 2.0, c.z - sz.z / 2.0, sz.x, sz.z))
	var duong: Array = hop_nhat(road_rs)
	road_rects = duong
	# dốc bê tông nối mặt đường lên vỉa hè: dải rộng DOC_W dọc mọi mép đường giáp vỉa hè
	doc_via = _tinh_doc(duong, full)
	var cat_nen: Array = duong.duplicate()
	for d in doc_via:
		cat_nen.append(d["rect"])
	var nen: Array = tru_hcn(full, cat_nen)    # phần còn lại: vỉa hè, khe nhà, sân (cao bằng mặt gạch)
	# va chạm: nền cát dưới lớp gạch (y = -6 cm) ở phần vỉa hè; lòng đường thấp hơn vỉa hè ROAD_Y; dốc: khối nêm
	var gb: StaticBody3D = StaticBody3D.new()
	for r in nen:
		_hop_nen(gb, r, -TILE_T)
	for r in duong:
		_hop_nen(gb, r, ROAD_Y)
	for d in doc_via:
		_nem_va_cham(gb, d)
	add_child(gb)
	# lớp cát nền bên dưới gạch (lộ ra ở chỗ gạch bong); không phủ lên lòng đường và dốc
	var sand: Material = _sand_mat()
	for r in nen:
		deco(self, Vector3(r.size.x, 0.9, r.size.y), Vector3(r.get_center().x, -TILE_T - 0.45, r.get_center().y), sand)
	# lớp gạch dày 6 cm, chừa các ô hố, lòng đường và dải dốc
	if sidewalk_mat == null:
		sidewalk_mat = tile
	var cat: Array = holes.duplicate()
	for r in cat_nen:
		cat.append({"rect": r})
	_build_slabs(size, cat, tile)
	mat_mat_dat.append([tile, 0.3])
	if sidewalk_mat != tile:
		mat_mat_dat.append([sidewalk_mat, 0.3])
	_dung_mat_duong(duong, road_rs)


const DOC_W: float = 0.45       # bề rộng dải dốc từ mép đường lên mặt vỉa hè (dốc ~18°, đi bộ / dắt xe lên được)
var doc_via: Array = []         # [{"p0", "p1" (Vector2 mép đường), "n" (hướng vào vỉa hè), "rect"}]


## Độ cao mặt đất tại (x, z): lòng đường ROAD_Y, trên dải dốc nội suy từ mép đường lên 0, còn lại 0 (mặt gạch).
func cao_mat_dat(x: float, z: float) -> float:
	var q: Vector2 = Vector2(x, z)
	var h: float = INF
	for d in doc_via:
		if (d["rect"] as Rect2).has_point(q):
			h = minf(h, _doc_cao(d, q))
	if h < INF:
		return h
	for r in road_rects:
		if (r as Rect2).has_point(q):
			return ROAD_Y
	return 0.0


func _doc_cao(d: Dictionary, q: Vector2) -> float:
	var k: float = clampf((q - (d["p0"] as Vector2)).dot(d["n"]) / DOC_W, 0.0, 1.0)
	return lerpf(ROAD_Y, 0.0, k)


## Mép đường giáp vỉa hè, tính chính xác theo khoảng (không lấy mẫu): mỗi cạnh của các ô lòng đường trừ đi phần
## giáp ô lòng đường khác và phần nằm ngoài khu phố.
func _tinh_doc(duong: Array, full: Rect2) -> Array:
	var out: Array = []
	for r in duong:
		var rr: Rect2 = r
		var canh: Array = [
			[Vector2(rr.position.x, rr.position.y), Vector2(rr.end.x, rr.position.y), Vector2(0, -1)],
			[Vector2(rr.position.x, rr.end.y), Vector2(rr.end.x, rr.end.y), Vector2(0, 1)],
			[Vector2(rr.position.x, rr.position.y), Vector2(rr.position.x, rr.end.y), Vector2(-1, 0)],
			[Vector2(rr.end.x, rr.position.y), Vector2(rr.end.x, rr.end.y), Vector2(1, 0)],
		]
		for e in canh:
			var a: Vector2 = e[0]
			var b: Vector2 = e[1]
			var n: Vector2 = e[2]
			var ngang: bool = absf(n.y) > 0.5          # cạnh song song trục x
			var o: Vector2 = a + n * 0.02             # đường lấy phía ngoài cạnh
			var s0: float = a.x if ngang else a.y
			var s1: float = b.x if ngang else b.y
			var che: Array = []                         # các khoảng bị ô lòng đường khác phủ
			var dong: float = o.y if ngang else o.x
			if (ngang and (dong < full.position.y or dong > full.end.y)) or (not ngang and (dong < full.position.x or dong > full.end.x)):
				continue
			for r2 in duong:
				var q: Rect2 = r2
				if ngang and dong > q.position.y and dong < q.end.y:
					che.append(Vector2(maxf(s0, q.position.x), minf(s1, q.end.x)))
				elif not ngang and dong > q.position.x and dong < q.end.x:
					che.append(Vector2(maxf(s0, q.position.y), minf(s1, q.end.y)))
			che.sort_custom(func(u: Vector2, v: Vector2) -> bool: return u.x < v.x)
			var cur: float = s0
			var khoang: Array = []
			for c in che:
				if c.y <= c.x:
					continue
				if c.x > cur + 0.001:
					khoang.append(Vector2(cur, c.x))
				cur = maxf(cur, c.y)
			if s1 > cur + 0.001:
				khoang.append(Vector2(cur, s1))
			for k in khoang:
				var p0: Vector2 = Vector2(k.x, a.y) if ngang else Vector2(a.x, k.x)
				var p1: Vector2 = Vector2(k.y, a.y) if ngang else Vector2(a.x, k.y)
				var c0: Vector2 = p0
				var c1: Vector2 = p1 + n * DOC_W
				var rect: Rect2 = Rect2(Vector2(minf(c0.x, c1.x), minf(c0.y, c1.y)), (c1 - c0).abs())
				out.append({"p0": p0, "p1": p1, "n": n, "rect": rect.intersection(full)})
	return out


## Khối nêm va chạm cho một dải dốc (đáy sâu 0,4 m để không lọt).
func _nem_va_cham(body: StaticBody3D, d: Dictionary) -> void:
	var p0: Vector2 = d["p0"]
	var p1: Vector2 = d["p1"]
	var n: Vector2 = d["n"]
	var day: float = ROAD_Y - 0.4
	var pts: PackedVector3Array = PackedVector3Array()
	for p in [p0, p1]:
		var q: Vector2 = p + n * DOC_W
		pts.append(Vector3(p.x, ROAD_Y, p.y))
		pts.append(Vector3(q.x, 0.0, q.y))
		pts.append(Vector3(p.x, day, p.y))
		pts.append(Vector3(q.x, day, q.y))
	var sh: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
	sh.points = pts
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


## Mặt đường nhựa (thấp hơn vỉa hè), dốc bê tông lên vỉa hè, dải bẩn sát chân dốc, song chắn rác, nắp hố ga.
func _dung_mat_duong(duong: Array, road_rs: Array) -> void:
	var asph: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(DUONG + "nhua_albedo.png"):
		asph.albedo_texture = load(DUONG + "nhua_albedo.png")
		asph.normal_enabled = true
		asph.normal_texture = load(DUONG + "nhua_normal.png")
		asph.normal_scale = 0.8
		asph.roughness_texture = load(DUONG + "nhua_rough.png")
		asph.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	else:
		asph.albedo_texture = asphalt_tex
	asph.roughness = 1.0
	asph.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat_mat_dat.append([asph, 0.12])
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in duong:
		var a: Vector3 = Vector3(r.position.x, ROAD_Y, r.position.y)
		var b: Vector3 = Vector3(r.end.x, ROAD_Y, r.end.y)
		_quad(st, [a, Vector3(b.x, ROAD_Y, a.z), b, Vector3(a.x, ROAD_Y, b.z)], Vector3.UP, 1.0 / NHUA_LAP_M)
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = asph
	add_child(mi)
	# dốc bê tông
	var bv: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(DUONG + "bo_via_albedo.png"):
		bv.albedo_texture = load(DUONG + "bo_via_albedo.png")
		bv.normal_enabled = true
		bv.normal_texture = load(DUONG + "bo_via_normal.png")
		bv.uv1_triplanar = true
		bv.uv1_world_triplanar = true
		bv.uv1_scale = Vector3(0.5, 2.0, 0.5)
	else:
		bv.albedo_color = Color(0.62, 0.6, 0.58)
	bv.roughness = 0.9
	mat_mat_dat.append([bv, 0.35])
	var bst: SurfaceTool = SurfaceTool.new()
	bst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for idx in doc_via.size():
		_luoi_doc(bst, idx)
	bst.generate_normals()
	var bmi: MeshInstance3D = MeshInstance3D.new()
	bmi.mesh = bst.commit()
	bmi.material_override = bv
	add_child(bmi)
	# dải bẩn sát chân dốc
	var ban: StandardMaterial3D = StandardMaterial3D.new()
	ban.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ban.albedo_texture = load(DUONG + "ban_mep.png") if ResourceLoader.exists(DUONG + "ban_mep.png") else null
	ban.roughness = 0.95
	ban.cull_mode = BaseMaterial3D.CULL_DISABLED
	var dst: SurfaceTool = SurfaceTool.new()
	dst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in doc_via:
		_dai_ban(dst, d["p0"], d["p1"], -(d["n"] as Vector2))
	var dmi: MeshInstance3D = MeshInstance3D.new()
	dmi.mesh = dst.commit()
	dmi.material_override = ban
	dmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dmi)
	_dung_cong(road_rs)


## Lưới mặt dốc của dải idx: độ cao lấy theo cao_mat_dat (chỗ hai dải gặp nhau ở góc phố lấy mặt thấp hơn nên
## nối liền); ô nào đã thuộc dải trước thì bỏ (không vẽ chồng). Hai đầu dải có mặt bịt đứng.
func _luoi_doc(st: SurfaceTool, idx: int) -> void:
	var d: Dictionary = doc_via[idx]
	var p0: Vector2 = d["p0"]
	var p1: Vector2 = d["p1"]
	var n: Vector2 = d["n"]
	var dai: float = p0.distance_to(p1)
	var nu: int = maxi(1, int(ceil(dai / 0.5)))
	var nv: int = 4
	var diem: Callable = func(u: float, v: float) -> Vector3:
		var q: Vector2 = p0.lerp(p1, u) + n * (DOC_W * v)
		return Vector3(q.x, cao_mat_dat(q.x, q.y), q.y)
	for i in nu:
		for j in nv:
			var u0: float = float(i) / float(nu)
			var u1: float = float(i + 1) / float(nu)
			var v0: float = float(j) / float(nv)
			var v1: float = float(j + 1) / float(nv)
			var tam: Vector2 = p0.lerp(p1, (u0 + u1) / 2.0) + n * (DOC_W * (v0 + v1) / 2.0)
			var trung: bool = false
			for k in idx:
				if (doc_via[k]["rect"] as Rect2).has_point(tam):
					trung = true
					break
			if trung:
				continue
			var a: Vector3 = diem.call(u0, v0)
			var b: Vector3 = diem.call(u1, v0)
			var c: Vector3 = diem.call(u1, v1)
			var e: Vector3 = diem.call(u0, v1)
			var tri: Array = [a, b, c, a, c, e] if (b - a).cross(c - a).y < 0.0 else [a, c, b, a, e, c]
			for v in tri:
				st.add_vertex(v)
	# mặt bịt hai đầu: từ mép trên của dốc xuống tới mặt đường
	for u in [0.0, 1.0]:
		for j in nv:
			var v0: float = float(j) / float(nv)
			var v1: float = float(j + 1) / float(nv)
			var t0: Vector3 = diem.call(u, v0)
			var t1: Vector3 = diem.call(u, v1)
			if t0.y <= ROAD_Y + 0.002 and t1.y <= ROAD_Y + 0.002:
				continue
			var b0: Vector3 = Vector3(t0.x, ROAD_Y - 0.02, t0.z)
			var b1: Vector3 = Vector3(t1.x, ROAD_Y - 0.02, t1.z)
			for v in [t0, t1, b1, t0, b1, b0, t0, b1, t1, t0, b0, b1]:   # hai mặt (không biết trước hướng nhìn)
				st.add_vertex(v)


## Song chắn rác bằng gang sát chân dốc (~16 m một cái) và nắp hố ga tròn giữa lòng đường (~22 m một cái).
func _dung_cong(road_rs: Array) -> void:
	var gang: StandardMaterial3D = StandardMaterial3D.new()
	gang.albedo_color = Color(0.14, 0.115, 0.095)   # gang cũ hơi gỉ, ít phản chiếu trời
	gang.metallic = 0.3
	gang.roughness = 0.7
	mat_mat_dat.append([gang, 0.25])
	var ho: StandardMaterial3D = StandardMaterial3D.new()
	ho.albedo_color = Color(0.015, 0.013, 0.012)
	ho.roughness = 1.0
	var vien: StandardMaterial3D = StandardMaterial3D.new()
	vien.albedo_color = Color(0.5, 0.49, 0.47)
	vien.roughness = 0.9
	mat_mat_dat.append([vien, 0.3])
	var sg: SurfaceTool = SurfaceTool.new()
	sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sh: SurfaceTool = SurfaceTool.new()
	sh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sv: SurfaceTool = SurfaceTool.new()
	sv.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in doc_via:
		var p0: Vector2 = d["p0"]
		var p1: Vector2 = d["p1"]
		var n: Vector2 = d["n"]
		var dai: float = p0.distance_to(p1)
		var k: int = int(floor(dai / 16.0))
		var dc: Vector2 = (p1 - p0).normalized()
		for i in k:
			var c: Vector2 = p0.lerp(p1, (float(i) + 0.5) / float(k)) - n * 0.24
			# trục cục bộ: dọc mép (dc, dài 0,9 m) và ngang (n, rộng 0,42 m)
			var y: float = ROAD_Y
			_hop_st(sv, c, dc, n, 0.98, 0.5, y - 0.02, y + 0.006)                      # viền bê tông quanh hố
			_hop_st(sh, c, dc, n, 0.86, 0.38, y - 0.02, y + 0.0075)                    # lòng hố tối
			_hop_st(sg, c + dc * 0.0, dc, n, 0.88, 0.03, y, y + 0.018, 0.2)             # khung gang 4 cạnh
			_hop_st(sg, c, dc, n, 0.03, 0.42, y, y + 0.018, 0.0, 0.43)
			_hop_st(sg, c, dc, n, 0.03, 0.42, y, y + 0.018, 0.0, -0.43)
			_hop_st(sg, c, dc, n, 0.88, 0.03, y, y + 0.018, -0.2)
			for b in 11:                                                               # thanh gang ngang hố
				var o: float = -0.36 + float(b) * 0.072
				_hop_st(sg, c, dc, n, 0.022, 0.38, y, y + 0.016, 0.0, o)
	var nap: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(DUONG + "nap_ho_ga.png"):
		nap.albedo_texture = load(DUONG + "nap_ho_ga.png")
		nap.normal_enabled = true
		nap.normal_texture = load(DUONG + "nap_ho_ga_normal.png")
		nap.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		nap.alpha_scissor_threshold = 0.5
	nap.metallic = 0.5
	nap.roughness = 0.5
	mat_mat_dat.append([nap, 0.2])
	for r in road_rs:
		var rr: Rect2 = r
		var doc: bool = rr.size.y > rr.size.x
		var dai2: float = maxf(rr.size.x, rr.size.y)
		var k2: int = int(floor(dai2 / 22.0))
		for i in k2:
			var t: float = (float(i) + 0.5) / float(k2)
			var c2: Vector2 = Vector2(rr.get_center().x + 0.7, rr.position.y + rr.size.y * t) if doc else Vector2(rr.position.x + rr.size.x * t, rr.get_center().y + 0.7)
			var pm: PlaneMesh = PlaneMesh.new()
			pm.size = Vector2(0.78, 0.78)
			var m: MeshInstance3D = MeshInstance3D.new()
			m.mesh = pm
			m.material_override = nap
			m.position = Vector3(c2.x, ROAD_Y + 0.004, c2.y)
			m.rotation.y = float(i) * 1.3
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(m)
	for e in [[sg, gang], [sh, ho], [sv, vien]]:
		(e[0] as SurfaceTool).generate_normals()
		var mm: MeshInstance3D = MeshInstance3D.new()
		mm.mesh = (e[0] as SurfaceTool).commit()
		mm.material_override = e[1]
		add_child(mm)


## Hộp (6 mặt) vào SurfaceTool, trục cục bộ: u dọc dc (dài lu), v dọc n (rộng lv), tâm c + dc*ou + n*ov.
func _hop_st(st: SurfaceTool, c: Vector2, dc: Vector2, n: Vector2, lu: float, lv: float, y0: float, y1: float, ov: float = 0.0, ou: float = 0.0) -> void:
	var o: Vector2 = c + dc * ou + n * ov
	var hu: Vector2 = dc * (lu / 2.0)
	var hv: Vector2 = n * (lv / 2.0)
	var g: Array = [o - hu - hv, o + hu - hv, o + hu + hv, o - hu + hv]
	var bot: Array = []
	var top: Array = []
	for q in g:
		bot.append(Vector3(q.x, y0, q.y))
		top.append(Vector3(q.x, y1, q.y))
	var mats: Array = [[top[0], top[1], top[2], top[3]], [bot[3], bot[2], bot[1], bot[0]]]
	for k in 4:
		var k2: int = (k + 1) % 4
		mats.append([bot[k], bot[k2], top[k2], top[k]])
	var tam: Vector3 = Vector3(o.x, (y0 + y1) / 2.0, o.y)
	for f in mats:
		var a: Vector3 = f[0]
		var b: Vector3 = f[1]
		var cc: Vector3 = f[2]
		var dd: Vector3 = f[3]
		var nn: Vector3 = (b - a).cross(cc - a)
		var ra: Vector3 = (a + cc) / 2.0 - tam
		var tri: Array = [a, b, cc, a, cc, dd] if nn.dot(ra) < 0.0 else [a, cc, b, a, dd, cc]
		for v in tri:
			st.add_vertex(v)


## Dải bẩn trên mặt đường sát chân bó vỉa (đất cát, nước đọng), rộng ~0,45 m.
func _dai_ban(st: SurfaceTool, p0: Vector2, p1: Vector2, n: Vector2) -> void:
	var y: float = ROAD_Y + 0.003
	var w: float = 0.45
	var len: float = p0.distance_to(p1)
	var a: Vector3 = Vector3(p0.x, y, p0.y)
	var b: Vector3 = Vector3(p1.x, y, p1.y)
	var c: Vector3 = Vector3(p1.x + n.x * w, y, p1.y + n.y * w)
	var e: Vector3 = Vector3(p0.x + n.x * w, y, p0.y + n.y * w)
	var u0: float = (p0.x + p0.y) / 4.0
	var u1: float = u0 + len / 4.0
	var vs: Array = [[a, Vector2(u0, 0)], [b, Vector2(u1, 0)], [c, Vector2(u1, 1)], [a, Vector2(u0, 0)], [c, Vector2(u1, 1)], [e, Vector2(u0, 1)]]
	for v in vs:
		st.set_normal(Vector3.UP)
		st.set_uv(v[1])
		st.add_vertex(v[0])


func _hop_nen(body: StaticBody3D, r: Rect2, top: float) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(r.size.x, 1.0, r.size.y)
	cs.shape = bs
	cs.position = Vector3(r.get_center().x, top - 0.5, r.get_center().y)
	body.add_child(cs)


## Hợp các hình chữ nhật thành các hình chữ nhật rời nhau (quét theo trục x, gộp khoảng theo z).
static func hop_nhat(rs: Array) -> Array:
	var xs: Array = []
	for r in rs:
		xs.append((r as Rect2).position.x)
		xs.append((r as Rect2).end.x)
	xs.sort()
	var out: Array = []
	var dang: Dictionary = {}   # khoảng z đang mở -> Rect2 đang kéo dài theo x
	for i in xs.size() - 1:
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		if xb - xa < 0.0001:
			continue
		var khoang: Array = []
		for r in rs:
			var rr: Rect2 = r
			if rr.position.x < xb - 0.0001 and rr.end.x > xa + 0.0001:
				khoang.append(Vector2(rr.position.y, rr.end.y))
		khoang.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var gop: Array = []
		for k in khoang:
			if not gop.is_empty() and k.x <= (gop[-1] as Vector2).y + 0.0001:
				gop[-1] = Vector2((gop[-1] as Vector2).x, maxf((gop[-1] as Vector2).y, k.y))
			else:
				gop.append(k)
		var moi: Dictionary = {}
		for g in gop:
			var key: String = "%.4f_%.4f" % [g.x, g.y]
			if dang.has(key):
				var rr2: Rect2 = dang[key]
				rr2.size.x = xb - rr2.position.x
				moi[key] = rr2
			else:
				moi[key] = Rect2(xa, g.x, xb - xa, g.y - g.x)
		for key in dang:
			if not moi.has(key):
				out.append(dang[key])
		dang = moi
	for key in dang:
		out.append(dang[key])
	return out


## full trừ đi các hình chữ nhật cuts -> các hình chữ nhật rời nhau.
static func tru_hcn(full: Rect2, cuts: Array) -> Array:
	var xs: Array = [full.position.x, full.end.x]
	for c in cuts:
		xs.append(clampf((c as Rect2).position.x, full.position.x, full.end.x))
		xs.append(clampf((c as Rect2).end.x, full.position.x, full.end.x))
	xs.sort()
	var out: Array = []
	for i in xs.size() - 1:
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		if xb - xa < 0.0001:
			continue
		var khoang: Array = []
		for c in cuts:
			var cr: Rect2 = c
			if cr.position.x < xb - 0.0001 and cr.end.x > xa + 0.0001:
				khoang.append(Vector2(cr.position.y, cr.end.y))
		khoang.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var cur: float = full.position.y
		for k in khoang:
			if k.x > cur + 0.0001:
				out.append(Rect2(xa, cur, xb - xa, k.x - cur))
			cur = maxf(cur, k.y)
		if full.end.y > cur + 0.0001:
			out.append(Rect2(xa, cur, xb - xa, full.end.y - cur))
	return out


# ====================================================================== dãy nhà ống

## Dựng một dãy nhà ống lấp đầy ô (center, frontage dài L, sâu D), mặt tiền quay theo yaw.
## spec: {"kind", "sign", "floors"}. Trả về thông tin cửa của căn chính (nếu có).
## Danh sách từng căn nhà đã dựng (cho bản đồ / kế hoạch): tâm mặt tiền, bề ngang, sâu, số tầng, kiểu mặt tiền, biển
var nha_list: Array = []


var _root_cuoi: Node3D = null
var _st_nha: Array = []   # trạng thái rng lúc bắt đầu dựng từng căn của dãy vừa dựng


## spec["gop"] = [i, i + 1]: gộp hai căn liền nhau thành một căn rộng (quán cơm A5+A6, quán phở A2+A3).
## Để không xáo trộn các căn khác trên phố (mọi căn dùng chung rng theo thứ tự), dựng thử dãy gốc (spec["goc"])
## rồi bỏ đi, chỉ để rng chạy đúng như cũ; dãy đã gộp dựng bằng rng từ cùng trạng thái đầu.
func build_block(center: Vector3, L: float, D: float, yaw: float, spec: Dictionary) -> Dictionary:
	if spec.has("gop"):
		var st0: int = rng.state
		var co: Array = [window_mats.size(), sign_mats.size(), nha_list.size(), bike_spots.size()]
		build_block(center, L, D, yaw, spec.get("goc", {}))
		var st1: int = rng.state
		var st_goc: Array = _st_nha.duplicate()
		var gi: int = int(spec["gop"][0])
		st_goc.remove_at(gi + 1)   # căn gộp dùng trạng thái của căn đầu cặp
		_root_cuoi.free()
		window_mats.resize(co[0])
		sign_mats.resize(co[1])
		nha_list.resize(co[2])
		bike_spots.resize(co[3])
		rng.state = st0
		var spec2: Dictionary = spec.duplicate()
		spec2.erase("goc")
		spec2["_st"] = st_goc
		var kq: Dictionary = _build_block(center, L, D, yaw, spec2)
		rng.state = st1
		return kq
	return _build_block(center, L, D, yaw, spec)


func _build_block(center: Vector3, L: float, D: float, yaw: float, spec: Dictionary) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.position = center
	root.rotation = Vector3(0, yaw, 0)
	add_child(root)
	_root_cuoi = root
	var n: int = maxi(1, int(round(L / 4.6)))
	var widths: Array = []
	var total: float = 0.0
	for i in n:
		var wv: float = rng.randf_range(0.85, 1.15)
		widths.append(wv)
		total += wv
	for i in n:
		widths[i] = float(widths[i]) / total * L
	if spec.has("gop"):
		var gi: int = int(spec["gop"][0])
		widths[gi] = float(widths[gi]) + float(widths[gi + 1])
		widths.remove_at(gi + 1)
		n -= 1
	var kind: String = str(spec.get("kind", ""))
	var main_i: int = clampi(int(spec.get("main_i", n / 2)), 0, n - 1)
	# căn bên trái căn chính (nhìn từ phố) dựng bằng model riêng có bề ngang cố định
	var trai_i: int = main_i - 1 if spec.has("trai_model") and main_i >= 1 and ResourceLoader.exists(str(spec["trai_model"])) else -1
	# căn chính dựng bằng model riêng (nhà cấp 4 nhân vật thuê) cũng có bề ngang cố định
	var main_m: bool = kind != "" and spec.has("main_model") and ResourceLoader.exists(str(spec["main_model"]))
	var co_dinh: Dictionary = {}
	if trai_i >= 0:
		co_dinh[trai_i] = float(spec.get("trai_rong", 4.2))
	if main_m:
		co_dinh[main_i] = float(spec.get("main_rong", 4.0))
	# căn bên phải căn chính (nhìn từ phố): nhà hàng xóm dựng sẵn, chỉ để nhìn
	var phai_i: int = main_i + 1 if spec.has("phai_model") and main_i + 1 < n and ResourceLoader.exists(str(spec["phai_model"])) else -1
	if phai_i >= 0:
		co_dinh[phai_i] = float(spec.get("phai_rong", 4.1))
	if not co_dinh.is_empty():
		var con: float = 0.0
		var rong_cd: float = 0.0
		for i in n:
			if co_dinh.has(i):
				rong_cd += float(co_dinh[i])
			else:
				con += float(widths[i])
		for i in n:
			widths[i] = float(co_dinh[i]) if co_dinh.has(i) else float(widths[i]) / maxf(con, 0.001) * (L - rong_cd)
	var x: float = -L / 2.0
	var result: Dictionary = {}
	var result_trai: Dictionary = {}
	_st_nha.clear()
	for i in n:
		if spec.has("_st"):
			rng.state = int(spec["_st"][i])   # dãy đã gộp: mỗi căn bốc ngẫu nhiên y như căn tương ứng của dãy gốc
		_st_nha.append(rng.state)
		var hw: float = widths[i]
		var cx: float = x + hw / 2.0
		x += hw
		var is_main: bool = kind != "" and i == main_i
		var floors: int = rng.randi_range(2, 4)
		if is_main and spec.has("floors"):
			floors = int(spec["floors"])
		var opts: Dictionary = {}
		if is_main:
			opts = spec.duplicate()
		else:
			var r: float = rng.randf()
			if r < 0.35:
				opts = {"front": "shop", "sign": str(SHOP_SIGNS[rng.randi_range(0, SHOP_SIGNS.size() - 1)])}
			elif r < 0.75:
				opts = {"front": "shutter"}
			else:
				opts = {"front": "gate"}
		var ghi: Dictionary = {"tam": root.to_global(Vector3(cx, 0, 0)), "mat": root.to_global(Vector3(cx, 0, D / 2.0)), "rong": hw, "sau": D,
			"tang": floors, "kind": kind if is_main else "", "front": str(opts.get("front", "")), "sign": str(opts.get("sign", "")), "yaw": yaw}
		if i == trai_i:
			ghi["model"] = str(spec["trai_model"]).get_file()
		elif i == phai_i:
			ghi["model"] = str(spec["phai_model"]).get_file()
		elif is_main and main_m:
			ghi["model"] = str(spec["main_model"]).get_file()
		nha_list.append(ghi)
		if i == trai_i:
			result_trai = _nha_model(root, str(spec["trai_model"]), cx, hw, D)
			continue
		if i == phai_i:
			_nha_ben_model(root, str(spec["phai_model"]), cx, hw, D)
			continue
		if is_main and main_m:
			if str(spec.get("main_kieu", "")) == "photo":
				result = _quan_photo_model(root, str(spec["main_model"]), cx, hw, D)
			else:
				result = _nha_tro_model(root, str(spec["main_model"]), cx, hw, D)
			continue
		var info: Dictionary = _tube_house(root, cx, hw, D, floors, opts)
		if is_main:
			result = info
		elif rng.randf() < 0.3:
			bike_spots.append({"pos": root.to_global(Vector3(cx + rng.randf_range(-0.8, 0.8), 0, D / 2.0 + 1.3)), "yaw": yaw_of(root) + rng.randf_range(-0.25, 0.25)})
	if not result_trai.is_empty() and not result.is_empty():
		result["trai"] = result_trai
	return result


## Đặt một ngôi nhà dựng sẵn trong Blender (mặt tiền ở z = 0 quay về +Z, thân kéo về -Z) vào ô (cx, rộng hw)
## của dãy nhà: texture theo tên vật liệu, va chạm khối thân (mặt trước lùi sau cửa xếp).
func _nha_model(root: Node3D, path: String, cx: float, hw: float, D: float) -> Dictionary:
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = Vector3(cx, 0, D / 2.0)
	root.add_child(n)
	_nha_fix(n)
	var f: float = D / 2.0
	# Vào được trong nhà (tools/blender/nha_chu_tro.py): phòng khách sâu 6,4 m, cầu thang bên phải lên chiếu
	# nghỉ tầng 2 (cửa phòng ngủ của bà). Va chạm theo toạ độ Blender [x0, x1, y0, y1, z0, z1].
	var HWN: float = 2.1        # nửa bề ngang nhà
	var XIN: float = 1.75       # mặt trong tường hồi
	var IN: float = 6.4         # tường sau phòng khách
	var ZS: float = 3.5         # sàn tầng 2
	var X0: float = 0.85        # mép trái cầu thang
	var YC0: float = 3.25       # vách trước giếng cầu thang (mép lỗ trần)
	var YC1: float = 7.85       # vách sau chiếu nghỉ (cửa phòng ngủ)
	var khoi: Array = [
		[-HWN, -XIN, -0.05, 12.8, 0.0, 12.6],                 # tường + trụ trái
		[XIN, HWN, -0.05, 12.8, 0.0, 12.6],                   # tường + trụ phải
		# tường sau phòng khách, chừa ô cửa bếp x 0,05..0,85 (cao 2,3 m); cánh cửa bếp có va chạm riêng (main.gd)
		[-XIN, 0.05, IN, IN + 0.2, 0.0, ZS - 0.1],
		[0.85, XIN, IN, IN + 0.2, 0.0, ZS - 0.1],
		[0.05, 0.85, IN, IN + 0.2, 2.3, ZS - 0.1],
		# bếp (y IN+0,2 .. 10): tường sau bếp + phần sau nhà, bệ bếp dọc tường trái, bàn ăn, hai ghế, kệ, thùng rác
		[-XIN, XIN, 10.0, 12.8, 0.0, ZS - 0.1],
		[-XIN, XIN, IN, 10.0, 3.34, ZS - 0.1],
		[-XIN, -XIN + 0.66, IN + 0.45, 10.0, 0.0, 0.93],
		[-0.03, 0.73, 8.27, 9.03, 0.0, 0.8],
		[0.14, 0.56, 7.84, 8.26, 0.0, 0.98],
		[0.14, 0.56, 9.04, 9.46, 0.0, 0.98],
		[1.0, XIN, 6.72, 7.58, 0.0, 1.25],
		[-0.9, -0.6, 9.6, 9.9, 0.0, 0.45],
		[-XIN, X0 - 0.05, 0.0, 12.8, ZS - 0.1, 12.6],         # tầng trên, bên trái giếng cầu thang
		[X0 - 0.05, XIN, 0.0, YC0, ZS - 0.1, 12.6],           # tầng trên, phía trước giếng
		[X0 - 0.05, XIN, YC1, 12.8, ZS - 0.1, 12.6],          # sau chiếu nghỉ (cửa phòng ngủ: không vào được)
		[X0 - 0.05, XIN, YC0, YC1, ZS + 3.05, 12.6],          # trần giếng cầu thang
		[X0, XIN, IN - 0.02, YC1, ZS - 0.12, ZS],             # sàn chiếu nghỉ
		[-1.8, -0.33, 0.27, 0.39, 0.0, 3.0],                  # cửa xếp đang mở (gập bên trái)
		[-XIN, -XIN + 0.5, 0.53, 0.97, 0.0, 0.66],            # bàn thờ thần tài
		[-1.05, -0.15, IN - 0.45, IN, 0.0, 1.3],              # tủ tivi + tivi CRT sát tường ngăn bếp
		[-1.72, -0.18, 2.75, 3.35, 0.0, 1.1],                 # trường kỷ đặt ngang, nhìn vào tivi
		[-1.47, -0.43, 3.88, 4.52, 0.0, 0.5],                 # bàn trà
		[-XIN, -XIN + 0.6, 5.3, 5.9, 0.0, 1.5],               # tủ lạnh
		# gầm cầu thang (thấp hơn mặt dốc): không chui vào được
		[X0, XIN, 3.0, 4.0, 0.0, 0.4],
		[X0, XIN, 4.0, 5.0, 0.0, 1.25],
		[X0, XIN, 5.0, IN, 0.0, 2.1],
	]
	for k in khoi:
		_hop_va_cham(root, cx, f, k)
	# mặt dốc cầu thang (đi lên mượt thay vì từng bậc) + tay vịn bên trái từ bậc thứ 3
	var ya: float = 2.36
	var yb: float = IN
	_doc(root, cx, f, X0, XIN, ya, 0.0, yb + 0.02, ZS, 0.12, 0.0)
	var yv: float = 2.55 + 2.0 * (IN - 2.55) / 20.0 + 0.05
	var zv: float = (yv - ya) * ZS / (yb - ya)
	_doc(root, cx, f, X0 - 0.06, X0 + 0.02, yv, zv, yb, ZS, 1.15, 0.0)
	# cửa xếp khi đóng (20h - 6h): bật / tắt theo giờ
	var cua: StaticBody3D = _hop_va_cham(root, cx, f, [-1.8, 1.8, 0.27, 0.39, 0.0, 3.0])
	# biển hộp đèn đứng trước cửa (tools/blender/nha_chu_tro.py: tâm (1,32; -1,6), rộng 0,64 theo trục Y Blender)
	var bb: StaticBody3D = StaticBody3D.new()
	var bc: CollisionShape3D = CollisionShape3D.new()
	var bx: BoxShape3D = BoxShape3D.new()
	bx.size = Vector3(0.55, 1.4, 0.7)
	bc.shape = bx
	bc.position = Vector3(cx + 1.32, 0.7, D / 2.0 + 1.6)
	bb.add_child(bc)
	root.add_child(bb)
	# chậu cây hai bên cửa
	for sx in [-1.55, 1.55]:
		var b2: StaticBody3D = StaticBody3D.new()
		var c2: CollisionShape3D = CollisionShape3D.new()
		var cy: CylinderShape3D = CylinderShape3D.new()
		cy.radius = 0.22
		cy.height = 0.5
		c2.shape = cy
		c2.position = Vector3(cx + sx, 0.25, D / 2.0 + 0.35)
		b2.add_child(c2)
		root.add_child(b2)
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	# đèn trong nhà (bật buổi tối khi chưa đóng cửa)
	var den: OmniLight3D = OmniLight3D.new()
	den.position = Vector3(-0.2, 2.9, -2.8)
	den.light_color = Color(1.0, 0.93, 0.8)
	den.light_energy = 1.4
	den.omni_range = 5.5
	den.shadow_enabled = false
	den.visible = false
	n.add_child(den)
	n.set_meta("den", den)
	# đèn chiếu nghỉ tầng 2 (soi cả khe cửa phòng ngủ)
	var den2: OmniLight3D = OmniLight3D.new()
	den2.position = Vector3(1.3, ZS + 2.6, -7.0)
	den2.light_color = Color(1.0, 0.9, 0.75)
	den2.light_energy = 0.7
	den2.omni_range = 4.5
	den2.shadow_enabled = false
	n.add_child(den2)
	n.set_meta("den2", den2)
	# Toạ độ từ tools/blender/nha_chu_tro.py (Blender (x, y, z) -> Godot (x, z, -y)): ghế bà, màn hình tivi
	return {"root": root, "local": Vector3(cx, 0, D / 2.0), "width": hw, "node": n,
		"ghe": Vector3(-0.95, 0.0, -3.1), "tv": Vector3(-0.6, 1.0, -5.92), "cua": Vector3(0.0, 1.3, -0.18),
		"cua_xep": cua, "cx": cx, "f": f, "chan_cau_thang": Vector3(0.45, 0.0, -3.0)}


## Tấm va chạm dốc (mặt dốc cầu thang, tay vịn): từ (y0, z0) đến (y1, z1) theo toạ độ Blender, bề ngang x0..x1;
## day: bề dày tấm (mặt trên nằm đúng trên đường dốc), nang: nâng cả tấm lên trên đường dốc.
func _doc(root: Node3D, cx: float, f: float, x0: float, x1: float, y0: float, z0: float, y1: float, z1: float, day: float, nang: float) -> StaticBody3D:
	var a: Vector3 = Vector3(cx + (x0 + x1) / 2.0, z0, f - y0)
	var b: Vector3 = Vector3(cx + (x0 + x1) / 2.0, z1, f - y1)
	var truc: Vector3 = (b - a).normalized()
	var ox: Vector3 = Vector3.RIGHT
	var oy: Vector3 = truc.cross(ox).normalized()
	if oy.y < 0.0:
		oy = -oy
	var bas: Basis = Basis(ox, oy, ox.cross(oy).normalized())
	var st: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(x1 - x0, day, a.distance_to(b))
	cs.shape = bs
	var tam: Vector3 = (a + b) / 2.0 + oy * (nang + (day / 2.0 if nang > 0.0 else -day / 2.0))
	if day > 0.5:
		tam = (a + b) / 2.0 + oy * (day / 2.0)       # tay vịn: đứng trên đường dốc
	st.transform = Transform3D(bas, tam)
	st.add_child(cs)
	root.add_child(st)
	return st


## Nhà cấp 4 nhân vật chính thuê (tools/blender/nha_tro.py): một tầng, tường chắn mái cao 3,95 m, cửa đi lệch phải.
## Trả về như _tube_house: "door_local" (vùng tương tác cửa), "root", "width".
func _nha_tro_model(root: Node3D, path: String, cx: float, hw: float, D: float) -> Dictionary:
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = Vector3(cx, 0, D / 2.0)
	root.add_child(n)
	_nha_fix(n)
	for node in n.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var f: float = D / 2.0
	var sau: float = 12.8
	# mặt tiền Tripo (tools: nha_tro_tripo.glb): cửa đi bên trái, thùng xốp + ghế nhựa bên trái, xô + chổi bên phải
	# mặt tiền dựng tay nha_tro_mt.glb (tools/blender/nha_tro_mat_tien.py) cùng bố cục với bản Tripo cũ
	var tripo: bool = path.ends_with("_tripo.glb") or path.ends_with("_mt.glb")
	var tu_dung: bool = path.ends_with("_mt.glb")
	var cua_x: float = -0.53 if tripo else 0.6
	# thân nhà, thềm, đồ trước cửa (toạ độ Blender (x, y, z) -> Godot (x, z, -y))
	var khoi: Array = [
		[Vector3(hw, 3.95, sau), Vector3(cx, 3.95 / 2.0, f - sau / 2.0)],
		[Vector3(2.3, 0.15, 0.44), Vector3(cx + 0.35, 0.075, f + 0.22)],
		[Vector3(0.55, 0.42, 0.36), Vector3(cx - 1.0, 0.21, f + 0.28)],
		[Vector3(0.32, 0.45, 0.32), Vector3(cx + 1.55, 0.225, f + 0.45)],
		[Vector3(0.3, 0.32, 0.3), Vector3(cx + 1.85, 0.16, f + 0.22)],
	]
	if tripo:
		khoi = [
			[Vector3(hw, 4.6, sau), Vector3(cx, 2.3, f - sau / 2.0)],
			[Vector3(1.4, 0.15, 0.78 if tu_dung else 0.45), Vector3(cx - 0.545, 0.075, f + (0.06 if tu_dung else 0.225))],      # bậc thềm trước cửa
			[Vector3(0.8, 0.5, 0.45), Vector3(cx - 1.53, 0.25, f + 0.33)] if tu_dung else [Vector3(1.2, 0.5, 0.8), Vector3(cx - 1.32, 0.25, f + 0.4)],   # thùng xốp hành (+ ghế nhựa bản Tripo)
			[Vector3(0.54, 0.5, 0.46), Vector3(cx + 1.15, 0.25, f + 0.23)],         # xô
		]
		if ResourceLoader.exists("res://models/nha/nha_tro_cua.glb"):
			# đi liền mạch vào phòng trọ (main.gd _build_room): bỏ khối thân nhà phía trước, chỉ giữ phần sau phòng
			# (sâu 6,65 m trở vào) và phần mái trên trần phòng (trần cao 3,45 m); tường phòng có va chạm riêng
			khoi[0] = [Vector3(hw, 4.6, sau - 7.15), Vector3(cx, 2.3, f - 7.15 - (sau - 7.15) / 2.0)]
			khoi.append([Vector3(hw, 1.05, 7.15), Vector3(cx, 4.075, f - 3.575)])
	for k in khoi:
		var b: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = k[0]
		cs.shape = bs
		cs.position = k[1]
		b.add_child(cs)
		root.add_child(b)
	# đèn tuýp trên cửa (bật buổi tối)
	var den: OmniLight3D = OmniLight3D.new()
	den.position = Vector3(cua_x, 2.9 if tripo else 2.25, 0.45)
	if tripo and not tu_dung:
		# bóng tuýp trên cửa (mặt tiền Tripo chỉ vẽ trên texture): thêm ống thật, tên vật liệu DenTuyp để main bật sáng buổi tối
		var ong: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.92, 0.035, 0.035)
		var dm: StandardMaterial3D = StandardMaterial3D.new()
		dm.resource_name = "DenTuyp"
		dm.albedo_color = Color(0.62, 0.63, 0.62)
		bm.material = dm
		ong.mesh = bm
		ong.position = Vector3(cua_x - 0.02, 3.1, 0.07)
		n.add_child(ong)
	den.light_color = Color(0.92, 0.96, 1.0)
	den.light_energy = 1.2
	den.omni_range = 5.0
	den.shadow_enabled = false
	den.visible = false
	n.add_child(den)
	n.set_meta("den", den)
	return {"root": root, "node": n, "door_local": Vector3(cx + cua_x, 1.2, f + 0.15), "width": 1.4}


## Quán photocopy (tools/blender/quan_photo.py): tầng trệt mở, đi thẳng vào không cần bấm cửa.
## Toạ độ trong model là toạ độ Blender (x, y sâu vào nhà, z lên) -> Godot (cx + x, z, mặt tiền - y).
func _quan_photo_model(root: Node3D, path: String, cx: float, hw: float, D: float) -> Dictionary:
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = Vector3(cx, 0, D / 2.0)
	root.add_child(n)
	_nha_fix(n)
	for node in n.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var f: float = D / 2.0
	var IN: float = 7.6
	var ZT: float = 3.35
	var XI: float = hw / 2.0 - 0.2
	# [x0, x1, y0, y1, z0, z1] theo toạ độ Blender của model
	var khoi: Array = [
		[-hw / 2.0, hw / 2.0, 0.0, 12.8, ZT, 11.05],             # các tầng trên
		[-hw / 2.0, -0.3, IN, IN + 0.1, 0.0, ZT],                # tường sau quán, trái lối rèm
		[0.7, hw / 2.0, IN, IN + 0.1, 0.0, ZT],                  # tường sau quán, phải lối rèm
		[-0.3, 0.7, IN, IN + 0.1, 2.65, ZT],                     # lanh tô trên lối rèm
		[-hw / 2.0, hw / 2.0, KHO_CUOI, 12.8, 0.0, ZT],          # tường cuối kho
		[-hw / 2.0, -XI + 0.06, -0.1, KHO_CUOI, 0.0, ZT],        # tường + trụ trái (cả kho)
		[XI - 0.06, hw / 2.0, -0.1, KHO_CUOI, 0.0, ZT],          # tường + trụ phải (cả kho)
		[-XI + 0.06, -0.6, 2.025, 2.575, 0.0, 1.0],              # quầy kính
		[XI - 0.69, XI - 0.03, 1.29, 1.91, 0.0, 1.36],           # máy photo 1
		[XI - 0.69, XI - 0.03, 2.69, 3.31, 0.0, 1.36],           # máy photo 2
		[XI - 0.58, XI - 0.02, 4.05, 5.05, 0.0, 0.9],            # bàn ép plastic / đóng gáy
		[0.88, XI - 0.03, 7.13, 7.57, 0.0, 2.0],                 # kệ giấy
		[-XI, -XI + 0.66, 3.75, 5.05, 0.0, 1.2],                 # bàn in ảnh thẻ
	]
	# kho sau rèm (tools/blender/quan_photo.py kho()): kệ sắt + giá banner
	var ke: Array = ke_kho(XI)
	for k in ke:
		khoi.append([float(k["x0"]), float(k["x1"]), float(k["y0"]), float(k["y1"]), 0.0, 2.0 if str(k["id"]) != "banner" else 0.85])
	khoi.append([-1.7, -0.8, IN + 0.15, IN + 0.95, 0.0, 0.8])     # pallet + thùng carton cũ cạnh cửa
	khoi.append([0.92, 1.38, IN + 0.15, IN + 0.65, 0.0, 1.1])     # xe đẩy hàng
	for k in khoi:
		_hop_va_cham(root, cx, f, k)
	# cửa cuốn khi đóng: thân va chạm bật / tắt theo giờ
	var cua: StaticBody3D = _hop_va_cham(root, cx, f, [-hw / 2.0 + 0.25, hw / 2.0 - 0.25, 0.1, 0.26, 0.0, ZT])
	# đèn trong quán (2 bộ đèn tuýp)
	var dens: Array = []
	for yy in [2.0, 5.0]:
		var den: OmniLight3D = OmniLight3D.new()
		den.position = Vector3(0, ZT - 0.25, -yy)
		den.light_color = Color(0.93, 0.97, 1.0)
		den.light_energy = 0.75
		den.omni_range = 5.5
		den.shadow_enabled = false
		n.add_child(den)
		dens.append(den)
	# đèn tuýp trong kho
	var den_kho: OmniLight3D = OmniLight3D.new()
	den_kho.position = Vector3(0, ZT - 0.25, -(IN + KHO_CUOI) / 2.0)
	den_kho.light_color = Color(0.93, 0.97, 1.0)
	den_kho.light_energy = 0.7
	den_kho.omni_range = 4.5
	den_kho.shadow_enabled = false
	n.add_child(den_kho)
	dens.append(den_kho)
	return {"root": root, "node": n, "door_local": Vector3(cx, 1.2, f + 0.15), "width": 1.4,
		"chu": Vector3(cx - 1.2, 0.0, f - 2.95), "cua_cuon": cua, "den": dens, "local": Vector3(cx, 0, f), "rong": hw,
		"ke": ke, "cx": cx, "f": f}


## Kệ trong kho quán photo, toạ độ Blender của model (x ngang, y sâu tính từ mặt tiền, z cao). Khớp KE trong
## tools/blender/quan_photo.py. tang: độ cao các đợt kệ (mặt trên).
const KHO_CUOI: float = 12.55
static func ke_kho(xi: float) -> Array:
	return [
		{"id": "giay", "ten": "GIẤY", "x0": -xi + 0.03, "x1": -xi + 0.55, "y0": 8.0, "y1": 9.8, "mau": Color(0.1, 0.3, 0.7), "chu_mau": Color.WHITE},
		{"id": "muc", "ten": "MỰC IN", "x0": -xi + 0.03, "x1": -xi + 0.55, "y0": 10.2, "y1": 12.0, "mau": Color(0.04, 0.04, 0.05), "chu_mau": Color.WHITE},
		{"id": "ghim", "ten": "GHIM", "x0": xi - 0.55, "x1": xi - 0.03, "y0": 8.0, "y1": 9.8, "mau": Color(0.9, 0.72, 0.15), "chu_mau": Color(0.15, 0.1, 0.0)},
		{"id": "bang_dinh", "ten": "BĂNG DÍNH", "x0": xi - 0.55, "x1": xi - 0.03, "y0": 10.2, "y1": 12.0, "mau": Color(0.95, 0.45, 0.08), "chu_mau": Color.WHITE},
		{"id": "banner", "ten": "BANNER", "x0": -0.9, "x1": 0.9, "y0": 11.95, "y1": 12.5, "mau": Color(0.2, 0.55, 0.25), "chu_mau": Color.WHITE},
	]


func _hop_va_cham(root: Node3D, cx: float, f: float, k: Array) -> StaticBody3D:
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(float(k[1]) - float(k[0]), float(k[5]) - float(k[4]), float(k[3]) - float(k[2]))
	cs.shape = bs
	cs.position = Vector3(cx + (float(k[0]) + float(k[1])) / 2.0, (float(k[4]) + float(k[5])) / 2.0, f - (float(k[2]) + float(k[3])) / 2.0)
	b.add_child(cs)
	root.add_child(b)
	return b


## Nhà hàng xóm bên phải nhà mình (tools/blender/nha_ben.py): 3 tầng + tum, không tương tác.
func _nha_ben_model(root: Node3D, path: String, cx: float, hw: float, D: float) -> void:
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = Vector3(cx, 0, D / 2.0)
	root.add_child(n)
	_nha_fix(n)
	for node in n.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var f: float = D / 2.0
	var sau: float = 12.8
	var khoi: Array = [
		[Vector3(hw, 11.05, sau), Vector3(cx, 11.05 / 2.0, f - sau / 2.0)],
		[Vector3(hw, 3.0, 0.1), Vector3(cx, 1.5, f + 0.05)],              # mặt trụ nhô ra
		[Vector3(0.3, 0.45, 0.25), Vector3(cx - hw / 2.0 + 0.15, 0.22, f + 0.25)],   # bàn thờ thổ địa
	]
	for k in khoi:
		var b: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = k[0]
		cs.shape = bs
		cs.position = k[1]
		b.add_child(cs)
		root.add_child(b)
	# xe máy dựng trước cửa cuốn
	bike_spots.append({"pos": root.to_global(Vector3(cx + 0.6, 0, f + 1.3)), "yaw": yaw_of(root) + 0.15})


const NHA_TEX: String = "res://textures/nha_chu_tro/"


## Vật liệu nhà dựng sẵn theo tên: vữa vàng ố, xi măng, sơn xanh gỗ (chiếu tam phẳng theo thế giới),
## bạt sọc, gạch hoa, biển, tranh (theo UV), đèn tự sáng, kính tối bóng.
func _nha_fix(n: Node) -> void:
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var nm: String = m.resource_name
			var key: String = "nha_" + nm
			if not mats.has(key):
				mats[key] = _nha_mat(nm, m)
			if mats[key] != null:
				mi.set_surface_override_material(i, mats[key])


func _nha_mat(nm: String, goc: Material) -> Material:
	var t: StandardMaterial3D = null
	var tri: Dictionary = {"VuaVang": ["vua_vang_nhat", 2.0, 0.9], "XiMang": ["xi_mang", 2.0, 0.95], "SonXanhGo": ["son_xanh_go", 0.6, 0.65],
		"TranVoi": ["tran_voi", 1.5, 0.95], "TuongTrong": ["voi_vang_trong", 2.0, 0.92],
		"VoiBep": ["voi_xanh_bep", 2.0, 0.9], "GachMenBep": ["gach_men_bep", 1.0, 0.18], "RemHoa": ["rem_hoa", 0.35, 0.95], "DaMai": ["xi_mang", 0.8, 0.45]}
	var uvt: Dictionary = {"BatSoc": ["bat_soc", Vector3(0.5, 1, 1)], "GachHoa": ["gach_hoa", Vector3.ONE], "BienChoThue": ["bien_cho_thue", Vector3.ONE], "TranhDo": ["tranh_do", Vector3.ONE],
		"AnhCu1": ["anh_cu_1", Vector3.ONE], "AnhCu2": ["anh_cu_2", Vector3.ONE], "AnhCu3": ["anh_cu_3", Vector3.ONE],
		"LichBloc": ["lich_bloc", Vector3.ONE], "TranhPhongCanh": ["tranh_phong_canh", Vector3.ONE], "GachDo": ["gach_do", Vector3.ONE]}
	var tex_nt: Dictionary = {"GachOp": ["gach_op", 1.0, 0.3], "SonHong": ["son_hong", 2.0, 0.9], "SonKem": ["son_kem", 2.0, 0.9]}
	if tex_nt.has(nm):
		var e3: Array = tex_nt[nm]
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/" + str(e3[0]) + ".png")
		t.uv1_triplanar = true
		t.uv1_world_triplanar = true
		t.uv1_scale = Vector3.ONE / float(e3[1])
		t.roughness = float(e3[2])
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm in ["QuangCaoTuong", "BienSoNha11", "BienCho", "BienPhoto", "BienVay", "BangGia", "Standee"]:
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/" + {"QuangCaoTuong": "quang_cao_tuong", "BienSoNha11": "bien_so_nha_11", "BienCho": "bien_cho",
			"BienPhoto": "bien_photo", "BienVay": "bien_vay", "BangGia": "bang_gia", "Standee": "standee"}[nm] + ".png")
		if nm in ["BienVay", "Standee"]:
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
		t.roughness = 0.9 if nm == "QuangCaoTuong" else 0.35
		if nm == "QuangCaoTuong":
			t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "GachLatSang":
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/phong_tro/gach_lat.png")
		t.albedo_color = Color(1.12, 1.1, 1.06)
		t.roughness = 0.25
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "TuongTrang":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.9, 0.89, 0.85)
		t.roughness = 0.92
	elif nm == "KinhQuay":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.8, 0.9, 0.9, 0.18)
		t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		t.roughness = 0.04
		t.metallic_specular = 0.9
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif nm == "ManHinhMay":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.15, 0.25, 0.4)
		t.emission_enabled = true
		t.emission = Color(0.55, 0.72, 0.95)
		t.emission_energy_multiplier = 1.2
		t.roughness = 0.15
	elif nm == "Rem":
		t = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else StandardMaterial3D.new()
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif nm == "NhomKinh":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.16, 0.26, 0.3)
		t.roughness = 0.05
		t.metallic = 0.3
		t.metallic_specular = 0.9
	elif nm in ["HoaGiay", "La"]:
		t = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else StandardMaterial3D.new()
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif nm == "VoiXanhNgoc":
		# vôi xanh ngọc mặt tiền nhà trọ (nha_tro_mat_tien.py): nền sơn kem nhuộm xanh, loang nhẹ, không gỉ sét
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/son_kem.png")
		t.albedo_color = Color(0.55, 0.9, 1.0)
		t.uv1_triplanar = true
		t.uv1_world_triplanar = true
		t.uv1_scale = Vector3.ONE / 2.5
		t.roughness = 0.93
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "VoiXanh":
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/voi_xanh.png")
		t.uv1_triplanar = true
		t.uv1_world_triplanar = true
		t.uv1_scale = Vector3.ONE / 2.0
		t.roughness = 0.93
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "BienSoNha":
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/bien_so_nha.png")
		t.roughness = 0.35
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "KinhMo":
		# kính mờ (kính hoa) cũ: sáng đục, hơi bóng
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.5, 0.57, 0.55)
		t.roughness = 0.3
		t.metallic_specular = 0.7
	elif nm in ["Ton", "TonGi"]:
		t = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else StandardMaterial3D.new()
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif tri.has(nm):
		var e: Array = tri[nm]
		t = StandardMaterial3D.new()
		t.albedo_texture = load(NHA_TEX + str(e[0]) + ".png")
		t.uv1_triplanar = true
		t.uv1_world_triplanar = true
		t.uv1_scale = Vector3.ONE / float(e[1])
		t.roughness = float(e[2])
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if nm == "VuaVang":
			t.roughness_texture = load(NHA_TEX + "vua_vang_rough.png")
			t.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		if nm == "DaMai":
			t.albedo_color = Color(1.15, 1.12, 1.08)   # bậc đá mài
		if nm == "GachMenBep":
			t.metallic_specular = 0.7
		if nm == "RemHoa":
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
		if nm == "SonXanhGo":
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif uvt.has(nm):
		var e2: Array = uvt[nm]
		t = StandardMaterial3D.new()
		t.albedo_texture = load(NHA_TEX + str(e2[0]) + ".png")
		t.uv1_scale = e2[1]
		t.roughness = 0.85
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if nm == "BatSoc":
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
		if nm.begins_with("AnhCu") or nm == "TranhPhongCanh":
			t.roughness = 0.18          # ảnh lồng kính: bóng nhẹ
			t.cull_mode = BaseMaterial3D.CULL_DISABLED   # tấm phẳng một lớp: write_glb có thể lật pháp tuyến
			t.metallic_specular = 0.7
		if nm in ["LichBloc", "TranhDo"]:
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
		if nm == "GachDo":
			t.roughness = 0.62
		if nm == "BienChoThue":
			# biển hộp đèn: tối bật sáng (set_night chỉnh độ sáng qua sign_mats)
			t.cull_mode = BaseMaterial3D.CULL_DISABLED
			t.roughness = 0.4
			t.emission_enabled = true
			t.emission_texture = t.albedo_texture
			t.emission = Color(0.22, 0.22, 0.22)   # đèn trong hộp: sáng vừa đủ đọc chữ, không cháy trắng
			t.emission_energy_multiplier = 0.0
			sign_mats.append(t)
	elif nm == "NhaTroMatTien":
		# mặt tiền nhà trọ (Tripo, đã khoét cửa: tools/blender/nha_tro_khoet_cua.py): màu / pháp tuyến / nhám-kim loại
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/nha_tro/nha_tro_mt_mau.png")
		t.normal_enabled = true
		t.normal_texture = load("res://textures/nha_tro/nha_tro_mt_phap.png")
		t.roughness_texture = load("res://textures/nha_tro/nha_tro_mt_nham.png")
		t.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		t.metallic_texture = t.roughness_texture
		t.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		t.metallic = 1.0
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "LuaGa":
		# lửa ga xanh trên bếp: main.gd chỉ hiện khi bà đang nấu
		t = StandardMaterial3D.new()
		t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		t.albedo_color = Color(0.35, 0.6, 1.0, 0.85)
		t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	elif nm in ["DenDo", "DenTuyp"]:
		t = StandardMaterial3D.new()
		var c: Color = Color(1.0, 0.18, 0.08) if nm == "DenDo" else Color(0.92, 0.96, 1.0)
		t.albedo_color = c
		t.emission_enabled = true
		t.emission = c
		t.emission_energy_multiplier = 3.0 if nm == "DenDo" else 4.0
	elif nm == "KinhToi":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.1, 0.12, 0.13)
		t.roughness = 0.06
		t.metallic_specular = 0.8
	elif nm in ["GoNau", "SanGo"]:
		# gỗ: vân gỗ thật (gỗ nâu đỏ đánh véc-ni), bóng nhẹ
		t = StandardMaterial3D.new()
		t.albedo_texture = load("res://textures/phong_giam_doc/" + ("van_go_oc" if nm == "GoNau" else "san_go") + ".png")
		t.uv1_triplanar = true
		t.uv1_world_triplanar = true
		t.uv1_scale = Vector3.ONE / (0.7 if nm == "GoNau" else 1.6)
		t.albedo_color = Color(0.85, 0.8, 0.78) if nm == "GoNau" else Color.WHITE
		t.roughness = 0.42
		t.metallic_specular = 0.6
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm == "DaBep":
		t = StandardMaterial3D.new()
		t.albedo_color = Color(0.13, 0.13, 0.14)
		t.roughness = 0.2
		t.metallic_specular = 0.8
	elif nm == "LaBui":
		t = StandardMaterial3D.new()
		t.albedo_texture = load(NHA_TEX + "la_bui.png")
		t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		t.alpha_scissor_threshold = 0.45
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
		t.roughness = 0.75
		t.backlight_enabled = true
		t.backlight = Color(0.25, 0.35, 0.12)
		t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	elif nm in ["LaLuoiHo", "LaVienVang", "LaKimTien"]:
		t = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else StandardMaterial3D.new()
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
		t.backlight_enabled = true
		t.backlight = Color(0.15, 0.25, 0.08)
	elif nm.begins_with("QuanAo"):
		var q: StandardMaterial3D = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else StandardMaterial3D.new()
		q.cull_mode = BaseMaterial3D.CULL_DISABLED
		return q
	return t


func yaw_of(n: Node3D) -> float:
	return n.rotation.y


func _tube_house(root: Node3D, cx: float, hw: float, D: float, floors: int, o: Dictionary) -> Dictionary:
	var H: float = float(floors) * FLOOR_H
	var front: float = D / 2.0
	var wall: Color = WALL_COLORS[rng.randi_range(0, WALL_COLORS.size() - 1)]
	var wall_m: StandardMaterial3D = mat(wall)
	var trim_m: StandardMaterial3D = mat(wall.darkened(0.25))
	# thân nhà (có va chạm)
	solid(root, Vector3(hw - 0.04, H, D), Vector3(cx, H / 2.0, 0), wall_m)
	# gờ chia tầng
	for f in range(1, floors):
		deco(root, Vector3(hw - 0.04, 0.12, 0.1), Vector3(cx, float(f) * FLOOR_H, front + 0.05), trim_m)
	var kind: String = str(o.get("kind", ""))
	var fr: String = str(o.get("front", "shop" if kind in ["food", "jewelry_shop", "shop", "casino"] else "gate"))
	var info: Dictionary = {}
	# ---- tầng trệt
	var open_w: float = hw - 0.7
	match fr:
		"shop":
			deco(root, Vector3(open_w, 2.6, 0.06), Vector3(cx, 1.3, front + 0.02), mat(Color(0.12, 0.1, 0.09)))
			# ánh đèn bên trong quán
			var glow: StandardMaterial3D = StandardMaterial3D.new()
			glow.albedo_color = Color(1.0, 0.92, 0.75)
			glow.emission_enabled = true
			glow.emission = Color(1.0, 0.85, 0.6)
			glow.emission_energy_multiplier = 0.6
			deco(root, Vector3(open_w * 0.8, 0.08, 0.05), Vector3(cx, 2.45, front + 0.05), glow)
			# hộp cửa cuốn kéo lên
			deco(root, Vector3(open_w + 0.1, 0.3, 0.3), Vector3(cx, 2.75, front + 0.12), mat(Color(0.55, 0.55, 0.57), 0.6, 0.4))
			# kệ hàng / tủ kính bên trong
			deco(root, Vector3(open_w * 0.7, 0.9, 0.4), Vector3(cx, 0.45, front - 0.3), mat(Color(0.6, 0.5, 0.35)))
		"shutter":
			var sm: StandardMaterial3D = StandardMaterial3D.new()
			sm.albedo_texture = shutter_tex
			sm.uv1_scale = Vector3(1, 10, 1)
			sm.metallic = 0.3
			sm.roughness = 0.6
			deco(root, Vector3(open_w, 2.6, 0.06), Vector3(cx, 1.3, front + 0.03), sm)
			deco(root, Vector3(open_w + 0.1, 0.3, 0.3), Vector3(cx, 2.75, front + 0.12), mat(Color(0.55, 0.55, 0.57), 0.6, 0.4))
		_:
			# cửa sắt / cửa gỗ nhà ở
			deco(root, Vector3(open_w * 0.6, 2.4, 0.08), Vector3(cx, 1.2, front + 0.04), mat(Color(0.2, 0.32, 0.28), 0.5, 0.3))
			for k in 5:
				deco(root, Vector3(0.03, 2.3, 0.1), Vector3(cx - open_w * 0.3 + float(k) * open_w * 0.15, 1.2, front + 0.09), mat(Color(0.15, 0.2, 0.18), 0.5, 0.4))
	# ---- biển hiệu
	var sign: String = str(o.get("sign", ""))
	if sign != "":
		var bg: Color = o.get("sign_bg", Color.from_hsv(rng.randf(), 0.75, 0.75))
		var fg: Color = o.get("sign_fg", Color(1, 1, 0.85))
		var sm2: StandardMaterial3D = StandardMaterial3D.new()
		sm2.albedo_color = bg
		sm2.emission_enabled = true
		sm2.emission = bg
		sm2.emission_energy_multiplier = 0.0
		sign_mats.append(sm2)
		deco(root, Vector3(hw - 0.2, 1.1, 0.14), Vector3(cx, 3.6, front + 0.12), sm2)
		var fs: float = clampf((hw - 0.7) / (maxf(float(sign.length()), 4.0) * 0.6), 0.18, 0.55)
		text3d(root, sign, Vector3(cx, 3.72 if o.has("sub") else 3.6, front + 0.2), fs, fg)
		if o.has("sub"):
			var fs2: float = clampf((hw - 0.7) / (maxf(float(str(o["sub"]).length()), 4.0) * 0.6), 0.1, 0.2)
			text3d(root, str(o["sub"]), Vector3(cx, 3.3, front + 0.2), fs2, fg)
	# ---- các tầng trên: ban công, cửa sổ, cục nóng, cây
	for f in range(1, floors):
		var y: float = float(f) * FLOOR_H
		if f == 1 and sign != "":
			# tầng 1 bị biển hiệu che phần dưới: chỉ có cửa sổ phía trên biển
			var gm1: StandardMaterial3D = StandardMaterial3D.new()
			gm1.albedo_color = Color(0.25, 0.32, 0.38)
			gm1.roughness = 0.15
			gm1.emission_enabled = true
			gm1.emission = Color(1.0, 0.82, 0.55)
			gm1.emission_energy_multiplier = 0.0
			window_mats.append(gm1)
			deco(root, Vector3((hw - 0.4) * 0.6, 1.0, 0.05), Vector3(cx, y + 2.0, front + 0.03), gm1)
			continue
		deco(root, Vector3(hw - 0.3, 0.15, 0.9), Vector3(cx, y + 0.07, front + 0.45), trim_m)
		if rng.randf() < 0.5:
			deco(root, Vector3(hw - 0.3, 0.9, 0.08), Vector3(cx, y + 0.6, front + 0.86), wall_m)  # lan can xây
		else:
			var rail: StandardMaterial3D = mat(Color(0.18, 0.18, 0.2), 0.5, 0.6)
			deco(root, Vector3(hw - 0.3, 0.05, 0.05), Vector3(cx, y + 1.05, front + 0.86), rail)
			for k in int((hw - 0.4) / 0.35):
				deco(root, Vector3(0.03, 0.95, 0.03), Vector3(cx - (hw - 0.4) / 2.0 + 0.15 + float(k) * 0.35, y + 0.55, front + 0.86), rail)
		# cửa kính / cửa sổ
		var gm: StandardMaterial3D = StandardMaterial3D.new()
		gm.albedo_color = Color(0.25, 0.32, 0.38)
		gm.roughness = 0.2
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.82, 0.55)
		gm.emission_energy_multiplier = 0.0
		if rng.randf() < 0.6:
			window_mats.append(gm)
		var ww: float = (hw - 0.4) * rng.randf_range(0.5, 0.7)
		deco(root, Vector3(ww, 2.2, 0.05), Vector3(cx, y + 1.25, front + 0.03), gm)
		deco(root, Vector3(ww + 0.12, 0.08, 0.08), Vector3(cx, y + 2.38, front + 0.05), trim_m)
		if rng.randf() < 0.55:
			var ax: float = cx + (hw / 2.0 - 0.6) * (1.0 if rng.randf() < 0.5 else -1.0)
			deco(root, Vector3(0.75, 0.5, 0.28), Vector3(ax, y + 2.55, front + 0.16), mat(Color(0.93, 0.93, 0.9), 0.6))
			cyl(root, 0.17, 0.17, 0.05, Vector3(ax, y + 2.55, front + 0.31), mat(Color(0.3, 0.3, 0.3)), Vector3(PI / 2.0, 0, 0))
		for k in rng.randi_range(0, 2):
			var px: float = cx + rng.randf_range(-hw / 2.0 + 0.5, hw / 2.0 - 0.5)
			cyl(root, 0.16, 0.12, 0.25, Vector3(px, y + 0.27, front + 0.6), mat(Color(0.55, 0.3, 0.2)))
			var leaf: MeshInstance3D = MeshInstance3D.new()
			var sp: SphereMesh = SphereMesh.new()
			sp.radius = 0.25
			sp.height = 0.45
			leaf.mesh = sp
			leaf.material_override = mat(Color(0.25, 0.55, 0.25))
			leaf.position = Vector3(px, y + 0.6, front + 0.6)
			root.add_child(leaf)
	# ---- mái
	deco(root, Vector3(hw - 0.04, 0.9, 0.12), Vector3(cx, H + 0.45, front - 0.06), wall_m)
	var roof_r: float = rng.randf()
	if roof_r < 0.45:
		var tin: StandardMaterial3D = mat(Color.from_hsv(rng.randf_range(0.0, 0.6), 0.45, 0.55), 0.5, 0.5)
		var tm: MeshInstance3D = deco(root, Vector3(hw - 0.2, 0.06, D * 0.55), Vector3(cx, H + 1.0, -D * 0.12), tin)
		tm.rotation = Vector3(deg_to_rad(9.0), 0, 0)
		for k in 2:
			deco(root, Vector3(0.08, 1.2, 0.08), Vector3(cx - hw / 2.0 + 0.3 + float(k) * (hw - 0.6), H + 0.6, -D * 0.12 + D * 0.25), mat(Color(0.3, 0.3, 0.3)))
	if rng.randf() < 0.75:
		var inox: StandardMaterial3D = mat(Color(0.82, 0.83, 0.86), 0.25, 0.9)
		var tx: float = cx + rng.randf_range(-hw / 4.0, hw / 4.0)
		cyl(root, 0.45, 0.45, 1.3, Vector3(tx, H + 1.2, -D / 2.0 + 1.2), inox, Vector3(0, 0, PI / 2.0))
		deco(root, Vector3(1.1, 0.5, 0.6), Vector3(tx, H + 0.25, -D / 2.0 + 1.2), mat(Color(0.4, 0.4, 0.42)))
	# ---- số nhà
	var num_m: StandardMaterial3D = mat(Color(0.15, 0.35, 0.7))
	var nx: float = cx + hw / 2.0 - 0.35
	deco(root, Vector3(0.32, 0.22, 0.03), Vector3(nx, 2.3, front + 0.02), num_m)
	text3d(root, str(rng.randi_range(2, 98)), Vector3(nx, 2.3, front + 0.04), 0.12, Color(1, 1, 1), Color(0, 0, 0, 0))
	# ---- vị trí cửa (cho tương tác)
	info["door_local"] = Vector3(cx, 1.2, front + 0.15)
	info["root"] = root
	info["width"] = open_w
	return info


# ====================================================================== đồ vật đường phố

## Xe máy dựng chân chống giữa trên vỉa hè: xe ga cổ điển dáng Ý (vỏ thép bo tròn, đèn pha tròn, yên dài),
## dựng bằng Blender (tools/blender/xe_may.py -> models/xe_may/xe_co.glb). Mỗi chiếc một màu sơn riêng, không trùng.
const XE_MAY: Array = ["res://models/xe_may/xe_co.glb"]
## màu sơn kiểu xe cổ điển: trắng, đỏ, xanh pastel, xanh bạc hà, vàng, đen, be, xám mờ, xanh than, cam
const SON_XE: Array = [Color(0.86, 0.86, 0.84), Color(0.6, 0.03, 0.03), Color(0.36, 0.56, 0.72), Color(0.45, 0.7, 0.58),
	Color(0.85, 0.62, 0.08), Color(0.02, 0.02, 0.025), Color(0.78, 0.7, 0.54), Color(0.32, 0.33, 0.34), Color(0.05, 0.09, 0.24), Color(0.8, 0.3, 0.06)]
## yên: nâu đỏ, đen, nâu da bò
const YEN_XE: Array = [Color(0.36, 0.06, 0.05), Color(0.03, 0.03, 0.03), Color(0.35, 0.2, 0.1)]
var _xe_mat: Dictionary = {}
var _xe_dem: int = -1     # chiếc thứ mấy: màu sơn lần lượt theo bảng (bắt đầu ngẫu nhiên) nên không trùng nhau


func build_motorbike(pos: Vector3, yaw: float) -> Node3D:
	var path: String = XE_MAY[rng.randi_range(0, XE_MAY.size() - 1)]
	var r: Node3D = Node3D.new()
	r.position = pos
	r.rotation = Vector3(0, yaw, 0)
	add_child(r)
	if ResourceLoader.exists(path):
		var m: Node3D = (load(path) as PackedScene).instantiate()
		r.add_child(m)
		if _xe_dem < 0:
			_xe_dem = rng.randi_range(0, SON_XE.size() - 1)
		var son: int = _xe_dem % SON_XE.size()
		_xe_dem += 1
		var bien: int = rng.randi_range(0, 3)
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			for i in mesh.get_surface_count():
				var sm: Material = mesh.surface_get_material(i)
				if sm == null:
					continue
				var ten: String = sm.resource_name
				var thay: Material = _xe_vat_lieu(ten, son, bien, sm)
				if thay != null:
					(mi as MeshInstance3D).set_surface_override_material(i, thay)
	else:
		deco(r, Vector3(0.3, 0.5, 1.6), Vector3(0, 0.5, 0), mat(SON_XE[0], 0.4))
	# va chạm: thân xe (hộp) — người chơi đi vòng qua, không trèo lên được
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = Vector3(0.6, 1.0, 1.85)
	cs.shape = sh
	cs.position = Vector3(0.0, 0.5, -0.03)
	b.add_child(cs)
	r.add_child(b)
	r.set_meta("than", b)
	return r


func _xe_vat_lieu(ten: String, son: int, bien: int, goc: Material) -> Material:
	var key: String = "%s_%d_%d" % [ten, son, bien]
	if _xe_mat.has(key):
		return _xe_mat[key]
	var m: StandardMaterial3D = null
	match ten:
		"SonXe":
			m = StandardMaterial3D.new()
			m.albedo_color = SON_XE[son]
			m.roughness = 0.22
			m.metallic = 0.12
			m.clearcoat_enabled = true
			m.clearcoat = 0.8
			m.clearcoat_roughness = 0.15
			key = "SonXe_%d" % son
		"YenXe":
			m = StandardMaterial3D.new()
			m.albedo_color = YEN_XE[son % YEN_XE.size()]
			m.roughness = 0.55
			key = "YenXe_%d" % (son % YEN_XE.size())
		"BienSoXe":
			m = StandardMaterial3D.new()
			if ResourceLoader.exists("res://textures/xe_may/bien_so.png"):
				m.albedo_texture = load("res://textures/xe_may/bien_so.png")
			m.uv1_offset = Vector3(float(bien % 2) * 0.5, float(bien / 2) * 0.5, 0) - Vector3(0, 0, 0)
			m.roughness = 0.45
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"DenPhaXe", "DenHauXe", "XiNhanXe":
			m = (goc as StandardMaterial3D).duplicate() if goc is StandardMaterial3D else null
			if m != null:
				m.emission_enabled = true
				m.emission = m.albedo_color * (0.12 if ten == "DenPhaXe" else 0.25)
			key = ten
		_:
			return null
	_xe_mat[key] = m
	return m


const STOOL_MODELS: Array = ["res://models/ban_ghe/ghe_nhua_xanh_reu.glb", "res://models/ban_ghe/ghe_nhua_vang.glb", "res://models/ban_ghe/ghe_nhua_do.glb", "res://models/ban_ghe/ghe_nhua_xanh.glb"]
const TABLE_MODELS: Array = ["res://models/ban_ghe/ban_nhua_xanh_reu.glb", "res://models/ban_ghe/ban_nhua_do.glb"]
var _shape_cache: Dictionary = GameState.hinh_va_cham   # bao lồi tính một lần, giữ qua các lần tải lại cảnh


## Đặt model .glb; collide = true thì thêm khối va chạm bao lồi (convex) đúng theo hình model.
func _place_model(parent: Node3D, path: String, pos: Vector3, yaw: float, collide: bool = true) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var ps: PackedScene = load(path)
	if ps == null:
		return false
	GameState.tai_nguyen_giu[path] = ps
	var n: Node3D = ps.instantiate()
	n.position = pos
	n.rotation = Vector3(0, yaw, 0)
	parent.add_child(n)
	if collide:
		add_model_collision(n, path)
	return true


## Thêm StaticBody3D + CollisionShape3D bao lồi cho model (dùng chung shape cho cùng một file).
func add_model_collision(n: Node3D, key: String) -> void:
	var mis: Array = n.find_children("*", "MeshInstance3D", true, false)
	if mis.is_empty():
		return
	var mi: MeshInstance3D = mis[0]
	if not _shape_cache.has(key):
		_shape_cache[key] = mi.mesh.create_convex_shape(true, true)
	var body: StaticBody3D = StaticBody3D.new()
	body.set_meta("model", key.get_file().get_basename())
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.shape = _shape_cache[key]
	var t: Transform3D = Transform3D()
	var cur: Node = mi
	while cur != null and cur != n:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	cs.transform = t
	body.add_child(cs)
	n.add_child(body)


func build_stools(center: Vector3, yaw: float) -> void:
	# Bộ bàn ghế nhựa vỉa hè (models/ban_ghe, dựng bằng Blender); thiếu file thì dựng khối đơn giản.
	var r: Node3D = Node3D.new()
	r.position = center
	r.rotation = Vector3(0, yaw, 0)
	add_child(r)
	var cols: Array = [Color(0.85, 0.15, 0.15), Color(0.15, 0.35, 0.8), Color(0.95, 0.75, 0.1)]
	for t in 2:
		var tx: float = -1.2 + float(t) * 2.4
		var tyaw: float = rng.randf_range(-0.12, 0.12)
		if not _place_model(r, TABLE_MODELS[rng.randi_range(0, TABLE_MODELS.size() - 1)], Vector3(tx, 0, 0), tyaw):
			var tc: Color = cols[rng.randi_range(0, 2)]
			solid(r, Vector3(0.7, 0.04, 0.7), Vector3(tx, 0.5, 0), mat(tc, 0.5))
			for lx in [-0.3, 0.3]:
				for lz in [-0.3, 0.3]:
					deco(r, Vector3(0.04, 0.5, 0.04), Vector3(tx + lx, 0.25, lz), mat(tc, 0.5))
		# bàn dài 0,7 m theo trục x: mỗi bên dài 2 ghế, thỉnh thoảng 1 ghế ở đầu bàn
		var seats: Array = [Vector3(-0.2, 0, -0.55), Vector3(0.2, 0, -0.55), Vector3(-0.2, 0, 0.55), Vector3(0.2, 0, 0.55)]
		if rng.randf() < 0.5:
			seats.append(Vector3(0.72 if rng.randf() < 0.5 else -0.72, 0, 0))
		for sp0 in seats:
			if rng.randf() < 0.15:
				continue  # ghế bị kéo đi chỗ khác
			var sp: Vector3 = Vector3(tx, 0, 0) + sp0.rotated(Vector3.UP, tyaw) + Vector3(rng.randf_range(-0.08, 0.08), 0, rng.randf_range(-0.08, 0.08))
			if not _place_model(r, STOOL_MODELS[rng.randi_range(0, STOOL_MODELS.size() - 1)], sp, rng.randf_range(-0.35, 0.35)):
				var sc: Color = cols[rng.randi_range(0, 2)]
				solid(r, Vector3(0.32, 0.04, 0.32), sp + Vector3(0, 0.3, 0), mat(sc, 0.5))
				cyl(r, 0.14, 0.17, 0.28, sp + Vector3(0, 0.14, 0), mat(sc, 0.5))


const TREE_MODELS: Array = ["res://models/cay/cay_1.glb", "res://models/cay/cay_2.glb", "res://models/cay/cay_3.glb"]
var _tree_leaf_mat: ShaderMaterial
var _tree_bark_mat: StandardMaterial3D


## Cây xanh đường phố dựng bằng Blender (models/cay): thân thẳng ~3 m, tán vòm lá kép lông chim.
## Thiếu file thì dựng cây khối đơn giản như cũ.
func _place_tree_model(r: Node3D) -> bool:
	var path: String = TREE_MODELS[rng.randi_range(0, TREE_MODELS.size() - 1)]
	if not ResourceLoader.exists(path):
		return false
	if _tree_leaf_mat == null:
		_tree_leaf_mat = ShaderMaterial.new()
		_tree_leaf_mat.shader = load("res://shaders/la_cay.gdshader")
		_tree_leaf_mat.set_shader_parameter("albedo_tex", load("res://textures/cay/la_cay_atlas.png"))
		_tree_bark_mat = StandardMaterial3D.new()
		_tree_bark_mat.albedo_texture = load("res://textures/cay/vo_cay.png")
		_tree_bark_mat.normal_enabled = true
		_tree_bark_mat.normal_texture = load("res://textures/cay/vo_cay_normal.png")
		_tree_bark_mat.roughness = 0.95
		_tree_bark_mat.albedo_color = Color(0.95, 0.92, 0.88)
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.rotation.y = rng.randf() * TAU
	n.scale = Vector3.ONE * rng.randf_range(0.74, 0.88)  # phố hẹp: tán ~6-7 m để bớt chạm tường nhà
	r.add_child(n)
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		for i in m.mesh.get_surface_count():
			var sm: Material = m.mesh.surface_get_material(i)
			var nm: String = sm.resource_name.to_lower() if sm != null else ""
			if nm.begins_with("la"):
				m.set_surface_override_material(i, _tree_leaf_mat)
			else:
				m.set_surface_override_material(i, _tree_bark_mat)
	return true


func build_tree(pos: Vector3) -> void:
	var r: Node3D = Node3D.new()
	r.position = pos
	add_child(r)
	cyl(r, 0.42, 0.42, 0.08, Vector3(0, 0.04, 0), mat(Color(0.55, 0.55, 0.52)))  # bồn gốc cây
	if not _place_tree_model(r):
		var h: float = rng.randf_range(3.5, 5.5)
		cyl(r, 0.12, 0.18, h, Vector3(0, h / 2.0, 0), mat(Color(0.4, 0.3, 0.2)))
		for k in 3:
			var leaf: MeshInstance3D = MeshInstance3D.new()
			var sp: SphereMesh = SphereMesh.new()
			var rad: float = rng.randf_range(1.0, 1.5)
			sp.radius = rad
			sp.height = rad * 1.6
			sp.radial_segments = 10
			sp.rings = 6
			leaf.mesh = sp
			leaf.material_override = mat(Color(0.2 + rng.randf() * 0.1, 0.45 + rng.randf() * 0.15, 0.2))
			leaf.position = Vector3(rng.randf_range(-0.6, 0.6), h + rng.randf_range(-0.3, 0.5), rng.randf_range(-0.6, 0.6))
			r.add_child(leaf)
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CylinderShape3D = CylinderShape3D.new()
	sh.radius = 0.24
	sh.height = 3.0
	cs.shape = sh
	cs.position = Vector3(0, 1.5, 0)
	b.add_child(cs)
	r.add_child(b)


## Hàng cột điện bê tông dọc một đoạn đường, dây điện chằng giữa các cột, đèn đường trên cột
## Lưới cột điện bê tông dựng trên vỉa hè, sát mép đường.
## cot: [{"pos": Vector3, "den": Vector3 (hướng cần đèn ra lòng đường, ZERO = không đèn), "bien_ap": bool}]
## nhip: [[i, j], ...] nhịp dây điện giữa hai cột (cả nhịp vắt ngang qua đường ở ngã ba / ngã tư).
func build_pole_net(cot: Array, nhip: Array) -> void:
	var concrete: StandardMaterial3D = mat(Color(0.62, 0.62, 0.6))
	var wire: StandardMaterial3D = mat(Color(0.05, 0.05, 0.05), 0.8)
	var sat: StandardMaterial3D = mat(Color(0.3, 0.3, 0.3), 0.5, 0.5)
	# hướng xà ngang: vuông góc với hướng dây đi qua cột
	var huong: Array = []
	for i in cot.size():
		huong.append(Vector3.ZERO)
	for nh in nhip:
		var d: Vector3 = ((cot[nh[1]]["pos"] as Vector3) - (cot[nh[0]]["pos"] as Vector3)).normalized()
		for k in [0, 1]:
			var h: Vector3 = huong[nh[k]]
			huong[nh[k]] = h + (d if h.dot(d) >= 0.0 else -d)
	for i in cot.size():
		var c: Dictionary = cot[i]
		var p: Vector3 = c["pos"]
		cyl(self, 0.1, 0.16, 7.5, p + Vector3(0, 3.75, 0), concrete)
		var sb: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var sh: CylinderShape3D = CylinderShape3D.new()
		sh.radius = 0.17
		sh.height = 3.0
		cs.shape = sh
		cs.position = p + Vector3(0, 1.5, 0)
		sb.add_child(cs)
		add_child(sb)
		var dir: Vector3 = (huong[i] as Vector3).normalized()
		if dir == Vector3.ZERO:
			dir = Vector3(1, 0, 0)
		var across: Vector3 = Vector3(-dir.z, 0, dir.x)
		var arm: MeshInstance3D = deco(self, Vector3(0.08, 0.08, 1.4), p + Vector3(0, 7.0, 0), sat)
		arm.rotation.y = atan2(across.x, across.z)
		if bool(c.get("bien_ap", false)):
			cyl(self, 0.35, 0.35, 0.8, p + Vector3(0, 5.6, 0) + across * 0.3, mat(Color(0.45, 0.47, 0.45), 0.5, 0.5))  # biến áp
		for k in 3:
			cyl(self, 0.2, 0.2, 0.12, p + Vector3(0, 6.2 + float(k) * 0.15, 0), wire)   # bó dây quấn quanh cột
		var den: Vector3 = c.get("den", Vector3.ZERO)
		if den != Vector3.ZERO:
			var arm2: Vector3 = p + Vector3(0, 6.0, 0) + den * 1.2
			beam(self, p + Vector3(0, 6.0, 0), arm2, 0.04, sat)
			var bulb: StandardMaterial3D = StandardMaterial3D.new()
			bulb.albedo_color = Color(1, 0.95, 0.8)
			bulb.emission_enabled = true
			bulb.emission = Color(1, 0.85, 0.55)
			bulb.emission_energy_multiplier = 0.0
			lamp_bulbs.append(bulb)
			var bong: MeshInstance3D = deco(self, Vector3(0.35, 0.1, 0.2), arm2 + Vector3(0, -0.05, 0), bulb)
			bong.rotation.y = atan2(den.x, den.z)
			# đèn chiếu hình nón xuống mặt đường, hơi nghiêng ra lòng đường: vũng sáng bán kính ~5 m dưới mỗi cột,
			# giữa hai cột (cách nhau 15-24 m) còn khoảng tối
			var l: SpotLight3D = SpotLight3D.new()
			var goc_l: Vector3 = arm2 + Vector3(0, -0.12, 0)
			var huong_l: Vector3 = (den * 1.6 + Vector3(0, -6.0, 0)).normalized()
			l.transform = Transform3D(Basis.looking_at(huong_l, Vector3.FORWARD if absf(den.x) > 0.5 else Vector3.RIGHT), goc_l)
			add_child(l)
			l.spot_range = 10.0
			l.spot_angle = 44.0
			l.spot_angle_attenuation = 1.6
			l.spot_attenuation = 0.7
			l.light_energy = 0.0
			l.light_color = Color(1.0, 0.8, 0.5)
			l.light_specular = 0.6
			l.shadow_enabled = false
			lamps.append(l)
	# dây điện võng giữa các cột (nhiều sợi, độ cao khác nhau; nhịp dài võng nhiều hơn)
	for nh in nhip:
		var p0: Vector3 = cot[nh[0]]["pos"]
		var p1: Vector3 = cot[nh[1]]["pos"]
		var vong: float = clampf(p0.distance_to(p1) / 40.0, 0.25, 0.8)
		for k in 4:
			var h: float = 6.3 + float(k) * 0.22
			var mid: Vector3 = (p0 + p1) / 2.0 + Vector3(0, h - vong - float(k) * 0.1, 0)
			beam(self, p0 + Vector3(0, h, 0), mid, 0.015, wire)
			beam(self, mid, p1 + Vector3(0, h, 0), 0.015, wire)


## Ban đêm: bật đèn cửa sổ, biển hiệu, đèn đường. t = 0 (ngày) .. 1 (đêm)
## Đèn buổi tối. t: độ tối (0 ngày - 1 đêm), h: giờ trong ngày (có phần lẻ).
## - Nhà dân (cửa sổ) và biển hiệu: bật khi trời bắt đầu tối; từ 22:30 tắt dần mỗi nhà một lúc, 23:30 tắt hết
##   (đến sáng không bật lại).
## - Đèn đường: sáng suốt đêm theo độ tối.
func set_night(t: float, h: float = 20.0) -> void:
	var khuya: bool = h < 5.5
	for i in window_mats.size():
		var tat: float = 22.5 + _ngau_nhien(i, 17) * 1.0
		var bat: bool = not khuya and h < tat
		(window_mats[i] as StandardMaterial3D).emission_energy_multiplier = (t * (1.2 + 1.2 * float(i % 3) / 2.0)) if bat else 0.0
	for i in sign_mats.size():
		var tat2: float = 22.5 + _ngau_nhien(i, 41) * 1.0
		var bat2: bool = not khuya and h < tat2
		(sign_mats[i] as StandardMaterial3D).emission_energy_multiplier = (t * 1.5) if bat2 else 0.0
	for m in lamp_bulbs:
		(m as StandardMaterial3D).emission_energy_multiplier = t * 2.5
	for l in lamps:
		(l as SpotLight3D).light_energy = t * 9.0


## Số giả ngẫu nhiên cố định 0..1 theo chỉ số (mỗi nhà một giờ tắt đèn riêng, không đổi giữa các lần gọi).
static func _ngau_nhien(i: int, muoi: int) -> float:
	var x: int = (i * 73856093) ^ (muoi * 19349663)
	x = (x ^ (x >> 13)) * 1274126177
	return float(absi(x) % 10007) / 10007.0


# ====================================================================== người

const SKINS: Array = [Color(0.93, 0.76, 0.6), Color(0.85, 0.66, 0.5), Color(0.76, 0.57, 0.42), Color(0.95, 0.8, 0.66)]
const HAIRS: Array = [Color(0.06, 0.05, 0.05), Color(0.12, 0.08, 0.06), Color(0.2, 0.15, 0.1)]
const PANTS: Array = [Color(0.15, 0.17, 0.25), Color(0.25, 0.22, 0.2), Color(0.1, 0.1, 0.12), Color(0.35, 0.33, 0.3), Color(0.3, 0.4, 0.55)]


## Dựng một người low-poly, gốc ở chân. Trả về các khớp để làm chuyển động đi bộ.
## o: shirt, pants, skin, hair, female (tóc dài), hat (nón lá), rng
func humanoid(parent: Node3D, o: Dictionary = {}) -> Dictionary:
	var r: RandomNumberGenerator = o.get("rng", rng)
	var root: Node3D = Node3D.new()
	root.name = "Body"
	parent.add_child(root)
	var skin: Color = o.get("skin", SKINS[r.randi_range(0, SKINS.size() - 1)])
	var shirt: Color = o.get("shirt", Color.from_hsv(r.randf(), r.randf_range(0.25, 0.7), r.randf_range(0.45, 0.92)))
	var pants: Color = o.get("pants", PANTS[r.randi_range(0, PANTS.size() - 1)])
	var hair: Color = o.get("hair", HAIRS[r.randi_range(0, HAIRS.size() - 1)])
	var female: bool = bool(o.get("female", r.randf() < 0.5))
	var sk: StandardMaterial3D = mat(skin, 0.8)
	var sh: StandardMaterial3D = mat(shirt, 0.85)
	var pm: StandardMaterial3D = mat(pants, 0.9)
	var hm: StandardMaterial3D = mat(hair, 0.7)
	var shoe: StandardMaterial3D = mat(Color(0.1, 0.1, 0.1))
	var legs: Array = []
	for sx in [-0.1, 0.1]:
		var hip: Node3D = Node3D.new()
		hip.position = Vector3(sx, 0.86, 0)
		root.add_child(hip)
		deco(hip, Vector3(0.15, 0.82, 0.17), Vector3(0, -0.41, 0), pm)
		deco(hip, Vector3(0.15, 0.08, 0.26), Vector3(0, -0.82, -0.04), shoe)
		legs.append(hip)
	deco(root, Vector3(0.42, 0.62, 0.24), Vector3(0, 1.17, 0), sh)
	var arms: Array = []
	for sx in [-0.27, 0.27]:
		var sho: Node3D = Node3D.new()
		sho.position = Vector3(sx, 1.44, 0)
		root.add_child(sho)
		deco(sho, Vector3(0.12, 0.34, 0.13), Vector3(0, -0.15, 0), sh)
		deco(sho, Vector3(0.1, 0.3, 0.11), Vector3(0, -0.45, 0), sk)
		arms.append(sho)
	deco(root, Vector3(0.12, 0.08, 0.12), Vector3(0, 1.51, 0), sk)
	var head: Node3D = Node3D.new()
	head.position = Vector3(0, 1.66, 0)
	root.add_child(head)
	deco(head, Vector3(0.24, 0.26, 0.24), Vector3.ZERO, sk)
	deco(head, Vector3(0.26, 0.09, 0.26), Vector3(0, 0.12, 0.0), hm)
	deco(head, Vector3(0.26, 0.16, 0.06), Vector3(0, 0.04, 0.11), hm)
	if female:
		deco(head, Vector3(0.26, 0.4, 0.08), Vector3(0, -0.1, 0.12), hm)
	# mắt
	for ex in [-0.055, 0.055]:
		deco(head, Vector3(0.035, 0.035, 0.01), Vector3(ex, 0.01, -0.121), mat(Color(0.05, 0.05, 0.05)))
	if bool(o.get("hat", false)):
		var cone: MeshInstance3D = cyl(head, 0.0, 0.32, 0.2, Vector3(0, 0.23, 0), mat(Color(0.88, 0.8, 0.55)))
		cone.name = "NonLa"
	return {"root": root, "legs": legs, "arms": arms}


## Cử động đi bộ: phase tăng theo thời gian; moving = false thì đứng yên
func animate_walk(parts: Dictionary, phase: float, moving: bool) -> void:
	var a: float = sin(phase) * 0.55 if moving else 0.0
	var legs: Array = parts.get("legs", [])
	var arms: Array = parts.get("arms", [])
	if legs.size() == 2:
		(legs[0] as Node3D).rotation.x = a
		(legs[1] as Node3D).rotation.x = -a
	if arms.size() == 2:
		(arms[0] as Node3D).rotation.x = -a * 0.8
		(arms[1] as Node3D).rotation.x = a * 0.8


# ====================================================================== gạch vỉa hè 3D, hố bong gạch, lá rụng

const TILE_P: float = 0.3      # chu kỳ viên gạch (khớp texture: 8 viên / 2,4 m)
const TILE_T: float = 0.06     # độ dày viên gạch
const ROAD_Y: float = -0.15     # mặt đường nhựa thấp hơn mặt vỉa hè 15 cm
const BO_VIA_W: float = 0.2     # bề rộng viên bó vỉa
const NHUA_LAP_M: float = 4.0   # texture nhựa đường lặp mỗi 4 m
const DUONG: String = "res://textures/duong/"
var road_rects: Array = []      # lòng đường (Rect2 theo x, z), main dùng để tính độ cao chân người
const TILE_OCT_MODEL: String = "res://models/via_he/gach_bat_giac.glb"
const TILE_SQ_MODEL: String = "res://models/via_he/gach_vuong.glb"
const LEAF_MODEL: String = "res://models/via_he/la_rung.glb"
var dmg_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _sand: StandardMaterial3D
var sidewalk_mat: Material  # vật liệu mặt gạch (texture theo toạ độ thế giới) - gạch 3D tại chỗ dùng chung để liền mạch


func _sand_mat() -> StandardMaterial3D:
	if _sand != null:
		return _sand
	var img: Image = Image.create(64, 64, false, Image.FORMAT_RGB8)
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = 515
	for y in 64:
		for x in 64:
			var v: float = r.randf_range(-0.07, 0.07)
			if r.randf() < 0.04:
				v -= 0.18  # sỏi sẫm
			img.set_pixel(x, y, Color(0.56 + v, 0.5 + v, 0.41 + v))
	_sand = StandardMaterial3D.new()
	_sand.albedo_texture = ImageTexture.create_from_image(img)
	_sand.uv1_triplanar = true
	_sand.uv1_world_triplanar = true
	_sand.uv1_scale = Vector3.ONE / 0.35
	_sand.roughness = 1.0
	return _sand


var _slab_rects: Array = []


## Lát mặt gạch thành các tấm chữ nhật, chừa ra hình chữ nhật của từng hố.
func _build_slabs(size: Vector3, holes: Array, tile: Material) -> void:
	var x0: float = -size.x / 2.0
	var x1: float = size.x / 2.0
	var z0: float = -size.z / 2.0
	var z1: float = size.z / 2.0
	var xs: Array = [x0, x1]
	for h in holes:
		var hr: Rect2 = h["rect"]
		xs.append(hr.position.x)
		xs.append(hr.end.x)
	xs.sort()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in xs.size() - 1:
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		if xb - xa < 0.001:
			continue
		var cuts: Array = []
		for h in holes:
			var hr2: Rect2 = h["rect"]
			if hr2.position.x < xb - 0.0001 and hr2.end.x > xa + 0.0001:
				cuts.append(Vector2(hr2.position.y, hr2.end.y))
		cuts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var cur: float = z0
		for c in cuts:
			if c.x > cur + 0.0001:
				_slab(st, xa, xb, cur, c.x)
			cur = maxf(cur, c.y)
		if z1 > cur + 0.0001:
			_slab(st, xa, xb, cur, z1)
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = tile
	add_child(mi)
	# va chạm từng tấm gạch (mặt trên y = 0)
	var sb: StaticBody3D = StaticBody3D.new()
	for r in _slab_rects:
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = Vector3(r.size.x, TILE_T, r.size.y)
		cs.shape = bs
		cs.position = Vector3(r.get_center().x, -TILE_T / 2.0, r.get_center().y)
		sb.add_child(cs)
	add_child(sb)


## Một tấm gạch chữ nhật: mặt trên (UV theo toạ độ thế giới để khớp texture) + 4 mặt bên dày 6 cm.
func _slab(st: SurfaceTool, xa: float, xb: float, za: float, zb: float) -> void:
	_slab_rects.append(Rect2(xa, za, xb - xa, zb - za))
	var k: float = 1.0 / SIDEWALK_REPEAT_M
	var y0: float = -TILE_T
	_quad(st, [Vector3(xa, 0, za), Vector3(xb, 0, za), Vector3(xb, 0, zb), Vector3(xa, 0, zb)], Vector3.UP, k)
	_quad(st, [Vector3(xa, 0, zb), Vector3(xb, 0, zb), Vector3(xb, y0, zb), Vector3(xa, y0, zb)], Vector3.BACK, k)
	_quad(st, [Vector3(xb, 0, za), Vector3(xa, 0, za), Vector3(xa, y0, za), Vector3(xb, y0, za)], Vector3.FORWARD, k)
	_quad(st, [Vector3(xb, 0, zb), Vector3(xb, 0, za), Vector3(xb, y0, za), Vector3(xb, y0, zb)], Vector3.RIGHT, k)
	_quad(st, [Vector3(xa, 0, za), Vector3(xa, 0, zb), Vector3(xa, y0, zb), Vector3(xa, y0, za)], Vector3.LEFT, k)


func _quad(st: SurfaceTool, v: Array, n: Vector3, k: float) -> void:
	# thứ tự đỉnh theo chiều kim đồng hồ khi nhìn từ phía pháp tuyến (mặt trước của Godot)
	for idx in [0, 1, 2, 0, 2, 3]:
		var p: Vector3 = v[idx]
		st.set_normal(n)
		if n == Vector3.UP:
			st.set_uv(Vector2(p.x, p.z) * k)
		elif absf(n.x) > 0.5:
			st.set_uv(Vector2(p.z, -p.y) * k)
		else:
			st.set_uv(Vector2(p.x, -p.y) * k)
		st.add_vertex(p)


## Chọn chỗ vỉa hè bị bong gạch. walks: các Rect2 (x, z) của vỉa hè; avoid: các điểm cần tránh.
func plan_holes(walks: Array, avoid: Array, count: int) -> Array:
	dmg_rng.seed = 6060
	var out: Array = []
	var tries: int = 0
	while out.size() < count and tries < 600:
		tries += 1
		var r: Rect2 = walks[dmg_rng.randi_range(0, walks.size() - 1)]
		var cw: int = dmg_rng.randi_range(4, 6)
		var cd: int = dmg_rng.randi_range(3, 5)
		var w: float = float(cw) * TILE_P
		var d: float = float(cd) * TILE_P
		if r.size.x < w + 1.2 or r.size.y < d + 1.2:
			continue
		var x: float = ceilf(dmg_rng.randf_range(r.position.x + 0.5, r.end.x - 0.5 - w) / TILE_P) * TILE_P
		var z: float = ceilf(dmg_rng.randf_range(r.position.y + 0.5, r.end.y - 0.5 - d) / TILE_P) * TILE_P
		var rect: Rect2 = Rect2(x, z, w, d)
		if not r.encloses(rect):
			continue
		var bad: bool = false
		for o in out:
			if (o["rect"] as Rect2).grow(1.5).intersects(rect):
				bad = true
		for a in avoid:
			if rect.grow(1.4).has_point(Vector2(a.x, a.z)):
				bad = true
		if bad:
			continue
		var missing: Dictionary = {}
		missing[Vector2i(dmg_rng.randi_range(1, cw - 2), dmg_rng.randi_range(1, cd - 2))] = true
		var want: int = dmg_rng.randi_range(2, mini(7, (cw - 2) * (cd - 2)))
		var guard: int = 0
		var dirs: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		while missing.size() < want and guard < 60:
			guard += 1
			var keys: Array = missing.keys()
			var k: Vector2i = keys[dmg_rng.randi_range(0, keys.size() - 1)]
			var nb: Vector2i = k + (dirs[dmg_rng.randi_range(0, 3)] as Vector2i)
			if nb.x >= 1 and nb.x <= cw - 2 and nb.y >= 1 and nb.y <= cd - 2:
				missing[nb] = true
		out.append({"rect": rect, "cw": cw, "cd": cd, "missing": missing})
	return out


func _put(parent: Node3D, ps: PackedScene, pos: Vector3, rot: Vector3, top: Material = null, collide: bool = false) -> void:
	var n: Node3D = ps.instantiate()
	n.position = pos
	n.rotation = rot
	parent.add_child(n)
	if collide:
		add_model_collision(n, ps.resource_path)
	if top != null:
		for c in n.find_children("*", "MeshInstance3D", true, false):
			(c as MeshInstance3D).set_surface_override_material(0, top)


## Va chạm một ô gạch còn nằm trong vùng hố (mặt trên y = 0).
func _o_gach(parent: Node3D, c: Vector3) -> void:
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(TILE_P, TILE_T, TILE_P)
	cs.shape = bs
	b.position = c + Vector3(0, -TILE_T / 2.0, 0)
	b.add_child(cs)
	parent.add_child(b)


## Dựng các viên gạch 3D trong vùng hố: gạch còn lại, gạch lỏng quanh hố, đống gạch bị cạy chất bên cạnh.
func build_tile_patches(holes: Array) -> void:
	if holes.is_empty() or not ResourceLoader.exists(TILE_OCT_MODEL) or not ResourceLoader.exists(TILE_SQ_MODEL):
		return
	var oct: PackedScene = load(TILE_OCT_MODEL)
	var sq: PackedScene = load(TILE_SQ_MODEL)
	for h in holes:
		var root: Node3D = Node3D.new()
		add_child(root)
		var R: Rect2 = h["rect"]
		var cw: int = h["cw"]
		var cd: int = h["cd"]
		var missing: Dictionary = h["missing"]
		for i in cw:
			for j in cd:
				var key: Vector2i = Vector2i(i, j)
				if missing.has(key):
					continue
				var near: bool = missing.has(key + Vector2i(1, 0)) or missing.has(key - Vector2i(1, 0)) or missing.has(key + Vector2i(0, 1)) or missing.has(key - Vector2i(0, 1))
				var c: Vector3 = Vector3(R.position.x + (float(i) + 0.5) * TILE_P, 0.002, R.position.y + (float(j) + 0.5) * TILE_P)
				var rot: Vector3 = Vector3.ZERO
				if near:
					# gạch lỏng: lún / kênh nhẹ
					c.y += dmg_rng.randf_range(-0.014, 0.01)
					rot = Vector3(dmg_rng.randf_range(-0.06, 0.06), dmg_rng.randf_range(-0.04, 0.04), dmg_rng.randf_range(-0.06, 0.06))
				_put(root, oct, c, rot, sidewalk_mat)
				_o_gach(root, Vector3(c.x, 0, c.z))
		var loose_sq: int = 0
		for i in cw + 1:
			for j in cd + 1:
				var adj: int = 0
				for di in [-1, 0]:
					for dj in [-1, 0]:
						if missing.has(Vector2i(i + di, j + dj)):
							adj += 1
				if adj >= 2 or (adj == 1 and dmg_rng.randf() < 0.5):
					loose_sq += 1
					continue
				var c2: Vector3 = Vector3(R.position.x + float(i) * TILE_P, 0.002, R.position.y + float(j) * TILE_P)
				var rot2: Vector3 = Vector3.ZERO
				if adj == 1:
					c2.y += dmg_rng.randf_range(-0.01, 0.008)
					rot2 = Vector3(dmg_rng.randf_range(-0.08, 0.08), 0, dmg_rng.randf_range(-0.08, 0.08))
				_put(root, sq, c2, rot2, sidewalk_mat)
		# (bỏ đống gạch cạy chất cạnh hố: dễ làm nhân vật kẹt khi bước / nhảy lên)


## Rải lá vàng rụng trên vỉa hè (MultiMesh, nhiều quanh gốc cây).
func scatter_leaves(walks: Array, trees: Array, holes: Array, density: float = 0.9) -> void:
	if not ResourceLoader.exists(LEAF_MODEL):
		return
	var tmp: Node = (load(LEAF_MODEL) as PackedScene).instantiate()
	var meshes: Array = []
	for c in tmp.find_children("*", "MeshInstance3D", true, false):
		meshes.append((c as MeshInstance3D).mesh)
	tmp.free()
	if meshes.is_empty():
		return
	var weights: Array = [0.42, 0.2, 0.16, 0.22]
	var lr: RandomNumberGenerator = RandomNumberGenerator.new()
	lr.seed = 909
	var per: Array = []
	for m in meshes:
		per.append([])
	var add_leaf: Callable = func(x: float, z: float) -> void:
		for h in holes:
			if (h["rect"] as Rect2).grow(0.05).has_point(Vector2(x, z)):
				return
		var pick: float = lr.randf()
		var idx: int = 0
		var acc: float = 0.0
		for wi in meshes.size():
			acc += weights[wi % weights.size()]
			if pick <= acc:
				idx = wi
				break
		var b: Basis = Basis.from_euler(Vector3(lr.randf_range(-0.18, 0.18), lr.randf() * TAU, lr.randf_range(-0.18, 0.18)))
		b = b.scaled(Vector3.ONE * lr.randf_range(0.9, 1.5))
		per[idx].append(Transform3D(b, Vector3(x, 0.004 + lr.randf() * 0.004, z)))
	for r in walks:
		var rr: Rect2 = r
		var n: int = int(rr.get_area() * density)
		for i in n:
			add_leaf.call(lr.randf_range(rr.position.x, rr.end.x), lr.randf_range(rr.position.y, rr.end.y))
	for t in trees:
		var tp: Vector3 = t
		for i in 160:
			var ang: float = lr.randf() * TAU
			var rad: float = absf(lr.randfn(0.0, 1.6)) + 0.35
			add_leaf.call(tp.x + cos(ang) * rad, tp.z + sin(ang) * rad)
	for i in meshes.size():
		var list: Array = per[i]
		if list.is_empty():
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, list[k])
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)


# ====================================================================== đụn lá khô / đụn rác

const DRY_TINTS: Array = [Color(0.62, 0.46, 0.38), Color(0.5, 0.36, 0.3), Color(0.72, 0.6, 0.5), Color(0.44, 0.3, 0.27), Color(0.58, 0.42, 0.37), Color(0.78, 0.68, 0.58)]
const PILE_LEAF_WEIGHTS: Dictionary = {"la_nau": 0.6, "la_cam": 0.22, "la_vang": 0.13, "la_vang_xanh": 0.05}
var _pile_meshes: Array = []
var _pile_mats: Array = []
var _pile_names: Array = []


func _ensure_pile_meshes() -> bool:
	if not _pile_meshes.is_empty():
		return true
	if not ResourceLoader.exists(LEAF_MODEL):
		return false
	var tmp: Node = (load(LEAF_MODEL) as PackedScene).instantiate()
	for c in tmp.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (c as MeshInstance3D).mesh
		var src: Material = mesh.surface_get_material(0)
		var m2: StandardMaterial3D = (src as StandardMaterial3D).duplicate() if src is StandardMaterial3D else StandardMaterial3D.new()
		m2.vertex_color_use_as_albedo = true  # nhân màu từng lá (MultiMesh) -> lá khô nhiều sắc nâu
		m2.cull_mode = BaseMaterial3D.CULL_DISABLED
		_pile_meshes.append(mesh)
		_pile_mats.append(m2)
		_pile_names.append(String(c.name).to_lower())
	tmp.free()
	return not _pile_meshes.is_empty()


func _pick_leaf(r: RandomNumberGenerator) -> int:
	var total: float = 0.0
	for n in _pile_names:
		total += float(PILE_LEAF_WEIGHTS.get(_leaf_key(n), 0.1))
	var x: float = r.randf() * total
	for i in _pile_names.size():
		x -= float(PILE_LEAF_WEIGHTS.get(_leaf_key(_pile_names[i]), 0.1))
		if x <= 0.0:
			return i
	return 0


func _leaf_key(n: String) -> String:
	for k in PILE_LEAF_WEIGHTS.keys():
		if n.begins_with(k) and not (k == "la_vang" and n.begins_with("la_vang_xanh")):
			return k
	return n


## Dựng một đụn lá khô (rất nhiều lá gom lại thành ụ) vào node vis. Trả về Vector2(bán kính, chiều cao).
func build_leaf_pile(vis: Node3D, kind: String, r: RandomNumberGenerator) -> Vector2:
	var R: float = r.randf_range(0.38, 0.5)
	var H: float = r.randf_range(0.27, 0.36) * (0.85 if kind == "trash" else 1.0)
	# lõi sẫm màu bên trong để không nhìn xuyên qua kẽ lá
	var core: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = R * 0.7
	sm.height = H * 1.5
	sm.radial_segments = 12
	sm.rings = 6
	core.mesh = sm
	core.material_override = mat(Color(0.2, 0.13, 0.08), 1.0)
	vis.add_child(core)
	if not _ensure_pile_meshes():
		core.material_override = mat(Color(0.55, 0.36, 0.18), 1.0)
		return Vector2(R, H)
	var per: Array = []
	for i in _pile_meshes.size():
		per.append([])
	var n_main: int = 175 if kind == "leaves" else 110
	for i in n_main:
		var u: float = sqrt(r.randf())
		var th: float = r.randf() * TAU
		var h: float = H * pow(maxf(0.0, 1.0 - u * u), 0.7)
		var p: Vector3 = Vector3(cos(th) * u * R, maxf(0.012, h - r.randf_range(0.0, 0.04)), sin(th) * u * R)
		var nrm: Vector3 = Vector3(cos(th) * u * 1.3, 1.0, sin(th) * u * 1.3).normalized()
		var b: Basis = Basis(Quaternion(Vector3.UP, nrm)) * Basis(Vector3.UP, r.randf() * TAU)
		b = b * Basis(Vector3.RIGHT, r.randf_range(-1.0, 1.0)) * Basis(Vector3.BACK, r.randf_range(-0.7, 0.7))
		b = b.scaled(Vector3.ONE * r.randf_range(1.8, 2.8))
		per[_pick_leaf(r)].append([Transform3D(b, p), DRY_TINTS[r.randi_range(0, DRY_TINTS.size() - 1)]])
	# lá rơi vãi quanh chân đụn
	for i in 30:
		var th2: float = r.randf() * TAU
		var rr: float = R * r.randf_range(0.95, 1.8)
		var b2: Basis = Basis.from_euler(Vector3(r.randf_range(-0.25, 0.25), r.randf() * TAU, r.randf_range(-0.25, 0.25))).scaled(Vector3.ONE * r.randf_range(1.3, 2.0))
		per[_pick_leaf(r)].append([Transform3D(b2, Vector3(cos(th2) * rr, 0.008, sin(th2) * rr)), DRY_TINTS[r.randi_range(0, DRY_TINTS.size() - 1)]])
	for i in _pile_meshes.size():
		var list: Array = per[i]
		if list.is_empty():
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _pile_meshes[i]
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, list[k][0])
			mm.set_instance_color(k, list[k][1])
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = _pile_mats[i]
		vis.add_child(mmi)
	# vài cành que khô chọc ra
	for i in r.randi_range(2, 4):
		var tw: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.003
		cm.bottom_radius = 0.005
		cm.height = r.randf_range(0.3, 0.55)
		cm.radial_segments = 5
		tw.mesh = cm
		tw.material_override = mat(Color(0.42, 0.36, 0.3), 1.0)
		var th3: float = r.randf() * TAU
		tw.position = Vector3(cos(th3) * R * 0.4, H * 0.45, sin(th3) * R * 0.4)
		tw.rotation = Vector3(r.randf_range(1.0, 1.4), th3, 0)
		vis.add_child(tw)
	return Vector2(R, H)


## Rác lẫn trong đụn: túi nilon, cốc nhựa, giấy, lon, chai.
func add_trash_bits(vis: Node3D, R: float, H: float, r: RandomNumberGenerator) -> void:
	var n: int = r.randi_range(6, 9)
	for i in n:
		var u: float = sqrt(r.randf()) * 0.9
		var th: float = r.randf() * TAU
		var h: float = H * pow(maxf(0.0, 1.0 - u * u), 0.7)
		var p: Vector3 = Vector3(cos(th) * u * R, h - 0.02, sin(th) * u * R)
		var mi: MeshInstance3D = MeshInstance3D.new()
		var kind: int = r.randi_range(0, 4)
		match kind:
			0, 1:  # túi nilon
				var sp: SphereMesh = SphereMesh.new()
				var rad: float = r.randf_range(0.07, 0.13)
				sp.radius = rad
				sp.height = rad * r.randf_range(1.0, 1.5)
				sp.radial_segments = 7
				sp.rings = 4
				mi.mesh = sp
				var bag_cols: Array = [Color(0.06, 0.06, 0.07), Color(0.06, 0.06, 0.07), Color(0.14, 0.24, 0.45), Color(0.5, 0.12, 0.1), Color(0.82, 0.82, 0.8)]
				mi.material_override = mat(bag_cols[r.randi_range(0, 4)], 0.35)
				mi.scale = Vector3(1.0, r.randf_range(0.6, 0.9), r.randf_range(0.8, 1.2))
			2:  # cốc nhựa / lon
				var cy: CylinderMesh = CylinderMesh.new()
				var can: bool = r.randf() < 0.5
				cy.top_radius = 0.033 if can else 0.042
				cy.bottom_radius = 0.033 if can else 0.03
				cy.height = 0.12 if can else 0.1
				cy.radial_segments = 10
				mi.mesh = cy
				var m: StandardMaterial3D = mat(Color(0.75, 0.1, 0.1) if can else Color(0.92, 0.92, 0.9), 0.3)
				m.metallic = 0.6 if can else 0.0
				mi.material_override = m
				mi.rotation = Vector3(r.randf_range(1.1, 1.6), r.randf() * TAU, 0)
			3:  # giấy, hộp xốp
				var bx: BoxMesh = BoxMesh.new()
				bx.size = Vector3(r.randf_range(0.1, 0.18), 0.004, r.randf_range(0.08, 0.14))
				mi.mesh = bx
				mi.material_override = mat(Color(0.88, 0.86, 0.8), 0.9)
				mi.rotation = Vector3(r.randf_range(-0.8, 0.8), r.randf() * TAU, r.randf_range(-0.8, 0.8))
			_:  # chai nhựa
				var cy2: CylinderMesh = CylinderMesh.new()
				cy2.top_radius = 0.02
				cy2.bottom_radius = 0.035
				cy2.height = 0.2
				cy2.radial_segments = 10
				mi.mesh = cy2
				var mb: StandardMaterial3D = mat(Color(0.7, 0.85, 0.8), 0.15)
				mi.material_override = mb
				mi.rotation = Vector3(r.randf_range(1.2, 1.5), r.randf() * TAU, 0)
		mi.position = p
		vis.add_child(mi)


# ====================================================================== tường gạch bao quanh khu phố

const WALL_H: float = 3.2         # cao tường
const WALL_T: float = 0.22        # dày tường
const BRICK_TILE_M: float = 16.0  # gạch nền lặp liền mạch mỗi 16 m


## Tường gạch cũ liền một dải quanh 4 cạnh phố (tạo bằng tools/tao_tuong_lien.py):
## gạch nền xây tay + lớp ố/bóng/ẩm riêng từng cạnh (không lặp), khối vữa nhiều tầng nổi khỏi gạch
## (lót trắng mỏng, vữa vàng, lớp sơn), chữ quảng cáo vẽ tay rải dọc tường.
func build_perimeter_wall(hw: float, hd: float) -> void:
	var sides: Array = [
		[Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd), Vector3(0, 0, 1)],
		[Vector3(hw, 0, -hd), Vector3(hw, 0, hd), Vector3(-1, 0, 0)],
		[Vector3(hw, 0, hd), Vector3(-hw, 0, hd), Vector3(0, 0, -1)],
		[Vector3(-hw, 0, hd), Vector3(-hw, 0, -hd), Vector3(1, 0, 0)],
	]
	var white: StandardMaterial3D = StandardMaterial3D.new()
	white.albedo_color = Color(0.82, 0.8, 0.74)   # vữa lót xám trắng
	white.roughness = 1.0
	var decals: Array = []
	if FileAccess.file_exists("res://textures/tuong/chu_son.json"):
		decals = JSON.parse_string(FileAccess.get_file_as_string("res://textures/tuong/chu_son.json"))
	for i in sides.size():
		var a: Vector3 = sides[i][0]
		var b: Vector3 = sides[i][1]
		var n: Vector3 = sides[i][2]
		var length: float = a.distance_to(b)
		var dir: Vector3 = (b - a) / length
		var root: Node3D = Node3D.new()
		root.transform = Transform3D(Basis(dir, Vector3.UP, n), a)  # x dọc tường, y lên, z ra phố
		add_child(root)
		# gạch nền: mặt trong, đỉnh, mặt ngoài
		var mat_b: StandardMaterial3D = StandardMaterial3D.new()
		if ResourceLoader.exists("res://textures/tuong/gach_nen.jpg"):
			mat_b.albedo_texture = load("res://textures/tuong/gach_nen.jpg")
			mat_b.normal_enabled = true
			mat_b.normal_texture = load("res://textures/tuong/gach_nen_normal.png")
			mat_b.normal_scale = 1.2
		else:
			mat_b.albedo_color = Color(0.7, 0.36, 0.22)
		var ban: String = "res://textures/tuong/tuong_ban_%d.png" % i
		if ResourceLoader.exists(ban):
			mat_b.detail_enabled = true
			mat_b.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			mat_b.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			mat_b.detail_albedo = load(ban)
		mat_b.roughness = 0.92
		mat_b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ur: float = length / BRICK_TILE_M
		_wall_quad(st, [Vector3(0, WALL_H, 0), Vector3(length, WALL_H, 0), Vector3(length, 0, 0), Vector3(0, 0, 0)], Vector3.BACK,
				[Vector2(0, 0), Vector2(ur, 0), Vector2(ur, 1), Vector2(0, 1)], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		_wall_quad(st, [Vector3(0, WALL_H, -WALL_T), Vector3(length, WALL_H, -WALL_T), Vector3(length, WALL_H, 0), Vector3(0, WALL_H, 0)], Vector3.UP,
				[Vector2(0, 0), Vector2(ur, 0), Vector2(ur, 0.02), Vector2(0, 0.02)], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.01), Vector2(0, 0.01)])
		_wall_quad(st, [Vector3(length, WALL_H, -WALL_T), Vector3(0, WALL_H, -WALL_T), Vector3(0, 0, -WALL_T), Vector3(length, 0, -WALL_T)], Vector3.FORWARD,
				[Vector2(ur, 0), Vector2(0, 0), Vector2(0, 1), Vector2(ur, 1)], [Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)])
		st.generate_tangents()
		var wmi: MeshInstance3D = MeshInstance3D.new()
		wmi.mesh = st.commit()
		wmi.material_override = mat_b
		root.add_child(wmi)
		# khối vữa nhiều tầng
		var gp: String = "res://models/tuong/tuong_canh_%d.glb" % i
		if ResourceLoader.exists(gp):
			var yellow: StandardMaterial3D = StandardMaterial3D.new()
			yellow.albedo_texture = load("res://textures/tuong/vua_mau_%d.jpg" % i)
			yellow.roughness = 0.95
			yellow.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			var midm: StandardMaterial3D = StandardMaterial3D.new()
			midm.albedo_texture = yellow.albedo_texture
			midm.albedo_color = Color(0.86, 0.8, 0.72)   # lớp vữa trát be sẫm hơn lớp sơn
			midm.roughness = 1.0
			var pl: Node3D = (load(gp) as PackedScene).instantiate()
			root.add_child(pl)
			for mi in pl.find_children("*", "MeshInstance3D", true, false):
				var m: MeshInstance3D = mi
				for k in m.mesh.get_surface_count():
					var sm: Material = m.mesh.surface_get_material(k)
					var nm: String = sm.resource_name if sm != null else ""
					if nm.begins_with("VuaVang"):
						m.set_surface_override_material(k, yellow)
					elif nm.begins_with("VuaNen"):
						m.set_surface_override_material(k, midm)
					else:
						m.set_surface_override_material(k, white)
		# chữ sơn vẽ tay (trên lớp sơn trên cùng)
		for dcl in decals:
			if int(dcl["side"]) != i:
				continue
			var q: MeshInstance3D = MeshInstance3D.new()
			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(float(dcl["w"]), float(dcl["h"]))
			q.mesh = qm
			var dm: StandardMaterial3D = StandardMaterial3D.new()
			dm.albedo_texture = load("res://textures/tuong/" + str(dcl["file"]))
			dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			dm.roughness = 0.8
			q.material_override = dm
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			q.position = Vector3(float(dcl["x"]) + float(dcl["w"]) / 2.0, float(dcl["y"]) + float(dcl["h"]) / 2.0, 0.0258)
			root.add_child(q)


func _wall_quad(st: SurfaceTool, v: Array, n: Vector3, uv: Array, uv2: Array) -> void:
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uv[idx])
		st.set_uv2(uv2[idx])
		st.add_vertex(v[idx])
