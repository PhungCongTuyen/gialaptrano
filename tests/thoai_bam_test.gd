extends Node
## Bấm chuột trái qua thoại: lần 1 hiện hết câu, lần 2 sang câu kế; Space qua thoại không làm nhân vật nhảy.
func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m
var xong: int = 0

func bam_chuot() -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var e2 := InputEventMouseButton.new()
	e2.button_index = MOUSE_BUTTON_LEFT
	e2.pressed = false
	Input.parse_input_event(e2)
	await get_tree().process_frame

func space(on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.pressed = on
	Input.parse_input_event(e)

func _ready() -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await wait(2.0)
	m.title_menu.start_game.emit()
	await wait(1.0)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.game_live = true
	m._exit_room()
	await wait(0.6)
	var h = m.hud
	var pl = m.player
	m._say("Em Huy (sinh viên)", "Đồ án tốt nghiệp của em là làm chatbot. Làm xong mới thấy hơi sợ, nó code còn nhanh hơn em nhiều lắm anh ạ.", func(): xong += 1, "")
	await wait(0.3)
	print("A: đang chạy chữ ratio=%.2f open=%s nhan=%s" % [h.body_label.visible_ratio, h.menu_open, h.skip_label.text])
	await bam_chuot()
	await wait(0.1)
	print("B: sau click 1 ratio=%.2f open=%s nhan=%s xong=%d" % [h.body_label.visible_ratio, h.menu_open, h.skip_label.text, xong])
	await bam_chuot()
	await wait(0.1)
	print("C: sau click 2 open=%s xong=%d" % [h.menu_open, xong])
	# Space qua thoại: không nhảy
	m._say("Chị Lan (bán xôi)", "Ăn sáng chưa em?", func(): xong += 1, "")
	await wait(1.0)
	var y0: float = pl.global_position.y
	space(true)
	await wait(0.05)
	print("D: sau Space open=%s xong=%d" % [h.menu_open, xong])
	var ymax: float = y0
	for i in 30:
		await get_tree().physics_frame
		ymax = maxf(ymax, pl.global_position.y)
	space(false)
	print("KETQUA: nhảy khi qua thoại %.3f m (0 là đúng)" % (ymax - y0))
	# Space lúc chơi bình thường: vẫn nhảy
	await wait(0.4)
	space(true)
	y0 = pl.global_position.y
	ymax = y0
	for i in 30:
		await get_tree().physics_frame
		ymax = maxf(ymax, pl.global_position.y)
	space(false)
	print("KETQUA: nhảy khi đang chơi %.3f m (>0 là đúng)" % (ymax - y0))
	get_tree().quit()
