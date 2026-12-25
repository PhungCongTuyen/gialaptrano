extends SceneTree
## Đổi góc máy ở màn hình chính: chữ menu phải giữ nguyên độ sáng. -- <thư mục ảnh>
func _initialize() -> void:
	var a: String = OS.get_cmdline_user_args()[0]
	var g: Node = load("res://scenes/khoi_dong.tscn").instantiate()
	root.add_child(g)
	while g.trang == 0: await process_frame
	await create_timer(3.0).timeout
	g._tc = 15.8
	var chu: Array = []
	var nen: Array = []
	for i in 9:
		var im: Image = root.get_texture().get_image()
		var w: int = im.get_width()
		var h: int = im.get_height()
		var m: float = 0.0
		for x in range(int(w * 0.056), int(w * 0.30), 2):
			m = maxf(m, im.get_pixel(x, int(h * 0.205)).get_luminance())
		var t: float = 0.0
		for k in 200: t += im.get_pixel(int(w * (0.55 + 0.4 * fmod(k * 0.618, 1.0))), int(h * (0.1 + 0.8 * k / 200.0))).get_luminance() / 200.0
		chu.append("%.2f" % m)
		nen.append("%.3f" % t)
		if i in [3, 4]: im.save_png("%s/dc_%d.png" % [a, i])
		await create_timer(0.25).timeout
	print("XONG_DT chu=", chu)
	print("XONG_DT nen=", nen, " canh=", g._ic)
	g._tc = 16.3
	await process_frame
	g._choi_moi()
	await create_timer(2.5).timeout
	print("XONG_DT vao choi giua luc doi canh: trang=%d den_nen=%.2f den=%.2f" % [g.trang, g._den_nen.modulate.a, g._den.modulate.a])
	quit()
