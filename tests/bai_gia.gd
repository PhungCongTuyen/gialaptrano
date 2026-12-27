class_name BaiGia
extends Node3D
## Bản đồ giả cho quán trà: chỉ đủ thứ QuanTra cần (chạy nhanh, không dựng phố). that = true: đồ vật thật, màu đơn giản để soi động tác
static var that: bool = false
const MAU: Dictionary = {"go": Color(0.45, 0.28, 0.14), "su": Color(0.9, 0.9, 0.88), "dong_tho": Color(0.6, 0.45, 0.2), "may": Color(0.75, 0.58, 0.35), "vai_do": Color(0.7, 0.12, 0.14), "inox": Color(0.75, 0.76, 0.78), "nhom": Color(0.6, 0.61, 0.62), "nhua_ghe": Color(0.75, 0.13, 0.12), "nhua_ban": Color(0.12, 0.3, 0.65), "nhua_nap": Color(0.2, 0.4, 0.8), "nhua_trong": Color(0.75, 0.82, 0.88), "da_lanh": Color(0.85, 0.92, 0.95), "son_canh": Color(0.85, 0.85, 0.8), "tay_nam": Color(0.3, 0.3, 0.32), "son_ke": Color(0.4, 0.4, 0.42), "bat_do": Color(0.7, 0.2, 0.15), "bat_kem": Color(0.85, 0.8, 0.65)}
var _luoi_rieng: Dictionary = {}
var kho: Kho = Kho.new()
var nguoi: Node3D
func _init() -> void:
	nguoi = Node3D.new()
	add_child(nguoi)
	nguoi.position = Vector3(-23.5, 0.15, -13.5)
static func luoi(ten: String) -> Mesh:
	var g: GLTFDocument = GLTFDocument.new()
	var s: GLTFState = GLTFState.new()
	g.append_from_file("res://models/do/%s.glb" % ten, s)
	var n: Node = g.generate_scene(s)
	var m: ArrayMesh = null
	for x in n.find_children("*", "", true, false):
		if x is MeshInstance3D:
			m = x.mesh
		elif x is ImporterMeshInstance3D:
			m = x.mesh.get_mesh()
	for i in m.get_surface_count():
		var t: String = m.surface_get_name(i)
		if m.surface_get_material(i) != null: t = m.surface_get_material(i).resource_name
		var v: StandardMaterial3D = StandardMaterial3D.new()
		v.albedo_color = MAU.get(t, Color(0.6, 0.55, 0.5))
		v.roughness = 0.6
		v.cull_mode = BaseMaterial3D.CULL_DISABLED
		v.set_meta("ten", t)
		m.surface_set_material(i, v)
	n.free()
	return m
func _lay_luoi(ten: String) -> Mesh:
	return luoi(ten) if that else ArrayMesh.new()
class Kho:
	func lay(_a: String, _b: String) -> Material:
		if not BaiGia.that:
			return null
		var v: StandardMaterial3D = StandardMaterial3D.new()
		v.albedo_color = Color(0.15, 0.3, 0.7) if _b.ends_with("xanh") else (Color(0.86, 0.85, 0.8) if _b == "sc_trang" else Color(0.75, 0.13, 0.12))
		v.cull_mode = BaseMaterial3D.CULL_DISABLED
		return v
