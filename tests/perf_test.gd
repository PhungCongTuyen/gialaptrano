extends Node
## Đo hiệu năng từng cảnh: FPS trung bình, 1% thấp nhất, khung chậm nhất, thời gian CPU/GPU,
## số draw call / vật thể / tam giác, và ghi lại các lần giật (> 33 ms) kèm việc đang xảy ra.
var m
var out: Array = []
var _rec: bool = false
var _dts: PackedFloat64Array = PackedFloat64Array()
var _cpu: float = 0.0
var _gpu: float = 0.0
var _phy: float = 0.0
var _scr: float = 0.0
var _n: int = 0
var _spikes: Array = []
var _label: String = ""
var _last_us: int = 0

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _process(_d: float) -> void:
	var now: int = Time.get_ticks_usec()
	if _rec and _last_us > 0:
		var dt: float = (now - _last_us) / 1000.0
		_dts.append(dt)
		var vr: RID = get_viewport().get_viewport_rid()
		_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vr) + RenderingServer.get_frame_setup_time_cpu()
		_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vr)
		_phy += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		_scr += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		_n += 1
		if dt > 33.0:
			_spikes.append("%.0fms@%.1fs" % [dt, (now - _t0) / 1e6])
	_last_us = now

var _t0: int = 0

func measure(label: String, secs: float, during: Callable = Callable()) -> void:
	_label = label
	_dts = PackedFloat64Array()
	_cpu = 0.0
	_gpu = 0.0
	_phy = 0.0
	_scr = 0.0
	_n = 0
	_spikes = []
	_t0 = Time.get_ticks_usec()
	_rec = true
	var t: float = 0.0
	while t < secs:
		if during.is_valid():
			during.call(t)
		await get_tree().process_frame
		t += get_process_delta_time()
	_rec = false
	var s: PackedFloat64Array = _dts.duplicate()
	s.sort()
	var avg: float = 0.0
	for v in s:
		avg += v
	avg /= maxf(1.0, s.size())
	var p99: float = s[int(s.size() * 0.99)] if s.size() > 10 else 0.0
	var line: String = "%-26s fps=%5.1f  tb=%5.1fms  1%%cham=%5.1fms  max=%6.1fms  renderCPU=%5.2fms  gpu=%5.2fms  vatly=%5.2f  process=%5.2f  draw=%d  vat=%d  tamgiac=%dk  giat=%d %s" % [
		label, 1000.0 / avg, avg, p99, s[s.size() - 1], _cpu / maxf(1, _n), _gpu / maxf(1, _n), _phy / maxf(1, _n), _scr / maxf(1, _n),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0), _spikes.size(), str(_spikes.slice(0, 8))]
	print("PERF ", line)
	out.append(line)

func _ready() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var t0: int = Time.get_ticks_msec()
	m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().process_frame
	await get_tree().process_frame
	print("PERF tai_main %d ms" % (Time.get_ticks_msec() - t0))
	await wait(1.0)
	await measure("man_hinh_chinh", 5.0)
	m.title_menu.start_game.emit()
	await wait(0.5)
	await measure("intro_van_phong", 8.0, func(t: float): m.player.rotation.y = t * 0.6)
	m.hud.hide_menu()
	m._intro_boss_enter()
	await wait(0.5)
	await measure("phong_giam_doc", 6.0, func(t: float): m.player.rotation.y = PI + sin(t) * 0.8)
	m.hud.hide_menu()
	m._intro_end_mid()
	await wait(0.5)
	m.hud.hide_menu()
	m.hud.visible = false
	GameState.minutes = 19.0 * 60.0
	m._apply_time()
	m._enter_room(false)
	await wait(1.0)
	await measure("phong_tro_toi", 6.0, func(t: float): m.player.rotation.y = t * 0.8)
	GameState.minutes = 9.0 * 60.0
	m._apply_time()
	var t1: int = Time.get_ticks_usec()
	m._update_world_force()
	print("PERF sinh_nguoi_ban_ngay %.1f ms" % ((Time.get_ticks_usec() - t1) / 1000.0))
	m._exit_room()
	await wait(1.0)
	var sp: Vector3 = m.player.global_position
	await measure("pho_ban_ngay_dung_yen", 6.0, func(t: float): m.player.rotation.y = t * 0.5)
	await measure("pho_ban_ngay_di_bo", 10.0, func(t: float):
		m.player.global_position = sp + Vector3(sin(t * 0.3) * 25.0, 0, 0)
		m.player.rotation.y = -PI / 2.0)
	GameState.minutes = 18.0 * 60.0 + 30.0
	m._apply_time()
	await measure("pho_chieu_toi", 5.0, func(t: float):
		m.player.global_position = sp + Vector3(sin(t * 0.3) * 25.0, 0, 0)
		m.player.rotation.y = -PI / 2.0)
	GameState.minutes = 23.2 * 60.0
	m._apply_time()
	await measure("pho_dem", 6.0, func(t: float): m.player.rotation.y = t * 0.5)
	get_tree().quit()
	return
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://_tam/perf.txt"), FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(out))
		f.close()
	get_tree().quit()
