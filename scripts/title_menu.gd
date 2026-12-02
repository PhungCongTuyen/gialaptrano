extends CanvasLayer
## Màn hình vào game: Bắt đầu / Tiếp tục (bảng bản lưu) / Tùy chọn / Thoát.
## Phía sau là cảnh phố lúc chiều tà, camera trôi chậm (do main.gd điều khiển).

signal start_game
signal load_slot(slot: int)
signal quit_game

const UI = preload("res://scripts/ui_style.gd")
const OptionsPanel = preload("res://scripts/options_panel.gd")

var root: Control
var menu_box: VBoxContainer
var title_l: Label
var sub_l: Label
var hint_l: Label
var btn: Dictionary = {}
var overlay: Control = null   # bảng đang mở (bản lưu / tùy chọn)


func _ready() -> void:
	layer = 20
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	# phủ tối + tối dần ra bốn góc (cảnh phố chiều tà vẫn trôi phía sau)
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm: ShaderMaterial = ShaderMaterial.new()
	var sh: Shader = Shader.new()
	sh.code = """shader_type canvas_item;
void fragment() {
	vec2 v = UV - vec2(0.5, 0.46);
	float d = length(v * vec2(1.3, 1.0));
	COLOR = vec4(0.0, 0.0, 0.0, mix(0.42, 0.88, smoothstep(0.12, 0.75, d)));
}
"""
	sm.shader = sh
	shade.material = sm
	root.add_child(shade)
	# cột giữa: tên game, gạch, khẩu hiệu, các nút xếp dọc
	var giua: CenterContainer = CenterContainer.new()
	giua.set_anchors_preset(Control.PRESET_FULL_RECT)
	giua.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(giua)
	var col: VBoxContainer = VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	giua.add_child(col)
	title_l = UI.label("60 NGÀY", 104, Color(1, 0.96, 0.88))
	title_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	title_l.add_theme_constant_override("outline_size", 4)
	col.add_child(title_l)
	var gach: ColorRect = ColorRect.new()
	gach.color = Color(UI.ACCENT, 0.85)
	gach.custom_minimum_size = Vector2(84, 2)
	gach.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(gach)
	sub_l = UI.label("", 20, Color(UI.TEXT, 0.7))
	sub_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub_l)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 50)
	col.add_child(gap)
	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 4)
	menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(menu_box)
	for k in ["continue", "start", "options", "quit"]:
		var b: Button = UI.center_button("", 32)
		menu_box.add_child(b)
		btn[k] = b
	btn["start"].pressed.connect(func(): start_game.emit())
	btn["continue"].pressed.connect(_open_saves)
	btn["options"].pressed.connect(_open_options)
	btn["quit"].pressed.connect(func(): quit_game.emit())
	hint_l = UI.label("", 15, Color(UI.DIM, 0.8))
	hint_l.anchor_left = 0.5
	hint_l.anchor_right = 0.5
	hint_l.anchor_top = 1.0
	hint_l.anchor_bottom = 1.0
	hint_l.offset_top = -48
	hint_l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint_l)
	var ver: Label = UI.label("v0.1", 14, Color(UI.DIM, 0.55))
	ver.anchor_left = 1.0
	ver.anchor_right = 1.0
	ver.anchor_top = 1.0
	ver.anchor_bottom = 1.0
	ver.offset_left = -80
	ver.offset_top = -44
	root.add_child(ver)
	Settings.changed.connect(_refresh)
	_refresh()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# hiện dần
	root.modulate.a = 0.0
	create_tween().tween_property(root, "modulate:a", 1.0, 1.2)
	(btn["continue"] if _has_saves() else btn["start"]).grab_focus()
	_title_col = col


var _title_col: Control = null


func _has_saves() -> bool:
	for i in range(1, GameState.SAVE_SLOTS + 1):
		if not GameState.slot_info(i).is_empty():
			return true
	return false


func _refresh() -> void:
	sub_l.text = Settings.t("subtitle")
	hint_l.text = Settings.t("hint_menu")
	for k in btn.keys():
		(btn[k] as Button).text = Settings.t(k)
	btn["continue"].disabled = not _has_saves()
	btn["continue"].visible = _has_saves()      # chưa có bản lưu: ẩn hẳn "Tiếp tục"


# ---------------------------------------------------------------- bảng bản lưu

func _open_saves() -> void:
	_close_overlay()
	var p: VBoxContainer = VBoxContainer.new()
	p.add_theme_constant_override("separation", 10)
	var t: Label = UI.label(Settings.t("saves"), 40, Color(1, 0.96, 0.88))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(t)
	var gach: ColorRect = ColorRect.new()
	gach.color = Color(UI.ACCENT, 0.85)
	gach.custom_minimum_size = Vector2(64, 2)
	gach.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_child(gach)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	p.add_child(gap)
	var first: Control = null
	for i in range(1, GameState.SAVE_SLOTS + 1):
		var m: Dictionary = GameState.slot_info(i)
		var card: Button = UI.slot_card(i, m, Settings.t("empty"))
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if m.is_empty():
			card.disabled = true
		else:
			card.pressed.connect(func(): load_slot.emit(i))
			if first == null:
				first = card
		p.add_child(card)
	var back: Button = UI.center_button("← " + Settings.t("back"), 24)
	back.pressed.connect(_close_overlay)
	p.add_child(back)
	_show_overlay(p, first if first != null else back)


func _open_options() -> void:
	_close_overlay()
	var p: PanelContainer = OptionsPanel.new()
	_show_overlay(p, null)
	p.closed.connect(func():
		overlay = null
		_title_col.visible = true
		btn["options"].grab_focus())


func _show_overlay(p: Control, focus: Control) -> void:
	overlay = p
	_title_col.visible = false
	if p is PanelContainer:
		root.add_child(p)    # bảng tùy chọn tự căn giữa
	else:
		var cc: CenterContainer = CenterContainer.new()
		cc.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.add_child(cc)
		cc.add_child(p)
		p.tree_exited.connect(cc.queue_free)
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.2)
	if focus != null:
		focus.grab_focus()


func _close_overlay() -> void:
	if overlay != null and is_instance_valid(overlay):
		if overlay.has_method("close"):
			overlay.close()
			return
		overlay.queue_free()
	overlay = null
	_title_col.visible = true
	if btn["continue"].disabled:
		btn["start"].grab_focus()
	else:
		btn["continue"].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and overlay != null and not overlay.has_method("close"):
		get_viewport().set_input_as_handled()
		_close_overlay()


## Tắt dần rồi tự huỷ.
func dismiss() -> void:
	var tw: Tween = create_tween()
	tw.tween_property(root, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)
