extends SceneTree
## Đo thời gian vẽ mỗi khung (1080p, tắt vsync), lần lượt tắt từng hiệu ứng để biết cái nào nặng.
var g: Node3D
func _do(n: String) -> void:
	for i in 25: await process_frame
	var t: int = Time.get_ticks_usec()
	for i in 60: await process_frame
	print("XONG_DT %-34s %.1f ms" % [n, (Time.get_ticks_usec() - t) / 60000.0])
func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.size = Vector2i(1920, 1080)
	g = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(g)
	for i in 30: await process_frame
	var e: Environment = g.mt.environment
	for d in ["Phố trên", "Phòng trọ - giữa phòng", "Công trường - tầng 2", "Siêu thị - lối vào"]:
		g.toi(d)
		await _do(d)
	g.dat_gio(21.0)
	for d in ["Phố trên", "Phố đông", "Quán trà đá"]:
		g.toi(d)
		await _do("Đêm: " + d)
	g.dat_gio(10.0)
	g.toi("Phố trên")
	e.volumetric_fog_enabled = false
	await _do("- sương")
	e.ssr_enabled = false
	await _do("- SSR")
	e.ssao_enabled = false
	await _do("- SSAO")
	e.sdfgi_enabled = false
	await _do("- SDFGI")
	for n in g.find_children("*", "MultiMeshInstance3D", true, false): n.cast_shadow = 0
	await _do("- bóng đồ vật/cây")
	g.nang.shadow_enabled = false
	await _do("- bóng nắng")
	for n in g.find_children("*", "Decal", true, false): n.visible = false
	await _do("- decal")
	quit()
