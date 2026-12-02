extends RefCounted
## Kiểu giao diện dùng chung cho màn hình chính / tùy chọn / bản lưu.

const ACCENT: Color = Color(0.96, 0.78, 0.3)
const TEXT: Color = Color(0.93, 0.91, 0.86)
const DIM: Color = Color(0.62, 0.6, 0.56)
const PANEL_BG: Color = Color(0.07, 0.065, 0.06, 0.92)


static func panel_box() -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = PANEL_BG
	sb.border_color = Color(ACCENT, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(26)
	return sb


static func menu_button(text: String, size: int = 30) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", ACCENT)
	b.add_theme_color_override("font_focus_color", ACCENT)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.6))
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.45))
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for st in ["normal", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	var hov: StyleBoxFlat = StyleBoxFlat.new()
	hov.bg_color = Color(ACCENT, 0.08)
	hov.border_color = ACCENT
	hov.border_width_left = 3
	hov.set_content_margin_all(4)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("focus", hov)
	b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus())
	return b


static func label(text: String, size: int, color: Color = TEXT) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if size >= 34:
		l.add_theme_font_override("font", Settings.font(300, 2))      # tiêu đề lớn: nét mảnh, giãn chữ
	elif size <= 17:
		l.add_theme_font_override("font", Settings.font(500))
	# chữ trong menu nằm trên nền tối: không cần bóng / viền
	l.add_theme_constant_override("outline_size", 0)
	return l


## Chữ mềm: không viền đen cứng, chỉ một quầng bóng tối mờ phía sau để đọc được trên nền sáng.
static func bong_mem(l: Control, dam: float = 0.55, loang: int = 5) -> void:
	# quầng tối đều quanh chữ (lệch 1 px xuống), độ đậm thấp: chữ nổi trên nền sáng mà không thành viền cứng
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, dam * 0.6))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("shadow_outline_size", mini(loang, 6))


static func card_style(hover: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.07) if hover else Color(1, 1, 1, 0.03)
	sb.border_color = ACCENT if hover else Color(1, 1, 1, 0.12)
	sb.set_border_width_all(2 if hover else 1)
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(16)
	return sb


## Nút menu căn giữa (menu chính, menu tạm dừng): chữ lớn, khi trỏ / chọn thì chữ vàng và hai gạch ngang hai bên.
static func center_button(text: String, size: int = 30) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(420, size + 26)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_font_override("font", Settings.font(400))
	b.add_theme_color_override("font_color", Color(TEXT, 0.82))
	b.add_theme_color_override("font_hover_color", ACCENT)
	b.add_theme_color_override("font_focus_color", ACCENT)
	b.add_theme_color_override("font_hover_pressed_color", Color(1, 0.9, 0.6))
	b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.6))
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.35))
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for st in ["normal", "pressed", "disabled", "hover", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus())
	b.focus_entered.connect(b.queue_redraw)
	b.focus_exited.connect(b.queue_redraw)
	b.draw.connect(func():
		if not b.has_focus() or b.disabled:
			return
		var f: Font = b.get_theme_font("font")
		var w: float = f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var cy: float = b.size.y * 0.5 + 1.0
		var cx: float = b.size.x * 0.5
		var gap: float = w * 0.5 + 18.0
		# dải sáng mờ phía sau chữ
		var band: Rect2 = Rect2(Vector2(cx - gap - 40.0, 3.0), Vector2((gap + 40.0) * 2.0, b.size.y - 6.0))
		b.draw_rect(band, Color(ACCENT, 0.06))
		b.draw_line(Vector2(cx - gap - 34.0, cy), Vector2(cx - gap, cy), Color(ACCENT, 0.9), 2.0, true)
		b.draw_line(Vector2(cx + gap, cy), Vector2(cx + gap + 34.0, cy), Color(ACCENT, 0.9), 2.0, true))
	return b


## Thẻ bản lưu (ô số, ngày giờ, tiền, nợ, lúc lưu). trống = thẻ mờ.
static func slot_card(i: int, m: Dictionary, empty_text: String) -> Button:
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(560, 92)
	card.focus_mode = Control.FOCUS_ALL
	card.add_theme_stylebox_override("normal", card_style(false))
	card.add_theme_stylebox_override("hover", card_style(true))
	card.add_theme_stylebox_override("focus", card_style(true))
	card.add_theme_stylebox_override("pressed", card_style(true))
	card.add_theme_stylebox_override("disabled", card_style(false))
	var hb: HBoxContainer = HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 18
	hb.offset_right = -18
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 22)
	card.add_child(hb)
	var num: Label = label(str(i), 42, ACCENT if not m.is_empty() else Color(DIM, 0.5))
	num.custom_minimum_size = Vector2(40, 0)
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.size_flags_vertical = Control.SIZE_FILL
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(num)
	var info: VBoxContainer = VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(info)
	if m.is_empty():
		info.add_child(label(empty_text, 21, Color(DIM, 0.6)))
	else:
		info.add_child(label("%s  ·  %s" % [Settings.t("day") % int(m.get("day", 1)), str(m.get("clock", ""))], 23))
		info.add_child(label("%s: %s     %s: %s" % [Settings.t("money"), GameState.fmt_money(int(m.get("money", 0))),
				Settings.t("debt"), GameState.fmt_money(int(m.get("debt", 0)))], 17, DIM))
		info.add_child(label("%s %s" % [Settings.t("saved_at"), str(m.get("saved_at", "")).replace("T", " ")], 14, Color(DIM, 0.75)))
	for lb in info.get_children():
		(lb as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.mouse_entered.connect(func(): if not card.disabled: card.grab_focus())
	return card


## Nền phủ toàn màn hình: làm mờ cảnh phía sau + tối dần ra mép.
static func backdrop(darkness: float = 0.62) -> ColorRect:
	var r: ColorRect = ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	var sm: ShaderMaterial = ShaderMaterial.new()
	var sh: Shader = Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D man : hint_screen_texture, filter_linear_mipmap;
uniform float toi = 0.62;
void fragment() {
	vec3 c = textureLod(man, SCREEN_UV, 3.2).rgb * 0.55 + textureLod(man, SCREEN_UV, 4.5).rgb * 0.45;
	float g = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, vec3(g), 0.35);
	vec2 v = SCREEN_UV - 0.5;
	float vig = smoothstep(0.85, 0.2, length(v * vec2(1.25, 1.0)));
	c *= mix(1.0 - toi, (1.0 - toi) * 1.35, vig);
	COLOR = vec4(c, 1.0);
}
"""
	sm.shader = sh
	sm.set_shader_parameter("toi", darkness)
	r.material = sm
	return r
