extends Control
## Mục chọn trong menu: chữ lớn, khi trỏ tới thì trượt nhẹ sang phải và hiện vạch đèn.

signal bam
const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
var chu: String = ""
var co: int = 24
var tat: bool = false
var nguy: bool = false            ## hành động không quay lại được
var giua: bool = false            ## canh giữa (nút trong hộp thoại)
var _t: float = 0.0
var _an: float = 0.0


static func tao(t: String, khi_bam: Callable, co_: int = 24) -> Control:
	var n: Control = (load("res://scripts/giao_dien/nut.gd") as GDScript).new()
	n.chu = t
	n.co = co_
	n.bam.connect(khi_bam)
	return n


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE if tat else Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_ARROW if tat else Control.CURSOR_POINTING_HAND
	var r: float = K.chu(600).get_string_size(chu, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	custom_minimum_size = Vector2(maxf(custom_minimum_size.x, r + 48.0), co * 1.95)
	mouse_entered.connect(func() -> void: if not tat: grab_focus())
	focus_entered.connect(func() -> void: K.keu(self, "di"))


func _process(dt: float) -> void:
	var m: float = 1.0 if has_focus() and not tat else 0.0
	var c: float = _t
	_t = lerpf(_t, m, 1.0 - exp(-16.0 * dt))
	_an = maxf(0.0, _an - dt * 5.0)
	if absf(c - _t) > 0.0005 or _an > 0.0:
		queue_redraw()


func _draw() -> void:
	var mau: Color = K.NHAT if tat else K.MO.lerp(K.CHU, _t)
	if nguy and not tat:
		mau = K.MO.lerp(K.DO.lightened(0.25), _t)
	var f: Font = K.chu(600)
	var y: float = size.y * 0.5 + (f.get_ascent(co) - f.get_descent(co)) * 0.5
	if giua:
		draw_style_box(K.hop(Color(K.CHU, 0.05 + 0.10 * _t + 0.10 * _an), 4, Color(K.DO if nguy else K.DEN, 0.15 + 0.75 * _t)), Rect2(Vector2.ZERO, size))
		draw_string(f, Vector2(0, y), chu, HORIZONTAL_ALIGNMENT_CENTER, size.x, co, mau)
		return
	var h: float = co * 0.95
	draw_rect(Rect2(0, (size.y - h) * 0.5, 3, h), Color(K.DO if nguy else K.DEN, _t))
	draw_string(f, Vector2(4.0 + 16.0 * _t, y), chu, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


func _gui_input(ev: InputEvent) -> void:
	if tat:
		return
	if (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed) or ev.is_action_pressed("ui_accept"):
		accept_event()
		_an = 1.0
		K.keu(self, "chon")
		bam.emit()
