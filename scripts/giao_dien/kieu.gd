extends RefCounted
## Bảng màu, chữ và âm thanh chung của giao diện.

const NEN: Color = Color(0.045, 0.048, 0.055)
const CHU: Color = Color(0.93, 0.915, 0.88)
const MO: Color = Color(0.93, 0.915, 0.88, 0.66)
const NHAT: Color = Color(0.93, 0.915, 0.88, 0.40)
const VACH: Color = Color(0.93, 0.915, 0.88, 0.12)
const DEN: Color = Color(0.965, 0.665, 0.26)          ## màu đèn đường
const DO: Color = Color(0.88, 0.36, 0.28)
static var _phong: Dictionary = {}
static var _tieng: Dictionary = {}


static func chu(dam: int = 500) -> Font:
	if not _phong.has(dam):
		var f: FontVariation = FontVariation.new()
		f.base_font = load("res://fonts/Montserrat-VF.ttf")
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): dam}
		_phong[dam] = f
	return _phong[dam]


static func nhan(t: String, co: int, mau: Color = CHU, dam: int = 500) -> Label:
	var l: Label = Label.new()
	l.text = t
	l.add_theme_font_override("font", chu(dam))
	l.add_theme_font_size_override("font_size", co)
	l.add_theme_color_override("font_color", mau)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func hop(mau: Color, bo: int = 0, vien: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = mau
	s.set_corner_radius_all(bo)
	if vien.a > 0.0:
		s.border_color = vien
		s.set_border_width_all(1)
	s.anti_aliasing = true
	return s


## Tiếng giao diện: "di" (lướt qua), "chon", "lui", "nac" (đổi một nấc)
static func keu(n: Node, ten: String) -> void:
	if not n.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var g: Node = n.get_tree().root
	var p: AudioStreamPlayer = g.get_node_or_null("TiengGiaoDien")
	if p == null:
		p = AudioStreamPlayer.new()
		p.name = "TiengGiaoDien"
		p.bus = "HieuUng"
		p.max_polyphony = 4
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		g.add_child(p)
	if not _tieng.has(ten):
		_tieng[ten] = load("res://sfx/ui_%s.wav" % ten)
	p.stream = _tieng[ten]
	p.play()
