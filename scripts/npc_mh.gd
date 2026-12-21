extends RefCounted
class_name NpcMh
# NPC MetaHuman: glb có 3 mức chi tiết (mesh tên ..._L0 gần, _L1 giữa, _L2 xa). Gọi NpcMh.dat_lod(nut) sau khi instantiate.
const GAN := 6.0   # dưới ngưỡng này dùng L0
const XA := 18.0   # trên ngưỡng này dùng L2

static func dat_lod(goc: Node, gan: float = GAN, xa: float = XA) -> void:
	for n in goc.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		var ten := String(m.name)
		if ten.ends_with("_L0"):
			m.visibility_range_begin = 0.0
			m.visibility_range_end = gan
		elif ten.ends_with("_L1"):
			m.visibility_range_begin = gan
			m.visibility_range_end = xa
		elif ten.ends_with("_L2"):
			m.visibility_range_begin = xa
			m.visibility_range_end = 0.0
		else:
			continue
		m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		m.visibility_range_begin_margin = 0.5
		m.visibility_range_end_margin = 0.5


# ---- động tác: models/nguoi/dong_tac_mh.glb (tools/blender/mixamo_dong_tac.py với MX_TARGET = ba_nam_mh.glb)
const DONG_TAC := "res://models/nguoi/dong_tac_mh.glb"
const MOT_LAN := ["ngoi_xuong", "dung_day", "nhat_do", "lay_do_cao", "bam_nut", "vay_tay", "nhay", "quay_trai", "quay_phai", "quay_lai_di"]
static var _goc: AnimationLibrary = null
static var _goc_duong: String = ""

## Thêm AnimationPlayer (thư viện động tác dùng chung) vào nhân vật MetaHuman, trả về nó. Tên hoạt ảnh: mx/di, mx/di_gia, mx/dung...
static func gan_dong_tac(goc: Node) -> AnimationPlayer:
	if _goc == null:
		var sc: Node = (load(DONG_TAC) as PackedScene).instantiate()
		var aps: Array = sc.find_children("*", "AnimationPlayer", true, false)
		var sks: Array = sc.find_children("*", "Skeleton3D", true, false)
		var ap0: AnimationPlayer = aps[0]
		_goc_duong = str(ap0.get_node(ap0.root_node).get_path_to(sks[0]))
		_goc = AnimationLibrary.new()
		for a in ap0.get_animation_list():
			_goc.add_animation(a, ap0.get_animation(a))
		sc.free()
	var sk: Skeleton3D = goc.find_children("*", "Skeleton3D", true, false)[0]
	var duong: String = str(goc.get_path_to(sk))
	var lib := AnimationLibrary.new()
	for a in _goc.get_animation_list():
		var an: Animation = _goc.get_animation(a).duplicate()
		for t in an.get_track_count():
			var p: String = str(an.track_get_path(t))
			if p.begins_with(_goc_duong + ":"):
				an.track_set_path(t, NodePath(duong + p.substr(_goc_duong.length())))
		an.loop_mode = Animation.LOOP_NONE if MOT_LAN.has(str(a)) else Animation.LOOP_LINEAR
		lib.add_animation(a, an)
	var ap := AnimationPlayer.new()
	goc.add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("mx", lib)
	return ap
