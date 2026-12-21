extends Node3D
## Dựng đoạn phố 3D, hai căn phòng và toàn bộ menu tương tác.
## Mọi thứ được tạo bằng code (khối hộp đơn giản) để dễ chỉnh và thay model sau này.

const AnhSang = preload("res://scripts/anh_sang.gd")
const OLD_ORIGIN: Vector3 = Vector3(300, 0, 0)
const NEW_ORIGIN: Vector3 = Vector3(400, 0, 0)
const OLD_SIZE: Vector3 = Vector3(3.7, 3.3, 6.0)   # phòng trọ nằm trong căn nhà trọ A14 (đi liền mạch)
const NEW_SIZE: Vector3 = Vector3(10, 3.2, 8)
const OFFICE_ORIGIN: Vector3 = Vector3(500, 0, 0)
const OFFICE_SIZE: Vector3 = Vector3(12, 3.0, 9)
const BOSS_ORIGIN: Vector3 = Vector3(600, 0, 0)
const BOSS_SIZE: Vector3 = Vector3(8, 3.0, 6)

var player  # CharacterBody3D (scripts/player.gd)
var town  # Node3D (scripts/town.gd): dựng nhà ống, cột điện, xe máy...
var hud  # CanvasLayer (scripts/hud.gd)
var may_tinh  # CanvasLayer (scripts/may_tinh.gd): màn hình máy tính ở nhà (app tìm việc + Ops)
var ban_may_tinh: Array = []     # thân "desk" ở hai nhà (gắn dấu ! khi có tin việc mới)
var _muc_tieu_viec: String = ""  # mục tiêu đang hiện do hệ thống việc làm đặt (để xoá đúng lúc)
var _viec_t: float = 0.0
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var env_vp: Environment      # môi trường trong văn phòng (intro)
var env_gd: Environment      # môi trường phòng giám đốc (intro)
var gi_rooms: Array = []     # VoxelGI các phòng intro, nướng sau khi dựng xong
var env_pt: Environment     # môi trường trong phòng trọ
var intro_trong_nha: bool = false   # đang ở văn phòng / phòng giám đốc: không đổi trời, nắng theo giờ
var tt: Node3D = null               # thời tiết + bầu trời (scripts/thoi_tiet.gd)
var env: Environment
var lamps: Array = []
var piles: Array = []  # đụn rác / đụn lá trên vỉa hè
var street_items: Node3D
var exit_pos: Vector3 = Vector3.ZERO
var exit_yaw: float = 0.0
var in_room: bool = true
# Intro (văn phòng -> phòng giám đốc)
var intro_took_report: bool = false
var office_report: StaticBody3D
var boss_paper: StaticBody3D
var linh: Node3D
## Đồng hồ chỉ chạy khi đã vào game thật (sau intro và mở đầu ngày 1)
var game_live: bool = false
var guong_pt: Node3D = null   # gương trong phòng trọ
var nha_ba: Dictionary = {}
var pt_root: Node3D = null        # gốc phòng trọ (trong căn nhà trọ A14), null nếu dùng phòng riêng ngoài bản đồ
var cua_tro: Dictionary = {}      # cánh cửa nhà trọ: node, thân va chạm, mở/đóng
var _pt_trong: bool = false    # nhà bà chủ trọ (town._nha_model): node, ghế, tivi, cửa
var bui_cay_node: Node3D = null
var bui_nguoi: Node3D = null
var bui_nguoi2: Node3D = null
var nha_minh: Node3D = null        # model nhà cấp 4 mình thuê (đèn tuýp trên cửa bật buổi tối)      # cùng ông đó, chuyển sang bụi cuối khe thứ hai sau khi bị bắt gặp
var wives: Array = []        # mô hình vợ trong phòng trọ và nhà mới
var creditor_npc: Node3D     # chủ nợ đứng trước cửa (ngày 1)
var site_gate: StaticBody3D  # cổng khóa khu công trường
var trays: Array = []        # mâm cơm vợ nấu (phòng trọ, nhà mới)
var junk_npc: Node3D
var walkers: Array = []
var _dang_noi_voi: Node = null   # người đi đường đang nói chuyện với mình      # người đi đường (đi cả trên mặt đường, vào quán ăn, tiệm vàng)
var groups: Array = []       # các nhóm người đứng nói chuyện
var group_period: String = ""
var robbers: Array = []      # trấn lột sau 23:00
var stream_kind: String = "game"
var stream_res: Dictionary = {}
var stream_rest: float = 0.0   # số giờ stream còn lại sau cảnh 23:00
var ending_shown: bool = false
# Công trường
var site_c: Vector3
var site_w: float = 0.0
var site_d: float = 0.0
var gate_guard: Node3D        # bảo vệ đứng cổng (trước ngày 37)
var patrol_guard: Node3D      # bảo vệ tuần tra bên trong (từ ngày 37 tới khi lấy được cuộn dây đồng)
var patrol_pts: Array = []
var patrol_i: int = 0
var patrol_phase: float = 0.0
var detect: float = 0.0
var coil_node: StaticBody3D
var site_digs: Array = []
var linh_npc: StaticBody3D
var warned_hunger: bool = false
var warned_thirst: bool = false

var time_sets: Array = [
	{"bg": Color(0.55, 0.72, 0.92), "amb": Color(0.8, 0.82, 0.9), "amb_e": 0.8, "sun": 1.0, "lamp": 0.0},
	{"bg": Color(0.6, 0.78, 0.95), "amb": Color(0.85, 0.88, 0.95), "amb_e": 0.9, "sun": 1.2, "lamp": 0.0},
	{"bg": Color(0.95, 0.62, 0.4), "amb": Color(0.9, 0.7, 0.55), "amb_e": 0.7, "sun": 0.8, "lamp": 0.6},
	{"bg": Color(0.04, 0.05, 0.12), "amb": Color(0.25, 0.28, 0.45), "amb_e": 0.6, "sun": 0.1, "lamp": 2.2},
]


func _ready() -> void:
	var t0: int = Time.get_ticks_msec()
	var moc: Array = []
	GameState.reset()
	_build_environment()
	town = preload("res://scripts/town.gd").new()
	add_child(town)
	street_items = Node3D.new()
	add_child(street_items)
	moc.append(["moi_truong", Time.get_ticks_msec()])
	_build_street()
	moc.append(["pho", Time.get_ticks_msec()])
	_build_room(OLD_ORIGIN, OLD_SIZE, false)
	_build_room(NEW_ORIGIN, NEW_SIZE, true)
	_build_office()
	_build_boss_room()
	moc.append(["phong", Time.get_ticks_msec()])

	var ps: GDScript = preload("res://scripts/player.gd")
	player = ps.new()
	add_child(player)
	_gan_than_nguoi_choi()
	var hs: GDScript = preload("res://scripts/hud.gd")
	hud = hs.new()
	add_child(hud)
	player.interact.connect(_on_interact)
	player.stand_requested.connect(func():
		if player.seated and not player.busy:
			player.stand_up_to(player.cho_dung_day)
			_dang_ngoi = false
			# đứng dậy giữa chừng trong phòng giám đốc: ghế khách bấm E ngồi lại được
			if boss_ghe != null and intro_trong_nha and boss_paper != null and boss_paper.is_inside_tree():
				_mark(boss_ghe, "ghe_khach", "Ngồi xuống"))
	hud.use_requested.connect(_use_item)
	may_tinh = preload("res://scripts/may_tinh.gd").new()
	add_child(may_tinh)
	may_tinh.dong.connect(_dong_may_tinh)
	may_tinh.mo_stream.connect(_bam_ops)
	may_tinh.da_nhan_viec.connect(_da_nhan_viec)
	GameState.item_first.connect(_on_item_first)
	hud.pause_requested.connect(_menu_pause)
	_tao_pause_menu()
	_build_npcs()
	moc.append(["nguoi_hud", Time.get_ticks_msec()])
	GameState.changed.connect(_apply_time)
	# ánh sáng gián tiếp các phòng intro: nướng một lần (người chơi, nhân vật không tham gia)
	AnhSang.loai_khoi_gi(player)
	for gi in gi_rooms:
		AnhSang.nuong_gi(gi)
	moc.append(["gi", Time.get_ticks_msec()])

	_apply_time()
	moc.append(["gio", Time.get_ticks_msec()])
	var dong: String = "Dựng cảnh %d ms:" % (Time.get_ticks_msec() - t0)
	var truoc: int = t0
	for mc in moc:
		dong += " %s %d" % [mc[0], int(mc[1]) - truoc]
		truoc = int(mc[1])
	print(dong)
	if GameState.pending_load > 0:
		var slot: int = GameState.pending_load
		GameState.pending_load = 0
		_resume_from_save(GameState.load_game(slot))
	else:
		_show_title()


func _process(delta: float) -> void:
	player.locked = player.busy or hud.menu_open or hud.fading or hud.inv_open or hud.live_open or digging or title_menu != null \
		or (may_tinh != null and may_tinh.dang_mo) or (viec_tram != null and viec_tram.dang_mo)
	# tay phải cầm món đang chọn trên thanh đồ (khi đang ăn/uống thì giữ nguyên món đó)
	if player.use_time < 0.0:
		player.hold_item(GameState.selected_id() if game_live and player.be_node == null else "")
	var free: bool = game_live and not hud.menu_open and not hud.fading and not hud.inv_open and not hud.live_open and not GameState.finished
	# người ngoài phố vẫn đi lại bình thường khi mình đang nói chuyện / mở túi đồ (chỉ người đang nói với mình
	# đứng lại); dừng khi tạm dừng game (ESC), đang chuyển cảnh, ở màn hình chính
	if game_live and not hud.fading and not GameState.finished and title_menu == null:
		_move_walkers(delta)
	_cap_nhat_giay_tay(delta)
	if free:
		GameState.tick(delta)
		_check_needs()
		_update_world()
		_check_first_meet()
		_check_robbers()
		_update_site(delta)
		_viec_tick(delta)
		_kiem_tra_cau_thang(delta)
		_poll_state()
	_quay_quat_nha_ba(delta)
	_quay_quat_phong(delta)
	_cap_nhat_cua_tro(delta)
	# trong phòng trọ: môi trường trong nhà (tường kín, chỉ đèn tuýp + nắng qua cửa sổ)
	if not intro_trong_nha and env_pt != null and world_env != null:
		# phòng liền mạch với phố: giữ nguyên môi trường ngoài trời (đổi môi trường làm trời ngoài cửa đổi màu)
		var in_pt: bool = false if pt_root != null else (in_room and player.global_position.distance_to(OLD_ORIGIN) < 8.0)
		var want_env: Environment = env_pt if in_pt else env
		if world_env.environment != want_env:
			world_env.environment = want_env
	if in_room and linh != null:
		_update_office(delta)
	if in_room and not faces.is_empty():
		_update_faces(delta)
	_update_watch()
	if tt != null:
		tt.trong_nha = in_room or intro_trong_nha or _trong_nha_ba()
		tt.theo_doi(delta, player.cam if player != null else null)
		if env != null and not intro_trong_nha:
			_huong_nang(GameState.minutes / 60.0)
		_cap_nhat_o()
	_cap_nhat_vien()
	hud.cross.visible = title_menu == null      # màn hình chính: không có tâm ngắm
	var label: String = ""
	if is_instance_valid(player.target) and not hud.menu_open and not hud.inv_open:
		label = str(player.target.get_meta("label", ""))
	hud.set_prompt(label)


# ---------------------------------------------------------------- viền trắng khi trỏ vào thứ tương tác được

var _vien_t: Node = null
var _vien_mat: StandardMaterial3D = null


## Viền trắng quanh vật / người đang được trỏ vào (dùng stencil: chỉ vẽ đường bao ngoài, không vẽ cạnh bên trong).
func _cap_nhat_vien() -> void:
	var tg: Node = null
	# cả lúc đang chơi lẫn trong cảnh intro (văn phòng, phòng giám đốc): chỉ tắt ở màn hình chính / khi mở menu
	if is_instance_valid(player.target) and not hud.menu_open and not hud.inv_open and not hud.fading and title_menu == null:
		tg = player.target
	if tg == _vien_t:
		return
	if is_instance_valid(_vien_t):
		_dat_vien(_vien_t, false)
	_vien_t = tg
	if tg != null:
		_dat_vien(tg, true)


func _dat_vien(t: Node, bat: bool) -> void:
	if _vien_mat == null:
		_vien_mat = StandardMaterial3D.new()
		_vien_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_vien_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_vien_mat.albedo_color = Color(1, 1, 1, 0)
		_vien_mat.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
		_vien_mat.stencil_color = Color(1, 1, 1, 0.95)
		_vien_mat.stencil_outline_thickness = 0.014
	var goc: Node = t
	if t.has_meta("vien") and is_instance_valid(t.get_meta("vien")):
		goc = t.get_meta("vien")
	var ds: Array = goc.find_children("*", "MeshInstance3D", true, false)
	if goc is MeshInstance3D:
		ds.append(goc)
	for n in ds:
		var mi: MeshInstance3D = n
		if mi.name == "_vien_phang":
			continue
		if mi.mesh is QuadMesh:
			# vật phẳng (tờ giấy): viền stencil nở theo pháp tuyến nên không loe ra mép được -> khung trắng
			# lớn hơn 1 cm mỗi bên nằm ngay sau mặt giấy
			_vien_phang(mi, bat)
			continue
		if bat:
			# bỏ qua lưới ẩn và lưới quá lớn (cả căn nhà): chỉ viền đồ vật / người
			if not mi.is_visible_in_tree() or mi.mesh == null or mi.mesh.get_aabb().size.length() > 7.0:
				continue
			if mi.material_overlay == null:
				mi.material_overlay = _vien_mat
		elif mi.material_overlay == _vien_mat:
			mi.material_overlay = null


var _vien_phang_mat: StandardMaterial3D = null


func _vien_phang(mi: MeshInstance3D, bat: bool) -> void:
	var k: MeshInstance3D = mi.get_node_or_null("_vien_phang")
	if not bat:
		if k != null:
			k.visible = false
		return
	if not mi.is_visible_in_tree() or mi.rotation.y != 0.0:
		return      # chỉ gắn khung vào mặt trước (mặt sau quay ngược)
	if k == null:
		if _vien_phang_mat == null:
			_vien_phang_mat = StandardMaterial3D.new()
			_vien_phang_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_vien_phang_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			_vien_phang_mat.albedo_color = Color(1, 1, 1)
		k = MeshInstance3D.new()
		k.name = "_vien_phang"
		var q: QuadMesh = QuadMesh.new()
		q.size = (mi.mesh as QuadMesh).size + Vector2(0.02, 0.02)
		k.mesh = q
		k.material_override = _vien_phang_mat
		k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k.position = Vector3(0, 0, -0.0006)     # giữa mặt trước và mặt sau tờ giấy
		mi.add_child(k)
	k.visible = true


func _update_watch() -> void:
	var g = GameState
	var hungry: int = 100 - int(g.hunger)
	var thirsty: int = 100 - int(g.thirst)
	player.set_watch("%s  N%d\n%s\nĐói  %d%%\nKhát %d%%" % [g.clock_str(), g.day, _ngay_am_str(), hungry, thirsty])


## "Mùng 8 ÂL", "Rằm", "28 ÂL" theo tuổi trăng.
func _ngay_am_str() -> String:
	var n: int = GameState.ngay_am()
	if n == 15:
		return "Rằm"
	return ("Mùng %d" % n if n <= 10 else "%d" % n) + " ÂL"


## Nhắc khi bắt đầu đói / khát (mỗi lần xuống ngưỡng nhắc một lần)
func _check_needs() -> void:
	var g = GameState
	if g.hunger < 30.0 and not warned_hunger:
		warned_hunger = true
		hud.toast("Bụng bắt đầu sôi... Bạn đói rồi (xem đồng hồ: Q)", 3.5)
	elif g.hunger >= 40.0:
		warned_hunger = false
	if g.thirst < 30.0 and not warned_thirst:
		warned_thirst = true
		hud.toast("Cổ họng khô rát... Bạn khát nước rồi", 3.5)
	elif g.thirst >= 40.0:
		warned_thirst = false


## Hiện những gì GameState xếp hàng: kết thúc, gục ngã, qua 0h, vợ chào đi làm, sự kiện sáng, cảnh báo
func _poll_state() -> void:
	var g = GameState
	if hud.menu_open or hud.fading or not game_live:
		return
	if g.finished:
		_show_ending()
		return
	if g.midnight_pending:
		game_live = false
		hud.set_hint("")
		hud.transition(_midnight_mid, 1.2)
		return
	if g.night_warn_pending:
		g.night_warn_pending = false
		if not in_room:
			var t: String = "Đã 23:30. Về nhà trước 00:00! Nửa đêm còn ở ngoài đường sẽ bị mất 5% số tiền mang theo."
			hud.show_menu("SẮP NỬA ĐÊM", t, [{"label": "Về nhà ngay", "cb": _noop}], "Đã mười một giờ rưỡi. Về nhà trước nửa đêm.", "night_warn")
			return
		hud.toast("23:30 rồi. 00:00 sẽ tự đi ngủ.", 3.0)
	if not g.pending_rollovers.is_empty():
		var r: Dictionary = g.pending_rollovers.pop_front()
		_spawn_street_items()
		hud.show_menu("THỐNG KÊ NGÀY %d" % int(r["day"]), "\n".join(PackedStringArray(r["lines"])), [{"label": "Sang ngày %d" % (int(r["day"]) + 1), "cb": _show_new_day_card}])
		return
	if g.wife_leave_pending:
		g.wife_leave_pending = false
		if in_room:
			var arr: Array = g.data.get("wife_leave", [])
			var t: String = str(arr.pick_random()) if arr.size() > 0 else "Em đi làm đây."
			_say("Vợ  ·  07:00", t, _noop, "")
			return
	if g.morning_pending:
		g.morning_pending = false
		var ev: Dictionary = g.roll_morning_event()
		if not ev.is_empty():
			_show_event(ev, "NGÀY %d" % g.day)
			return
	var nhac: String = g.viec_nhac_sang() if g.minutes >= float(6 * 60) else ""
	if nhac != "":
		_say("Tôi (nghĩ thầm)", nhac, _noop, "")
		return
	if _story_poll():
		return
	if g.warn_pending:
		g.warn_pending = false
		var w: String = "Bạn sắp ngất rồi, cần nghỉ ngơi. Bạn đã thức gần 2 ngày. Về nhà ngủ ngay (sẽ ngủ 12 tiếng), nếu không bạn sẽ gục và mất trọn một ngày."
		hud.show_menu("CẢNH BÁO", w, [{"label": "Đã hiểu", "cb": _noop}], "Bạn sắp ngất rồi, cần nghỉ ngơi.", "warn_awake")


func _show_new_day_card() -> void:
	hud.show_day_card(GameState.day, GameState.TOTAL_DAYS, GameState.ngay_duong() + "  ·  " + str(GameState.thoi_tiet()["ten"]))


func _resume_play() -> void:
	game_live = true


## 00:00: cắt cảnh, ngủ đến 06:00. Còn ở ngoài đường thì mất 5% tiền.
func _midnight_mid() -> void:
	var outside: bool = not in_room
	_clear_robbers()
	_enter_room(GameState.new_house)
	_reset_wives()
	var lines: Array = GameState.night_sleep(outside)
	_show_night_panel(lines, outside)


## Gộp bảng thống kê ngày cũ với phần ngủ đêm
func _show_night_panel(sleep_lines: Array, outside: bool) -> void:
	var g = GameState
	var lines: Array = []
	var title: String = "Ngày mới · %s" % g.clock_str()
	if not g.pending_rollovers.is_empty():
		var r: Dictionary = g.pending_rollovers.pop_front()
		title = "HẾT NGÀY %d" % int(r["day"])
		lines.append_array(r["lines"])
		lines.append("")
	lines.append_array(sleep_lines)
	if outside:
		title += "  ·  KHÔNG VỀ NHÀ KỊP"
	_spawn_street_items()
	hud.show_menu(title, "\n".join(PackedStringArray(lines)), [{"label": "Sang ngày %d" % g.day, "cb": _night_done}])


func _night_done() -> void:
	game_live = true
	hud.show_day_card(GameState.day, GameState.TOTAL_DAYS, GameState.ngay_duong() + "  ·  " + str(GameState.thoi_tiet()["ten"]))


func _after_collapse() -> void:
	game_live = true
	if GameState.finished:
		_show_ending()


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))


# ====================================================================== dựng thế giới

func _build_environment() -> void:
	env = Environment.new()
	var sky: Sky = Sky.new()
	tt = preload("res://scripts/thoi_tiet.gd").new()
	add_child(tt)
	sky.sky_material = tt.sky_mat
	# trời có mây trôi + sao lấp lánh: nướng ánh sáng môi trường dần qua nhiều khung hình, độ phân giải thấp
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	# ánh sáng môi trường chủ yếu là màu trung tính ấm (ít lấy màu xanh của trời)
	# để chỗ bóng râm không bị ngả tím trên gạch đỏ
	env.ambient_light_sky_contribution = 0.2
	env.ambient_light_color = Color(0.86, 0.81, 0.74)
	# che khuất môi trường (bản Forward+/Mobile): kẽ gạch, chân tường tối hơn, đỡ phẳng
	env.ssao_enabled = true
	env.ssao_radius = 0.6
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.fog_enabled = true
	env.fog_density = 0.0025
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	world_env = we
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	# bóng mềm, chuyển tầng (cascade) không lộ đường nối, ít răng cưa / nhấp nháy ở mép bóng
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_split_1 = 0.08
	sun.directional_shadow_split_2 = 0.22
	sun.directional_shadow_split_3 = 0.5
	sun.directional_shadow_fade_start = 0.85
	sun.shadow_blur = 1.6
	sun.shadow_normal_bias = 1.4
	sun.shadow_bias = 0.03
	add_child(sun)


## Hướng mặt trời theo giờ (có phần lẻ của phút). Gọi MỖI KHUNG HÌNH để bóng đổ trôi đều;
## trước đây chỉ đổi khi đồng hồ nhảy phút (~0,7 giây/lần) nên bóng giật từng nấc.
func _huong_nang(h: float) -> void:
	var elev: float = clampf((h - 6.0) / 12.0, 0.0, 1.0) * 180.0
	sun.rotation_degrees = Vector3(-maxf(elev, 8.0) if elev < 90.0 else -(180.0 - maxf(180.0 - elev, 8.0)), -40.0 + elev * 0.3, 0)
	if tt != null:
		tt.dat_huong(h)


## Trời sáng/tối liên tục theo giờ: mặt trời, màu trời, đèn đường, đèn cửa sổ, biển hiệu
func _apply_time() -> void:
	if env == null or intro_trong_nha:
		return
	var h: float = GameState.minutes / 60.0
	# 0 = ban ngày, 1 = đêm
	var night: float = 0.0
	if h >= 17.5 and h < 19.5:
		night = (h - 17.5) / 2.0
	elif h >= 19.5 or h < 5.0:
		night = 1.0
	elif h >= 5.0 and h < 6.5:
		night = 1.0 - (h - 5.0) / 1.5
	var dusk: float = clampf(1.0 - absf(h - 18.0) / 1.5, 0.0, 1.0) + clampf(1.0 - absf(h - 6.0) / 1.2, 0.0, 1.0)
	_huong_nang(h)
	sun.light_energy = lerpf(1.15, 0.0, night)
	sun.light_color = Color(1.0, 0.93, 0.82).lerp(Color(1.0, 0.6, 0.35), dusk)
	var day_top: Color = Color(0.28, 0.52, 0.85)
	var day_hor: Color = Color(0.72, 0.82, 0.92)
	var dusk_hor: Color = Color(0.98, 0.6, 0.38)
	var night_top: Color = Color(0.02, 0.03, 0.08)
	var night_hor: Color = Color(0.08, 0.09, 0.16)
	var top: Color = day_top.lerp(night_top, night)
	var hor: Color = day_hor.lerp(dusk_hor, clampf(dusk, 0.0, 1.0) * (1.0 - night * 0.6)).lerp(night_hor, night)
	# thời tiết: mây che bớt nắng (bóng đổ mờ đi), mưa thì tối và mù hơn; đêm sáng theo pha trăng
	var w: Dictionary = tt.cap_nhat_troi(h, night, dusk, top, hor, sun.light_color)
	var may: float = float(w["may"])
	var mua: float = float(w["mua"])
	var che: float = smoothstep(0.35, 0.95, may)
	sun.light_energy *= (1.0 - 0.72 * che) * (1.0 - 0.25 * mua)
	sun.shadow_opacity = 1.0 - 0.6 * che
	sun.visible = sun.light_energy > 0.002
	var xam: Color = Color(0.62, 0.65, 0.68).lerp(Color(0.07, 0.07, 0.08), night)
	env.ambient_light_energy = lerpf(0.7, 0.3, night) + 0.12 * che * (1.0 - night) + 0.1 * float(w["sang_trang"]) * (1.0 - may) * night - 0.08 * mua
	env.ambient_light_color = Color(0.86, 0.81, 0.74).lerp(Color(0.45, 0.5, 0.68), night).lerp(Color(0.95, 0.75, 0.6), clampf(dusk, 0.0, 1.0) * (1.0 - night) * 0.5)
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.78, 0.8, 0.82).lerp(Color(0.4, 0.42, 0.5), night), che * 0.5)
	env.fog_density = 0.0025 + 0.002 * che + 0.014 * mua
	# sương mù chỉ phủ nhẹ lên bầu trời (để thấy mây, trăng, sao); mưa thì trời mờ đặc hơn
	env.fog_sky_affect = 0.12 + 0.55 * mua
	env.fog_light_color = hor.lerp(xam, clampf(che * 0.6 + mua * 0.5, 0.0, 1.0))
	town.set_night(night, h)


func _box(parent: Node, size: Vector3, pos: Vector3, color: Color, solid: bool = true) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	body.add_child(mi)
	if solid:
		var cs: CollisionShape3D = CollisionShape3D.new()
		var sh: BoxShape3D = BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
	parent.add_child(body)
	return body


func _invisible_wall(pos: Vector3, size: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	add_child(body)


func _glow(body: Node, color: Color) -> void:
	var mi: MeshInstance3D = body.get_child(0) as MeshInstance3D
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 1.5
	mi.material_override = m


func _mark(body: Node, kind: String, label: String) -> void:
	body.set_meta("interact", kind)
	body.set_meta("label", label)


func _label(parent: Node, text: String, pos: Vector3, scale_f: float = 1.0, yaw: float = 0.0) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = 0.008 * scale_f
	l.font = Settings.font(600)
	l.outline_size = 7
	l.outline_modulate = Color(0, 0, 0, 0.45)
	l.position = pos
	l.rotation = Vector3(0, yaw, 0)
	parent.add_child(l)
	return l


# ---------------------------------------------------------------- BẢN ĐỒ KHU PHỐ
# Dựng theo ảnh bản đồ 603 x 735 px, 1 px = 0,1 m, mở rộng thêm 30 m về phía đông
# (đường dọc thứ hai + dãy nhà mặt phố bên kia đường): khu phố ~90 x 73 m.
# Tọa độ trong các bảng dưới đây là pixel trên ảnh: [x0, y0, x1, y1].
const PX: float = 0.1
const MAP_W: float = 903.0
const MAP_H: float = 735.0
const ROADS: Array = [
	[171, 0, 221, 735],     # đường dọc (hẹp ~5 m)
	[171, 173, 693, 223],   # đường ngang trên (nối sang đường dọc phía đông)
	[171, 537, 693, 587],   # đường ngang dưới
	[643, 0, 693, 735],     # đường dọc phía đông (mới)
]
## Khoảng trống đi lại được (mặt đường + vỉa hè), mỗi ô là một hình chữ nhật thông thoáng.
## Người đi đường di chuyển thẳng trong một ô, chuyển ô qua phần giao nhau.
const CORRIDORS: Array = [
	[132, 0, 243, 735],     # 0: trục dọc
	[132, 130, 727, 262],   # 1: trục ngang trên
	[132, 496, 727, 622],   # 2: trục ngang dưới
	[609, 0, 727, 735],     # 3: trục dọc phía đông (mới)
]
## kind: loại tương tác ("" = nhà thường). side: mặt có cửa, hướng ra đường (e/w/n/s).
## style "site": công trường bỏ hoang (dựng riêng).
const BUILDINGS: Array = [
	{"r": [0, 0, 122, 130], "c": Color(0.0, 0.64, 0.91), "h": 7.0, "side": "e", "kind": "pho", "sign": "QUÁN PHỞ", "label": "Vào quán phở"},
	{"r": [0, 147, 123, 268], "c": Color(0.13, 0.69, 0.3), "h": 5.0, "side": "e", "kind": "food", "sign": "QUÁN CƠM", "label": "Vào quán cơm"},
	{"r": [0, 289, 128, 425], "c": Color(0.85, 0.7, 0.2), "h": 6.0, "side": "e", "kind": "jewelry_shop", "sign": "TIỆM VÀNG BẠC", "label": "Tiệm vàng bạc (mua bán trang sức)"},
	{"r": [0, 447, 128, 577], "c": Color(0.0, 0.64, 0.91), "h": 6.5, "side": "e", "kind": "photo", "sign": "", "label": "Quán photocopy"},
	{"r": [0, 597, 129, 720], "c": Color(0.64, 0.29, 0.64), "h": 6.0, "side": "e", "kind": "door_old", "sign": "NHÀ MÌNH", "label": "Vào nhà"},
	{"r": [275, 0, 422, 127], "c": Color(1.0, 0.5, 0.15), "h": 5.0, "side": "s", "kind": "casino", "sign": "ĐỎ ĐEN", "label": "Chỗ đỏ đen (mở từ 14:00)"},
	{"r": [458, 0, 603, 127], "c": Color(0.93, 0.11, 0.14), "h": 7.0, "side": "s", "kind": "creditor", "sign": "NHÀ CHỦ NỢ", "label": "Nhà chủ nợ (trả nợ)"},
	{"r": [268, 266, 430, 493], "c": Color(1.0, 0.95, 0.0), "h": 8.0, "side": "n", "kind": "door_new", "sign": "NHÀ CHO THUÊ", "label": "Nhà mới cho thuê"},
	{"r": [451, 264, 603, 493], "c": Color(0.5, 0.5, 0.5), "h": 9.0, "side": "n", "kind": "", "sign": "", "style": "site"},
	{"r": [265, 624, 589, 733], "c": Color(1.0, 0.68, 0.8), "h": 5.5, "side": "n", "kind": "shop", "sign": "ĐỒ MÁY TÍNH", "label": "Cửa hàng đồ máy tính"},
	# dãy nhà mặt phố bên kia đường dọc phía đông (cửa quay về hướng tây, ra đường)
	{"r": [733, 0, 868, 158], "c": Color(0.8, 0.8, 0.8), "h": 7.0, "side": "w", "kind": "", "sign": ""},
	{"r": [733, 178, 868, 338], "c": Color(0.8, 0.8, 0.8), "h": 6.0, "side": "w", "kind": "", "sign": ""},
	{"r": [733, 358, 868, 518], "c": Color(0.8, 0.8, 0.8), "h": 7.0, "side": "w", "kind": "", "sign": ""},
	{"r": [733, 538, 868, 735], "c": Color(0.8, 0.8, 0.8), "h": 6.0, "side": "w", "kind": "", "sign": ""},
]

## Chỗ đứng ngay ngoài cửa mỗi nhà (để ra khỏi nhà): kind -> {"pos", "yaw"}
var door_spots: Dictionary = {}


func _m(px: float, py: float) -> Vector3:
	return Vector3((px - MAP_W / 2.0) * PX, 0.0, (py - MAP_H / 2.0) * PX)


func _build_street() -> void:
	var roads_w: Array = []
	for r in ROADS:
		var c: Vector3 = _m((r[0] + r[2]) / 2.0, (r[1] + r[3]) / 2.0)
		roads_w.append({"center": c, "size": Vector3((r[2] - r[0]) * PX, 0.04, (r[3] - r[1]) * PX)})
	# tường vô hình bao quanh khu phố
	var hw: float = MAP_W * PX / 2.0
	var hd: float = MAP_H * PX / 2.0
	_invisible_wall(Vector3(-hw - 0.5, 3, 0), Vector3(1, 6, hd * 2.0))
	_invisible_wall(Vector3(hw + 0.5, 3, 0), Vector3(1, 6, hd * 2.0))
	_invisible_wall(Vector3(0, 3, -hd - 0.5), Vector3(hw * 2.0, 6, 1))
	_invisible_wall(Vector3(0, 3, hd + 0.5), Vector3(hw * 2.0, 6, 1))
	town.build_perimeter_wall(hw, hd)  # tường gạch cũ bao quanh phố
	for b in BUILDINGS:
		_map_building(b)
	# nền vỉa hè: chọn chỗ bong gạch (tránh cửa nhà, gốc cây, quán ghế nhựa) rồi mới lát
	var walks: Array = _sidewalk_rects_world()
	var avoid: Array = []
	for k in door_spots.keys():
		avoid.append(door_spots[k]["pos"])
	for p in TREE_PIXELS:
		avoid.append(_m(p[0], p[1]))
	avoid.append(_m(255, 240))
	var holes: Array = town.plan_holes(walks, avoid, 9)
	town.build_ground(Vector3(MAP_W * PX, 1.0, MAP_H * PX), roads_w, holes)
	for e in town.mat_mat_dat:
		tt.them_mat_uot(e[0], float(e[1]))
	_build_street_props()
	town.build_tile_patches(holes)
	var trees_w: Array = []
	for p in TREE_PIXELS:
		trees_w.append(_m(p[0], p[1]))
	town.scatter_leaves(walks, trees_w, holes)


const TREE_PIXELS: Array = [[150, 135], [150, 280], [150, 440], [150, 585], [300, 255], [470, 258], [580, 600], [330, 530], [520, 530],
	[622, 95], [622, 330], [622, 450], [622, 680], [714, 90], [714, 300], [714, 470], [714, 660]]


func _sidewalk_rects_world() -> Array:
	var out: Array = []
	for r in SIDEWALKS:
		var a: Vector3 = _m(r[0], r[1])
		var b: Vector3 = _m(r[2], r[3])
		out.append(Rect2(a.x, a.z, b.x - a.x, b.z - a.z))
	return out


## Cột điện: mỗi tuyến đường một hàng cột, đứng trên vỉa hè cách mép đường ~0,5 m, khoảng cách 15-24 m.
## Cột góc ngã ba / ngã tư dùng chung cho hai tuyến; dây vắt ngang qua lòng đường giữa các cột góc.
## Mỗi phần tử: [x, y (pixel bản đồ), hướng đèn ("w"/"e"/"n"/"s"/""), biến áp]
const COT_DIEN: Array = [
	# 0-4: đường dọc phía tây (vỉa hè đông, x = 226); cột 1 và 3 đứng ở góc hai ngã ba
	[226, 22, "w", false], [226, 168, "w", true], [226, 382, "w", false], [226, 592, "w", true], [226, 712, "w", false],
	# 5-6: đường ngang trên (vỉa hè bắc, y = 168)
	[400, 168, "s", false], [560, 168, "s", true],
	# 7-8: đường ngang dưới (vỉa hè nam, y = 592)
	[380, 592, "n", true], [530, 592, "n", false],
	# 9-13: đường dọc phía đông (vỉa hè đông, x = 698); cột 10 và 12 ở đầu hai đường ngang
	[698, 22, "w", false], [698, 168, "w", false], [698, 380, "w", true], [698, 592, "w", false], [698, 712, "w", false],
]
const NHIP_DIEN: Array = [
	[0, 1], [1, 2], [2, 3], [3, 4],                          # tuyến dọc tây (1-2, 2-3 vắt qua hai đường ngang)
	[1, 5], [5, 6], [6, 10],                                 # tuyến ngang trên, 6-10 vắt qua đường dọc đông
	[3, 7], [7, 8], [8, 12],                                 # tuyến ngang dưới
	[9, 10], [10, 11], [11, 12], [12, 13],                   # tuyến dọc đông
]


func _dung_cot_dien() -> void:
	var huong: Dictionary = {"w": Vector3(-1, 0, 0), "e": Vector3(1, 0, 0), "n": Vector3(0, 0, -1), "s": Vector3(0, 0, 1), "": Vector3.ZERO}
	var cot: Array = []
	for c in COT_DIEN:
		cot.append({"pos": _m(float(c[0]), float(c[1])), "den": huong[str(c[2])], "bien_ap": bool(c[3])})
	town.build_pole_net(cot, NHIP_DIEN)


var xe_may: Array = []


## Sau khi dựng phố: dò mặt đất dưới hai bánh từng xe; bánh nào đè lên bậc thềm / vật cao hơn mặt vỉa hè
## thì lùi xe ra phía đường từng 15 cm (tối đa 1,2 m) để bánh không chìm vào nền nhà.
func _ke_xe() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for xe in xe_may:
		var n: Node3D = xe
		if not is_instance_valid(n):
			continue
		var bo: Array = [(n.get_meta("than") as CollisionObject3D).get_rid()] if n.has_meta("than") else []
		for _i in 8:
			var cao: float = -1.0
			for dz in [0.66, -0.67]:
				var q: Vector3 = n.global_position + n.global_basis.z * dz
				var rq: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(q + Vector3(0, 1.2, 0), q - Vector3(0, 0.3, 0))
				rq.exclude = bo
				var hit: Dictionary = space.intersect_ray(rq)
				if not hit.is_empty():
					cao = maxf(cao, (hit["position"] as Vector3).y)
			if cao <= n.global_position.y + 0.015:
				break
			n.global_position -= n.global_basis.z * 0.15


## Cột điện, dây điện, đèn đường, xe máy dựng trước cửa, cây xanh, ghế nhựa quán ăn
func _build_street_props() -> void:
	# cột điện dọc mép đường (đèn đường gắn trên cột)
	_dung_cot_dien()
	# xe máy dựng trước các nhà (tránh trước cửa nhà có tương tác)
	# ít xe hơn: tối đa 7 chiếc, cách nhau >= 7 m, không chắn cửa nhà có tương tác
	var da_dung: Array = []
	for bs in town.bike_spots:
		var p: Vector3 = bs["pos"]
		var ok: bool = da_dung.size() < 7
		for k in door_spots.keys():
			if _flat_dist(p, door_spots[k]["pos"]) < 3.0:
				ok = false
		for q in da_dung:
			if _flat_dist(p, q) < 7.0:
				ok = false
		if ok:
			da_dung.append(p)
			# dắt lên vỉa hè: đầu vào nhà, đuôi ra đường; lùi ra 0,7 m để bánh trước không đè lên bậc thềm cửa
			var yx: float = float(bs["yaw"]) + PI
			var ra: Vector3 = -Vector3(sin(yx), 0.0, cos(yx)) * 0.7
			xe_may.append(town.build_motorbike(Vector3(p.x + ra.x, 0.0, p.z + ra.z), yx))
	_ke_xe.call_deferred()
	# cây xanh trên vỉa hè
	for p in TREE_PIXELS:
		var wp: Vector3 = _m(p[0], p[1])
		var ok2: bool = true
		for k in door_spots.keys():
			if _flat_dist(wp, door_spots[k]["pos"]) < 3.0:
				ok2 = false
		if ok2:
			town.build_tree(wp)
	# bàn ghế nhựa trước quán ăn
	if door_spots.has("food"):
		var fp: Vector3 = door_spots["food"]["pos"]
		town.build_stools(Vector3(fp.x + 0.4, 0, fp.z - 3.5), PI / 2.0)
	if door_spots.has("pho"):
		var pp: Vector3 = door_spots["pho"]["pos"]
		town.build_stools(Vector3(pp.x + 0.4, 0, pp.z + 2.2), PI / 2.0)
	# quán trà đá góc phố
	town.build_stools(_m(255, 240) , 0.0)


const BLOCK_SPECS: Dictionary = {
	# quán cơm: gộp A5 + A6 (hai căn giữa dãy thứ hai) thành một căn rộng; "goc" = dãy trước khi gộp (giữ rng các căn khác)
	"food": {"sign": "CƠM BÌNH DÂN", "sub": "Cơm suất - Canh chua - Cá kho tộ", "sign_bg": Color(0.8, 0.1, 0.1), "sign_fg": Color(1, 0.9, 0.2), "front": "shop", "floors": 2,
		"gop": [0, 1], "main_i": 0,
		"goc": {"kind": "food", "sign": "CƠM BÌNH DÂN • PHỞ", "sub": "Bún - Phở - Cơm tấm", "sign_bg": Color(0.8, 0.1, 0.1), "sign_fg": Color(1, 0.9, 0.2), "front": "shop", "floors": 2}},
	# quán phở: gộp A2 + A3 (dãy đầu tiên, trước là nhà ở)
	"pho": {"sign": "PHỞ BÒ GIA TRUYỀN", "sub": "Phở tái - Phở chín - Quẩy nóng", "sign_bg": Color(0.98, 0.86, 0.3), "sign_fg": Color(0.7, 0.05, 0.05), "front": "shop", "floors": 3,
		"gop": [0, 1], "main_i": 0, "goc": {}},
	"jewelry_shop": {"sign": "TIỆM VÀNG KIM HOA", "sub": "Mua bán vàng bạc - đá quý", "sign_bg": Color(0.75, 0.05, 0.05), "sign_fg": Color(1, 0.85, 0.3), "front": "shop", "floors": 3},
	"shop": {"sign": "LINH KIỆN MÁY TÍNH", "sub": "PC - Gaming - Livestream", "sign_bg": Color(0.1, 0.3, 0.7), "sign_fg": Color(1, 1, 1), "front": "shop", "floors": 3},
	"creditor": {"sign": "CẦM ĐỒ • CHO VAY", "sub": "Giải ngân nhanh trong ngày", "sign_bg": Color(0.12, 0.12, 0.14), "sign_fg": Color(1, 0.8, 0.2), "front": "gate", "floors": 3},
	"casino": {"sign": "CLB BIDA • GIẢI TRÍ", "sub": "Mở cửa từ 14h", "sign_bg": Color(0.25, 0.05, 0.1), "sign_fg": Color(1, 0.3, 0.3), "front": "shop", "floors": 2},
	"door_new": {"sign": "CHO THUÊ NHÀ", "sub": "Nhà rộng - LH: 0912 xxx xxx", "sign_bg": Color(0.85, 0.1, 0.1), "sign_fg": Color(1, 1, 1), "front": "gate", "floors": 3},
	# quán photocopy: căn đầu dãy phía nam (cạnh khe có bụi cây thứ hai), tầng trệt mở, đi thẳng vào
	"photo": {"main_i": 0, "main_model": "res://models/nha/quan_photo.glb", "main_rong": 4.4, "main_kieu": "photo", "di_vao": true},
	# nhà cấp 4 mình thuê (model riêng, một tầng); bên trái: nhà bà chủ trọ
	"door_old": {"front": "gate", "floors": 1, "main_model": "res://models/nha/nha_tro_mt.glb", "main_du_phong": "res://models/nha/nha_tro.glb", "main_rong": 4.0,
		"trai_model": "res://models/nha/nha_chu_tro.glb", "trai_rong": 4.2,
		"phai_model": "res://models/nha/nha_ben.glb", "phai_rong": 4.1},   # bên phải: nhà hàng xóm (chỉ để nhìn)
}


func _map_building(b: Dictionary) -> void:
	if str(b.get("style", "")) == "site":
		_build_site(b)
		return
	var r: Array = b["r"]
	var c: Vector3 = _m((r[0] + r[2]) / 2.0, (r[1] + r[3]) / 2.0)
	var w: float = (r[2] - r[0]) * PX
	var d: float = (r[3] - r[1]) * PX
	var side: String = str(b["side"])
	var yaw: float = 0.0
	var L: float = w
	var D: float = d
	match side:
		"e":
			yaw = PI / 2.0
			L = d
			D = w
		"w":
			yaw = -PI / 2.0
			L = d
			D = w
		"n":
			yaw = PI
		_:
			yaw = 0.0
	var kind: String = str(b["kind"])
	var spec: Dictionary = {}
	if kind != "":
		spec = BLOCK_SPECS.get(kind, {"front": "gate"}).duplicate()
		spec["kind"] = kind
		if spec.has("main_du_phong") and not ResourceLoader.exists(str(spec["main_model"])):
			spec["main_model"] = spec["main_du_phong"]   # chưa có mặt tiền Tripo: dùng model Blender cũ
	var info: Dictionary = town.build_block(c, L, D, yaw, spec)
	if kind == "" or info.is_empty():
		return
	var root: Node3D = info["root"]
	var dl: Vector3 = info["door_local"]
	if bool(spec.get("di_vao", false)):
		# quán mở: không có vùng bấm cửa, khách đi thẳng vào
		door_spots[kind] = {"pos": root.to_global(Vector3(dl.x, 1.0, dl.z + 1.5)), "yaw": yaw + PI}
		if kind == "photo":
			_dung_quan_photo(info)
		return
	if info.has("node") and kind == "door_old":
		nha_minh = info["node"]
		if ResourceLoader.exists("res://models/nha/nha_tro_cua.glb"):
			# nhà trọ: cửa thật mở ra phố (cánh cửa tạo trong _build_room), không có vùng bấm chắn lối vào
			door_spots[kind] = {"pos": root.to_global(Vector3(dl.x, 1.0, dl.z + 1.5)), "yaw": yaw + PI}
			_xu_ly_hai_ben(info, root, yaw)
			return
	# vùng tương tác vô hình ngay mặt tiền căn chính
	var door: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = Vector3(maxf(1.4, float(info["width"]) * 0.7), 2.4, 0.3)
	cs.shape = sh
	door.add_child(cs)
	add_child(door)
	door.global_position = root.to_global(dl)
	door.rotation = Vector3(0, yaw, 0)
	_mark(door, kind, str(b.get("label", "")))
	door_spots[kind] = {"pos": root.to_global(Vector3(dl.x, 1.0, dl.z + 1.5)), "yaw": yaw + PI}
	if info.has("node") and kind == "door_old":
		nha_minh = info["node"]
	_xu_ly_hai_ben(info, root, yaw)


## Nhà bà chủ trọ ngay bên trái nhà trọ: chỗ bà đứng trước cửa, bụi cây, tivi, quạt, bếp.
func _xu_ly_hai_ben(info: Dictionary, root: Node3D, yaw: float) -> void:
	if info.has("trai"):
		var tl: Vector3 = info["trai"]["local"]
		door_spots["nha_chu_tro"] = {"pos": root.to_global(Vector3(tl.x, 1.0, tl.z + 1.1)), "yaw": yaw + PI}
		nha_ba = info["trai"]
		_dung_bui_cay(root, tl + Vector3(-float(nha_ba["width"]) / 2.0 - 0.85, 0, -0.9))
		_tao_tv_quat_nha_ba()


func _build_room(origin: Vector3, sz: Vector3, nice: bool) -> void:
	var root: Node3D = Node3D.new()
	root.position = origin
	if not nice and nha_minh != null and ResourceLoader.exists("res://models/nha/nha_tro_cua.glb"):
		# phòng trọ nằm ngay trong căn nhà trọ ngoài phố: tường trước sát sau mặt tiền (mặt tường z -0,33),
		# sàn cao 0,15 m (bậc thềm). Toạ độ phòng: +Z là phía mặt tiền.
		root.position = Vector3(0, 0.15, -0.34 - 0.2 - sz.z / 2.0)   # tường trước dày 0,2 ngay sau lớp mặt tiền
		nha_minh.add_child(root)
		pt_root = root
		_tao_cua_tro()
	else:
		add_child(root)
	var w: float = sz.x
	var h: float = sz.y
	var d: float = sz.z
	if not nice and ResourceLoader.exists(PT + "pt_phong.glb"):
		_build_phong_tro(root, sz)
		return
	var wall_c: Color = Color(0.85, 0.82, 0.74) if nice else Color(0.6, 0.58, 0.52)
	_box(root, Vector3(w, 0.2, d), Vector3(0, -0.1, 0), Color(0.45, 0.35, 0.28))
	_box(root, Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0), Color(0.9, 0.9, 0.9))
	_box(root, Vector3(w, h, 0.2), Vector3(0, h / 2.0, -d / 2.0), wall_c)
	_box(root, Vector3(w, h, 0.2), Vector3(0, h / 2.0, d / 2.0), wall_c)
	_box(root, Vector3(0.2, h, d), Vector3(-w / 2.0, h / 2.0, 0), wall_c)
	_box(root, Vector3(0.2, h, d), Vector3(w / 2.0, h / 2.0, 0), wall_c)

	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.position = Vector3(0, h - 0.4, 0)
	lamp.omni_range = 14.0
	lamp.light_energy = 1.4
	lamp.light_color = Color(1.0, 0.92, 0.78)
	root.add_child(lamp)

	var bed: StaticBody3D = _box(root, Vector3(2.0, 0.5, 1.0), Vector3(-w / 2.0 + 1.3, 0.25, -d / 2.0 + 0.9), Color(0.3, 0.4, 0.7))
	_mark(bed, "bed", "Giường (ngủ, kết thúc ngày)")
	var desk: StaticBody3D = _box(root, Vector3(1.6, 0.8, 0.7), Vector3(w / 2.0 - 1.2, 0.4, -d / 2.0 + 0.7), Color(0.4, 0.28, 0.18))
	_mark(desk, "desk", "Máy tính")
	_gan_cham_than(desk, Vector3(0, 0.95, 0))
	ban_may_tinh.append(desk)
	var mon: StaticBody3D = _box(root, Vector3(0.8, 0.5, 0.05), Vector3(w / 2.0 - 1.2, 1.1, -d / 2.0 + 0.45), Color(0.1, 0.3, 0.8), false)
	_glow(mon, Color(0.2, 0.5, 1.0))
	if nice:
		var mon2: StaticBody3D = _box(root, Vector3(0.8, 0.5, 0.05), Vector3(w / 2.0 - 2.3, 1.1, -d / 2.0 + 0.45), Color(0.1, 0.3, 0.8), false)
		_glow(mon2, Color(0.5, 0.2, 1.0))
		_box(root, Vector3(2.4, 0.55, 0.9), Vector3(-w / 4.0, 0.28, 1.2), Color(0.55, 0.3, 0.3))
		_box(root, Vector3(3.0, 0.02, 2.0), Vector3(0, 0.01, 0), Color(0.6, 0.55, 0.4), false)

	_make_wife(root, Vector3(0, 0.8, -0.2))
	(wives[wives.size() - 1] as Node3D).set_meta("bed_pos", Vector3(-w / 2.0 + 1.3, 0.78, -d / 2.0 + 0.9))
	_box(root, Vector3(0.9, 0.7, 0.6), Vector3(w / 2.0 - 1.0, 0.35, d / 2.0 - 1.3), Color(0.5, 0.35, 0.2))
	var tray: StaticBody3D = _box(root, Vector3(0.6, 0.12, 0.4), Vector3(w / 2.0 - 1.0, 0.76, d / 2.0 - 1.3), Color(0.95, 0.85, 0.6))
	_glow(tray, Color(0.9, 0.7, 0.35))
	_mark(tray, "dinner", "Ăn cơm vợ nấu")
	tray.visible = false
	tray.collision_layer = 0
	trays.append(tray)

	var kitchen: StaticBody3D = _box(root, Vector3(0.9, 0.9, 0.6), Vector3(-w / 2.0 + 0.6, 0.45, d / 2.0 - 0.9), Color(0.75, 0.75, 0.78))
	_mark(kitchen, "kitchen", "Góc bếp (uống nước, nấu mì)")
	var jug: StaticBody3D = _box(root, Vector3(0.18, 0.35, 0.18), Vector3(-w / 2.0 + 0.45, 1.07, d / 2.0 - 0.9), Color(0.4, 0.7, 1.0), false)
	_glow(jug, Color(0.4, 0.7, 1.0))

	var door: StaticBody3D = _box(root, Vector3(1.1, 2.1, 0.1), Vector3(0, 1.05, d / 2.0 - 0.15), Color(0.2, 0.45, 0.25))
	_mark(door, "door_exit", "Ra ngoài phố")
	_label(root, "RA NGOÀI", Vector3(0, 2.35, d / 2.0 - 0.25), 0.5, PI)


# ---------------------------------------------------------------------- phòng trọ cũ
# Đồ đạc dựng trong Blender: tools/blender/phong_tro.py -> models/phong_tro/*.glb
# Texture: tools/tao_texture_phong_tro.py -> textures/phong_tro/*.png
const PT: String = "res://models/phong_tro/"
const PT_TEX: String = "res://textures/phong_tro/"
const PT_COLS: Dictionary = {
	"pt_giuong": [[Vector3(2.0, 0.5, 1.4), Vector3(0, 0.25, 0)]],
	"pt_ban_may": [[Vector3(1.2, 0.76, 0.6), Vector3(0, 0.38, 0)], [Vector3(0.2, 0.43, 0.45), Vector3(0.76, 0.215, 0)]],
	"pt_tu_vai": [[Vector3(0.9, 1.75, 0.45), Vector3(0, 0.87, 0)]],
	"pt_bep": [[Vector3(0.6, 0.9, 1.2), Vector3(0, 0.45, 0)]],
	"pt_ban_an": [[Vector3(0.9, 0.7, 0.6), Vector3(0, 0.35, 0)]],
	"pt_ke_nhua": [[Vector3(0.45, 0.9, 0.4), Vector3(0, 0.45, 0)]],
	"pt_quat": [[Vector3(0.36, 1.3, 0.36), Vector3(0, 0.65, 0)]],
	"pt_binh_nuoc": [[Vector3(0.3, 0.85, 0.3), Vector3(0, 0.42, 0)]],
	"pt_ghe_nhua": [[Vector3(0.44, 0.9, 0.44), Vector3(0, 0.45, 0)]],
	"pt_ghe_dau": [[Vector3(0.34, 0.27, 0.34), Vector3(0, 0.13, 0)]],
}


func _pt(parent: Node3D, name: String, pos: Vector3, yaw: float = 0.0, collide: bool = true) -> Node3D:
	var path: String = PT + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	_pt_fix(n)
	if collide and PT_COLS.has(name):
		for c in PT_COLS[name]:
			var body: StaticBody3D = StaticBody3D.new()
			var cs: CollisionShape3D = CollisionShape3D.new()
			var sh: BoxShape3D = BoxShape3D.new()
			sh.size = c[0]
			cs.shape = sh
			cs.position = c[1]
			body.add_child(cs)
			n.add_child(body)
	return n


## Đồ Tripo trong phòng trọ (models/phong_tro/<tp>.glb, gốc tâm đáy, mặt trước +Z như các mô hình pt_*):
## va chạm lấy theo PT_COLS[cols] (để "" nếu mô hình pt_* đi kèm đã có va chạm).
func _pt_tripo(parent: Node3D, cols: String, tp: String, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var g: Node3D = Node3D.new()
	g.position = pos
	g.rotation.y = yaw
	parent.add_child(g)
	if _gan_mo_hinh_tripo(g, tp, tp, Vector3.ZERO, ".png", false, "phong_tro", "phong_tro", tp == "tp_ban_an") == null:
		g.queue_free()
		return _pt(parent, cols, pos, yaw) if cols != "" else null
	if PT_COLS.has(cols):
		for c in PT_COLS[cols]:
			var body: StaticBody3D = StaticBody3D.new()
			var cs: CollisionShape3D = CollisionShape3D.new()
			var sh: BoxShape3D = BoxShape3D.new()
			sh.size = c[0]
			cs.shape = sh
			cs.position = c[1]
			body.add_child(cs)
			g.add_child(body)
	return g


## Cánh cửa nhà trọ: mảnh cắt từ mặt tiền Tripo (tools/blender/nha_tro_khoet_cua.py), gốc ở bản lề (x -1,09 phía nhà
## bà Năm, mặt tường z -0,33), mở vào trong phòng (+90°). Bấm E ở cả hai phía; đi qua là vào / ra phòng, không chuyển cảnh.
func _tao_cua_tro() -> void:
	var g: Node3D = Node3D.new()
	g.position = Vector3(-1.09, 0.0, -0.33)        # bản lề sát mép tường lỗ cửa
	nha_minh.add_child(g)
	var m: Node3D = (load("res://models/nha/nha_tro_cua.glb") as PackedScene).instantiate()
	g.add_child(m)
	town._nha_fix(m)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var st: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bx: BoxShape3D = BoxShape3D.new()
	bx.size = Vector3(1.07, 2.7, 0.08)
	cs.shape = bx
	cs.position = Vector3(0.545, 1.65, 0.0)
	st.add_child(cs)
	g.add_child(st)
	_mark(st, "cua_tro", "Mở cửa")
	cua_tro = {"node": g, "than": st, "mo": false}


func _dong_mo_cua_tro() -> void:
	if cua_tro.is_empty():
		return
	cua_tro["mo"] = not bool(cua_tro["mo"])


## Mỗi khung hình: xoay cánh cửa tới góc muốn, và vào / ra phòng theo vị trí người chơi.
func _cap_nhat_cua_tro(delta: float) -> void:
	if cua_tro.is_empty():
		return
	var g: Node3D = cua_tro["node"]
	var muon: float = deg_to_rad(92.0) if bool(cua_tro["mo"]) else 0.0
	if not is_equal_approx(g.rotation.y, muon):
		g.rotation.y = move_toward(g.rotation.y, muon, delta * 2.4)
		(cua_tro["than"] as Node).set_meta("label", "Đóng cửa" if bool(cua_tro["mo"]) else "Mở cửa")
	if intro_trong_nha or player == null:
		return
	var trong: bool = _trong_phong_tro()
	if trong != _pt_trong:
		_pt_trong = trong
		in_room = trong


func _trong_phong_tro() -> bool:
	if pt_root == null or player == null:
		return false
	var lp: Vector3 = pt_root.to_local(player.global_position)
	return absf(lp.x) < OLD_SIZE.x / 2.0 + 0.05 and lp.z > -OLD_SIZE.z / 2.0 - 0.05 and lp.z < OLD_SIZE.z / 2.0 and lp.y < 4.5


## Toạ độ / hướng nhìn trong phòng trọ -> toàn cục (phòng nằm trong căn nhà ngoài phố, có thể xoay theo dãy phố).
func _pt_g(p: Vector3) -> Vector3:
	return pt_root.to_global(p) if pt_root != null else OLD_ORIGIN + p


func _pt_yaw(y: float) -> float:
	return y + (pt_root.global_rotation.y if pt_root != null else 0.0)


## Quạt cây phòng trọ: cùng mô hình với quạt nhà bà Năm (models/nha/quat_cay_than / _dau / _canh), cánh quay,
## đầu lắc qua lại khi mình ở trong phòng.
var quat_phong: Dictionary = {}

func _quat_phong(parent: Node3D, pos: Vector3, yaw: float) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	g.rotation.y = yaw
	parent.add_child(g)
	var phan: Array = []
	for e in [["quat_cay_than", g, Vector3.ZERO], ["quat_cay_dau", null, Vector3(0, 1.05, 0)], ["quat_cay_canh", null, Vector3(0, 0.1, 0.05)]]:
		var path: String = "res://models/nha/" + str(e[0]) + ".glb"
		if not ResourceLoader.exists(path):
			return
		var m: Node3D = (load(path) as PackedScene).instantiate()
		m.position = e[2]
		(e[1] if e[1] != null else phan[phan.size() - 1]).add_child(m)
		town._nha_fix(m)
		phan.append(m)
	var body: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = Vector3(0.36, 1.3, 0.36)
	cs.shape = sh
	cs.position = Vector3(0, 0.65, 0)
	body.add_child(cs)
	g.add_child(body)
	quat_phong = {"dau": phan[1], "canh": phan[2], "t": 0.0}
	# quạt trần giữa phòng (Blender phòng (0; -0,2), trần cao 2,8 m): thân + cánh của quạt trần nhà bà Năm
	var tran: Node3D = parent
	for e2 in [["quat_tran_than", Vector3(0, 2.8, 0.2)], ["quat_tran_canh", Vector3(0, 2.8 - 0.36, 0.2)]]:
		var p2: String = "res://models/nha/" + str(e2[0]) + ".glb"
		if ResourceLoader.exists(p2):
			var m2: Node3D = (load(p2) as PackedScene).instantiate()
			m2.position = e2[1]
			tran.add_child(m2)
			town._nha_fix(m2)
			quat_phong[str(e2[0])] = m2


func _quay_quat_phong(delta: float) -> void:
	if quat_phong.is_empty() or not in_room or not is_instance_valid(quat_phong["dau"]):
		return
	quat_phong["t"] = float(quat_phong["t"]) + delta
	(quat_phong["canh"] as Node3D).rotate_object_local(Vector3(0, 0, 1), -delta * 22.0)
	(quat_phong["dau"] as Node3D).rotation.y = 0.55 * sin(float(quat_phong["t"]) * 0.55)
	if quat_phong.has("quat_tran_canh"):
		(quat_phong["quat_tran_canh"] as Node3D).rotate_object_local(Vector3.UP, -delta * 7.0)


## Texture phòng trọ theo tên vật liệu: gạch, tường ố, ga hoa, rèm, vải tủ (chiếu tam phẳng theo thế giới),
## màn hình game, lịch, áp phích (theo UV), đèn tuýp tự sáng.
func _pt_fix(n: Node) -> void:
	const TRI: Dictionary = {"GachLat": ["gach_lat", 0.8, 0.32], "TuongVang": ["tuong_vang", 2.0, 0.92], "GaHoa": ["ga_hoa", 0.5, 0.95],
		"Rem": ["rem", 0.5, 0.95], "VaiTu": ["vai_tu", 0.5, 0.95]}
	const UVT: Dictionary = {"ManHinhGame": "man_hinh_game", "Lich": "lich", "ApPhich": "ap_phich"}
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var nm: String = m.resource_name
			var key: String = "pt_" + nm
			if not _vp_cache.has(key):
				var t: StandardMaterial3D = null
				if TRI.has(nm):
					var e: Array = TRI[nm]
					t = StandardMaterial3D.new()
					if ResourceLoader.exists(PT_TEX + str(e[0]) + ".png"):
						t.albedo_texture = load(PT_TEX + str(e[0]) + ".png")
					t.uv1_triplanar = true
					t.uv1_world_triplanar = false     # theo toạ độ phòng: phòng nằm trong nhà ngoài phố, có thể xoay
					t.uv1_scale = Vector3.ONE / float(e[1])
					t.roughness = float(e[2])
					t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					if nm == "Rem":
						t.cull_mode = BaseMaterial3D.CULL_DISABLED
					if nm == "TuongVang":
						# trần phòng mới cao 3,3 m: ảnh tuong_vang có dải bẩn chân tường bị lặp lên giữa tường ->
						# dùng vôi vàng đều màu (như nhà bà Năm), nhuộm cũ hơn một chút
						t.albedo_texture = load("res://textures/nha_chu_tro/voi_vang_trong.png")
						t.albedo_color = Color(0.97, 0.93, 0.84)
						t.uv1_scale = Vector3.ONE / 2.0
				elif UVT.has(nm):
					t = StandardMaterial3D.new()
					var tex: Texture2D = load(PT_TEX + str(UVT[nm]) + ".png") if ResourceLoader.exists(PT_TEX + str(UVT[nm]) + ".png") else null
					t.albedo_texture = tex
					t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					t.roughness = 0.5
					if nm == "ManHinhGame":
						t.albedo_color = Color(0.05, 0.05, 0.05)
						t.emission_enabled = true
						t.emission_texture = tex
						t.emission_energy_multiplier = 1.3
						t.roughness = 0.15
				elif nm == "DenTuyp":
					t = StandardMaterial3D.new()
					t.albedo_color = Color(0.9, 0.92, 0.95)
					t.emission_enabled = true
					t.emission = Color(0.92, 0.97, 1.0)
					t.emission_energy_multiplier = 6.0
				_vp_cache[key] = t
			if _vp_cache[key] != null:
				mi.set_surface_override_material(i, _vp_cache[key])


## Phòng trọ cũ 6 x 5 m (toạ độ Godot, gốc = tâm sàn). Tường sau (-Z): giường trái, bàn máy tính phải;
## tường trước (+Z): cửa ra vào giữa, góc bếp trái, bàn ăn gấp phải; tường trái có cửa sổ song sắt.
func _build_phong_tro(root: Node3D, sz: Vector3) -> void:
	var w: float = sz.x
	var h: float = sz.y
	var d: float = sz.z
	_pt(root, "pt_phong", Vector3.ZERO, 0.0, false)
	set_meta("phong_tro_root", root)      # cho bài test chụp ảnh lấy toạ độ phòng
	# gương nhỏ cạnh cửa: phản chiếu thật (scripts/guong.gd), đặt sát trước mặt kính trong model
	guong_pt = preload("res://scripts/guong.gd").new()
	guong_pt.position = Vector3(0.245, 1.5, d / 2.0 - 0.031)
	guong_pt.rotation.y = PI
	root.add_child(guong_pt)
	# va chạm vỏ phòng (tường, sàn, trần); tường trước chừa lỗ cửa đi x -1,09..0 (cao 2,85)
	_vp_col(root, Vector3(w + 1, 0.2, d + 1), Vector3(0, -0.1, 0))
	_vp_col(root, Vector3(w + 1, 0.2, d + 1), Vector3(0, h + 0.15, 0))
	_vp_col(root, Vector3(w + 1, h, 0.3), Vector3(0, h / 2.0, -d / 2.0 - 0.15))
	_vp_col(root, Vector3(w / 2.0 + 0.5 - 1.09, h, 0.2), Vector3((-w / 2.0 - 0.5 - 1.09) / 2.0, h / 2.0, d / 2.0 + 0.1))
	_vp_col(root, Vector3(w / 2.0 + 0.5, h, 0.2), Vector3((w / 2.0 + 0.5) / 2.0, h / 2.0, d / 2.0 + 0.1))
	_vp_col(root, Vector3(1.09, h - 2.85, 0.2), Vector3(-0.545, (2.85 + h) / 2.0, d / 2.0 + 0.1))
	_vp_col(root, Vector3(0.3, h, d + 1), Vector3(-w / 2.0 - 0.15, h / 2.0, 0))
	_vp_col(root, Vector3(0.3, h, d + 1), Vector3(w / 2.0 + 0.15, h / 2.0, 0))
	# đồ đạc (bố cục docs/GHI_CHU_DU_AN.md mục 7: đứng trong phòng nhìn ra phố, cửa đi bên phải, cửa sổ bên trái)
	var giuong: Node3D = _pt_tripo(root, "pt_giuong", "tp_giuong", Vector3(-0.85, 0, -2.2))
	# tủ nhựa, thân bàn máy, tủ vải, bàn inox: mô hình Tripo (tools/blender/tripo_nhap.py); pt_ke_nhua / pt_ban_may
	# chỉ còn đồ đặt bên trên (đèn bàn; màn hình, bàn phím, cây máy...). Quạt cây dùng chung mô hình với nhà bà Năm.
	_pt(root, "pt_ke_nhua", Vector3(0.47, 0, -2.65))
	_pt_tripo(root, "", "tp_tu_nhua", Vector3(0.47, 0, -2.65))
	_quat_phong(root, Vector3(0.85, 0, -1.85), -PI / 2.0 - 0.2)
	var ban_may: Node3D = _pt(root, "pt_ban_may", Vector3(1.55, 0, 0.4), -PI / 2.0)
	_pt_tripo(root, "", "tp_ban_may", Vector3(1.55, 0, 0.4), -PI / 2.0)
	_pt(root, "pt_ghe_nhua", Vector3(0.95, 0, 0.4), PI / 2.0 + 0.1)
	_pt_tripo(root, "pt_tu_vai", "tp_tu_vai", Vector3(1.625, 0, -2.05), -PI / 2.0)
	var bep: Node3D = _pt(root, "pt_bep", Vector3(-1.55, 0, 1.1))
	if _pt_do(root, "tp_binh_nuoc", Vector3(-1.7, 0, 0.25), PI / 2.0) == null:
		_pt(root, "pt_binh_nuoc", Vector3(-1.7, 0, 0.25))
	_do_phong_tro_tripo(root)
	_pt_tripo(root, "pt_ban_an", "tp_ban_an", Vector3(0.97, 0, 2.58))
	# hai ghế đẩu nhựa cạnh bàn ăn (dưới cửa sổ): cùng mô hình ghế quán trà đá ngoài phố (models/ban_ghe)
	if not town._place_model(root, "res://models/ban_ghe/ghe_nhua_xanh.glb", Vector3(0.27, 0, 2.58), 0.15):
		_pt(root, "pt_ghe_dau", Vector3(0.27, 0, 2.58))
	if not town._place_model(root, "res://models/ban_ghe/ghe_nhua_do.glb", Vector3(1.67, 0, 2.58), 0.4):
		_pt(root, "pt_ghe_dau", Vector3(1.67, 0, 2.58), 0.4)
	_pt(root, "pt_do_san", Vector3(-0.55, 0, 2.3), 0.2, false)
	# vùng tương tác (thân vô hình, giữ nguyên tên/meta như phòng cũ)
	var bed: StaticBody3D = _box(root, Vector3(2.0, 0.52, 1.4), Vector3(-0.85, 0.26, -2.2), Color.WHITE)
	_an_hinh(bed)
	_mark(bed, "bed", "Giường (ngủ, kết thúc ngày)")
	bed.set_meta("vien", giuong)
	var desk: StaticBody3D = _box(root, Vector3(0.6, 0.78, 1.2), Vector3(1.55, 0.39, 0.4), Color.WHITE)
	_an_hinh(desk)
	_mark(desk, "desk", "Máy tính")
	_gan_cham_than(desk, Vector3(0, 0.95, 0))
	ban_may_tinh.append(desk)
	desk.set_meta("vien", ban_may)
	_make_wife(root, Vector3(0, 0.8, -0.2))
	(wives[wives.size() - 1] as Node3D).set_meta("bed_pos", Vector3(-0.95, 0.6, -1.9))
	var tray: StaticBody3D = _box(root, Vector3(0.6, 0.12, 0.4), Vector3(0.97, 0.76, 2.58), Color(0.95, 0.85, 0.6))
	_glow(tray, Color(0.9, 0.7, 0.35))
	_mark(tray, "dinner", "Ăn cơm vợ nấu")
	tray.visible = false
	tray.collision_layer = 0
	trays.append(tray)
	var kitchen: StaticBody3D = _box(root, Vector3(0.6, 0.92, 1.2), Vector3(-1.55, 0.46, 1.1), Color.WHITE)
	_an_hinh(kitchen)
	_mark(kitchen, "kitchen", "Góc bếp (uống nước, nấu mì)")
	kitchen.set_meta("vien", bep)
	# ánh sáng: đèn tuýp trắng lạnh trên tường sau + hắt trần, đèn màn hình máy tính
	var tuyp: SpotLight3D = SpotLight3D.new()
	tuyp.position = Vector3(0, h - 0.36, -d / 2.0 + 0.15)
	tuyp.rotation = Vector3(-1.05, 0, 0)
	tuyp.spot_angle = 75.0
	tuyp.spot_range = 7.0
	tuyp.light_energy = 2.2
	tuyp.light_color = Color(0.9, 0.95, 1.0)
	tuyp.light_size = 0.4
	tuyp.shadow_enabled = true
	tuyp.shadow_blur = 1.5
	root.add_child(tuyp)
	var fill: OmniLight3D = OmniLight3D.new()
	fill.position = Vector3(0, h - 0.4, 0.3)
	fill.omni_range = 5.5
	fill.light_energy = 0.35
	fill.light_color = Color(0.95, 0.96, 1.0)
	root.add_child(fill)
	var scr: OmniLight3D = OmniLight3D.new()
	scr.position = Vector3(1.35, 1.05, 0.4)
	scr.omni_range = 1.6
	scr.light_energy = 0.4
	scr.light_color = Color(0.6, 0.85, 0.7)
	root.add_child(scr)
	env_pt = AnhSang.env_trong_nha("phong_tro")
	gi_rooms.append(AnhSang.gi_phong(root, sz, 1.1))
	AnhSang.phan_chieu(root, sz, Color(0.55, 0.55, 0.5))
	# mâm cơm vợ nấu: mô hình Tripo (mâm nhôm, bát cơm, rau muống xào, bát canh, thịt kho); thiếu thì dựng khối đơn giản
	_an_hinh(tray)
	(tray.get_child(0) as MeshInstance3D).material_override = null
	if _pt_do(tray, "tp_mam_com", Vector3(0, -0.06, 0), 0.0, false) != null:
		return
	var mam: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.26
	cm.bottom_radius = 0.24
	cm.height = 0.02
	mam.mesh = cm
	mam.position = Vector3(0, -0.05, 0)
	var am: StandardMaterial3D = StandardMaterial3D.new()
	am.albedo_color = Color(0.72, 0.72, 0.74)
	am.metallic = 0.8
	am.roughness = 0.35
	mam.material_override = am
	tray.add_child(mam)
	for spec in [[Vector3(-0.1, -0.02, 0.08), 0.06, Color(0.95, 0.94, 0.9)], [Vector3(0.1, -0.02, 0.08), 0.06, Color(0.95, 0.94, 0.9)],
			[Vector3(0.0, -0.03, -0.1), 0.1, Color(0.35, 0.55, 0.25)], [Vector3(0.14, -0.02, -0.08), 0.07, Color(0.75, 0.55, 0.3)]]:
		var bw: MeshInstance3D = MeshInstance3D.new()
		var bc: CylinderMesh = CylinderMesh.new()
		bc.top_radius = spec[1]
		bc.bottom_radius = float(spec[1]) * 0.55
		bc.height = 0.05
		bw.mesh = bc
		bw.position = spec[0]
		var bm2: StandardMaterial3D = StandardMaterial3D.new()
		bm2.albedo_color = spec[2]
		bm2.roughness = 0.4
		bw.material_override = bm2
		tray.add_child(bw)


## Một món đồ nhỏ Tripo trong phòng trọ (models/phong_tro/tp_*.glb, gốc tâm đáy, mặt trước +Z), không va chạm.
## kim_loai: dùng kênh kim loại của texture (đồ inox, nhôm); để false cho nhựa, vải, sứ.
func _pt_do(parent: Node3D, tp: String, pos: Vector3, yaw: float = 0.0, kim_loai: bool = false) -> Node3D:
	var g: Node3D = Node3D.new()
	g.position = pos
	g.rotation.y = yaw
	parent.add_child(g)
	if _gan_mo_hinh_tripo(g, tp, tp, Vector3.ZERO, ".png", false, "phong_tro", "phong_tro", kim_loai) == null:
		g.queue_free()
		return null
	return g


## Dàn máy tính hiện đại trên bàn (màn hình 27", bàn phím cơ, chuột, tai nghe, mic, webcam, cốc; case kính dưới sàn,
## ổ cắm) và đồ góc bếp (bếp ga mini, nồi cơm điện, ấm siêu tốc, rổ bát, bình ga): mô hình Tripo
## (tools/blender/phong_tro_tripo.py). Toạ độ theo bàn máy (1,55; 0,4) quay -90° và kệ bếp (-1,55; 1,1) như phong_tro.py.
func _do_phong_tro_tripo(root: Node3D) -> void:
	var ban: Node3D = Node3D.new()
	ban.position = Vector3(1.55, 0, 0.4)
	ban.rotation.y = -PI / 2.0
	root.add_child(ban)
	var H: float = 0.75
	for e in [["tp_man_hinh", Vector3(-0.05, H, -0.14), 0.0], ["tp_webcam", Vector3(-0.05, H + 0.46, -0.15), 0.0],
			["tp_ban_phim", Vector3(-0.08, H, 0.12), 0.0], ["tp_chuot", Vector3(0.3, H, 0.13), 0.0],
			["tp_tai_nghe", Vector3(-0.45, H, 0.06), 0.4], ["tp_mic", Vector3(0.38, H, -0.1), -0.3],
			["tp_coc", Vector3(-0.44, H, -0.16), 0.6], ["tp_case_pc", Vector3(0.78, 0, -0.02), 0.0],
			["tp_o_cam", Vector3(0.15, 0, -0.2), 0.0]]:
		_pt_do(ban, e[0], e[1], e[2])
	var bep: Node3D = Node3D.new()
	bep.position = Vector3(-1.55, 0, 1.1)
	root.add_child(bep)
	for e in [["tp_bep_ga", Vector3(0.02, 0.9, 0.3), true], ["tp_noi_com", Vector3(0.0, 0.9, -0.1), false],
			["tp_am", Vector3(0.05, 0.9, -0.42), true], ["tp_ro_bat", Vector3(0.0, 0.36, 0.25), false],
			["tp_binh_ga", Vector3(0.05, 0, 0.85), true]]:
		_pt_do(bep, e[0], e[1], PI / 2.0, e[2])


## Ẩn phần hình của thân tương tác (chỉ giữ va chạm + meta).
func _an_hinh(b: Node3D) -> void:
	for ch in b.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false


func _make_wife(parent: Node3D, pos: Vector3) -> void:
	var b: StaticBody3D = StaticBody3D.new()
	b.set_meta("home_pos", pos)
	wives.append(b)
	b.position = pos
	var mv: String = MODEL_VO if ResourceLoader.exists(NGUOI + MODEL_VO + ".glb") else "vo"
	if ResourceLoader.exists(NGUOI + mv + ".glb"):
		parent.add_child(b)
		_gan_nguoi(b, mv, -0.8, "dung")
		parent.remove_child(b)
	else:
		var parts: Dictionary = town.humanoid(b, {"shirt": Color(0.95, 0.6, 0.7), "pants": Color(0.2, 0.2, 0.3), "female": true, "skin": Color(0.95, 0.8, 0.68)})
		(parts["root"] as Node3D).position = Vector3(0, -0.8, 0)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CapsuleShape3D = CapsuleShape3D.new()
	sh.radius = 0.28
	sh.height = 1.6
	cs.shape = sh
	b.add_child(cs)
	parent.add_child(b)
	_mark(b, "wife", "Nói chuyện với vợ")
	if not b.has_meta("npc"):
		var l: Label3D = _label(b, "Vợ", Vector3(0, 1.25, 0), 0.4)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED


## NPC ngoài phố: chú Tư ve chai (thu mua ve chai, bán lockpick) và chủ nợ (chỉ hiện ở ngày 1)
func _build_npcs() -> void:
	var p: Vector3 = _m(260, 60)
	var tu: StaticBody3D = _person(self, p + Vector3(0, 0.8, 0), Color(0.45, 0.38, 0.25), "Chú Tư ve chai")
	tu.rotation.y = PI / 2.0   # quay mặt ra đường dọc tây (người mặc định nhìn về -Z, sau lưng là tường bao phía bắc)
	junk_npc = tu
	_mark(tu, "junk_npc", "Chú Tư ve chai (thu mua ve chai, bán lockpick)")
	_box(self, Vector3(1.0, 0.7, 1.6), p + Vector3(0, 0.35, 1.3), Color(0.35, 0.25, 0.15))
	door_spots["npc"] = {"pos": p + Vector3(0, 1.0, 0), "yaw": 0.0}
	var spot: Dictionary = door_spots["door_old"]
	creditor_npc = _person(self, Vector3(spot["pos"].x + 1.8, 0.8, spot["pos"].z), Color(0.1, 0.1, 0.12), "Chủ nợ")
	creditor_npc.visible = false
	(creditor_npc as CollisionObject3D).collision_layer = 0


func _shell(root: Node3D, sz: Vector3, wall_c: Color, floor_c: Color) -> void:
	var w: float = sz.x
	var h: float = sz.y
	var d: float = sz.z
	_box(root, Vector3(w, 0.2, d), Vector3(0, -0.1, 0), floor_c)
	_box(root, Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0), Color(0.92, 0.92, 0.92))
	_box(root, Vector3(w, h, 0.2), Vector3(0, h / 2.0, -d / 2.0), wall_c)
	_box(root, Vector3(w, h, 0.2), Vector3(0, h / 2.0, d / 2.0), wall_c)
	_box(root, Vector3(0.2, h, d), Vector3(-w / 2.0, h / 2.0, 0), wall_c)
	_box(root, Vector3(0.2, h, d), Vector3(w / 2.0, h / 2.0, 0), wall_c)
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.position = Vector3(0, h - 0.4, 0)
	lamp.omni_range = 18.0
	lamp.light_energy = 1.6
	lamp.light_color = Color(1.0, 0.96, 0.88)
	root.add_child(lamp)


func _person(parent: Node3D, pos: Vector3, color: Color, name_text: String, opts: Dictionary = {}) -> StaticBody3D:
	var b: StaticBody3D = StaticBody3D.new()
	b.position = pos
	var model: String = str(NGUOI_THEO_TEN.get(name_text, ""))
	if model != "" and ResourceLoader.exists(NGUOI + model + ".glb"):
		parent.add_child(b)
		_gan_nguoi(b, model, -0.8, "dung")
		parent.remove_child(b)
	else:
		var o: Dictionary = opts.duplicate()
		o["shirt"] = color
		o["female"] = bool(opts.get("female", name_text in ["Linh", "Vợ"]))
		var parts: Dictionary = town.humanoid(b, o)
		(parts["root"] as Node3D).position = Vector3(0, -0.8, 0)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CapsuleShape3D = CapsuleShape3D.new()
	sh.radius = 0.28
	sh.height = 1.6
	cs.shape = sh
	b.add_child(cs)
	parent.add_child(b)
	var l: Label3D = _label(b, name_text, Vector3(0, 1.25, 0), 0.4)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return b


## Gắn người MPFB vào một thân (thay town.humanoid). y_off: chân người so với gốc thân.
func _gan_nguoi(body: Node3D, model: String, y_off: float, anim: String = "dung", tp: Dictionary = {}, tp_key: String = "") -> Node3D:
	var t: Dictionary = tp if not tp.is_empty() else TRANG_PHUC_NHA.get(model, {})
	var o: Node3D = _npc(body, model, Vector3(0, y_off, 0), 0.0, anim, -1.0, t, tp_key)
	if o != null:
		body.set_meta("npc", o)
		body.set_meta("idle_anim", anim)
	return o


## Thân thể đầy đủ cho nhân vật chính (models/nguoi/toi.glb): một bản nhìn thấy khi cúi xuống, một bản đổ bóng.
func _gan_than_nguoi_choi() -> void:
	var path: String = NGUOI + "toi.glb"
	if not ResourceLoader.exists(path):
		return
	var ps: PackedScene = load(path)
	var tp: Dictionary = TRANG_PHUC_NHA["toi"]
	var nhin: Node3D = ps.instantiate()
	var bong: Node3D = ps.instantiate()
	_npc_mats(nhin, "toi", tp, "toi")
	_npc_mats(bong, "toi", tp, "toi")
	AnhSang.loai_khoi_gi(nhin)
	AnhSang.loai_khoi_gi(bong)
	player.gan_than(nhin, bong)
	if guong_pt != null:
		guong_pt.nguon = player.cam
	if bui_nguoi != null:
		_npc_nhin(bui_nguoi, true)
	if bui_nguoi2 != null:
		_npc_nhin(bui_nguoi2, true)
	if chu_photo != null:
		_npc_nhin(chu_photo, true)


## Hoạt ảnh đi / đứng cho người ngoài phố (MPFB thì đổi clip, người khối cũ thì vung tay chân).
func _walk_anim(n: Node3D, moving: bool, speed: float = 1.25, phase: float = 0.0) -> void:
	if n == null:
		return
	if n.has_meta("npc"):
		var o: Node3D = n.get_meta("npc")
		if not is_instance_valid(o) or not o.has_meta("anim"):
			return
		var ap: AnimationPlayer = o.get_meta("anim")
		var want: String = "di_bo" if moving else str(n.get_meta("idle_anim", "dung"))
		var doi: Dictionary = n.get_meta("anim_map", {})
		want = str(doi.get(want, want))
		if ap.current_animation != want and ap.has_animation(want):
			ap.play(want, 0.35)
		ap.speed_scale = (clampf(speed / 1.25, 0.6, 1.9) if not want.begins_with("mx/") else clampf(speed / 1.2, 0.6, 1.6)) if moving else 1.0
	else:
		town.animate_walk(n.get_meta("parts", {}), phase, moving)


# ---------------------------------------------------------------------- văn phòng (intro)
# Đồ đạc dựng trong Blender: tools/blender/van_phong.py -> models/van_phong/*.glb
# Texture: tools/tao_texture_van_phong.py -> textures/van_phong/*.png
const VP: String = "res://models/van_phong/"
const VP_TEX: String = "res://textures/van_phong/"
const VP_SHIRTS: Array = [Color(0.92, 0.93, 0.95), Color(0.62, 0.74, 0.9), Color(0.92, 0.72, 0.76), Color(0.75, 0.76, 0.78), Color(0.16, 0.2, 0.34), Color(0.95, 0.9, 0.78), Color(0.55, 0.68, 0.6)]
const VP_PANTS: Array = [Color(0.05, 0.05, 0.06), Color(0.08, 0.1, 0.18), Color(0.25, 0.25, 0.27), Color(0.45, 0.4, 0.3)]
const VP_SKINS: Array = [Color(0.86, 0.66, 0.52), Color(0.8, 0.6, 0.46), Color(0.9, 0.72, 0.6), Color(0.74, 0.54, 0.4)]
const VP_SCREENS: Array = ["man_hinh_bang_tinh", "man_hinh_code", "man_hinh_email", "man_hinh_bieu_do"]
var office_workers: Array = []   # {"l": Node3D, "r": Node3D, "ph": float, "sp": float}
var office_door: Node3D
var linh_parts: Dictionary = {}
var linh_path: Array = []
var linh_walk_cb: Callable = Callable()
var linh_phase: float = 0.0
var linh_face_player: bool = false
var _vp_cache: Dictionary = {}
## Va chạm dạng hộp cho đồ nội thất (kích thước, tâm) theo toạ độ của model.
## Dùng hộp thay vì bao lồi: bao lồi của bàn phủ cả vách ngăn/màn hình nên che mất đồ trên bàn
## (không nhặt được báo cáo) và tạo các mặt dốc làm nhân vật bị kẹt.
const COL_BOXES: Dictionary = {
	"ban_lam_viec": [[Vector3(1.4, 0.75, 0.7), Vector3(0, 0.375, 0)], [Vector3(1.42, 1.17, 0.05), Vector3(0, 0.585, -0.36)]],
	"ghe_xoay": [[Vector3(0.42, 1.0, 0.42), Vector3(0, 0.5, 0)]],
	"tu_sat": [[Vector3(1.0, 1.83, 0.46), Vector3(0, 0.915, 0)]],
	"tu_ho_so": [[Vector3(0.47, 1.32, 0.63), Vector3(0, 0.66, 0)]],
	"cay_nuoc": [[Vector3(0.32, 1.5, 0.32), Vector3(0, 0.75, 0)]],
	"may_in": [[Vector3(0.62, 1.05, 0.6), Vector3(0, 0.525, 0)]],
	"chau_cay": [[Vector3(0.34, 0.8, 0.34), Vector3(0, 0.4, 0)]],
	"bgd_ban": [[Vector3(2.2, 0.75, 0.95), Vector3(0, 0.375, 0)], [Vector3(0.54, 0.74, 1.04), Vector3(-1.4, 0.37, -0.72)]],
	"bgd_ghe_gd": [[Vector3(0.5, 1.4, 0.5), Vector3(0, 0.7, 0)]],
	"bgd_ghe_khach": [[Vector3(0.56, 0.9, 0.56), Vector3(0, 0.45, 0)]],
	"bgd_tu_sach_a": [[Vector3(1.3, 2.3, 0.42), Vector3(0, 1.15, 0)]],
	"bgd_tu_sach_b": [[Vector3(1.3, 2.3, 0.42), Vector3(0, 1.15, 0)]],
	"bgd_sofa_3": [[Vector3(2.22, 0.8, 0.86), Vector3(0, 0.4, 0)]],
	"bgd_sofa_1": [[Vector3(0.98, 0.8, 0.86), Vector3(0, 0.4, 0)]],
	"bgd_ban_tra": [[Vector3(1.2, 0.43, 0.65), Vector3(0, 0.215, 0)]],
	"bgd_cay": [[Vector3(0.44, 1.0, 0.44), Vector3(0, 0.5, 0)]],
	"bgd_tu_thap": [[Vector3(2.24, 0.75, 0.49), Vector3(0, 0.375, 0)]],
}


func _model_cols(n: Node3D, name: String, path: String) -> void:
	if not COL_BOXES.has(name):
		town.add_model_collision(n, path)
		return
	var body: StaticBody3D = StaticBody3D.new()
	body.set_meta("model", name)
	for b in COL_BOXES[name]:
		var cs: CollisionShape3D = CollisionShape3D.new()
		var sh: BoxShape3D = BoxShape3D.new()
		sh.size = b[0]
		cs.shape = sh
		cs.position = b[1]
		body.add_child(cs)
	n.add_child(body)


func _vp_tex_mat(tex: String, unshaded: bool) -> StandardMaterial3D:
	var key: String = tex + ("_u" if unshaded else "")
	if _vp_cache.has(key):
		return _vp_cache[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var path: String = VP_TEX + tex + ".png"
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 0.35
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_vp_cache[key] = m
	return m


func _vp_tint(base: Material, c: Color) -> Material:
	var key: String = base.resource_name + c.to_html()
	if _vp_cache.has(key):
		return _vp_cache[key]
	var m: BaseMaterial3D = (base as BaseMaterial3D).duplicate()
	m.albedo_color = c
	_vp_cache[key] = m
	return m


## Gắn texture / màu theo tên vật liệu trong model Blender.
func _vp_fix(n: Node, o: Dictionary = {}) -> void:
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var r: Material = null
			match m.resource_name:
				"ManHinh":
					r = _vp_tex_mat(str(o.get("screen", "man_hinh_bang_tinh")), true)
				"DenLED":
					if not _vp_cache.has("led"):
						var lm: StandardMaterial3D = StandardMaterial3D.new()
						lm.albedo_color = Color(0.9, 0.9, 0.88)
						lm.emission_enabled = true
						lm.emission = Color(1.0, 0.98, 0.93)
						lm.emission_energy_multiplier = 3.2
						_vp_cache["led"] = lm
					r = _vp_cache["led"]
				"CanhNgoai":
					if not _vp_cache.has("canh_ngoai_e"):
						var cm: StandardMaterial3D = StandardMaterial3D.new()
						cm.albedo_color = Color.BLACK
						cm.emission_enabled = true
						if ResourceLoader.exists(VP_TEX + "canh_ngoai.png"):
							cm.emission_texture = load(VP_TEX + "canh_ngoai.png")
						cm.emission_energy_multiplier = 2.2
						cm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
						_vp_cache["canh_ngoai_e"] = cm
					r = _vp_cache["canh_ngoai_e"]
				"BangTrang":
					r = _vp_tex_mat("bang_trang", false)
				"MatDongHo":
					r = _vp_tex_mat("mat_dong_ho", false)
				"TranThach":
					r = _vp_tex_mat("tran", false)
					(r as StandardMaterial3D).albedo_color = Color(0.86, 0.86, 0.85)
				"TuongSon":
					r = _vp_tint(m, Color(0.8, 0.78, 0.74))
				"Ao", "Quan", "Da":
					var key: String = {"Ao": "ao", "Quan": "quan", "Da": "da"}[m.resource_name]
					if o.has(key):
						r = _vp_tint(m, o[key])
			if r != null:
				mi.set_surface_override_material(i, r)


## Kính cửa sổ nằm chung lưới với tường nên chắn mất nắng: tách các mặt kính sang một lưới riêng
## không đổ bóng (tường, khung, rèm lá vẫn đổ bóng -> vệt nắng xuyên qua khe rèm).
func _tach_kinh(mi: MeshInstance3D) -> void:
	var src: Mesh = mi.mesh
	if src == null:
		return
	var keep: ArrayMesh = ArrayMesh.new()
	var glass: ArrayMesh = ArrayMesh.new()
	var found: bool = false
	for i in src.get_surface_count():
		var mat: Material = mi.get_surface_override_material(i)
		if mat == null:
			mat = src.surface_get_material(i)
		var nm: String = str(src.surface_get_material(i).resource_name) if src.surface_get_material(i) != null else ""
		var target: ArrayMesh = glass if nm.begins_with("Kinh") else keep
		found = found or nm.begins_with("Kinh")
		target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(i))
		target.surface_set_material(target.get_surface_count() - 1, mat)
	if not found:
		return
	mi.mesh = keep
	for i in keep.get_surface_count():
		mi.set_surface_override_material(i, null)
	var g: MeshInstance3D = MeshInstance3D.new()
	g.mesh = glass
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_child(g)


## Đặt một model văn phòng. Trả về null nếu thiếu file.
func _vp(parent: Node3D, name: String, pos: Vector3, yaw: float = 0.0, collide: bool = false, o: Dictionary = {}) -> Node3D:
	var path: String = VP + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	_vp_fix(n, o)
	if collide:
		_model_cols(n, name, path)
	return n


func _vp_col(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	parent.add_child(body)


# ---------------------------------------------------------------------- người MPFB (models/nguoi, tools/blender/nguoi_mpfb.py)
const NGUOI: String = "res://models/nguoi/"
const TOC_DEN: Color = Color(0.34, 0.31, 0.29)
const NPC_NHIN = preload("res://scripts/npc_nhin.gd")
const NPC_O = preload("res://scripts/npc_o.gd")
const AO_SHADER = preload("res://shaders/quan_ao.gdshader")
const ANIM_MOT_LAN: Array = ["ngoi_vuon_vai", "moi_ngoi", "day_giay"]
const NV_NAM: Array = ["nv_nam_1", "nv_nam_2", "nv_nam_3", "nv_nam_4", "nv_nam_5", "nv_nam_6"]
## Bộ màu áo / quần cho nhân viên nam dùng chung model tripo_nv_nam (gốc: sơ mi xanh nhạt, quần xanh than).
## Mỗi vùng: Vector4(sắc mới 0..1, nhân độ đậm, nhân độ sáng, bật) — shaders/tripo_doi_mau.gdshader
const MAU_NV_NAM: Array = [
	{},                                                                                   # giữ nguyên
	{"ao": Vector4(0.0, 0.08, 1.15, 1), "quan": Vector4(0.0, 0.0, 0.85, 1)},              # sơ mi trắng, quần đen
	{"ao": Vector4(0.96, 1.0, 1.0, 1), "quan": Vector4(0.0, 0.0, 1.8, 1)},                # sơ mi hồng nhạt, quần xám
	{"ao": Vector4(0.3, 0.9, 0.95, 1), "quan": Vector4(0.09, 1.5, 2.6, 1)},               # sơ mi xanh bạc hà, quần kaki
	{"ao": Vector4(0.13, 1.1, 1.02, 1), "quan": Vector4(0.07, 1.3, 1.15, 1)},             # sơ mi vàng kem, quần nâu
	{"ao": Vector4(0.62, 2.2, 0.55, 1), "quan": Vector4(0.0, 0.0, 0.55, 1)},              # sơ mi xanh đậm, quần đen
]
const TRIPO_DOI_MAU = preload("res://shaders/tripo_doi_mau.gdshader")
## Model Tripo cho nhân viên nam văn phòng, ưu tiên theo thứ tự (tripo_nv_nam2: model tĩnh tự gắn xương,
## tools/blender/tripo_nhan_vat.lam; tripo_nv_nam: model đã rig trên Tripo)
const NV_NAM_TRIPO: Array = ["tripo_nv_nam2", "tripo_nv_nam"]
## Giám đốc: "tripo_giam_doc" (Tripo, chân thực hơn) hoặc "giam_doc_mpfb" (MPFB thử nghiệm: chớp mắt, nhép miệng)
var giam_doc_model: String = "tripo_giam_doc"


func _nv_nam_tripo() -> String:
	for t in NV_NAM_TRIPO:
		if ResourceLoader.exists(NGUOI + t + ".glb"):
			return t
	return ""

var _doi_mau_cache: Dictionary = {}


## Đổi màu áo / quần một nhân vật Tripo: thay vật liệu bằng shader đổi sắc vùng quần áo (dùng lại ảnh gốc).
func _doi_mau_tripo(w: Node3D, mau: Dictionary) -> void:
	if w == null or mau.is_empty():
		return
	for n in w.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src: BaseMaterial3D = mi.get_active_material(i) as BaseMaterial3D
			if src == null:
				continue
			var khoa: String = "%d|%s" % [src.get_instance_id(), str(mau)]
			if not _doi_mau_cache.has(khoa):
				var sm: ShaderMaterial = ShaderMaterial.new()
				sm.shader = TRIPO_DOI_MAU
				sm.set_shader_parameter("tex_albedo", src.albedo_texture)
				if src.normal_enabled and src.normal_texture != null:
					sm.set_shader_parameter("tex_normal", src.normal_texture)
					sm.set_shader_parameter("co_normal", true)
				if src.roughness_texture != null:
					sm.set_shader_parameter("tex_orm", src.roughness_texture)
					sm.set_shader_parameter("co_orm", true)
				sm.set_shader_parameter("ao", mau.get("ao", Vector4(0, 1, 1, 0)))
				sm.set_shader_parameter("quan", mau.get("quan", Vector4(0, 1, 1, 0)))
				_doi_mau_cache[khoa] = sm
			mi.set_surface_override_material(i, _doi_mau_cache[khoa])
const NV_NU: Array = ["nv_nu_1", "nv_nu_2", "nv_nu_3", "nv_nu_4", "nv_nu_5"]
## Trang phục từng người (tô lại quần áo MPFB): "ao"/"quan" = [Color màu trơn, mức giữ hoa văn]
## hoặc Vector3(lệch hue, x bão hòa, x sáng) để giữ nguyên hoa văn mà đổi màu.
const TRANG_PHUC: Dictionary = {
	"nv_nam_1": {"ao": [Color(0.93, 0.93, 0.91), 0.22], "quan": [Color(0.12, 0.12, 0.13), 0.3]},
	"nv_nam_2": {"ao": Vector3(0.62, 0.85, 1.15), "quan": [Color(0.5, 0.44, 0.33), 0.3]},
	"nv_nam_3": {"ao": [Color(0.6, 0.68, 0.78), 0.12], "quan": [Color(0.08, 0.1, 0.17), 0.3]},
	"nv_nam_4": {"ao": Vector3(0.0, 0.25, 0.75), "quan": [Color(0.06, 0.06, 0.07), 0.3]},
	"nv_nam_5": {"ao": [Color(0.86, 0.72, 0.73), 0.12], "quan": [Color(0.22, 0.22, 0.24), 0.3]},
	"nv_nam_6": {"ao": [Color(0.74, 0.84, 0.94), 0.12], "quan": [Color(0.05, 0.05, 0.06), 0.3]},
	"nv_nu_1": {"ao": [Color(0.94, 0.93, 0.9), 0.15], "quan": [Color(0.05, 0.05, 0.06), 0.3]},
	"nv_nu_2": {"ao": [Color(0.9, 0.82, 0.55), 0.12], "quan": [Color(0.09, 0.11, 0.2), 0.3]},
	"nv_nu_3": {"ao": [Color(0.84, 0.58, 0.6), 0.12], "quan": [Color(0.68, 0.6, 0.48), 0.3]},
	"nv_nu_4": {"ao": [Color(0.68, 0.78, 0.9), 0.15], "quan": [Color(0.09, 0.11, 0.2), 0.3]},
	"nv_nu_5": {"ao": Vector3(0.36, 0.7, 0.9), "quan": [Color(0.18, 0.18, 0.2), 0.3]},
	"linh": {"ao": [Color(0.95, 0.93, 0.87), 0.18], "quan": [Color(0.08, 0.09, 0.16), 0.3]},
}
const TRANG_PHUC_NHA: Dictionary = {
	"toi": {"ao": [Color(0.17, 0.22, 0.34), 0.25], "quan": [Color(0.13, 0.13, 0.15), 0.2]},   # nhân vật chính: sơ mi xanh than (khớp ống tay góc nhìn thứ nhất), quần tối
	"vo": {"ao": [Color(0.86, 0.62, 0.66), 0.12], "quan": [Color(0.3, 0.32, 0.4), 0.2]},          # bộ đồ mặc nhà
	"chu_no": {"ao": Vector3(0.0, 0.15, 0.35), "quan": [Color(0.05, 0.05, 0.06), 0.3]},            # áo khoác đen
	"chu_tu": {"ao": [Color(0.42, 0.38, 0.3), 0.35], "quan": [Color(0.3, 0.27, 0.22), 0.35]},      # đồ bảo hộ bạc màu
	"bao_ve": {"ao": [Color(0.62, 0.72, 0.84), 0.15], "quan": [Color(0.08, 0.1, 0.2), 0.25]},     # sơ mi xanh, quần xanh than
	"tran_lot": {"ao": [Color(0.06, 0.06, 0.07), 0.1], "quan": Vector3(0.0, 0.6, 0.55)},
}
## Người đi đường: mỗi người một màu áo / quần ngẫu nhiên (logo áo phông mờ đi)
const AO_PHO: Array = [Color(0.92, 0.92, 0.9), Color(0.06, 0.06, 0.07), Color(0.6, 0.1, 0.1), Color(0.1, 0.16, 0.32),
	Color(0.5, 0.5, 0.52), Color(0.9, 0.78, 0.35), Color(0.3, 0.45, 0.3), Color(0.62, 0.75, 0.9), Color(0.85, 0.6, 0.65), Color(0.85, 0.5, 0.2)]
const QUAN_PHO: Array = [Vector3(0.0, 1.0, 1.0), Color(0.06, 0.06, 0.07), Color(0.55, 0.48, 0.36), Color(0.3, 0.3, 0.32), Color(0.12, 0.14, 0.25)]
const PHO_NAM: Array = ["pho_nam_1", "pho_nam_2", "pho_nam_3", "pho_nam_4", "pho_nam_5", "pho_nam_6", "pho_nam_8", "pho_nam_9", "pho_nam_10"]
const PHO_NU: Array = ["pho_nu_1", "pho_nu_2", "pho_nu_3", "pho_nu_4", "pho_nu_5", "pho_nu_6", "pho_nu_8", "pho_nu_9", "pho_nu_10"]
## tên trên đầu -> người MPFB
## Người vợ: bản MPFB "vo" (đổi thành tên glb khác trong models/nguoi để thay model, thiếu file thì quay về "vo")
const MODEL_VO: String = "vo"
const NGUOI_THEO_TEN: Dictionary = {"Chú Tư ve chai": "tripo_chu_tu", "Chủ nợ": "chu_no", "Bảo vệ": "tripo_bao_ve", "Linh": "tripo_linh", "Trấn lột": "tran_lot", "Vợ": MODEL_VO}
# mức bạc tóc của người già (0..1)
const TOC_BAC: Dictionary = {"chu_tro": 0.9, "pho_nu_4": 0.75, "pho_nu_7": 0.85, "pho_nam_4": 0.6, "pho_nam_7": 0.85, "chu_tu": 0.7}
const TOC_MAU: Dictionary = {"nv_nu_3": Color(0.42, 0.3, 0.22), "nv_nam_4": Color(0.3, 0.29, 0.28), "nv_nu_4": Color(0.36, 0.28, 0.22)}
var _nv_nam_i: int = 0
var _nv_nu_i: int = 0


## Đặt một người MPFB. Trả về nút ngoài quay mặt về -Z khi yaw = 0 (giống các model cũ);
## model bên trong quay mặt về +Z nên được xoay 180°. Có meta "anim" là AnimationPlayer.
## Thư viện hoạt ảnh dùng chung "mx" (tools/blender/mixamo_dong_tac.py -> models/nguoi/dong_tac_mx.glb, chuyển từ
## Mixamo sang khung xương game_engine của người MPFB). Đường dẫn xương trong rãnh hoạt ảnh được đổi theo từng
## mô hình (mỗi người một tên khung xương), nên làm một lần cho mỗi đường dẫn rồi dùng lại.
const MX_MOT_LAN: Array = ["ngoi_xuong", "dung_day", "nhat_do", "lay_do_cao", "bam_nut", "vay_tay", "nhay", "quay_trai", "quay_phai"]
var _mx_goc: AnimationLibrary = null
var _mx_goc_duong: String = ""
var _mx_theo_duong: Dictionary = {}

func _mx_thu_vien(duong_xuong: String) -> AnimationLibrary:
	if _mx_goc == null:
		if not ResourceLoader.exists(NGUOI + "dong_tac_mx.glb"):
			return null
		var sc: Node = (load(NGUOI + "dong_tac_mx.glb") as PackedScene).instantiate()
		var aps: Array = sc.find_children("*", "AnimationPlayer", true, false)
		var sks: Array = sc.find_children("*", "Skeleton3D", true, false)
		if aps.is_empty() or sks.is_empty():
			sc.free()
			return null
		var ap0: AnimationPlayer = aps[0]
		_mx_goc_duong = str(ap0.get_node(ap0.root_node).get_path_to(sks[0]))
		_mx_goc = AnimationLibrary.new()
		for a in ap0.get_animation_list():
			_mx_goc.add_animation(a, ap0.get_animation(a))
		sc.free()
	if _mx_theo_duong.has(duong_xuong):
		return _mx_theo_duong[duong_xuong]
	var lib: AnimationLibrary = AnimationLibrary.new()
	for a in _mx_goc.get_animation_list():
		var an: Animation = _mx_goc.get_animation(a).duplicate()
		for t in an.get_track_count():
			var p: String = str(an.track_get_path(t))
			if p.begins_with(_mx_goc_duong + ":"):
				an.track_set_path(t, NodePath(duong_xuong + p.substr(_mx_goc_duong.length())))
		an.loop_mode = Animation.LOOP_NONE if MX_MOT_LAN.has(str(a)) else Animation.LOOP_LINEAR
		lib.add_animation(a, an)
	_mx_theo_duong[duong_xuong] = lib
	return lib


func _npc(parent: Node3D, name: String, pos: Vector3, yaw: float, anim: String, seek: float = -1.0, tp: Dictionary = {}, tp_key: String = "") -> Node3D:
	var path: String = NGUOI + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var outer: Node3D = Node3D.new()
	outer.position = pos
	outer.rotation.y = yaw
	parent.add_child(outer)
	var m: Node3D = (load(path) as PackedScene).instantiate()
	m.rotation.y = PI
	outer.add_child(m)
	_npc_mats(m, name, tp, tp_key)
	AnhSang.loai_khoi_gi(m)
	if name.ends_with("_mh"):
		# người MetaHuman (tools/blender/metahuman_nhan_vat.py): 3 mức chi tiết theo khoảng cách + thư viện động tác dùng chung
		NpcMh.dat_lod(m)
		NpcMh.gan_dong_tac(m)
	var sks: Array = m.find_children("*", "Skeleton3D", true, false)
	if sks.size() > 0:
		var nh: SkeletonModifier3D = NPC_NHIN.new()
		(sks[0] as Skeleton3D).add_child(nh)
		outer.set_meta("nhin", nh)
	var aps: Array = m.find_children("*", "AnimationPlayer", true, false)
	if aps.size() > 0:
		var ap: AnimationPlayer = aps[0]
		for a in ap.get_animation_list():
			ap.get_animation(a).loop_mode = Animation.LOOP_NONE if ANIM_MOT_LAN.has(str(a)) else Animation.LOOP_LINEAR
		if sks.size() > 0 and not ap.has_animation_library("mx"):
			var lib: AnimationLibrary = _mx_thu_vien(str(ap.get_node(ap.root_node).get_path_to(sks[0])))
			if lib != null:
				ap.add_animation_library("mx", lib)
		outer.set_meta("anim", ap)
		var ten_a: String = anim if ap.has_animation(anim) else "mx/" + anim
		if ap.has_animation(ten_a):
			ap.play(ten_a)
			ap.seek(seek if seek >= 0.0 else randf() * ap.current_animation_length, true)
	return outer


## Khuôn mặt: chớp mắt, biểu cảm nền, nhép miệng theo giọng của người đang nói.
var faces: Array = []   # Node3D có meta "mat"
var _boss_talk_until: float = 0.0
var _linh_talk_until: float = 0.0
var _boss_mot_lan_until: float = 0.0


## Giám đốc làm một động tác một lần (mời ngồi, đẩy giấy) rồi quay về ngồi nói/nghe.
func _boss_lam(anim: String) -> void:
	if boss_npc == null or not boss_npc.has_meta("anim"):
		return
	var ap: AnimationPlayer = boss_npc.get_meta("anim")
	if not ap.has_animation(anim):
		return
	ap.play(anim, 0.45)
	_boss_mot_lan_until = Time.get_ticks_msec() / 1000.0 + ap.get_animation(anim).length - 0.35


func _npc_nhin(n: Node3D, on: bool) -> void:
	if n == null or not n.has_meta("nhin"):
		return
	var nh = n.get_meta("nhin")
	nh.nhin_theo = player.cam
	nh.muc_tieu_bat = on


func _npc_face(n: Node3D, who: String, expr: Dictionary) -> void:
	if n == null:
		return
	var lst: Array = []
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
			continue
		var idx: Dictionary = {}
		for i in mi.mesh.get_blend_shape_count():
			idx[str(mi.mesh.get_blend_shape_name(i))] = i
		lst.append([mi, idx])
	if lst.is_empty():
		return
	n.set_meta("mat", lst)
	n.set_meta("who", who)
	n.set_meta("expr", expr)
	n.set_meta("blink", randf_range(0.5, 4.0))
	n.set_meta("jaw", 0.0)
	faces.append(n)


func _face_set(n: Node3D, vals: Dictionary) -> void:
	for e in n.get_meta("mat"):
		var mi: MeshInstance3D = e[0]
		var idx: Dictionary = e[1]
		for k in vals:
			if idx.has(k):
				mi.set_blend_shape_value(idx[k], vals[k])


func _update_faces(delta: float) -> void:
	var t: float = Time.get_ticks_msec() / 1000.0
	var who: String = hud.speaking_who if hud.is_speaking() else ""
	var lv: float = hud.voice_level() if who != "" else 0.0
	for n in faces:
		if not is_instance_valid(n) or not n.is_visible_in_tree():
			continue
		if n.global_position.distance_to(player.global_position) > 14.0:
			continue
		var v: Dictionary = (n.get_meta("expr") as Dictionary).duplicate()
		# chớp mắt
		var b: float = float(n.get_meta("blink")) - delta
		var blink: float = 0.0
		if b < 0.0:
			blink = clampf(1.0 - absf(b + 0.08) / 0.08, 0.0, 1.0)
			if b < -0.16:
				b = randf_range(2.0, 5.5)
		n.set_meta("blink", b)
		v["eyeBlinkLeft"] = maxf(float(v.get("eyeBlinkLeft", 0.0)), blink)
		v["eyeBlinkRight"] = maxf(float(v.get("eyeBlinkRight", 0.0)), blink)
		# nhép miệng: người đang nói trùng tên
		var talking: bool = who != "" and who.begins_with(str(n.get_meta("who")))
		var target: float = 0.0
		if talking:
			if lv < 0.0:   # giọng máy: giả nhịp âm tiết
				target = clampf(0.5 + 0.5 * sin(t * 17.0) * sin(t * 5.3 + 1.0), 0.0, 1.0) * 0.18
			else:
				target = pow(clampf(lv, 0.0, 1.0), 0.7) * 0.2
		var jaw: float = lerpf(float(n.get_meta("jaw")), target, minf(1.0, delta * 18.0))
		n.set_meta("jaw", jaw)
		if talking or jaw > 0.01:
			var shape: float = 0.5 + 0.5 * sin(t * 11.0 + 0.7)
			v["jawOpen"] = jaw
			# môi mở vừa phải, không kéo môi lên/xuống để khỏi lộ lợi
			v["mouthFunnel"] = jaw * 0.8 * shape
			v["mouthPucker"] = jaw * 0.3 * shape
			v["mouthStretchLeft"] = jaw * 0.35 * (1.0 - shape)
			v["mouthStretchRight"] = jaw * 0.35 * (1.0 - shape)
			v["mouthClose"] = 0.0
		_face_set(n, v)
	# cử chỉ khi nói: giữ cử chỉ thêm 1,2 giây sau khi ngừng để không đổi qua lại liên tục
	if who.begins_with("Giám đốc"):
		_boss_talk_until = t + 1.2
	if who.begins_with("Linh"):
		_linh_talk_until = t + 1.2
	if boss_npc != null and boss_looked_up and t > _boss_mot_lan_until:
		_npc_play(boss_npc, "noi" if t < _boss_talk_until else "ngoi_ngang", 0.7)
	if linh != null and linh.has_meta("anim") and linh_path.is_empty() and linh.visible:
		_npc_play(linh, "dung_noi" if t < _linh_talk_until else "dung", 0.7)
	# nhìn người chơi: giám đốc sau khi ngẩng lên; Linh khi đứng nói hoặc đi tới gần
	_npc_nhin(boss_npc, boss_looked_up)
	if linh != null and linh.visible:
		_npc_nhin(linh, linh_path.is_empty() or linh.global_position.distance_to(player.global_position) < 3.5)


func _npc_play(n: Node3D, anim: String, blend: float = 0.3) -> void:
	if n == null or not n.has_meta("anim"):
		return
	var ap: AnimationPlayer = n.get_meta("anim")
	if ap.current_animation != anim and ap.has_animation(anim):
		ap.play(anim, blend)


## Da ấm hơn, tóc đen, lông mày/mi/tóc dùng alpha cắt để không bị lỗi xếp lớp trong suốt.
func _npc_mats(n: Node, who: String = "", tp_over: Dictionary = {}, tp_key: String = "") -> void:
	var tpd: Dictionary = tp_over if not tp_over.is_empty() else TRANG_PHUC.get(who, {})
	var ao_key: String = tp_key if tp_key != "" else who
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if not (m is BaseMaterial3D):
				continue
			var nm: String = m.resource_name
			if (nm.find("suit") >= 0) and not tpd.is_empty():
				mi.set_surface_override_material(i, _ao_mat(m as BaseMaterial3D, tpd, ao_key))
				continue
			var key: String = "npc_" + nm + ("_" + who if TOC_MAU.has(who) else "")
			if TOC_BAC.has(who) and _la_toc(nm):
				# người già: tóc bạc (shaders/toc_bac.gdshader giữ độ trong của sợi tóc)
				var kb: String = "tocbac_" + who + "_" + nm
				if not _vp_cache.has(kb):
					var sb: ShaderMaterial = ShaderMaterial.new()
					sb.shader = preload("res://shaders/toc_bac.gdshader")
					sb.set_shader_parameter("tex_albedo", (m as BaseMaterial3D).albedo_texture)
					sb.set_shader_parameter("bac", float(TOC_BAC[who]))
					_vp_cache[kb] = sb
				mi.set_surface_override_material(i, _vp_cache[kb])
				continue
			if not _vp_cache.has(key):
				var c: BaseMaterial3D = (m as BaseMaterial3D).duplicate()
				c.vertex_color_use_as_albedo = false   # màu đỉnh chỉ dùng làm mặt nạ quần áo
				var hair: bool = false
				for h in ["short0", "long0", "bob0", "ponytail0", "braid0", "afro0"]:
					if nm.find(h) >= 0:
						hair = true
				if nm.ends_with(".body"):
					# da: tán xạ dưới bề mặt, bóng nhẹ, lỗ chân lông (lớp chi tiết dùng chung với tay)
					c.albedo_color = Color(0.97, 0.85, 0.74)
					c.roughness = 0.55
					if c.roughness_texture != null:
						# da nướng sẵn chi tiết (giam_doc_mpfb: màu, nhám, pháp tuyến 4K): giữ nguyên màu ảnh
						c.albedo_color = Color(0.95, 0.9, 0.88)
						c.subsurf_scatter_strength = 0.2
						c.roughness = 1.0
						c.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
					c.metallic_specular = 0.4
					c.subsurf_scatter_enabled = true
					c.subsurf_scatter_strength = 0.35
					c.subsurf_scatter_skin_mode = true
					c.rim_enabled = true
					c.rim = 0.12
					c.rim_tint = 0.5
				elif nm.find("teeth") >= 0:
					# răng ngà, lợi tối, nằm trong bóng miệng
					c.albedo_color = Color(0.9, 0.85, 0.76)
					c.roughness = 0.6
					c.metallic_specular = 0.2
				elif nm.find("tongue") >= 0:
					c.albedo_color = Color(0.35, 0.18, 0.17)
					c.roughness = 0.7
				elif hair:
					c.albedo_color = TOC_MAU.get(who, TOC_DEN)
					c.roughness = 0.42
					c.metallic_specular = 0.55
				elif nm.find("high-poly") >= 0:
					# mắt high-poly (UV riêng, ảnh mống nâu của MPFB): chỉ chỉnh độ ẩm, giữ ảnh gốc
					c.albedo_color = Color(0.82, 0.8, 0.78)
					c.roughness = 0.25
					c.metallic_specular = 0.5
				elif nm.find("low-poly") >= 0:
					# mắt: tròng nâu đen, lòng trắng không gân đỏ (textures/nguoi/mat_nau_dam.png)
					if ResourceLoader.exists("res://textures/nguoi/mat_nau_dam.png"):
						c.albedo_texture = load("res://textures/nguoi/mat_nau_dam.png")
					c.albedo_color = Color(0.9, 0.9, 0.9)
					c.roughness = 0.38      # ẩm nhẹ, có điểm sáng nhỏ nhưng không bóng như ngọc
					c.metallic_specular = 0.35
				if hair:
					# cắt alpha + khử răng cưa theo MSAA: viền tóc mềm, không lỗi xếp lớp
					c.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					c.alpha_scissor_threshold = 0.22
					c.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE_AND_TO_ONE
					c.alpha_antialiasing_edge = 0.3
					c.cull_mode = BaseMaterial3D.CULL_DISABLED
				elif nm.find("eyebrow") >= 0 or nm.find("eyelash") >= 0:
					c.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					c.cull_mode = BaseMaterial3D.CULL_DISABLED
				_vp_cache[key] = c
			mi.set_surface_override_material(i, _vp_cache[key])


func _la_toc(nm: String) -> bool:
	for h in ["short0", "long0", "bob0", "ponytail0", "braid0", "afro0"]:
		if nm.find(h) >= 0:
			return true
	return false


## Vật liệu quần áo tô lại màu (shaders/quan_ao.gdshader) theo bảng TRANG_PHUC.
func _ao_mat(src: BaseMaterial3D, tp: Dictionary, who: String) -> ShaderMaterial:
	var key: String = "ao_" + who + "_" + src.resource_name
	if _vp_cache.has(key):
		return _vp_cache[key]
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = AO_SHADER
	sm.set_shader_parameter("tex_albedo", src.albedo_texture)
	if src.normal_enabled and src.normal_texture != null:
		sm.set_shader_parameter("tex_normal", src.normal_texture)
		sm.set_shader_parameter("co_normal", true)
	for part in ["ao", "quan"]:
		var v = tp.get(part, null)
		if v is Vector3:
			sm.set_shader_parameter(part + "_hsv", Vector4(v.x, v.y, v.z, 0.0))
		elif v is Array:
			sm.set_shader_parameter(part + "_hsv", Vector4(0, 1, 1, 1.0))
			sm.set_shader_parameter(part + "_mau", v[0])
			if part == "ao":
				sm.set_shader_parameter("chi_tiet", v[1])
	if tp.has("hoa"):
		# áo hoa nhí: [màu hoa, mức phủ, mật độ]
		var hv: Array = tp["hoa"]
		sm.set_shader_parameter("hoa_mau", hv[0])
		sm.set_shader_parameter("hoa_van", float(hv[1]))
		sm.set_shader_parameter("hoa_mat", float(hv[2]) if hv.size() > 2 else 34.0)
	_vp_cache[key] = sm
	return sm


## Một người ngồi gõ phím. pos = tâm ghế trên sàn, quay mặt theo yaw (mặt về -Z khi yaw = 0).
func _vp_worker(parent: Node3D, pos: Vector3, yaw: float, female: bool, rng: RandomNumberGenerator) -> void:
	var ten: String = ""
	var mau: Dictionary = {}
	if female:
		ten = NV_NU[_nv_nu_i % NV_NU.size()]
		_nv_nu_i += 1
	else:
		ten = NV_NAM[_nv_nam_i % NV_NAM.size()]
		var tp: String = _nv_nam_tripo()
		if tp != "":
			# cùng một model Tripo cho mọi nhân viên nam, mỗi người một bộ màu áo / quần
			ten = tp
			mau = MAU_NV_NAM[_nv_nam_i % MAU_NV_NAM.size()]
		_nv_nam_i += 1
	if ResourceLoader.exists(NGUOI + ten + ".glb"):
		var w: Node3D = _npc(parent, ten, pos, yaw, "ngoi_go_phim", rng.randf() * 5.0)
		_doi_mau_tripo(w, mau)
		if w != null and w.has_meta("anim"):
			# mỗi người một nhịp riêng: cùng model, cùng động tác mà chạy y hệt nhau trông như dây chuyền
			(w.get_meta("anim") as AnimationPlayer).speed_scale = rng.randf_range(0.85, 1.1)
		_npc_face(w, "~", {"eyeSquintLeft": 0.12, "eyeSquintRight": 0.12})
		if w != null and ten == "tripo_nv_nam2" and w.has_meta("nhin"):
			# model tự gắn xương (khung MPFB 1 đốt cổ): ngẩng / ngoảnh nhiều thì quai hàm gập vào cổ
			var nh = w.get_meta("nhin")
			nh.gioi_han_doc = deg_to_rad(14.0)
			nh.gioi_han_ngang = deg_to_rad(45.0)
		if w != null:
			office_workers.append({"n": w, "next": rng.randf_range(3.0, 12.0), "anim": "ngoi_go_phim", "nhin_t": 0.0})
		return
	var o: Dictionary = {
		"ao": VP_SHIRTS[rng.randi_range(0, VP_SHIRTS.size() - 1)],
		"quan": VP_PANTS[rng.randi_range(0, VP_PANTS.size() - 1)],
		"da": VP_SKINS[rng.randi_range(0, VP_SKINS.size() - 1)]}
	var body: Node3D = _vp(parent, "nguoi_ngoi_nu" if female else "nguoi_ngoi_nam", pos, yaw, false, o)
	if body == null:
		return
	var k: float = 0.93 if female else 1.0
	var arms: Array = []
	for side in [-1.0, 1.0]:
		var a: Node3D = _vp(body, "cang_tay_phai" if side > 0 else "cang_tay_trai", Vector3(side * 0.205 * k, 0.87, -0.16), 0.0, false, o)
		arms.append(a)
	office_workers.append({"l": arms[0], "r": arms[1], "ph": rng.randf() * TAU, "sp": rng.randf_range(9.0, 13.0), "body": body})


## Bàn làm việc + ghế (+ người ngồi). pos = tâm bàn trên sàn; người ngồi phía +Z của bàn khi yaw = 0.
func _vp_desk(parent: Node3D, pos: Vector3, yaw: float, screen: String, who: String, rng: RandomNumberGenerator, chair_off: Vector3 = Vector3(INF, 0, 0), chair_yaw: float = 0.0) -> void:
	_vp(parent, "ban_lam_viec", pos, yaw, true, {"screen": screen})
	var basis: Basis = Basis(Vector3.UP, yaw)
	var seat: Vector3 = pos + basis * Vector3(0, 0, 0.72)
	if chair_off.x != INF:
		_vp(parent, "ghe_xoay", pos + basis * chair_off, yaw + chair_yaw, true)
	elif who == "":
		_vp(parent, "ghe_xoay", seat + basis * Vector3(rng.randf_range(-0.15, 0.15), 0, rng.randf_range(0.0, 0.25)), yaw + rng.randf_range(-0.5, 0.5), true)
	else:
		if who == "nam" and _nv_nam_tripo() != "":
			# nhân viên nam Tripo gõ phím bằng IK (tools/blender/tripo_nhan_vat.py KB_Y): ghế kéo sát bàn 12 cm như
			# người ngồi làm việc thật, chứ ngồi xa phải duỗi thẳng tay mới chạm phím
			seat -= basis * Vector3(0, 0, 0.12)
		_vp(parent, "ghe_xoay", seat, yaw, true)
		_vp_worker(parent, seat, yaw, who == "nu", rng)
	var c: int = rng.randi_range(0, 2)
	if c > 0 and who != "toi":
		_vp(parent, "do_tren_ban_%d" % c, pos + basis * Vector3(-0.45 if c == 1 else 0.5, 0, 0.02), yaw + rng.randf_range(-0.2, 0.2))


func _build_office() -> void:
	var root: Node3D = Node3D.new()
	root.position = OFFICE_ORIGIN
	add_child(root)
	if not ResourceLoader.exists(VP + "phong_vo.glb"):
		_build_office_simple(root)
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4547
	var hw: float = OFFICE_SIZE.x / 2.0
	var hd: float = OFFICE_SIZE.z / 2.0
	# sàn thảm ô vuông
	var fl: StaticBody3D = _box(root, Vector3(OFFICE_SIZE.x + 0.3, 0.2, OFFICE_SIZE.z + 0.3), Vector3(0, -0.1, 0), Color(0.5, 0.5, 0.5))
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(VP_TEX + "tham.png"):
		fm.albedo_texture = load(VP_TEX + "tham.png")
	fm.uv1_triplanar = true
	fm.uv1_world_triplanar = true
	fm.uv1_scale = Vector3(0.5, 0.5, 0.5)
	fm.roughness = 0.95
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	(fl.get_child(0) as MeshInstance3D).material_override = fm
	# vỏ phòng, trần, cảnh phố ngoài cửa sổ; va chạm tường
	var vo: Node3D = _vp(root, "phong_vo", Vector3.ZERO)
	_vp(root, "tran", Vector3.ZERO)
	if vo != null:
		for mi in vo.find_children("*", "MeshInstance3D", true, false):
			_tach_kinh(mi as MeshInstance3D)
	var cn: Node3D = _vp(root, "canh_ngoai", Vector3.ZERO)
	if cn != null:   # tấm cảnh phố không được chắn nắng chiếu vào cửa sổ
		for mi in cn.find_children("*", "GeometryInstance3D", true, false):
			(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vp_col(root, Vector3(OFFICE_SIZE.x + 1, 4, 0.3), Vector3(0, 2, -hd - 0.15))
	_vp_col(root, Vector3(OFFICE_SIZE.x + 1, 4, 0.3), Vector3(0, 2, hd + 0.15))
	_vp_col(root, Vector3(0.3, 4, OFFICE_SIZE.z + 1), Vector3(-hw - 0.15, 2, 0))
	_vp_col(root, Vector3(0.3, 4, OFFICE_SIZE.z + 1), Vector3(hw + 0.15, 2, 0))
	_vp_col(root, Vector3(OFFICE_SIZE.x + 1, 0.2, OFFICE_SIZE.z + 1), Vector3(0, OFFICE_SIZE.y + 0.1, 0))
	office_door = _vp(root, "cua_ra_vao", Vector3(-0.49, 0, hd - 0.02))
	# tấm chắn nắng trên trần (chỉ đổ bóng): trần thạch cao là một mặt mỏng, không chắn được mặt trời
	var roof: MeshInstance3D = MeshInstance3D.new()
	var rb: BoxMesh = BoxMesh.new()
	rb.size = Vector3(OFFICE_SIZE.x + 0.6, 0.3, OFFICE_SIZE.z + 0.6)
	roof.mesh = rb
	roof.position = Vector3(0, OFFICE_SIZE.y + 0.2, 0)
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	root.add_child(roof)
	# đèn LED âm trần 60x60: mỗi tấm một đèn chiếu xuống (bóng mềm), cộng ánh sáng gián tiếp nướng sẵn
	for lx in [-5.1, -2.7, -0.3, 2.1, 4.5]:
		for lz in [-3.6, -1.8, 0.0, 1.8, 3.6]:
			var sh: bool = absf(lz) < 2.0 and lx < 3.0
			AnhSang.den_am_tran(root, Vector3(lx, OFFICE_SIZE.y - 0.03, lz), 1.1, Color(1.0, 0.97, 0.92), 62.0, 5.0, sh)
	env_vp = AnhSang.env_trong_nha("van_phong")
	gi_rooms.append(AnhSang.gi_phong(root, OFFICE_SIZE, 1.3))
	AnhSang.phan_chieu(root, OFFICE_SIZE, Color(0.6, 0.62, 0.64))
	# hàng bàn sát cửa sổ (bàn nhân vật chính ở x = -3), cụm bàn đôi giữa phòng
	var cols: Array = [-4.45, -3.0, -1.55, 1.55, 3.0, 4.45]
	var row1: Array = ["nam", "toi", "nu", "nam", "", "nam"]
	var pod_a: Array = ["", "nu", "nam", "nu", "nam", ""]
	var pod_b: Array = ["nam", "", "", "nu", "", "nu"]
	for i in cols.size():
		var x: float = cols[i]
		var scr: String = VP_SCREENS[rng.randi_range(0, VP_SCREENS.size() - 1)]
		if row1[i] == "toi":
			_vp_desk(root, Vector3(x, 0, -3.4), 0.0, "man_hinh_bao_cao", "toi", rng, Vector3(-0.75, 0, 0.9), 0.6)
		else:
			_vp_desk(root, Vector3(x, 0, -3.4), 0.0, scr, row1[i], rng)
		_vp_desk(root, Vector3(x, 0, 0.85), PI, VP_SCREENS[rng.randi_range(0, VP_SCREENS.size() - 1)], pod_a[i], rng)
		_vp_desk(root, Vector3(x, 0, 1.55), 0.0, VP_SCREENS[rng.randi_range(0, VP_SCREENS.size() - 1)], pod_b[i], rng)
	# tủ, máy in, cây nước, cây cảnh dọc tường
	_vp(root, "tu_sat", Vector3(-5.3, 0, hd - 0.245), PI, true)
	_vp(root, "tu_sat", Vector3(-4.28, 0, hd - 0.245), PI, true)
	_vp(root, "tu_ho_so", Vector3(-3.45, 0, hd - 0.33), PI, true)
	_vp(root, "tu_ho_so", Vector3(-2.96, 0, hd - 0.33), PI, true)
	_vp(root, "chau_cay", Vector3(-2.2, 0, hd - 0.3), 0.0, true)
	_vp(root, "cay_nuoc", Vector3(1.25, 0, hd - 0.22), PI, true)
	_vp(root, "may_in", Vector3(2.5, 0, hd - 0.36), PI, true, {"screen": "man_hinh_bieu_do"})
	_vp(root, "tu_ho_so", Vector3(3.6, 0, hd - 0.33), PI, true)
	_vp(root, "tu_ho_so", Vector3(4.09, 0, hd - 0.33), PI, true)
	_vp(root, "chau_cay", Vector3(5.45, 0, hd - 0.35), 1.0, true)
	_vp(root, "tu_sat", Vector3(-hw + 0.245, 0, -1.55), PI / 2.0, true)
	_vp(root, "tu_sat", Vector3(-hw + 0.245, 0, -0.53), PI / 2.0, true)
	_vp(root, "chau_cay", Vector3(-5.5, 0, -4.05), 2.0, true)
	_vp(root, "chau_cay", Vector3(5.5, 0, -4.05), 0.4, true)
	_vp(root, "dieu_hoa", Vector3(-hw + 0.115, 2.55, 2.6), PI / 2.0)
	_vp(root, "dieu_hoa", Vector3(hw - 0.115, 2.55, 2.6), -PI / 2.0)
	_vp(root, "bang_trang", Vector3(hw - 0.02, 1.45, -1.3), -PI / 2.0)
	_vp(root, "dong_ho", Vector3(hw - 0.02, 2.45, 0.6), -PI / 2.0)
	# bản báo cáo trên bàn nhân vật chính (chỉ nhặt được sau khi chọn "lên sau")
	office_report = _box(root, Vector3(0.21, 0.014, 0.297), Vector3(-3.42, 0.762, -3.16), Color(0.97, 0.97, 0.94))
	office_report.rotation.y = 0.12
	_glow(office_report, Color(1.0, 0.97, 0.82))
	(office_report.get_child(0).material_override as StandardMaterial3D).emission_energy_multiplier = 0.35
	_mark(office_report, "report", "Nhặt bản báo cáo")
	office_report.remove_meta("interact")
	_giay_model(office_report, "bia_bao_cao")
	linh = _vp_linh(root)
	linh.visible = false


## Linh (dựng trong Blender): thân + 2 chân xoay ở hông + 2 tay xoay ở vai, đi được bằng town.animate_walk.
func _vp_linh(parent: Node3D) -> Node3D:
	var ten_linh: String = "tripo_linh" if ResourceLoader.exists(NGUOI + "tripo_linh.glb") else "linh"
	if ResourceLoader.exists(NGUOI + ten_linh + ".glb"):
		linh_parts = {}
		var l: Node3D = _npc(parent, ten_linh, Vector3.ZERO, 0.0, "dung")
		_npc_face(l, "Linh", {"browInnerUp": 0.25, "mouthSmileLeft": 0.12, "mouthSmileRight": 0.12})
		return l
	if not ResourceLoader.exists(VP + "linh_than.glb"):
		return _person(parent, Vector3(3.5, 0.8, 3.2), Color(0.9, 0.5, 0.7), "Linh")
	var n: Node3D = Node3D.new()
	parent.add_child(n)
	var o: Dictionary = {"ao": Color(0.95, 0.93, 0.9), "quan": Color(0.07, 0.08, 0.14)}
	_vp(n, "linh_than", Vector3.ZERO, 0.0, false, o)
	var legs: Array = [_vp(n, "linh_chan_trai", Vector3(-0.085, 0.9, 0), 0.0, false, o), _vp(n, "linh_chan_phai", Vector3(0.085, 0.9, 0), 0.0, false, o)]
	var arms: Array = [_vp(n, "linh_tay_trai", Vector3(-0.165, 1.33, 0), 0.0, false, o), _vp(n, "linh_tay_phai", Vector3(0.165, 1.33, 0), 0.0, false, o)]
	linh_parts = {"root": n, "legs": legs, "arms": arms}
	return n


## Cho Linh đi theo các điểm (toạ độ trong văn phòng), xong thì gọi cb.
func _linh_walk(pts: Array, cb: Callable = Callable()) -> void:
	linh_path = pts.duplicate()
	linh_walk_cb = cb
	linh_face_player = false


func _update_office(delta: float) -> void:
	var t: float = Time.get_ticks_msec() / 1000.0
	for w in office_workers:
		var d: Dictionary = w
		if d.has("n"):
			_worker_brain(d, delta)
			continue
		var ph: float = float(d["ph"])
		# gõ phím từng đợt: lúc gõ nhanh, lúc dừng cầm chuột / đọc màn hình
		var on: float = clampf(sin(t * 0.45 + ph) * 3.0 + 1.0, 0.0, 1.0)
		var sp: float = float(d["sp"])
		if is_instance_valid(d["l"]):
			(d["l"] as Node3D).rotation.x = (sin(t * sp + ph) * 0.05 + 0.02) * on
		if is_instance_valid(d["r"]):
			(d["r"] as Node3D).rotation.x = (sin(t * sp * 1.13 + ph + 1.7) * 0.05 + 0.02) * on
			(d["r"] as Node3D).rotation.y = (1.0 - on) * 0.18
	if linh == null or not linh.visible or (linh_parts.is_empty() and not linh.has_meta("anim")):
		return
	if linh_path.size() > 0:
		var target: Vector3 = OFFICE_ORIGIN + (linh_path[0] as Vector3)
		var to: Vector3 = target - linh.global_position
		to.y = 0.0
		var step: float = 1.2 * delta
		if to.length() <= step:
			linh.global_position = Vector3(target.x, linh.global_position.y, target.z)
			linh_path.pop_front()
			if linh_path.is_empty():
				if linh_parts.is_empty():
					_npc_play(linh, "dung", 0.4)
				else:
					town.animate_walk(linh_parts, 0.0, false)
				linh_face_player = true
				if linh_walk_cb.is_valid():
					var cb: Callable = linh_walk_cb
					linh_walk_cb = Callable()
					cb.call()
		else:
			linh.global_position += to.normalized() * step
			var want: float = atan2(-to.x, -to.z)
			linh.rotation.y = lerp_angle(linh.rotation.y, want, minf(1.0, delta * 8.0))
			linh_phase += delta * 8.2
			if linh_parts.is_empty():
				_npc_play(linh, "di_bo", 0.25)
			else:
				town.animate_walk(linh_parts, linh_phase, true)
	elif linh_face_player:
		var tp: Vector3 = player.global_position - linh.global_position
		linh.rotation.y = lerp_angle(linh.rotation.y, atan2(-tp.x, -tp.z), minf(1.0, delta * 4.0))


## Nhân viên: đổi việc ngẫu nhiên (gõ phím, rê chuột, ngả lưng đọc, chống cằm, thỉnh thoảng vươn vai),
## ngẩng lên nhìn khi người chơi đi ngang gần.
const VIEC: Array = [["ngoi_go_phim", 40], ["ngoi_chuot", 30], ["ngoi_doc", 14], ["ngoi_nghi", 10], ["ngoi_vuon_vai", 6]]


func _worker_brain(d: Dictionary, delta: float) -> void:
	var n: Node3D = d["n"]
	if not is_instance_valid(n):
		return
	d["next"] = float(d["next"]) - delta
	var ap: AnimationPlayer = n.get_meta("anim")
	var cur: String = str(d["anim"])
	if cur == "ngoi_vuon_vai" and not ap.is_playing():
		d["next"] = 0.0
	if float(d["next"]) <= 0.0:
		var tot: int = 0
		for v in VIEC:
			tot += int(v[1])
		var r: int = randi() % tot
		var pick: String = "ngoi_go_phim"
		for v in VIEC:
			r -= int(v[1])
			if r < 0:
				pick = v[0]
				break
		if not ap.has_animation(pick):
			pick = "ngoi_go_phim"   # model không có động tác này (vd. nhân viên tự gắn xương: bỏ vươn vai)
		if pick == cur:
			pick = "ngoi_go_phim" if cur != "ngoi_go_phim" else "ngoi_chuot"
		d["anim"] = pick
		d["next"] = 5.5 if pick == "ngoi_vuon_vai" else randf_range(6.0, 16.0)
		if ap.has_animation(pick):
			ap.play(pick, 0.9)
	# ngẩng nhìn người chơi khi đi ngang trong 2,2 m (giữ 1,5-3 giây)
	var nh = n.get_meta("nhin", null)
	if nh != null:
		var near: bool = n.global_position.distance_to(player.global_position) < 2.2
		d["nhin_t"] = float(d["nhin_t"]) - delta
		if near and float(d["nhin_t"]) < -4.0:
			d["nhin_t"] = randf_range(1.5, 3.0)
		nh.nhin_theo = player.cam
		nh.muc_tieu_bat = float(d["nhin_t"]) > 0.0
		nh.toc_do = 2.0


func _build_office_simple(root: Node3D) -> void:
	_shell(root, OFFICE_SIZE, Color(0.82, 0.84, 0.86), Color(0.35, 0.37, 0.4))
	# Hàng bàn làm việc phía trong. Bàn của nhân vật chính ở x = -3.
	for x in [-3.0, 0.5, 4.0]:
		_box(root, Vector3(2.0, 0.8, 0.9), Vector3(x, 0.4, -2.8), Color(0.55, 0.45, 0.35))
		var mon: StaticBody3D = _box(root, Vector3(0.8, 0.5, 0.05), Vector3(x, 1.1, -3.1), Color(0.1, 0.3, 0.8), false)
		_glow(mon, Color(0.3, 0.55, 0.9))
	for x in [0.5, 4.0]:
		_box(root, Vector3(2.0, 0.8, 0.9), Vector3(x, 0.4, 1.0), Color(0.55, 0.45, 0.35))
		var mon2: StaticBody3D = _box(root, Vector3(0.8, 0.5, 0.05), Vector3(x, 1.1, 0.7), Color(0.1, 0.3, 0.8), false)
		_glow(mon2, Color(0.3, 0.55, 0.9))
	# Cửa văn phòng (trang trí)
	_box(root, Vector3(1.2, 2.2, 0.1), Vector3(3.5, 1.1, OFFICE_SIZE.z / 2.0 - 0.15), Color(0.3, 0.2, 0.12), false)
	# Bản báo cáo trên bàn nhân vật chính (chỉ nhặt được sau khi chọn "lên sau")
	office_report = _box(root, Vector3(0.6, 0.04, 0.42), Vector3(-3.0, 0.82, -2.45), Color(0.97, 0.97, 0.9))
	_glow(office_report, Color(1.0, 0.95, 0.6))
	_mark(office_report, "report", "Nhặt bản báo cáo")
	office_report.remove_meta("interact")
	linh = _person(root, Vector3(3.5, 0.8, 3.2), Color(0.9, 0.5, 0.7), "Linh")
	linh.visible = false


# ---------------------------------------------------------------------- phòng giám đốc (intro)
# Dựng trong Blender: tools/blender/phong_giam_doc.py -> models/phong_giam_doc/*.glb
# Texture: tools/tao_texture_phong_giam_doc.py -> textures/phong_giam_doc/*.png
const BGD: String = "res://models/phong_giam_doc/"
const BGD_TEX: String = "res://textures/phong_giam_doc/"
var boss_head: Node3D
var boss_npc: Node3D
var boss_ghe: StaticBody3D      # khối va chạm ghế khách: bấm E để ngồi
var boss_looked_up: bool = false
# Tờ quyết định nằm trên bàn theo chiều giám đốc đang đọc (đầu trang về phía khách, mép dưới về phía ông).
# Ông nhón góc dưới-phải (góc gần tay phải ông): ngón cái đè mặt trên, ngón trỏ - ngón giữa đỡ dưới, rồi nhấc
# lên chìa tờ giấy ra theo hướng cánh tay về phía khách, hơi chếch lên — như người thật đưa giấy.
# Góc nhón khớp DG_GIAY trong tools/blender/tripo_nhan_vat.py (quy đổi bx = dx, by = -dz so với ghế ông (0, 0, -2,2)).
const BOSS_PAPER_START: Vector3 = Vector3(0.018, 0.767, -1.672)
const GIAY_GOC_CAM: Vector3 = Vector3(0.088, 0.0, 0.128)   # chỗ nhón trong toạ độ tờ giấy (góc dưới-phải, lẹm vào 1,7 cm)
const BOSS_PAPER_END: Vector3 = Vector3(0.38, 0.768, -1.05)       # đã đẩy về phía ghế khách bên phải


func _bgd(parent: Node3D, name: String, pos: Vector3, yaw: float = 0.0, collide: bool = false) -> Node3D:
	var path: String = BGD + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	_vp_fix(n, {"screen": "man_hinh_bieu_do"})
	_bgd_fix(n)
	if collide:
		_model_cols(n, name, path)
	return n


## Texture riêng của phòng giám đốc (vân gỗ óc chó, tranh, biển tên, bằng khen, thảm).
func _bgd_fix(n: Node) -> void:
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var key: String = ""
			match m.resource_name:
				"GoOc":
					key = "van_go_oc"
				"TranhSonThuy":
					key = "tranh_son_thuy"
				"BangTen":
					key = "bang_ten"
				"BangKhen":
					key = "bang_khen"
				"ThamTrai":
					key = "tham_trai"
				"TranhTruuTuong":
					key = "tranh_truu_tuong"
				"ChaoDen":
					key = "chao_den"
			if key == "":
				continue
			if not _vp_cache.has("bgd_" + key):
				var t: StandardMaterial3D = StandardMaterial3D.new()
				if ResourceLoader.exists(BGD_TEX + key + ".png"):
					t.albedo_texture = load(BGD_TEX + key + ".png")
				t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				if key == "chao_den":
					t.albedo_color = Color(0.95, 0.86, 0.7)
					t.emission_enabled = true
					t.emission = Color(1.0, 0.78, 0.5)
					t.emission_energy_multiplier = 1.6
					t.cull_mode = BaseMaterial3D.CULL_DISABLED
				elif key == "van_go_oc":
					t.uv1_triplanar = true
					t.uv1_scale = Vector3(1.6, 1.6, 1.6)
					t.roughness = 0.38
					t.albedo_color = Color(0.62, 0.55, 0.5)
				else:
					t.cull_mode = BaseMaterial3D.CULL_DISABLED
					t.roughness = 0.6 if key != "bang_ten" else 0.3
				_vp_cache["bgd_" + key] = t
			mi.set_surface_override_material(i, _vp_cache["bgd_" + key])


func _build_boss_room() -> void:
	var root: Node3D = Node3D.new()
	root.position = BOSS_ORIGIN
	add_child(root)
	if not ResourceLoader.exists(BGD + "bgd_phong.glb"):
		_shell(root, BOSS_SIZE, Color(0.55, 0.42, 0.32), Color(0.25, 0.12, 0.12))
		_box(root, Vector3(3.0, 0.8, 1.2), Vector3(0, 0.4, -1.5), Color(0.28, 0.17, 0.1))
		boss_paper = _box(root, Vector3(0.5, 0.04, 0.36), Vector3(0, 0.82, -1.15), Color(0.97, 0.97, 0.9))
		_glow(boss_paper, Color(1.0, 0.95, 0.6))
		_mark(boss_paper, "paper", "Nhận giấy cho nghỉ việc")
		boss_paper.remove_meta("interact")
		_person(root, Vector3(0, 0.8, -2.45), Color(0.2, 0.2, 0.28), "Giám đốc")
		return
	var hw: float = BOSS_SIZE.x / 2.0
	var hd: float = BOSS_SIZE.z / 2.0
	# sàn gỗ
	var fl: StaticBody3D = _box(root, Vector3(BOSS_SIZE.x + 0.3, 0.2, BOSS_SIZE.z + 0.3), Vector3(0, -0.1, 0), Color(0.5, 0.4, 0.3))
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	if ResourceLoader.exists(BGD_TEX + "san_go.png"):
		fm.albedo_texture = load(BGD_TEX + "san_go.png")
	fm.uv1_triplanar = true
	fm.uv1_world_triplanar = true
	fm.uv1_scale = Vector3(0.5, 0.5, 0.5)
	fm.roughness = 0.45
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	(fl.get_child(0) as MeshInstance3D).material_override = fm
	_bgd(root, "bgd_phong", Vector3.ZERO)
	_vp_col(root, Vector3(BOSS_SIZE.x + 1, 4, 0.3), Vector3(0, 2, -hd - 0.15))
	_vp_col(root, Vector3(BOSS_SIZE.x + 1, 4, 0.3), Vector3(0, 2, hd + 0.15))
	_vp_col(root, Vector3(0.3, 4, BOSS_SIZE.z + 1), Vector3(-hw - 0.15, 2, 0))
	_vp_col(root, Vector3(0.3, 4, BOSS_SIZE.z + 1), Vector3(hw + 0.15, 2, 0))
	var roof: MeshInstance3D = MeshInstance3D.new()
	var rb: BoxMesh = BoxMesh.new()
	rb.size = Vector3(BOSS_SIZE.x + 0.6, 0.3, BOSS_SIZE.z + 0.6)
	roof.mesh = rb
	roof.position = Vector3(0, BOSS_SIZE.y + 0.2, 0)
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	root.add_child(roof)
	# ánh sáng vàng ấm: đèn âm trần viền, 2 đèn rọi bàn làm việc / ghế khách, khe đèn hắt trần, đèn tường
	var warm: Color = Color(1.0, 0.86, 0.68)
	for xx in [-3.7, 3.7]:
		for zz in [-1.8, 0.0, 1.8]:
			AnhSang.den_am_tran(root, Vector3(xx, 2.73, zz), 0.9, warm, 50.0, 4.0, false)
	AnhSang.den_am_tran(root, Vector3(0, 2.97, -1.5), 1.5, warm, 48.0, 4.5, true)
	# đèn bàn kiểu ngân hàng trên bàn giám đốc: ánh vàng hắt lên mặt và giấy tờ
	_bgd(root, "bgd_den_ban", Vector3(0.72, 0.755, -1.62), 0.25)
	var dl: SpotLight3D = SpotLight3D.new()
	dl.position = Vector3(0.72, 1.05, -1.62)
	dl.rotation = Vector3(-PI / 2.0 + 0.35, 0.25, 0)
	dl.spot_angle = 60.0
	dl.spot_range = 1.8
	dl.light_energy = 1.2
	dl.light_color = Color(1.0, 0.8, 0.55)
	dl.shadow_enabled = true
	dl.light_size = 0.08
	root.add_child(dl)
	# ánh sáng hắt từ mặt bàn/giấy lên mặt giám đốc (nhẹ, không bóng)
	var fill: OmniLight3D = OmniLight3D.new()
	fill.position = Vector3(0.1, 1.05, -1.45)
	fill.light_color = Color(1.0, 0.88, 0.74)
	fill.light_energy = 0.35
	fill.omni_range = 1.6
	fill.omni_attenuation = 1.2
	root.add_child(fill)
	AnhSang.den_am_tran(root, Vector3(0, 2.97, 0.4), 1.0, warm, 55.0, 4.5, true)
	AnhSang.den_am_tran(root, Vector3(-2.5, 2.97, 0.6), 0.9, warm, 60.0, 4.5, true)
	for cx in [-3.2, -1.1, 1.1, 3.2]:
		for cz in [-2.35, 2.35]:
			var c: OmniLight3D = OmniLight3D.new()
			c.position = Vector3(cx, 2.86, cz)
			c.light_color = Color(1.0, 0.84, 0.62)
			c.light_energy = 0.35
			c.omni_range = 2.2
			c.omni_attenuation = 1.5
			root.add_child(c)
	for sz in [0.3, 2.9]:
		var sc: OmniLight3D = OmniLight3D.new()
		sc.position = Vector3(hw - 0.16, 1.98, sz)
		sc.light_color = Color(1.0, 0.8, 0.55)
		sc.light_energy = 0.5
		sc.omni_range = 2.4
		sc.omni_attenuation = 1.3
		root.add_child(sc)
	env_gd = AnhSang.env_trong_nha("giam_doc")
	gi_rooms.append(AnhSang.gi_phong(root, BOSS_SIZE, 1.4))
	AnhSang.phan_chieu(root, BOSS_SIZE, Color(0.5, 0.42, 0.34))
	# bàn, ghế giám đốc, 1 ghế khách (lùi xa bàn ~0,85 m: đứng dậy còn chỗ bước lên cầm giấy từ tay giám đốc)
	_bgd(root, "bgd_ban", Vector3(0, 0, -1.35), 0.0, true)
	_bgd(root, "bgd_ghe_gd", Vector3(0, 0, -2.2), PI, true)
	var ghe: Node3D = _bgd(root, "bgd_ghe_khach", GHE_KHACH, GHE_KHACH_YAW, true)
	if ghe != null:
		for c in ghe.get_children():
			if c is StaticBody3D:
				boss_ghe = c
				c.set_meta("vien", ghe)     # khối va chạm không chứa lưới ghế: viền cả cái ghế khi trỏ vào
	# tủ sách hai bên mảng ốp gỗ
	_bgd(root, "bgd_tu_sach_b", Vector3(-3.27, 0, -hd + 0.22), 0.0, true)
	_bgd(root, "bgd_tu_sach_a", Vector3(-1.95, 0, -hd + 0.22), 0.0, true)
	_bgd(root, "bgd_tu_sach_a", Vector3(1.95, 0, -hd + 0.22), 0.0, true)
	_bgd(root, "bgd_tu_sach_b", Vector3(3.27, 0, -hd + 0.22), 0.0, true)
	# góc tiếp khách: thảm, sofa, bàn trà
	_bgd(root, "bgd_tham", Vector3(-2.6, 0, 0.6))
	_bgd(root, "bgd_sofa_3", Vector3(-hw + 0.48, 0, 0.6), PI / 2.0, true)
	_bgd(root, "bgd_ban_tra", Vector3(-2.45, 0, 0.6), PI / 2.0, true)
	_bgd(root, "bgd_sofa_1", Vector3(-2.45, 0, 2.05), PI, true)
	_bgd(root, "bgd_tu_thap", Vector3(hw - 0.25, 0, 1.6), -PI / 2.0, true)
	_bgd(root, "bgd_cay", Vector3(3.5, 0, -1.0), 0.3, true)
	_bgd(root, "bgd_cay", Vector3(-3.55, 0, 2.55), 1.9, true)
	# tường: bằng khen, đồng hồ, điều hòa
	_bgd(root, "bgd_bang_khen", Vector3(-hw + 0.02, 1.55, 0.15), PI / 2.0)
	_bgd(root, "bgd_bang_khen", Vector3(-hw + 0.02, 1.55, 1.05), PI / 2.0)
	_vp(root, "dong_ho", Vector3(-hw + 0.02, 2.25, 0.6), PI / 2.0)
	_vp(root, "dieu_hoa", Vector3(-hw + 0.115, 2.5, -1.3), PI / 2.0)
	# giấy cho nghỉ việc trên bàn, phía khách
	boss_paper = _box(root, Vector3(0.21, 0.006, 0.297), BOSS_PAPER_START, Color(0.97, 0.97, 0.94))
	boss_paper.rotation.y = PI
	_glow(boss_paper, Color(1.0, 0.96, 0.8))
	(boss_paper.get_child(0).material_override as StandardMaterial3D).emission_energy_multiplier = 0.3
	_mark(boss_paper, "paper", "Nhận giấy cho nghỉ việc")
	boss_paper.remove_meta("interact")
	_giay_model(boss_paper, "to_giay")
	# giám đốc: thân + đầu (gật/ngẩng)
	boss_npc = _npc(root, giam_doc_model, Vector3(0, 0, -2.2), PI, "ngoi_cui", 0.0)
	if boss_npc == null:
		boss_npc = _npc(root, "tripo_giam_doc", Vector3(0, 0, -2.2), PI, "ngoi_cui", 0.0)
	if boss_npc == null:
		boss_npc = _npc(root, "giam_doc", Vector3(0, 0, -2.2), PI, "ngoi_cui", 0.0)
	_npc_face(boss_npc, "Giám đốc", {"browDownLeft": 0.35, "browDownRight": 0.35, "mouthFrownLeft": 0.15, "mouthFrownRight": 0.15, "mouthPressLeft": 0.2, "mouthPressRight": 0.2})
	var boss: Node3D = null if boss_npc != null else _bgd(root, "giam_doc_than", Vector3(0, 0, -2.2), PI)
	if boss != null:
		boss_head = _bgd(boss, "giam_doc_dau", Vector3(0, 1.215, -0.055))
		if boss_head != null:
			boss_head.rotation.x = -0.38   # đang cúi xem giấy tờ


## Giám đốc ngẩng đầu lên nhìn mình.
func _boss_look_up() -> void:
	_npc_play(boss_npc, "ngoi_ngang", 1.1)
	get_tree().create_timer(1.1).timeout.connect(func(): boss_looked_up = true)
	if boss_head == null:
		return
	var tw: Tween = create_tween()
	tw.tween_property(boss_head, "rotation:x", -0.1, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Điểm ngẫu nhiên trên mặt đường (hiện chưa dùng)
## Công trường bỏ hoang (ô xám): hàng rào tôn có lối vào phía bắc, nền bê tông,
## khung cột dở dang, giàn giáo, đống gạch đá. Tính năng riêng sẽ thêm sau.
func _build_site(b: Dictionary) -> void:
	var r: Array = b["r"]
	var c: Vector3 = _m((r[0] + r[2]) / 2.0, (r[1] + r[3]) / 2.0)
	var w: float = (r[2] - r[0]) * PX
	var d: float = (r[3] - r[1]) * PX
	var fence: Color = Color(0.45, 0.5, 0.42)
	var fh: float = 2.2
	_box(self, Vector3(w - 0.4, 0.15, d - 0.4), c + Vector3(0, 0.075, 0), Color(0.55, 0.53, 0.5))
	# hàng rào: 3 mặt kín, mặt bắc chừa lối vào rộng 3 m
	_box(self, Vector3(w, fh, 0.12), c + Vector3(0, fh / 2.0, d / 2.0), fence)
	_box(self, Vector3(0.12, fh, d), c + Vector3(-w / 2.0, fh / 2.0, 0), fence)
	_box(self, Vector3(0.12, fh, d), c + Vector3(w / 2.0, fh / 2.0, 0), fence)
	var seg: float = (w - 3.0) / 2.0
	_box(self, Vector3(seg, fh, 0.12), c + Vector3(-w / 2.0 + seg / 2.0, fh / 2.0, -d / 2.0), fence)
	_box(self, Vector3(seg, fh, 0.12), c + Vector3(w / 2.0 - seg / 2.0, fh / 2.0, -d / 2.0), fence)
	_label(self, "CÔNG TRƯỜNG BỎ HOANG", c + Vector3(-w / 4.0, fh + 0.5, -d / 2.0 - 0.1), 0.8, PI)
	var warn: StaticBody3D = _box(self, Vector3(1.6, 0.9, 0.05), c + Vector3(w / 4.0, 1.3, -d / 2.0 - 0.1), Color(0.95, 0.8, 0.1), false)
	_label(warn, "CẤM VÀO", Vector3(0, 0, -0.05), 0.5, PI)
	# khung cột bê tông dở dang + một phần sàn tầng 2
	var concrete: Color = Color(0.62, 0.6, 0.57)
	for ix in [-1, 0, 1]:
		for iz in [-1, 0, 1]:
			var hgt: float = 6.0 if iz < 1 else GameState.rng.randf_range(2.0, 5.0)
			var p: Vector3 = c + Vector3(float(ix) * w * 0.28, hgt / 2.0, float(iz) * d * 0.3 + 1.5)
			_box(self, Vector3(0.5, hgt, 0.5), p, concrete)
			_box(self, Vector3(0.04, 1.2, 0.04), p + Vector3(0.12, hgt / 2.0 + 0.6, 0.12), Color(0.45, 0.25, 0.15), false)
	_box(self, Vector3(w * 0.6, 0.3, d * 0.35), c + Vector3(0, 6.1, -d * 0.15 + 1.5), concrete)
	# giàn giáo
	var sc: Color = Color(0.25, 0.35, 0.55)
	var sx: float = w / 2.0 - 1.2
	for k in 4:
		var zz: float = -d / 2.0 + 4.0 + float(k) * 1.6
		_box(self, Vector3(0.08, 5.0, 0.08), c + Vector3(sx, 2.5, zz), sc)
		_box(self, Vector3(0.08, 5.0, 0.08), c + Vector3(sx - 1.2, 2.5, zz), sc)
	for lv in [1.6, 3.2, 4.8]:
		_box(self, Vector3(1.3, 0.06, 5.0), c + Vector3(sx - 0.6, lv, -d / 2.0 + 6.4), Color(0.55, 0.4, 0.25))
	# đống gạch, đá, bao xi măng
	for i in 6:
		var rp: Vector3 = c + Vector3(GameState.rng.randf_range(-w / 2.0 + 2.0, w / 2.0 - 4.0), 0, GameState.rng.randf_range(d * 0.15, d / 2.0 - 1.5))
		var sz: float = GameState.rng.randf_range(0.6, 1.4)
		_box(self, Vector3(sz, sz * 0.5, sz * 0.8), rp + Vector3(0, sz * 0.25, 0), Color(0.6, 0.35, 0.25) if i % 2 == 0 else Color(0.7, 0.7, 0.68))
	# cổng khóa ở lối vào: cạy bằng lockpick
	site_gate = _box(self, Vector3(3.0, fh, 0.15), c + Vector3(0, fh / 2.0, -d / 2.0), Color(0.35, 0.38, 0.33))
	_box(site_gate, Vector3(0.25, 0.3, 0.2), Vector3(0.4, 0.0, -0.12), Color(0.55, 0.45, 0.2), false)
	_mark(site_gate, "site_gate", "Cổng công trường (bị khóa)")
	door_spots["site"] = {"pos": c + Vector3(0, 1.0, -d / 2.0 - 1.5), "yaw": PI}
	site_c = c
	site_w = w
	site_d = d
	# bảo vệ gác cổng (trước ngày 37)
	gate_guard = _person(self, c + Vector3(2.2, 0.8, -d / 2.0 - 1.0), Color(0.15, 0.25, 0.45), "Bảo vệ")
	_mark(gate_guard, "gate_guard", "Bảo vệ công trường")
	# bảo vệ tuần tra bên trong, cầm đèn pin
	patrol_guard = _person_mesh(Color(0.15, 0.25, 0.45), "Bảo vệ")
	var torch: SpotLight3D = SpotLight3D.new()
	torch.position = Vector3(0, 1.5, -0.2)
	torch.spot_range = 9.0
	torch.spot_angle = 35.0
	torch.light_energy = 3.0
	torch.light_color = Color(1.0, 0.95, 0.7)
	patrol_guard.add_child(torch)
	patrol_guard.visible = false
	for p in [Vector3(-w / 2.0 + 2.5, 0, -d / 2.0 + 3.5), Vector3(w / 2.0 - 3.5, 0, -d / 2.0 + 3.5), Vector3(w / 2.0 - 3.5, 0, d / 2.0 - 3.0), Vector3(-w / 2.0 + 2.5, 0, d / 2.0 - 3.0), Vector3(0, 0, 0)]:
		patrol_pts.append(c + p)
	patrol_guard.position = patrol_pts[0]
	# cuộn dây đồng ở góc trong cùng
	coil_node = StaticBody3D.new()
	coil_node.position = c + Vector3(-w / 2.0 + 1.4, 0.0, d / 2.0 - 1.4)
	var cmi: MeshInstance3D = MeshInstance3D.new()
	var tor: TorusMesh = TorusMesh.new()
	tor.inner_radius = 0.25
	tor.outer_radius = 0.5
	cmi.mesh = tor
	cmi.position = Vector3(0, 0.2, 0)
	var cmat: StandardMaterial3D = StandardMaterial3D.new()
	cmat.albedo_color = Color(0.85, 0.45, 0.2)
	cmat.metallic = 0.8
	cmat.emission_enabled = true
	cmat.emission = Color(0.5, 0.22, 0.08)
	cmi.material_override = cmat
	coil_node.add_child(cmi)
	var ccs: CollisionShape3D = CollisionShape3D.new()
	var csh: BoxShape3D = BoxShape3D.new()
	csh.size = Vector3(1.0, 0.5, 1.0)
	ccs.shape = csh
	ccs.position = Vector3(0, 0.25, 0)
	coil_node.add_child(ccs)
	add_child(coil_node)
	_mark(coil_node, "coil", "Lấy cuộn dây đồng")
	# đống phế liệu để đào vụn dây đồng (sau khi công trường bỏ ngỏ)
	for p in [Vector3(-2.0, 0, 2.0), Vector3(3.0, 0, -4.0), Vector3(-4.0, 0, -6.0)]:
		var pile: StaticBody3D = _box(self, Vector3(1.4, 0.6, 1.2), c + p + Vector3(0, 0.3, 0), Color(0.5, 0.35, 0.25))
		_mark(pile, "site_dig", "Đào đống phế liệu (tìm vụn dây đồng)")
		site_digs.append(pile)


func _random_street_pos() -> Vector3:
	var total: float = 0.0
	for r in ROADS:
		total += float((r[2] - r[0]) * (r[3] - r[1]))
	var pick: float = GameState.rng.randf() * total
	var rr: Array = ROADS[0]
	for r in ROADS:
		pick -= float((r[2] - r[0]) * (r[3] - r[1]))
		if pick <= 0.0:
			rr = r
			break
	var px: float = GameState.rng.randf_range(float(rr[0]) + 8.0, float(rr[2]) - 8.0)
	var py: float = GameState.rng.randf_range(float(rr[1]) + 8.0, float(rr[3]) - 8.0)
	return _m(px, py) + Vector3(0, town.ROAD_Y + 0.06, 0)


func _spawn_street_items() -> void:
	group_period = ""
	_nhom_key = ""
	for p in piles:
		if is_instance_valid(p):
			(p as Node).queue_free()
	piles.clear()
	_spawn_piles()


## Rải 4-5 đụn rác / đụn lá ngẫu nhiên trên vỉa hè, cách nhau và cách cửa nhà.
func _spawn_piles() -> void:
	var count: int = GameState.rng.randi_range(4, 5)
	var placed: Array = []
	var tries: int = 0
	while placed.size() < count and tries < 200:
		tries += 1
		var pos: Vector3 = _random_sidewalk_pos()
		var ok: bool = true
		for q in placed:
			if _flat_dist(pos, q) < 8.0:
				ok = false
		for k in door_spots.keys():
			if _flat_dist(pos, door_spots[k]["pos"]) < 3.0:
				ok = false
		if not ok:
			continue
		placed.append(pos)
		var kind: String = "trash" if GameState.rng.randf() < 0.55 else "leaves"
		piles.append(_make_pile(pos, kind))


func _make_pile(pos: Vector3, kind: String) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos
	body.rotation.y = GameState.rng.randf() * TAU
	var vis: Node3D = Node3D.new()
	vis.name = "vis"
	body.add_child(vis)
	var rh: Vector2 = town.build_leaf_pile(vis, kind, GameState.rng)
	if kind == "trash":
		town.add_trash_bits(vis, rh.x, rh.y, GameState.rng)
	# va chạm hình vòm đúng theo ụ lá (chỏm cầu bán kính R, cao H)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var ss: SphereShape3D = SphereShape3D.new()
	var rs: float = (rh.x * rh.x + rh.y * rh.y) / (2.0 * rh.y)
	ss.radius = rs
	cs.shape = ss
	cs.position = Vector3(0, rh.y - rs, 0)
	body.add_child(cs)
	street_items.add_child(body)
	body.set_meta("pile", kind)
	_mark(body, "pile", "Bới đụn rác" if kind == "trash" else "Bới đụn lá")
	return body


## Vỉa hè (phần trắng trên bản đồ), tính bằng pixel [x0, y0, x1, y1]
const SIDEWALKS: Array = [
	[129, 0, 171, 173],     # dọc dãy nhà bên trái (trên)
	[129, 223, 171, 537],   # dọc dãy nhà bên trái (giữa)
	[129, 587, 171, 735],   # dọc dãy nhà bên trái (dưới)
	[221, 0, 275, 173],     # cạnh chỗ đỏ đen
	[275, 127, 643, 173],   # trước chỗ đỏ đen, nhà chủ nợ
	[221, 223, 643, 264],   # trước nhà cho thuê, công trường
	[221, 264, 268, 537],   # cạnh nhà cho thuê
	[268, 493, 643, 537],   # sau nhà cho thuê, công trường
	[221, 587, 643, 624],   # trước cửa hàng máy tính
	[603, 0, 643, 127],     # vỉa hè tây đường dọc phía đông (cạnh nhà chủ nợ)
	[603, 264, 643, 493],   # cạnh công trường
	[589, 624, 643, 735],   # cạnh cửa hàng máy tính
	[693, 0, 733, 735],     # vỉa hè trước dãy nhà phía đông
	[221, 624, 265, 735],   # cạnh cửa hàng máy tính
]


func _random_sidewalk_pos() -> Vector3:
	var total: float = 0.0
	for r in SIDEWALKS:
		total += float((r[2] - r[0]) * (r[3] - r[1]))
	var pick: float = GameState.rng.randf() * total
	var rr: Array = SIDEWALKS[0]
	for r in SIDEWALKS:
		pick -= float((r[2] - r[0]) * (r[3] - r[1]))
		if pick <= 0.0:
			rr = r
			break
	var px: float = GameState.rng.randf_range(float(rr[0]) + 6.0, float(rr[2]) - 6.0)
	var py: float = GameState.rng.randf_range(float(rr[1]) + 6.0, float(rr[3]) - 6.0)
	return _m(px, py)


# ====================================================================== thế giới theo giờ

func _shops_open() -> bool:
	var m: float = GameState.minutes
	return m >= float(GameState.SHOP_OPEN) and m < float(GameState.STREET_CLOSE)


func _set_active(n: Node3D, on: bool) -> void:
	n.visible = on
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 1 if on else 0


func _reset_wives() -> void:
	for w in wives:
		(w as Node3D).position = w.get_meta("home_pos")
		(w as Node3D).rotation = Vector3.ZERO


## Cập nhật những gì phụ thuộc giờ: vợ ở nhà từ 18h, mâm cơm, chú Tư, người đi đường, trấn lột
func _update_world() -> void:
	if not game_live:
		return
	var g = GameState
	var home: bool = g.wife_home()
	var asleep: bool = g.wife_asleep()
	for w in wives:
		_set_active(w, home)
		if home:
			(w as Node3D).position = w.get_meta("bed_pos") if asleep else w.get_meta("home_pos")
			if (w as Node3D).has_meta("npc"):
				# nằm ngửa trên giường, đầu về phía đầu giường (-X), mặt hướng lên trần
				(w as Node3D).basis = Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0)) if asleep else Basis.IDENTITY
				(w as Node3D).set_meta("idle_anim", "nam_ngu" if asleep else "dung")
				_walk_anim(w as Node3D, false)
			else:
				(w as Node3D).rotation = Vector3(0, 0, PI / 2.0) if asleep else Vector3.ZERO
	for i in trays.size():
		_set_active(trays[i], home and g.wife_cooked and not g.dinner_eaten)
	_set_active(junk_npc, _shops_open())
	if not is_instance_valid(linh_npc) and door_spots.has("food"):
		var fp: Vector3 = door_spots["food"]["pos"]
		linh_npc = _person(self, Vector3(fp.x + 1.2, 0.8, fp.z + 1.0), Color(0.9, 0.5, 0.7), "Linh")
		_mark(linh_npc, "linh", "Nói chuyện với Linh")
	_set_active(linh_npc, g.day == 31 and g.hour() >= 7 and g.hour() < 22 and not g.flags.has("story_31"))
	_cap_nhat_cu_dan(g.hour())
	_cap_nhat_nha_ba(g.hour())
	_cap_nhat_bui()
	if g.minutes >= float(g.STREET_CLOSE):
		var key: String = "robbers_night_%d" % g.day
		if robbers.is_empty() and not g.flags.has(key):
			g.flags[key] = true
			for _i in 5:
				robbers.append(_spawn_robber())
	elif not robbers.is_empty():
		_clear_robbers()


## Cập nhật thế giới theo giờ ngay cả khi chưa vào game (dùng khi tải game / chụp ảnh)
func _update_world_force() -> void:
	var was: bool = game_live
	game_live = true
	_update_world()
	game_live = was


func _check_first_meet() -> void:
	var g = GameState
	if not in_room or g.wife_met_today or not g.wife_home() or g.wife_asleep() or hud.menu_open:
		return
	g.wife_met_today = true
	if g.day == 19 and not g.new_house and not g.flags.has("story_19"):
		g.flags["story_19"] = true
		_say("Vợ", "Anh ơi... mấy hôm nay đêm nào em cũng không ngủ được vì đèn stream sáng quá. Sáng ra đi làm em cứ lờ đờ. Mình tìm chỗ nào rộng hơn được không anh?", _day19_2, "day19_01")
		return
	if g.wife_cooked:
		_say("Vợ", "Hôm nay em có nấu cơm, anh ăn đi nhé còn làm việc.", _noop, "wife_cooked")
	else:
		_say("Vợ", "Hôm nay em làm tăng ca nên ăn luôn ở công ty rồi.", _noop, "wife_overtime")


func _person_mesh(color: Color, label_text: String = "") -> Node3D:
	var n: Node3D = Node3D.new()
	var model: String = str(NGUOI_THEO_TEN.get(label_text, ""))
	if model != "" and ResourceLoader.exists(NGUOI + model + ".glb"):
		street_items.add_child(n)
		_gan_nguoi(n, model, 0.0, "dung")
		street_items.remove_child(n)
	else:
		var parts: Dictionary = town.humanoid(n, {"shirt": color, "pants": color.darkened(0.3), "female": false})
		n.set_meta("parts", parts)
	if label_text != "":
		var l: Label3D = _label(n, label_text, Vector3(0, 2.1, 0), 0.4)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.modulate = Color(1, 0.4, 0.4)
	street_items.add_child(n)
	return n


func _rand_in_rect(r: Array, margin: float) -> Vector3:
	var px: float = GameState.rng.randf_range(float(r[0]) + margin, float(r[2]) - margin)
	var py: float = GameState.rng.randf_range(float(r[1]) + margin, float(r[3]) - margin)
	var p: Vector3 = _m(px, py)
	p.y = _cao_dat(p)
	return p


## Độ cao mặt đất tại p: lòng đường thấp hơn vỉa hè (town.ROAD_Y), còn lại 0.
func _cao_dat(p: Vector3) -> float:
	return town.cao_mat_dat(p.x, p.z)


const NPC_NAMES_M: Array = ["Anh Hùng", "Bác Tâm", "Anh Tuấn", "Chú Bảy", "Anh Dũng", "Ông Năm", "Anh Khoa", "Anh Phát", "Em Huy", "Chú Sáng"]
const NPC_NAMES_F: Array = ["Chị Lan", "Cô Hoa", "Bà Sáu", "Em Vy", "Chị Mai", "Cô Thảo", "Chị Hằng", "Bé Na", "Cô Tư", "Chị Nhung"]
const NPC_ROLES: Array = ["người trong xóm", "xe ôm", "sinh viên", "bán xôi", "dân văn phòng", "công nhân", "bà nội trợ", "shipper"]


# ---------------------------------------------------------------- cư dân khu phố (data/cu_dan.json)
# 30 người, mỗi người: tên, giới, lứa tuổi, nghề, model + màu áo quần riêng, tốc độ đi, chỗ hay lui tới,
# lịch trong ngày ([giờ bắt đầu, giờ kết thúc, "di" đi lại | "tan_gau" đứng nói chuyện | "ban" đứng bán hàng, nơi]),
# câu giới thiệu lần đầu gặp và các câu thoại riêng (sáng / tối / khi mình nổi tiếng / khi đang bị đòi nợ).
var cu_dan: Array = []
var _cu_dan_by_id: Dictionary = {}
var _nhom_key: String = ""


func _nap_cu_dan() -> void:
	var f: FileAccess = FileAccess.open("res://data/cu_dan.json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		cu_dan = d.get("cu_dan", [])
	for c in cu_dan:
		_cu_dan_by_id[str(c["id"])] = c


## Ai đang ở ngoài phố lúc h giờ, đang làm gì: {id: [kiểu, nơi]}
func _cu_dan_luc(h: int) -> Dictionary:
	var out: Dictionary = {}
	for c in cu_dan:
		if str(c["id"]) == "nam":
			# bà Năm ở nhà / ra cửa / lên gác do _ba_nam_dieu_khien lo (một thân người đi lại liên tục);
			# chỉ giao cho hệ người đi bộ khi bà đã khoá cửa ra phố
			var l: Array = _lich_ba_nam(h)
			if not l.is_empty() and str(l[0]) == "di" and _ba_ra_pho:
				out["nam"] = l
			continue
		for e in c["lich"]:
			if h >= int(e[0]) and h < int(e[1]):
				out[str(c["id"])] = [str(e[2]), str(e[3]) if (e as Array).size() > 3 else ""]
				break
	return out


## Còn mấy ngày nữa tới ngày đóng tiền nhà (0..2), -1 nếu chưa tới gần; đang nợ tiền nhà thì coi như 0.
func _gan_ngay_tien_nha() -> int:
	var g = GameState
	if g.rent_owed > 0:
		return 0
	for d in g.RENT_DAYS:
		var con: int = int(d) - g.day
		if con >= 0 and con <= 2:
			return con
	return -1


## Bà Năm sống theo giờ giấc người già: 6h mở cửa, nấu ăn sáng / trưa / tối trong bếp rồi ngồi ăn ở bàn bếp,
## 8h30 khoá cửa đi chợ, chiều 15h15 đi dạo (ngày chẵn) hoặc đi siêu thị (ngày lẻ), còn lại ngồi ghế xem tivi;
## gần ngày đóng tiền nhà thì ra đứng trước cửa chờ (vẫn vào nấu cơm đúng bữa); 20h đóng cửa đi ngủ.
## Trả về ["o_nha", "tv" | "bep" | "an"], ["di", "cho" | "di_dao" | "sieu_thi"], ["ban", "nha_chu_tro"] hoặc [] (đã ngủ).
const BA_NAM_NAU: Array = [
	"Bà đang nấu cơm, con đứng xa cái bếp ra kẻo dầu bắn vào người.",
	"Nồi canh cua rau đay đấy, thơm không? Lát bà xới cho bát mà ăn.",
	"Ăn uống thất thường là hỏng dạ dày đấy con. Bà nấu nhiều, cứ ở lại ăn.",
	"Ga sắp hết rồi, mai lại phải gọi người ta mang bình đến.",
]
const BA_NAM_AN: Array = [
	"Bà ăn cơm đã con nhé. Ngồi xuống ăn với bà một bát cho vui?",
	"Già rồi ăn một mình cũng quen. Con ăn gì chưa?",
	"Cơm canh đạm bạc thôi, nhưng ăn ở nhà vẫn ngon hơn hàng quán.",
]
const BA_NAM_BUA: Array = [[360, 400, "bep"], [400, 420, "an"], [630, 690, "bep"], [690, 720, "an"], [1005, 1065, "bep"], [1065, 1095, "an"]]

func _lich_ba_nam(_h: int = 0) -> Array:
	if nha_ba.is_empty():
		return []
	var p: int = int(GameState.minutes) % 1440
	if p < 360 or p >= 1200:
		return []
	for e in BA_NAM_BUA:
		if p >= int(e[0]) and p < int(e[1]):
			return ["o_nha", str(e[2])]
	if _gan_ngay_tien_nha() >= 0 and p >= 420:
		return ["ban", "nha_chu_tro"]
	if p >= 510 and p < 585:
		return ["di", "cho"]
	if p >= 915 and p < 975:
		return ["di", "sieu_thi" if GameState.day % 2 == 1 else "di_dao"]
	return ["o_nha", "tv"]


## Cửa xếp, tivi, đèn nhà bà theo giờ: mở 6h-20h; tivi bật khi bà ngồi trong nhà; đèn bật khi trời tối.
func _cap_nhat_nha_ba(h: int) -> void:
	_cap_nhat_den_nha_minh(h)
	_cap_nhat_quan_photo(h)
	if nha_ba.is_empty():
		return
	var n: Node3D = nha_ba["node"]
	var lich: Array = _lich_ba_nam(h)
	# bà đi vắng (chợ, siêu thị, đi dạo) thì khoá cửa xếp, tắt đèn, tắt tivi
	var mo: bool = bool(nha_ba.get("cua_mo", not lich.is_empty() and str(lich[0]) != "di"))
	var o_cho: String = str(nha_ba.get("ba_den", ""))       # chỗ bà đã tới nơi (đang đi thì rỗng)
	var xem_tv: bool = mo and o_cho == "tv"
	var nau: bool = mo and o_cho == "bep"
	var toi: bool = h >= 17 or h < 7
	var khoa: String = "%s|%s|%s|%s" % [mo, xem_tv, nau, toi]
	if str(nha_ba.get("_khoa", "")) == khoa:
		_cap_nhat_cua_xep_ba(mo, lich)
		return
	nha_ba["_khoa"] = khoa
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			var nm: String = m.resource_name if m != null else ""
			if nm == "CuaXepMo" or nm == "CuaXepDong":
				# cả nhà là một lưới nhiều bề mặt: ẩn / hiện từng bề mặt bằng vật liệu
				var hien: bool = mo if nm == "CuaXepMo" else not mo
				mi.set_surface_override_material(i, _cua_xep_mat() if hien else _mat_an())
			elif nm == "ManHinhTV":
				mi.set_surface_override_material(i, nha_ba["tv_mat"] if xem_tv and nha_ba.has("tv_mat") else _tv_mat(false))
			elif nm == "LuaGa":
				mi.set_surface_override_material(i, null if nau else _mat_an())
			elif nm == "DenTuyp":
				var dm: StandardMaterial3D = StandardMaterial3D.new()
				var bat: bool = mo and (toi or nau)
				dm.albedo_color = Color(0.92, 0.96, 1.0) if bat else Color(0.6, 0.6, 0.6)
				dm.emission_enabled = bat
				dm.emission = Color(0.92, 0.96, 1.0)
				dm.emission_energy_multiplier = 4.0
				mi.set_surface_override_material(i, dm)
	if nha_ba.has("tv_vp"):
		(nha_ba["tv_vp"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ALWAYS if xem_tv else SubViewport.UPDATE_DISABLED
		(nha_ba["tv_den"] as OmniLight3D).visible = xem_tv
	nha_ba["quat_bat"] = xem_tv
	var den: OmniLight3D = n.get_meta("den")
	den.visible = mo
	den.light_energy = 1.4 if toi else 0.55     # ban ngày: bù sáng cho phòng khách sâu
	(n.get_meta("den2") as OmniLight3D).visible = mo
	if nha_ba.has("den_bep"):
		# bếp không có cửa sổ: nhà mở cửa là bật đèn bếp; lúc nấu sáng hơn, có lửa ga hắt xanh
		var db: OmniLight3D = nha_ba["den_bep"]
		db.visible = mo
		db.light_energy = 1.3 if (nau or toi) else 0.7
		(nha_ba["lua_den"] as OmniLight3D).visible = nau
	if nau and nha_ba.has("cua_bep"):
		nha_ba["cua_bep_mo"] = true        # bà vào bếp thì mở cửa
	_cap_nhat_cua_xep_ba(mo, lich)


## Cửa xếp nhà bà: đóng khi bà đi ngủ hoặc đi vắng; người chơi đang trong nhà thì bà mời ra rồi mới khoá.
func _cap_nhat_cua_xep_ba(mo: bool, lich: Array) -> void:
	var cua: StaticBody3D = nha_ba.get("cua_xep", null)
	if cua == null:
		return
	var dong: bool = not mo
	for c in cua.get_children():
		(c as CollisionShape3D).disabled = not dong
	if dong and _trong_nha_ba() and not hud.menu_open:
		var n: Node3D = nha_ba["node"]
		var ra: Vector3 = n.to_global(Vector3(0.6, 0.0, 1.6))
		player.teleport(ra + Vector3(0, 0.9, 0), _yaw_nha_ba(false))
		var cau: String = "Tám giờ rồi, bà đóng cửa đi ngủ đây. Con về đi, mai sang chơi."
		if not lich.is_empty():
			cau = {"cho": "Bà đi chợ một lát, con ra ngoài để bà khoá cửa nhé.",
				"sieu_thi": "Bà ra siêu thị mua ít đồ, con ra để bà khoá cửa đã.",
				"di_dao": "Chiều mát rồi, bà đi bộ một vòng cho giãn gân cốt. Con ra để bà khoá cửa nhé."}.get(str(lich[1]), cau)
		hud.show_menu("Bà Năm", cau, [{"label": "Dạ, con chào bà", "cb": _noop}], "", "")


## Tivi nhà bà chiếu chương trình thật (SubViewport + scripts/tv_chuong_trinh.gd), đèn hắt từ màn hình;
## quạt cây (đầu lắc, cánh quay) và quạt trần quay khi bà ở nhà (models/nha/quat_*.glb, tools/blender/nha_chu_tro.py).
func _tao_tv_quat_nha_ba() -> void:
	var n: Node3D = nha_ba["node"]
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.disable_3d = true
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var ct: Control = preload("res://scripts/tv_chuong_trinh.gd").new()
	vp.add_child(ct)
	add_child(vp)      # vào cây trước rồi mới lấy texture (lấy sớm thì màn hình đen)
	var tm: StandardMaterial3D = StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.albedo_texture = vp.get_texture()
	tm.albedo_color = Color(1.15, 1.15, 1.15)
	tm.uv1_scale = Vector3(-1, 1, 1)      # UV của mặt màn hình chạy ngược chiều ngang: lật lại cho hình không bị ngược
	tm.uv1_offset = Vector3(1, 0, 0)
	tm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED      # tấm phẳng một lớp: write_glb có thể lật pháp tuyến
	nha_ba["tv_vp"] = vp
	nha_ba["tv_ct"] = ct
	nha_ba["tv_mat"] = tm
	# đèn hắt từ màn hình (màu theo hình đang chiếu, chập chờn)
	var dl: OmniLight3D = OmniLight3D.new()
	dl.position = Vector3(-0.6, 0.98, -5.55)
	dl.omni_range = 2.6
	dl.light_energy = 0.35
	dl.shadow_enabled = false
	dl.visible = false
	n.add_child(dl)
	nha_ba["tv_den"] = dl
	# thân tivi CRT (mô hình Tripo, gốc ở đáy giữa) đặt trên mặt tủ tivi: Blender (1,5; 1,2; 0,6)
	var tvm: Node3D = _gan_mo_hinh_tripo(n, "tivi_tripo", "tivi", Vector3(-0.6, 0.6, -6.175), ".png")
	if tvm != null:
		tvm.rotation.y = PI / 2.0       # mặt tivi (mô hình quay -X) xoay ra phía cửa nhà
	# cửa xếp kéo tay: gốc ở trụ trái, co / giãn theo tay bà kéo (_cap_nhat_cua_xep_keo)
	if ResourceLoader.exists("res://models/nha/cua_xep_ba.glb"):
		var xep: Node3D = (load("res://models/nha/cua_xep_ba.glb") as PackedScene).instantiate()
		xep.position = Vector3(-1.8, 0.0, -0.33)
		n.add_child(xep)
		town._nha_fix(xep)
		nha_ba["xep"] = xep
		nha_ba["xep_rong"] = 0.43
	# mặt tiền tầng 2, tầng 3, mái: gian giữa của mô hình Tripo, đã đặt sẵn theo toạ độ nhà (tools: _tam/tripo)
	_gan_mo_hinh_tripo(n, "mat_tien_ba_tripo", "mat_tien", Vector3.ZERO, ".jpg", true)
	# (quạt cây đã bỏ: bà dùng quạt trần, giữa phòng khách để trống làm lối đi)
	var dau: Node3D = Node3D.new()
	var canh: Node3D = Node3D.new()
	var tran: Node3D = (load("res://models/nha/quat_tran_canh.glb") as PackedScene).instantiate()
	tran.position = Vector3(-0.3, 3.04, -3.0)
	n.add_child(tran)
	for q in [tran]:
		for mi in (q as Node).find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	nha_ba["quat_dau"] = dau
	nha_ba["quat_canh"] = canh
	nha_ba["quat_tran"] = tran
	nha_ba["quat_toc"] = 0.0
	nha_ba["quat_bat"] = false
	_tao_bep_nha_ba(n)


## Mô hình làm bằng Tripo (models/nha/<ten>.glb, xuất lại qua write_glb vì Godot không đọc lưới nén meshopt):
## texture màu / pháp tuyến / nhám-kim loại (kênh G nhám, B kim loại) ở textures/nha_chu_tro/<tex>_*.
func _gan_mo_hinh_tripo(n: Node3D, ten: String, tex: String, pos: Vector3, duoi: String, hai_mat: bool = false,
		nhom: String = "nha", nhom_tex: String = "nha_chu_tro", kim_loai: bool = true) -> Node3D:
	if not ResourceLoader.exists("res://models/" + nhom + "/" + ten + ".glb"):
		return null
	var m: Node3D = (load("res://models/" + nhom + "/" + ten + ".glb") as PackedScene).instantiate()
	m.position = pos
	n.add_child(m)
	var T: String = "res://textures/" + nhom_tex + "/" + tex + "_"
	var mt: StandardMaterial3D = StandardMaterial3D.new()
	mt.albedo_texture = load(T + "mau" + duoi)
	mt.normal_enabled = true
	mt.normal_texture = load(T + "phap" + duoi)
	mt.roughness_texture = load(T + "nham" + duoi)
	mt.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mt.metallic_texture = mt.roughness_texture
	mt.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mt.metallic = 1.0 if kim_loai else 0.0      # vải, nhựa, gỗ: Tripo hay đánh dấu nhầm là kim loại (bóng loá)
	mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if hai_mat:
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED     # vỏ mô hình đã cắt: mặt cắt hở không bị nhìn xuyên
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		(mi as MeshInstance3D).material_override = mt
	return m


## Bếp nhà bà (tools/blender/nha_chu_tro.py bep / cua_bep): cánh cửa gỗ xoay quanh bản lề (Blender (0,8; 6,58)),
## bấm E để mở / đóng; đèn tuýp trần bếp, ánh lửa ga khi bà nấu.
func _tao_bep_nha_ba(n: Node3D) -> void:
	var cb: Node3D = Node3D.new()
	cb.position = Vector3(0.8, 0.0, -6.58)
	n.add_child(cb)
	if ResourceLoader.exists("res://models/nha/cua_bep.glb"):
		var m: Node3D = (load("res://models/nha/cua_bep.glb") as PackedScene).instantiate()
		cb.add_child(m)
		town._nha_fix(m)
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var st: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bx: BoxShape3D = BoxShape3D.new()
	bx.size = Vector3(0.72, 2.22, 0.05)
	cs.shape = bx
	cs.position = Vector3(-0.37, 1.12, 0.02)
	st.add_child(cs)
	cb.add_child(st)
	_mark(st, "cua_bep", "Mở cửa bếp")
	nha_ba["cua_bep"] = cb
	nha_ba["cua_bep_than"] = st
	nha_ba["cua_bep_mo"] = false
	var db: OmniLight3D = OmniLight3D.new()
	db.position = Vector3(0.0, 2.9, -8.3)
	db.light_color = Color(0.95, 0.97, 1.0)
	db.omni_range = 4.5
	db.shadow_enabled = false
	db.visible = false
	n.add_child(db)
	nha_ba["den_bep"] = db
	var ld: OmniLight3D = OmniLight3D.new()
	ld.position = Vector3(-1.3, 1.1, -8.0)
	ld.light_color = Color(0.45, 0.6, 1.0)
	ld.light_energy = 0.35
	ld.omni_range = 1.4
	ld.shadow_enabled = false
	ld.visible = false
	n.add_child(ld)
	nha_ba["lua_den"] = ld
	_tao_dong_ho_lich_ba(n)


## Đồng hồ treo tường chạy đúng giờ trong game (kim giờ, kim phút quay trên mặt đồng hồ Blender
## (-XI + 0,055; 3,3; 2,15)), lịch bloc xé theo ngày chơi (SubViewport + scripts/lich_bloc.gd).
func _tao_dong_ho_lich_ba(n: Node3D) -> void:
	var den: StandardMaterial3D = StandardMaterial3D.new()
	den.albedo_color = Color(0.05, 0.05, 0.05)
	den.roughness = 0.5
	var kim: Array = []
	for e in [[0.075, 0.011, 0.0], [0.115, 0.007, 0.002], [0.12, 0.0025, 0.004]]:    # kim giờ, phút, giây
		var tru: Node3D = Node3D.new()
		tru.position = Vector3(-1.695 + float(e[2]), 2.15, -3.3)
		n.add_child(tru)
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.004, float(e[0]), float(e[1]))
		mi.mesh = bm
		mi.position = Vector3(0, float(e[0]) / 2.0 - 0.015, 0)
		var mt: StandardMaterial3D = den
		if kim.size() == 2:
			mt = den.duplicate()
			mt.albedo_color = Color(0.75, 0.1, 0.08)
		mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tru.add_child(mi)
		kim.append(tru)
	nha_ba["kim"] = kim
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(256, 384)
	vp.disable_3d = true
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var ct: Control = preload("res://scripts/lich_bloc.gd").new()
	vp.add_child(ct)
	add_child(vp)
	var lm: StandardMaterial3D = StandardMaterial3D.new()
	lm.albedo_texture = vp.get_texture()
	lm.roughness = 0.85
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED
	lm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for mi2 in n.find_children("*", "MeshInstance3D", true, false):
		for i in (mi2 as MeshInstance3D).mesh.get_surface_count():
			var m0: Material = (mi2 as MeshInstance3D).mesh.surface_get_material(i)
			if m0 != null and m0.resource_name == "LichBloc":
				(mi2 as MeshInstance3D).set_surface_override_material(i, lm)
	nha_ba["lich_vp"] = vp
	nha_ba["lich_ct"] = ct
	nha_ba["lich_ngay"] = -1


func _cap_nhat_dong_ho_lich_ba() -> void:
	if not nha_ba.has("kim"):
		return
	var ph: float = GameState.minutes
	var kim: Array = nha_ba["kim"]
	# nhìn từ phía trước mặt đồng hồ (+X): quay quanh trục X một góc âm = chiều kim đồng hồ
	(kim[0] as Node3D).rotation.x = -fmod(ph / 60.0, 12.0) / 12.0 * TAU
	(kim[1] as Node3D).rotation.x = -fmod(ph, 60.0) / 60.0 * TAU
	(kim[2] as Node3D).rotation.x = -floorf(fmod(ph * 60.0, 60.0)) / 60.0 * TAU
	if int(nha_ba["lich_ngay"]) != GameState.day:
		nha_ba["lich_ngay"] = GameState.day
		(nha_ba["lich_ct"] as Control).call("dat_ngay", GameState.day)
		(nha_ba["lich_vp"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


func _dong_mo_cua_bep() -> void:
	if not nha_ba.has("cua_bep"):
		return
	var mo: bool = not bool(nha_ba["cua_bep_mo"])
	nha_ba["cua_bep_mo"] = mo


var _quat_t: float = 0.0

func _quay_quat_nha_ba(delta: float) -> void:
	if not nha_ba.is_empty():
		_cap_nhat_cua_xep_keo(delta)
	if nha_ba.is_empty() or not nha_ba.has("quat_dau"):
		return
	_cap_nhat_dong_ho_lich_ba()
	if nha_ba.has("cua_bep"):
		var cb: Node3D = nha_ba["cua_bep"]
		var muon: float = deg_to_rad(-95.0) if bool(nha_ba["cua_bep_mo"]) else 0.0
		if not is_equal_approx(cb.rotation.y, muon):
			cb.rotation.y = move_toward(cb.rotation.y, muon, delta * 2.2)
			(nha_ba["cua_bep_than"] as Node).set_meta("label", "Đóng cửa bếp" if bool(nha_ba["cua_bep_mo"]) else "Mở cửa bếp")
	# quay nhanh dần khi bật, chậm dần khi tắt
	var toc: float = move_toward(float(nha_ba["quat_toc"]), 1.0 if bool(nha_ba.get("quat_bat", false)) else 0.0, delta * 0.5)
	nha_ba["quat_toc"] = toc
	if toc <= 0.0:
		return
	_quat_t += delta * toc
	(nha_ba["quat_canh"] as Node3D).rotate_object_local(Vector3(0, 0, 1), -delta * 22.0 * toc)
	(nha_ba["quat_tran"] as Node3D).rotate_object_local(Vector3.UP, -delta * 7.0 * toc)
	# đầu quạt cây lắc qua lại quanh hướng ghế bà
	(nha_ba["quat_dau"] as Node3D).rotation.y = -0.95 + 0.6 * sin(_quat_t * 0.55)
	if nha_ba.has("tv_den") and (nha_ba["tv_den"] as OmniLight3D).visible:
		var dl: OmniLight3D = nha_ba["tv_den"]
		var c: Color = (nha_ba["tv_ct"] as Control).get("mau_chu_dao")
		dl.light_color = dl.light_color.lerp(c.lerp(Color.WHITE, 0.35), minf(1.0, delta * 6.0))
		dl.light_energy = 0.3 + 0.08 * sin(Time.get_ticks_msec() * 0.013) * sin(Time.get_ticks_msec() * 0.0071)


## Toạ độ Blender của người chơi trong nhà bà Năm (x ngang, y sâu tính từ mặt tiền, z độ cao bàn chân).
func _vi_tri_nha_ba() -> Vector3:
	var n: Node3D = nha_ba["node"]
	var lp: Vector3 = n.to_local(player.global_position)
	return Vector3(lp.x, -lp.z, lp.y - 0.875)


func _trong_nha_ba() -> bool:
	if nha_ba.is_empty() or player == null:
		return false
	var b: Vector3 = _vi_tri_nha_ba()
	return absf(b.x) < 1.8 and b.y > 0.3 and b.y < 10.2


## Góc quay người chơi: nhìn ra phố (ra = false) hoặc nhìn vào trong nhà.
func _yaw_nha_ba(vao: bool) -> float:
	var n: Node3D = nha_ba["node"]
	var d: Vector3 = n.global_basis * Vector3(0, 0, -1.0 if vao else 1.0)
	return atan2(-d.x, -d.z)


var _cau_thang_lan: int = 0
var _cau_thang_cho: float = 0.0

## Lên gần đỉnh cầu thang nhà bà Năm: bà gọi xuống (phòng ngủ của bà ở trên), đưa người chơi về chân cầu thang.
func _kiem_tra_cau_thang(delta: float) -> void:
	_cau_thang_cho = maxf(0.0, _cau_thang_cho - delta)
	if nha_ba.is_empty() or player == null or hud.menu_open or _cau_thang_cho > 0.0:
		return
	var b: Vector3 = _vi_tri_nha_ba()
	if b.x < 0.8 or b.x > 1.8 or b.y < 5.5 or b.y > 8.0 or b.z < 2.85:
		return
	_cau_thang_cho = 3.0
	_cau_thang_lan += 1
	var lich: Array = _lich_ba_nam(GameState.hour())
	var ba_o_nha: bool = not lich.is_empty() and str(lich[0]) != "di"
	var ve: Callable = func():
		var n: Node3D = nha_ba["node"]
		player.teleport(n.to_global(nha_ba["chan_cau_thang"]) + Vector3(0, 0.9, 0), _yaw_nha_ba(false))
	if not ba_o_nha:
		_say("Tôi", "Thôi, bà đi vắng mà mình tự tiện lên phòng ngủ người ta thì không hay. Xuống thôi.", ve, "")
	elif _cau_thang_lan == 1:
		_say("Bà Năm", "Ơ kìa, con lên phòng ngủ của bà làm gì vậy? Xuống đi con.", ve, "")
	else:
		_say("Bà Năm", "Lại lên nữa à? Trên đấy là buồng ngủ của bà, có gì đâu mà xem. Xuống!", ve, "")


# ---------------------------------------------------------------- quán photocopy

var quan_photo: Dictionary = {}
var chu_photo: Node3D = null
const PHOTO_MO: int = 7
const PHOTO_DONG: int = 21


## Anh Thắng chủ quán đứng sau quầy kính, quay mặt ra cửa; biển chữ A trên vỉa hè trước quán.
func _dung_quan_photo(info: Dictionary) -> void:
	quan_photo = info
	var root: Node3D = info["root"]
	var p: Vector3 = root.to_global(info["chu"])
	var ra: Vector3 = root.global_transform.basis * Vector3(0, 0, 1)     # hướng ra phố
	var yaw: float = atan2(-ra.x, -ra.z)
	var b: StaticBody3D = StaticBody3D.new()
	add_child(b)
	b.global_position = p
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CapsuleShape3D = CapsuleShape3D.new()
	sh.radius = 0.24
	sh.height = 1.6
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0)
	b.add_child(cs)
	chu_photo = _npc(b, "tripo_chu_photo", Vector3.ZERO, yaw, "dung")
	if chu_photo == null:
		chu_photo = _npc(b, "chu_photo", Vector3.ZERO, yaw, "dung")
	if chu_photo == null:
		chu_photo = _npc(b, "pho_nu_8", Vector3.ZERO, yaw, "dung")
	b.set_meta("npc_name", "Anh Thắng")
	b.set_meta("npc_role", "chủ quán photo")
	_mark(b, "photo_chu", "Nói chuyện với anh Thắng (quán photo)")
	if chu_photo != null:
		b.set_meta("vien", chu_photo)
	info["than_chu"] = b
	# biển chữ A trên vỉa hè, lệch sang phải cửa
	var sp: String = "res://models/nha/standee_photo.glb"
	if ResourceLoader.exists(sp):
		var st: Node3D = (load(sp) as PackedScene).instantiate()
		root.add_child(st)
		var l: Vector3 = info["local"]
		st.position = Vector3(l.x + float(info["rong"]) / 2.0 - 0.7, 0, l.z + 1.1)
		st.rotation.y = 0.35
		town._nha_fix(st)
		_hop_vc_nho(root, st.position + Vector3(0, 0.5, 0), Vector3(0.62, 1.0, 0.62))


func _hop_vc_nho(root: Node3D, pos: Vector3, size: Vector3) -> void:
	var b: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	b.position = pos
	root.add_child(b)


## Giờ mở cửa 7h - 21h: cửa cuốn kéo lên, đèn sáng, anh Thắng đứng quầy; ngoài giờ cửa cuốn hạ.
func _cap_nhat_quan_photo(h: int) -> void:
	if quan_photo.is_empty():
		return
	var mo: bool = h >= PHOTO_MO and h < PHOTO_DONG
	if quan_photo.get("mo", null) == mo:
		return
	quan_photo["mo"] = mo
	var n: Node3D = quan_photo["node"]
	for node in n.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			var nm: String = m.resource_name if m != null else ""
			if nm == "CuaCuonMo" or nm == "CuaCuonDong":
				var hien: bool = mo if nm == "CuaCuonMo" else not mo
				mi.set_surface_override_material(i, null if hien else _mat_an())
			elif nm == "DenTuyp":
				var dm: StandardMaterial3D = StandardMaterial3D.new()
				dm.albedo_color = Color(0.92, 0.96, 1.0) if mo else Color(0.6, 0.6, 0.6)
				dm.emission_enabled = mo
				dm.emission = Color(0.92, 0.96, 1.0)
				dm.emission_energy_multiplier = 2.2
				mi.set_surface_override_material(i, dm)
	for d in quan_photo["den"]:
		(d as OmniLight3D).visible = mo
	var cua: StaticBody3D = quan_photo["cua_cuon"]
	for c in cua.get_children():
		(c as CollisionShape3D).disabled = mo
	if quan_photo.has("than_chu"):
		var b: StaticBody3D = quan_photo["than_chu"]
		b.visible = mo
		for c in b.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = not mo


const PHOTO_CHAO: Array = [
	"Em cần photo gì không? Giấy tờ để đây anh làm cho, nhanh lắm.",
	"Hôm nay đông khách quá, sinh viên in đề cương ôn thi cả sáng.",
	"Máy photo bên kia lại kẹt giấy, chiều thợ mới qua sửa.",
	"In màu thì đợi anh tí, máy in ảnh thẻ đang chạy.",
	"Em ở dãy bên kia đúng không? Chị hay thấy em đi qua.",
]


## Nói chuyện với anh Thắng. Chỗ "hỏi việc" là đầu mối nhiệm vụ sau này (_nhiem_vu_photo).
func _noi_chu_photo() -> void:
	var g = GameState
	if chu_photo != null:
		var ap: AnimationPlayer = chu_photo.get_meta("anim") if chu_photo.has_meta("anim") else null
		if ap != null and ap.has_animation("dung_noi"):
			ap.play("dung_noi", 0.3)
	var cau: String
	if not g.flags.has("photo_da_gap"):
		g.flags["photo_da_gap"] = g.day
		cau = "Chào em! Anh là Thắng, mở quán photo này cũng chục năm rồi. Cần in ấn, photo, ép plastic gì cứ qua anh nhé, hàng xóm anh lấy giá rẻ."
	else:
		cau = str(PHOTO_CHAO[g.rng.randi_range(0, PHOTO_CHAO.size() - 1)])
	hud.show_menu("Anh Thắng (chủ quán photo)", cau, [
		{"label": "Hỏi xem có việc gì làm", "cb": _nhiem_vu_photo},
		{"label": "Thôi, em chào anh", "cb": _xong_chu_photo}])


## Hỏi anh Thắng chuyện việc làm: ngày 1-2 từ chối; từ ngày 3 việc đăng trên app Việc Quanh Đây;
## đã nhận việc thì đến đúng khung giờ có mặt nói chuyện để bắt đầu (dời lịch nếu đến muộn).
func _nhiem_vu_photo() -> void:
	var g = GameState
	var ai: String = "Anh Thắng (chủ quán photo)"
	var m: Dictionary = g.viec_dang()
	var cua_photo: bool = str(m.get("quan", "")) == "photo"
	var tt: String = g.viec_trang_thai()
	if tt == "hom_nay" and cua_photo:
		if g.viec_trong_gio():
			var t: String = "À em đến rồi đấy à. Hôm nay em làm giúp anh: %s." % str(m["ten"]).to_lower()
			if bool(g.viec()["doi_lich"]):
				t = "Hôm nay đến đúng giờ rồi đấy. " + t
			hud.show_menu(ai, t, [
				{"label": "Vâng, em bắt đầu luôn", "cb": func(): _bat_dau_viec(m)},
				{"label": "Em chuẩn bị chút rồi quay lại", "cb": _xong_chu_photo}], t, "")
			return
		_say(ai, "Sớm thế em, %s anh mới %s. Em đi ăn sáng đi rồi qua." % [g.clock_of(int(m["co_mat"][0])), "mở kho" if str(m["id"]) == "photo_kho" else "bắt đầu"], _xong_chu_photo, "")
		return
	if tt == "cho" and cua_photo:
		var muon: String = "hàng xếp xong cả rồi" if str(m["id"]) == "photo_kho" else "việc hôm nay anh làm nốt rồi"
		var t2: String = "Muộn rồi em, %s. Mai %s em qua sớm nhé." % [muon, g.clock_of(int(m["co_mat"][0]))] if bool(g.viec()["doi_lich"]) \
			else "Mai %s em qua nhé, anh đợi." % g.clock_of(int(m["co_mat"][0]))
		_say(ai, t2, _xong_chu_photo, "")
		return
	if tt == "dang_lam" and cua_photo:
		_say(ai, "Làm tiếp đi em, xong việc anh tính tiền cho.", _xong_chu_photo, "")
		return
	if tt == "xong" and str(g.viec_info(_viec_xong_hom_nay()).get("quan", "")) == "photo":
		_say(ai, "Hôm nay vất vả rồi, về nghỉ đi em. Có việc anh lại đăng lên mạng.", _xong_chu_photo, "")
		return
	if tt == "moi" and str(g.viec_moi().get("quan", "")) == "photo":
		_say(ai, "Anh vừa đăng tin tuyển người trên mạng đấy. Em về mở app Việc Quanh Đây nhận việc, rồi đến đúng giờ nhé.", _xong_chu_photo, "")
		return
	_hoi_viec("photo", _xong_chu_photo)


func _viec_xong_hom_nay() -> String:
	var xong: Dictionary = GameState.viec()["xong"]
	for k in xong:
		if int(xong[k]["ngay"]) == GameState.day:
			return str(k)
	return ""


## Hỏi xin việc ở một quán chưa có việc (hoặc chưa đến lúc): câu từ chối riêng của quán, ghi lại đã đến hỏi.
func _hoi_viec(qid: String, xong: Callable = Callable()) -> void:
	var g = GameState
	var q: Dictionary = g.quan_info(qid)
	var ds: Array = q.get("tu_choi", [])
	var lan: int = int(g.flags.get("hoi_viec_" + qid + "_lan", 0))
	g.flags["hoi_viec_" + qid] = g.day
	g.flags["hoi_viec_" + qid + "_lan"] = lan + 1
	var t: String = str(ds[lan % ds.size()]) if ds.size() > 0 else "Chưa cần người cháu ạ."
	_say(str(q.get("chu", "Chủ quán")), t, xong if xong.is_valid() else _noop, "")


func _xong_chu_photo() -> void:
	if chu_photo != null:
		var ap: AnimationPlayer = chu_photo.get_meta("anim") if chu_photo.has_meta("anim") else null
		if ap != null and ap.has_animation("dung"):
			ap.play("dung", 0.4)


## Đèn tuýp trên cửa nhà mình: bật từ 18h đến sáng.
func _cap_nhat_den_nha_minh(h: int) -> void:
	if not is_instance_valid(nha_minh):
		return
	var bat: bool = h >= 18 or h < 6
	if nha_minh.has_meta("bat") and nha_minh.get_meta("bat") == bat:
		return
	nha_minh.set_meta("bat", bat)
	var dm: StandardMaterial3D = StandardMaterial3D.new()
	dm.albedo_color = Color(0.92, 0.96, 1.0) if bat else Color(0.62, 0.63, 0.62)
	dm.emission_enabled = bat
	dm.emission = Color(0.92, 0.96, 1.0)
	dm.emission_energy_multiplier = 4.0
	for node in nha_minh.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(i)
			if m != null and m.resource_name == "DenTuyp":
				mi.set_surface_override_material(i, dm)
	(nha_minh.get_meta("den") as OmniLight3D).visible = bat


var _tv_cache: Dictionary = {}
var _mat_an_c: ShaderMaterial = null
var _cua_xep_c: StandardMaterial3D = null


## Vật liệu "không vẽ" (bỏ hết điểm ảnh) để ẩn một bề mặt trong lưới gộp.
func _mat_an() -> ShaderMaterial:
	if _mat_an_c == null:
		_mat_an_c = ShaderMaterial.new()
		var sh: Shader = Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, shadows_disabled;\nvoid fragment() { discard; }\n"
		_mat_an_c.shader = sh
	return _mat_an_c


func _cua_xep_mat() -> StandardMaterial3D:
	if _cua_xep_c == null:
		_cua_xep_c = StandardMaterial3D.new()
		_cua_xep_c.albedo_color = Color(0.1, 0.3, 0.24)
		_cua_xep_c.roughness = 0.5
		_cua_xep_c.metallic = 0.6
	return _cua_xep_c


## Màn hình tivi: bật thì sáng nhấp nháy đổi màu như đang chiếu phim; tắt thì đen bóng.
func _tv_mat(bat: bool) -> Material:
	if _tv_cache.has(bat):
		return _tv_cache[bat]
	var m: Material
	if bat:
		var sm: ShaderMaterial = ShaderMaterial.new()
		var sh: Shader = Shader.new()
		sh.code = """shader_type spatial;
render_mode unshaded;
void fragment() {
	float t = floor(TIME * 1.3);
	vec3 c1 = vec3(0.35 + 0.3 * fract(sin(t * 12.9) * 437.5), 0.45 + 0.3 * fract(sin(t * 7.3) * 921.1), 0.6 + 0.3 * fract(sin(t * 3.1) * 517.3));
	float g = 0.75 + 0.25 * sin(UV.y * 3.0 + TIME * 0.7) * fract(sin(t * 5.7) * 91.3);
	float vach = 0.9 + 0.1 * sin(UV.y * 400.0);
	ALBEDO = c1 * g * vach * 1.6;
}
"""
		sm.shader = sh
		m = sm
	else:
		var sd: StandardMaterial3D = StandardMaterial3D.new()
		sd.albedo_color = Color(0.03, 0.035, 0.04)
		sd.roughness = 0.08
		m = sd
	_tv_cache[bat] = m
	return m


## Bụi cây um tùm ở khoảng trống cạnh nhà bà; trong bụi có một ông đang ngồi ỉa bậy.
func _dung_bui_cay(root: Node3D, local: Vector3) -> void:
	var d: Dictionary = _tao_bui(root, local, "bui_cay", 1.0)
	bui_cay_node = d.get("bui", null)
	bui_nguoi = d.get("nguoi", null)
	# bụi thứ hai: cuối khe thứ hai cùng dãy (khe giữa dãy nhà mình và dãy phía bắc), sát tường bao.
	# Gốc xoay như dãy nhà (mặt trước +Z hướng ra đường dọc), lùi sâu vào trong khe.
	var r2: Node3D = Node3D.new()
	r2.position = _m(19.0, 587.0)
	r2.rotation = Vector3(0, PI / 2.0, 0)
	add_child(r2)
	var d2: Dictionary = _tao_bui(r2, Vector3.ZERO, "bui_cay2", 0.92)
	bui_nguoi2 = d2.get("nguoi", null)
	_cap_nhat_bui()


## Một bụi cây (+ người ngồi xổm khuất sau bụi, quay mặt ra phía ngó vào) + vùng tương tác.
func _tao_bui(root: Node3D, local: Vector3, kind: String, co: float) -> Dictionary:
	var out: Dictionary = {}
	var path: String = "res://models/nha/bui_cay.glb"
	if not ResourceLoader.exists(path):
		return out
	var b: Node3D = (load(path) as PackedScene).instantiate()
	b.position = local
	b.scale = Vector3(co, 1.0, 1.0)
	root.add_child(b)
	town._nha_fix(b)
	out["bui"] = b
	if ResourceLoader.exists(NGUOI + "nguoi_bui.glb"):
		var ng: Node3D = Node3D.new()
		ng.position = local + Vector3(0.25 * co, 0, -0.7)
		root.add_child(ng)
		out["nguoi"] = _npc(ng, "nguoi_bui", Vector3.ZERO, PI, "ngoi_xom")   # nhìn theo mình: bật khi đã có người chơi
	var sb: StaticBody3D = StaticBody3D.new()
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(1.7 * co, 1.4, 1.3)
	cs.shape = bs
	cs.position = Vector3(0, 0.7, 0)
	sb.add_child(cs)
	sb.position = local
	root.add_child(sb)
	_mark(sb, kind, "Ngó vào bụi cây")
	sb.set_meta("vien", b)
	return out


## Ông ấy ở bụi nào: trước khi bị bắt gặp (và cả ngày bị bắt gặp) ở bụi cạnh nhà bà;
## từ ngày hôm sau chuyển hẳn sang bụi cuối khe thứ hai.
func _bui_da_chuyen() -> bool:
	var g = GameState
	return g.flags.has("bui_bat_gap") and g.day > int(g.flags["bui_bat_gap"])


## Bị bắt gặp cả ở bụi thứ hai: từ hôm sau ông ấy bỏ đi hẳn, không quay lại bụi nào nữa.
func _bui_da_di_han() -> bool:
	var g = GameState
	return g.flags.has("bui2_da_gap") and g.day > int(g.flags["bui2_da_gap"])


func _cap_nhat_bui() -> void:
	var chuyen: bool = _bui_da_chuyen()
	var het: bool = _bui_da_di_han()
	if is_instance_valid(bui_nguoi):
		bui_nguoi.get_parent().visible = not chuyen
	if is_instance_valid(bui_nguoi2):
		bui_nguoi2.get_parent().visible = chuyen and not het


const BUI_CAU_DAU: String = "Biến mẹ mày đi, đang ỉa bậy cứ ngó cái gì!"
const BUI_CAU_CUOI: String = "Thôi đi đi tao xin mày đấy."
const BUI_CAU_GIUA: Array = [
	"Sáng ăn cháo lòng đầu ngõ đau bụng, đã chui vào đây rồi còn gặp mày.",
	"Nhà vệ sinh công cộng thu năm nghìn, tao tiếc tiền thì sao? Đi ra!",
	"Mày có giấy không? Không có thì đứng xa ra, ngửi gì mà ngửi.",
	"Tao nhịn từ đầu phố đến đây đấy, chạy không kịp về nhà, hiểu chưa?",
	"Đừng có quay video đấy nhé, tao mà lên mạng là tao tìm mày.",
	"Muỗi đốt sưng hết mông rồi, mày còn đứng đấy hóng chuyện à?",
]


## Ông ấy ở bụi khác (từ ngày sau lần bắt gặp đầu tiên).
const BUI2_CAU_DAU: String = "Lại là mày à? Hôm trước ở bụi kia đã không yên, sang tận bụi này rồi vẫn gặp lại mày à!"
const BUI2_CAU_GIUA: Array = [
	"Bụi kia bị mày làm lộ rồi, tao phải chuyển nhà đấy, mày vừa lòng chưa?",
	"Ở đây sát tường, tối om, tao tưởng yên thân rồi chứ.",
	"Mày mà kể với bà chủ trọ là tao biết nhà mày đấy nhé.",
	"Hôm nay ăn bún đậu mắm tôm, mày đứng đây là mày tự chịu.",
	"Mày không có việc gì làm à? Đi kiếm tiền trả nợ đi!",
	"Tao đã chọn chỗ khuất nhất phố rồi đấy, mày đúng là cái số khổ của tao.",
]


func _cau_chua_dung(ds: Array, da: Array) -> String:
	var con: Array = []
	for c in ds:
		if not da.has(c):
			con.append(c)
	if con.is_empty():
		con = ds.duplicate()
	var cau: String = str(con[GameState.rng.randi_range(0, con.size() - 1)])
	da.append(cau)
	return cau


## Ngó vào bụi cây: câu đầu tiên trong ngày luôn là bị đuổi; lần 2, 3 mỗi lần một câu khác;
## từ lần 4 trở đi chỉ một câu. Từ ngày sau lần bắt gặp đầu tiên ông ấy đã chuyển sang bụi khác.
func _ngo_bui_cay() -> void:
	var g = GameState
	if _bui_da_chuyen():
		var ve: Array = [
			"(Bụi này hôm nay vắng tanh... chỉ còn lại cái mùi. Chắc lão chuyển chỗ rồi.)",
			"(Không có ai. Giấy báo vứt lung tung, lão này dọn đi chỗ khác thật rồi.)",
		]
		_say("Tôi (nghĩ thầm)", str(ve[g.rng.randi_range(0, ve.size() - 1)]), _noop, "")
		return
	if not g.flags.has("bui_bat_gap"):
		g.flags["bui_bat_gap"] = g.day
	var k: String = "bui_cay_%d" % g.day
	var lan: int = int(g.flags.get(k, 0)) + 1
	g.flags[k] = lan
	var cau: String = BUI_CAU_CUOI
	if lan == 1:
		cau = BUI_CAU_DAU
	elif lan <= 3:
		var da: Array = g.flags.get(k + "_da", [])
		cau = _cau_chua_dung(BUI_CAU_GIUA, da)
		g.flags[k + "_da"] = da
	_say("Người trong bụi cây", cau, _noop, "")


## Bụi cuối khe thứ hai.
func _ngo_bui_cay2() -> void:
	var g = GameState
	if not _bui_da_chuyen():
		_say("Tôi (nghĩ thầm)", "(Bụi cây rậm rạp sát tường. Không có ai, may quá.)", _noop, "")
		return
	if _bui_da_di_han():
		var ve: Array = [
			"(Lão ấy đi thật rồi. Bị bắt gặp hai lần, chắc chuyển hẳn sang phố khác.)",
			"(Trống trơn. Chỉ còn mấy tờ giấy báo với cái mùi quen thuộc.)",
			"(Không còn ai ở đây nữa. Tự nhiên thấy... hơi thiếu thiếu.)",
		]
		_say("Tôi (nghĩ thầm)", str(ve[g.rng.randi_range(0, ve.size() - 1)]), _noop, "")
		return
	var k: String = "bui_cay2_%d" % g.day
	var lan: int = int(g.flags.get(k, 0)) + 1
	g.flags[k] = lan
	var cau: String = BUI_CAU_CUOI
	if lan == 1:
		# bị bắt gặp ở đây là lần cuối: hết hôm nay ông ấy bỏ đi hẳn
		g.flags["bui2_da_gap"] = g.day
		cau = BUI2_CAU_DAU
	elif lan <= 3:
		var da: Array = g.flags.get(k + "_da", [])
		cau = _cau_chua_dung(BUI2_CAU_GIUA, da)
		g.flags[k + "_da"] = da
	_say("Người trong bụi cây", cau, _noop, "")


## Đồng bộ người ngoài phố với lịch, không để ai hiện ra / biến mất ngay trước mắt người chơi:
## - hết giờ đứng (nói chuyện / bán hàng) thì rời chỗ đi bộ tiếp, nhóm còn lại vẫn đứng nguyên;
## - hết giờ ra phố thì đi tiếp cho tới khi khuất mới biến mất (_move_walkers);
## - người mới tới (đi bộ hay đứng) chỉ xuất hiện ở chỗ người chơi không nhìn thấy, chưa có chỗ khuất thì chờ.
## Lần dựng đầu (vào game, sang ngày mới, nạp màn) thì dựng ngay cả nhóm.
func _cap_nhat_cu_dan(h: int) -> void:
	if cu_dan.is_empty():
		_nap_cu_dan()
	_ba_nam_dieu_khien()
	var hien: Dictionary = _cu_dan_luc(h)
	var lan_dau: bool = _nhom_key == ""
	if lan_dau:
		_nhom_key = "da_dung"
		_clear_groups()
	# 1) người đang đứng: ai không còn lịch đứng đúng chỗ đó thì rời nhóm đi bộ
	var dang_dung: Dictionary = {}
	for gi in range(groups.size() - 1, -1, -1):
		var g: Array = groups[gi]
		for j in range(g.size() - 1, -1, -1):
			var n: Node3D = g[j]
			if not is_instance_valid(n):
				g.remove_at(j)
				continue
			var id: String = str(n.get_meta("cu_dan", ""))
			if id == "":
				continue
			if hien.has(id) and "%s:%s" % [hien[id][0], hien[id][1]] == str(n.get_meta("don_vi", "")):
				dang_dung[id] = true
				continue
			if bool(n.get_meta("ngoi", false)):
				# ngồi trong nhà: đợi lúc không ai nhìn rồi mới cất (bà Năm đi vắng: ra cửa ngay, khoá cửa đi)
				if _thay_duoc(n.global_position) and not (id == "nam" and hien.has(id) and hien[id][0] == "di"):
					dang_dung[id] = true
					continue
				g.remove_at(j)
				n.queue_free()
				continue
			g.remove_at(j)
			_dung_thanh_di(n as StaticBody3D, id, not (hien.has(id) and hien[id][0] == "di"))
		if g.is_empty():
			groups.remove_at(gi)
		elif g.size() == 1 and is_instance_valid(g[0]):
			(g[0] as Node3D).set_meta("in_group", false)
			(g[0] as Node3D).set_meta("idle_anim", "dung")
	# 2) người đang đi bộ: hết giờ đi bộ thì đi khuất rồi biến mất
	var co: Dictionary = {}
	for wk in walkers:
		var id2: String = str(wk.get("id", ""))
		co[id2] = true
		if not (hien.has(id2) and hien[id2][0] == "di"):
			wk["roi_di"] = true
		else:
			wk.erase("roi_di")
	for id3 in hien:
		if hien[id3][0] == "di" and not co.has(id3) and not dang_dung.has(id3):
			walkers.append(_spawn_cu_dan_walker(_cu_dan_by_id[id3], lan_dau))
	# 3) người mới tới chỗ đứng (đã hết bóng đi bộ của chính họ): dựng ở chỗ khuất, ~4 lần / giây là đủ
	if not lan_dau and Engine.get_process_frames() % 15 != 0:
		return
	var theo_noi: Dictionary = {}
	for id4 in hien:
		var kieu: String = str(hien[id4][0])
		if kieu == "di" or dang_dung.has(id4) or co.has(id4):
			continue
		var noi: String = str(hien[id4][1])
		if kieu == "ban":
			_spawn_ban_hang(_cu_dan_by_id[id4], noi, not lan_dau)
		elif kieu == "o_nha":
			_spawn_o_nha(_cu_dan_by_id[id4], noi, not lan_dau)
		else:
			if not theo_noi.has(noi):
				theo_noi[noi] = []
			theo_noi[noi].append(id4)
	for noi2 in theo_noi:
		var ids: Array = theo_noi[noi2]
		ids.sort()
		var i: int = 0
		while i < ids.size():
			var con: int = ids.size() - i
			var k: int = 2 if (con == 4 or con == 2) else mini(3, con)
			_spawn_nhom_cu_dan(ids.slice(i, i + k), noi2, not lan_dau)
			i += k


## Người chơi có đang nhìn thấy chỗ này không (trong khung hình, đủ gần để nhận ra người)
func _thay_duoc(p: Vector3, xa: float = 45.0) -> bool:
	if in_room or player == null:
		return false
	return _flat_dist(p, player.global_position) < xa and player.cam.is_position_in_frustum(p + Vector3(0, 1.0, 0))


## Người đang đứng (nhóm / bán hàng) rời chỗ, đi bộ tiếp; roi = hết giờ ra phố, đi khuất thì biến mất.
func _dung_thanh_di(n: StaticBody3D, id: String, roi: bool) -> void:
	var rng: RandomNumberGenerator = GameState.rng
	var c: Dictionary = _cu_dan_by_id.get(id, {})
	n.set_meta("in_group", false)
	n.set_meta("idle_anim", "dung")
	if str(n.get_meta("don_vi", "")).begins_with("ban:") and n.has_meta("khong_o"):
		n.remove_meta("khong_o")   # rời mái hiên: mưa thì mở ô như mọi người
	n.remove_meta("don_vi")
	var wk: Dictionary = {"node": n, "id": id, "path": [], "shop": "", "wait": rng.randf_range(0.3, 2.0),
		"speed": float(c.get("toc_do", 1.2)) * rng.randf_range(0.92, 1.08)}
	if roi:
		wk["roi_di"] = true
	_walker_new_goal(wk)
	walkers.append(wk)


## Một cư dân (StaticBody: nhìn vào, bấm E nói chuyện). Model + màu áo quần riêng theo dữ liệu.
func _make_cu_dan(pos: Vector3, c: Dictionary) -> StaticBody3D:
	var b: StaticBody3D = StaticBody3D.new()
	b.position = pos
	if absf(pos.y) < 0.001:
		b.position = _tranh_xe(b.position)
		b.position.y = _cao_dat(b.position)   # đứng trên lòng đường / dốc: chân chạm mặt đất
	var model: String = str(c.get("model", "pho_nam_1"))
	if ResourceLoader.exists(NGUOI + model + ".glb"):
		street_items.add_child(b)
		var ao: Array = c.get("ao", [0.8, 0.8, 0.8])
		var qu: Array = c.get("quan", [0.2, 0.2, 0.2])
		var tp: Dictionary = {"ao": [Color(ao[0], ao[1], ao[2]), 0.25], "quan": [Color(qu[0], qu[1], qu[2]), 0.3]}
		if c.has("hoa"):
			var hv: Array = c["hoa"]
			tp["hoa"] = [Color(hv[0][0], hv[0][1], hv[0][2]), float(hv[1]), float(hv[2])]
			tp["ao"][1] = 0.02   # áo hoa: ít giữ hoa văn gốc của áo (logo) để chỉ thấy hoa nhí
		_gan_nguoi(b, model, 0.0, "dung", tp, "cd_" + str(c["id"]))
		street_items.remove_child(b)
	else:
		var parts: Dictionary = town.humanoid(b, {"rng": GameState.rng, "female": str(c.get("gioi", "nam")) == "nu"})
		b.set_meta("parts", parts)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CapsuleShape3D = CapsuleShape3D.new()
	sh.radius = 0.26
	sh.height = 1.6
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0)
	b.add_child(cs)
	b.set_meta("cu_dan", str(c["id"]))
	for e in GameState.viec_db.get("chi_duong", []):
		if str(e["cu_dan"]) == str(c["id"]):
			_gan_cham_than(b, Vector3(0, 2.1, 0)).visible = _can_chi_duong(str(c["id"])) != ""
	b.set_meta("npc_name", str(c["ten"]))
	b.set_meta("npc_role", str(c["nghe"]))
	_mark(b, "npc", "Nói chuyện với %s (%s)" % [str(c["ten"]), str(c["nghe"])])
	street_items.add_child(b)
	return b


## Điểm đi lại ngẫu nhiên; khi cư dân mới tới giữa chừng thì chọn chỗ xa / khuất người chơi.
func _cho_xuat_hien(khuat: bool) -> Vector3:
	var p: Vector3 = _rand_in_corr(GameState.rng.randi_range(0, CORRIDORS.size() - 1))
	if not khuat or player == null:
		return p
	var tot: Vector3 = p
	var xa_nhat: float = -1.0
	for _i in 40:
		var d: float = _flat_dist(p, player.global_position)
		if d > 18.0 and not _thay_duoc(p, 70.0):
			return p
		var diem: float = d + (0.0 if _thay_duoc(p, 70.0) else 1000.0)
		if diem > xa_nhat:
			xa_nhat = diem
			tot = p
		p = _rand_in_corr(GameState.rng.randi_range(0, CORRIDORS.size() - 1))
	return tot


func _spawn_cu_dan_walker(c: Dictionary, lan_dau: bool) -> Dictionary:
	var p0: Vector3 = _cho_xuat_hien(not lan_dau)
	if str(c["id"]) == "nam" and door_spots.has("nha_chu_tro"):
		p0 = door_spots["nha_chu_tro"]["pos"]      # bà khoá cửa rồi đi từ trước cửa nhà
		p0.y = 0.0
	var n: StaticBody3D = _make_cu_dan(p0, c)
	var sp: float = float(c.get("toc_do", 1.2)) * GameState.rng.randf_range(0.92, 1.08)
	var wk: Dictionary = {"node": n, "id": str(c["id"]), "path": [], "shop": "", "wait": GameState.rng.randf_range(0.0, 3.0), "speed": sp}
	_walker_new_goal(wk)
	return wk


## Chỗ đứng quanh một nơi: "tra_da" (quán trà đá góc phố), tên cửa hàng trong door_spots, "pho" (vỉa hè bất kỳ).
func _cho_dung_quanh(noi: String, r: float) -> Vector3:
	var goc: Vector3 = Vector3.INF
	if noi == "tra_da":
		goc = _m(255, 240)
	elif door_spots.has(noi):
		goc = door_spots[noi]["pos"]
		goc.y = 0.0
	for _i in 50:
		var p: Vector3 = _random_sidewalk_pos() if goc == Vector3.INF else goc + Vector3(GameState.rng.randf_range(-4.5, 4.5), 0, GameState.rng.randf_range(-4.5, 4.5))
		if _cho_trong(p, r) and (goc == Vector3.INF or _flat_dist(p, goc) > 1.6):
			return p
	return _random_sidewalk_pos()


func _spawn_nhom_cu_dan(ids: Array, noi: String, khuat: bool = false) -> bool:
	var cnt: int = ids.size()
	var rad: float = 0.75 if cnt > 1 else 0.0
	var center: Vector3 = _cho_dung_quanh(noi, rad + 0.55)
	if khuat:
		var thu: int = 0
		while _thay_duoc(center) and thu < 6:
			center = _cho_dung_quanh(noi, rad + 0.55)
			thu += 1
		if _thay_duoc(center):
			return false   # chỗ đứng đang trong tầm mắt: để lúc khác
	center.y = 0.0
	var members: Array = []
	var goc: float = GameState.rng.randf() * TAU
	for i in cnt:
		var ang: float = goc + TAU * float(i) / float(maxi(cnt, 1))
		var p: Vector3 = center + Vector3(cos(ang), 0, sin(ang)) * rad
		var n: StaticBody3D = _make_cu_dan(p, _cu_dan_by_id[ids[i]])
		var to_c: Vector3 = center - p
		if cnt > 1:
			n.rotation.y = atan2(-to_c.x, -to_c.z)
		else:
			n.rotation.y = GameState.rng.randf() * TAU
		n.set_meta("in_group", cnt > 1)
		n.set_meta("idle_anim", "dung_noi" if i == 0 and cnt > 1 else "dung")
		n.set_meta("don_vi", "tan_gau:" + noi)
		_walk_anim(n, false)
		members.append(n)
	groups.append(members)
	return true


## Bà Năm ngồi ghế bành trong nhà xem tivi; đi vào nhà (hoặc đứng ở cửa) bấm E vào bà để nói chuyện.
## Bà Năm trong nhà: "tv" ngồi ghế bành xem tivi, "bep" đứng nấu trước bếp ga (tư thế khuấy nồi
## scripts/npc_nau_an.gd), "an" ngồi ghế bàn ăn trong bếp. Toạ độ Blender từ tools/blender/nha_chu_tro.py.
const NAU_AN = preload("res://scripts/npc_nau_an.gd")

func _spawn_o_nha(c: Dictionary, noi: String = "tv", khuat: bool = false) -> void:
	if nha_ba.is_empty():
		return
	var h: Node3D = nha_ba["node"]
	var cho: Vector3 = nha_ba["ghe"]
	var nhin: Vector3 = nha_ba["tv"]
	var anim: String = "ngoi_yen"
	if noi == "bep":
		cho = Vector3(-0.8, 0.0, -7.95)       # trước họng bếp ga (Blender (-1,45; 8,0)), cách mép bệ 0,3 m
		nhin = Vector3(-1.45, 0.0, -7.95)
		anim = "dung"
	elif noi == "an":
		cho = Vector3(0.35, 0.0, -9.25)       # ghế bàn ăn phía trong, quay ra cửa bếp
		nhin = Vector3(0.35, 0.0, -8.65)
	var pos: Vector3 = h.to_global(cho)
	# bếp khuất sau tường: chỉ cần chờ khi người chơi đang đứng trong bếp nhìn thấy chỗ đó
	var trong_bep: bool = _trong_nha_ba() and _vi_tri_nha_ba().y > 6.5
	if khuat and _thay_duoc(pos, 25.0) and (noi == "tv" or trong_bep):
		return
	var n: StaticBody3D = _make_cu_dan(pos, c)
	n.global_position = pos
	var dv: Vector3 = h.to_global(nhin) - pos
	n.rotation.y = atan2(-dv.x, -dv.z)
	n.set_meta("in_group", false)
	n.set_meta("idle_anim", anim)
	n.set_meta("ngoi", true)
	n.set_meta("don_vi", "o_nha:" + noi)
	if noi == "bep":
		var sks: Array = n.find_children("*", "Skeleton3D", true, false)
		if not sks.is_empty():
			(sks[0] as Skeleton3D).add_child(NAU_AN.new())
	_walk_anim(n, false)
	groups.append([n])


## ---------------------------------------------------------------- bà Năm đi lại tự nhiên trong nhà
## Một thân người duy nhất: đứng dậy khỏi ghế rồi mới đi, đi theo lối giữa nhà (không xuyên đồ), tự ra kéo cửa xếp
## (mở sáng 6h, đóng khi đi vắng / 20h), lên gác ngủ bằng cầu thang. Toạ độ trong nhà (Godot, gốc nhà bà).
var _ba_ra_pho: bool = false      # bà đã khoá cửa đi ra phố (hệ người đi bộ lo tiếp)
const BA_GIUA: Vector3 = Vector3(0.1, 0.0, -2.25)            # điểm nút giữa phòng khách
const BA_LOI: Dictionary = {
	"tv": [Vector3(0.15, 0, -3.6), Vector3(-0.95, 0, -3.6), Vector3(-0.95, 0, -3.1)],
	"bep": [Vector3(0.4, 0, -5.6), Vector3(0.45, 0, -6.5), Vector3(0.45, 0, -7.1), Vector3(-0.35, 0, -7.65), Vector3(-0.8, 0, -7.95)],
	"an": [Vector3(0.4, 0, -5.6), Vector3(0.45, 0, -6.5), Vector3(0.45, 0, -7.1), Vector3(-0.4, 0, -8.2), Vector3(-0.4, 0, -9.6), Vector3(0.35, 0, -9.7), Vector3(0.35, 0, -9.25)],
	"cua": [Vector3(0.1, 0, -0.9), Vector3(0.15, 0, 0.1), Vector3(0.2, 0, 0.9), Vector3(0.75, 0, 0.75)],
	"keo_trong_trai": [Vector3(0.1, 0, -0.9), Vector3(-1.1, 0, -0.62)],
	"keo_trong_phai": [Vector3(0.1, 0, -0.9), Vector3(1.4, 0, -0.62)],
	"keo_ngoai_trai": [Vector3(0.1, 0, -0.9), Vector3(0.15, 0, 0.1), Vector3(-1.4, 0, 0.1)],
	"keo_ngoai_phai": [Vector3(0.1, 0, -0.9), Vector3(0.15, 0, 0.1), Vector3(1.4, 0, 0.1)],
	"gac": [Vector3(1.3, 0, -2.25), Vector3(1.3, 3.5, -6.3)],
}
const BA_NGOI: Array = ["tv", "an"]      # chỗ ngồi: đi tới trước ghế, quay lưng vào ghế rồi mới ngồi xuống
const BA_TU_THE: Dictionary = {     # chỗ -> [nhìn về, tư thế]
	"tv": [Vector3(-0.6, 1.0, -6.2), "ngoi_yen"], "bep": [Vector3(-1.45, 0, -7.95), "dung"],
	"an": [Vector3(0.35, 0, -8.65), "ngoi_yen"], "cua": [Vector3(0.75, 0, 3.0), "dung"],
	"keo_trong_trai": [Vector3(3.0, 0, -0.62), "dung"], "keo_trong_phai": [Vector3(-3.0, 0, -0.62), "dung"],
	"keo_ngoai_trai": [Vector3(3.0, 0, 0.1), "dung"], "keo_ngoai_phai": [Vector3(-3.0, 0, 0.1), "dung"],
	"gac": [Vector3(1.3, 3.5, -8.0), "dung"],
}

func _ba_lich_cho() -> String:
	# bà muốn ở đâu lúc này: tv / bep / an / cua (đứng chờ thu tiền nhà) / ra_pho / ngu
	var l: Array = _lich_ba_nam()
	if l.is_empty():
		return "ngu"
	if str(l[0]) == "di":
		return "ra_pho"
	if str(l[0]) == "ban":
		return "cua"
	return str(l[1])


func _ba_g(p: Vector3) -> Vector3:
	return (nha_ba["node"] as Node3D).to_global(p)


## Đường đi giữa hai chỗ: lùi theo lối của chỗ cũ tới chỗ rẽ chung, rồi theo lối chỗ mới
func _ba_duong(tu: String, den: String) -> Array:
	var a: Array = BA_LOI.get(tu, [])
	var b: Array = BA_LOI.get(den, [])
	var k: int = 0
	while k < a.size() - 1 and k < b.size() - 1 and a[k].is_equal_approx(b[k]):
		k += 1
	var d: Array = []
	for i in range(a.size() - 2, k - 1, -1):
		d.append(a[i])
	if k == 0:
		d.append(BA_GIUA)
	for i in range(k, b.size()):
		d.append(b[i])
	return d


func _ba_dat(n: Node3D, cho: String) -> void:
	var tt: Array = BA_TU_THE[cho]
	var dv: Vector3 = _ba_g(tt[0]) - n.global_position
	n.rotation.y = atan2(-dv.x, -dv.z)
	n.set_meta("idle_anim", tt[1])
	_walk_anim(n, false)
	for c in n.find_children("*", "Node", true, false):
		if c.get_script() == NAU_AN:
			c.queue_free()
	if cho == "bep":
		var sks: Array = n.find_children("*", "Skeleton3D", true, false)
		if not sks.is_empty():
			(sks[0] as Skeleton3D).add_child(NAU_AN.new())


func _ba_cua(mo: bool) -> void:
	if bool(nha_ba.get("cua_mo", not mo)) == mo:
		return
	nha_ba["cua_mo"] = mo
	nha_ba.erase("_khoa")
	_cap_nhat_nha_ba(GameState.hour())


## Đi tới một chỗ (đứng dậy trước nếu đang ngồi), xong gọi cb
func _ba_di_toi(den: String, cb: Callable = Callable()) -> void:
	var n: Node3D = nha_ba["ba"]
	var tu: String = str(nha_ba.get("ba_o", "tv"))
	nha_ba["ba_ban"] = true
	nha_ba["ba_den"] = ""
	if den in ["bep", "an"] or tu in ["bep", "an"]:
		nha_ba["cua_bep_mo"] = true          # đi qua cửa bếp: mở cửa
	_cap_nhat_nha_ba(GameState.hour())
	if str(n.get_meta("idle_anim", "dung")) != "dung":
		# đứng dậy khỏi ghế (động tác thật nếu có thư viện Mixamo), rồi mới bước đi
		var t_dd: float = _ba_mot_lan(n, "mx/dung_day")
		if t_dd > 0.0 and tu in BA_NGOI:
			var tw0: Tween = create_tween()       # vừa đứng lên vừa nhích người ra trước ghế
			tw0.tween_interval(0.3)
			tw0.tween_property(n, "global_position", _ba_g(BA_LOI[tu][-2]), minf(1.3, t_dd * 0.6)).set_trans(Tween.TRANS_SINE)
		n.set_meta("idle_anim", "dung")
		if t_dd <= 0.0:
			_walk_anim(n, false)
		await get_tree().create_timer(maxf(0.9, t_dd - 0.25)).timeout
		if not is_instance_valid(n):
			return
	for c in n.find_children("*", "Node", true, false):
		if c.get_script() == NAU_AN:
			c.queue_free()
	var par: Node3D = n.get_parent()
	var pts: Array = []
	for q in _ba_duong(tu, den):
		pts.append(par.to_local(_ba_g(q)))
	var ngoi: bool = den in BA_NGOI
	if ngoi:
		pts.pop_back()          # dừng trước ghế
	while not pts.is_empty() and (pts[0] as Vector3).distance_to(n.position) < 0.05:
		pts.pop_front()         # đang đứng sẵn ở điểm đầu (vừa đứng dậy khỏi ghế)
	_npc_di(n, pts, 1.0, func():
		if not is_instance_valid(n):
			return
		if ngoi:
			# quay mặt về hướng ngồi, lùi nửa bước vào ghế rồi hạ người xuống
			var tt: Array = BA_TU_THE[den]
			var dv: Vector3 = _ba_g(tt[0]) - n.global_position
			var tw: Tween = create_tween()
			tw.tween_property(n, "rotation:y", n.rotation.y + wrapf(atan2(-dv.x, -dv.z) - n.rotation.y, -PI, PI), 0.45)
			if not _ba_mx(n):
				tw.tween_property(n, "global_position", _ba_g(BA_LOI[den][-1]), 0.55)
			await tw.finished
			if not is_instance_valid(n):
				return
			# động tác ngồi xuống thật: chân đứng yên trước ghế, hông hạ dần ra sau lên mặt ghế
			var t_nx: float = _ba_mot_lan(n, "mx/ngoi_xuong")
			if t_nx > 0.0:
				# hông lùi dần về giữa mặt ghế trong lúc hạ người
				var tw2: Tween = create_tween()
				tw2.tween_interval(0.25)
				tw2.tween_property(n, "global_position", _ba_g(BA_LOI[den][-1]), minf(1.3, t_nx * 0.6)).set_trans(Tween.TRANS_SINE)
				await get_tree().create_timer(t_nx - 0.2).timeout
				if not is_instance_valid(n):
					return
		nha_ba["ba_o"] = den
		_ba_dat(n, den)
		nha_ba["ba_den"] = den
		nha_ba["ba_ban"] = false
		_cap_nhat_nha_ba(GameState.hour())
		if cb.is_valid():
			cb.call())


## Bà kéo cửa xếp: đứng ở mép cửa (chỗ tu), nắm tay nắm kéo đi tới chỗ den; mép cửa đi theo tay bà
func _ba_keo_cua(tu: String, den: String, dong: bool, cb: Callable) -> void:
	var n: Node3D = nha_ba["ba"]
	nha_ba["ba_ban"] = true
	var a: Vector3 = BA_LOI[tu][-1]
	var b: Vector3 = BA_LOI[den][-1]
	nha_ba["keo"] = {"x0": a.x, "x1": b.x, "e0": 0.43 if dong else 3.6, "e1": 3.6 if dong else 0.43}
	if _ba_mx(n):
		# nắm tay nắm, mặt hướng về phía cánh cửa, lùi dần kéo cửa theo
		var dv: Vector3 = _ba_g(a) - _ba_g(b)
		n.rotation.y = atan2(-dv.x, -dv.z)
		n.set_meta("idle_anim", "mx/keo")
		_walk_anim(n, false)
		var tw: Tween = create_tween()
		tw.tween_property(n, "global_position", _ba_g(b), absf(b.x - a.x) / 0.5)
		await tw.finished
		if not is_instance_valid(n):
			return
		n.set_meta("idle_anim", "dung")
		_walk_anim(n, false)
		nha_ba.erase("keo")
		nha_ba["xep_rong"] = 3.6 if dong else 0.43
		_ba_cua(not dong)
		nha_ba["ba_o"] = den
		_ba_dat(n, den)
		await get_tree().create_timer(0.5).timeout
		cb.call()
		return
	_npc_di(n, [n.get_parent().to_local(_ba_g(b))], 0.55, func():
		nha_ba.erase("keo")
		nha_ba["xep_rong"] = 3.6 if dong else 0.43
		_ba_cua(not dong)
		nha_ba["ba_o"] = den
		if is_instance_valid(n):
			_ba_dat(n, den)
		await get_tree().create_timer(0.5).timeout
		cb.call())


## Mỗi khung hình: bề rộng cửa xếp theo tay bà (đang kéo) hoặc theo trạng thái cửa
func _cap_nhat_cua_xep_keo(delta: float) -> void:
	var xep = nha_ba.get("xep", null)
	if xep == null:
		return
	var rong: float = float(nha_ba.get("xep_rong", 0.43))
	var k = nha_ba.get("keo", null)
	var b = nha_ba.get("ba", null)
	if k != null and b != null and is_instance_valid(b):
		var bx: float = (nha_ba["node"] as Node3D).to_local((b as Node3D).global_position).x
		var t: float = clampf((bx - float(k["x0"])) / (float(k["x1"]) - float(k["x0"])), 0.0, 1.0)
		rong = lerpf(float(k["e0"]), float(k["e1"]), t)
	else:
		rong = move_toward(rong, 0.43 if bool(nha_ba.get("cua_mo", true)) else 3.6, delta * 3.0)
	nha_ba["xep_rong"] = rong
	(xep as Node3D).scale.x = rong / 3.6


## Bà có thư viện động tác Mixamo (đi kiểu người già, ngồi xuống / đứng dậy, kéo cửa)?
func _ba_mx(n: Node3D) -> bool:
	return n.has_meta("anim_map")


## Chạy một động tác một lần (mx/...), trả về thời lượng (0 nếu không có)
func _ba_mot_lan(n: Node3D, ten: String) -> float:
	if not n.has_meta("npc"):
		return 0.0
	var o: Node3D = n.get_meta("npc")
	if not is_instance_valid(o) or not o.has_meta("anim"):
		return 0.0
	var ap: AnimationPlayer = o.get_meta("anim")
	if not ap.has_animation(ten):
		return 0.0
	ap.speed_scale = 1.0
	ap.play(ten, 0.3)
	return ap.get_animation(ten).length


func _ba_tao(cho: String) -> Node3D:
	var c: Dictionary = _cu_dan_by_id.get("nam", {})
	if c.is_empty():
		return null
	var pos: Vector3 = _ba_g(BA_LOI[cho][-1])
	var n: StaticBody3D = _make_cu_dan(pos, c)
	var npc_o = n.get_meta("npc") if n.has_meta("npc") else null
	if npc_o != null and (npc_o as Node3D).has_meta("anim") and (npc_o.get_meta("anim") as AnimationPlayer).has_animation("mx/di_gia"):
		n.set_meta("anim_map", {"di_bo": "mx/di", "di_bo_goc": "mx/di", "dung": "mx/dung", "ngoi_yen": "mx/ngoi"})
	n.global_position = pos
	n.set_meta("in_group", false)
	n.set_meta("don_vi", "o_nha:" + cho)
	nha_ba["ba"] = n
	nha_ba["ba_o"] = cho
	_ba_dat(n, cho)
	return n


func _ba_huy() -> void:
	var n = nha_ba.get("ba", null)
	if n != null and is_instance_valid(n):
		(n as Node).queue_free()
	nha_ba.erase("ba")
	nha_ba["ba_den"] = ""
	nha_ba["ba_ban"] = false


## Mỗi khung hình: so chỗ bà đang ở với lịch, cho bà tự đi tới (không hiện / biến mất trước mắt người chơi)
func _ba_nam_dieu_khien() -> void:
	if nha_ba.is_empty() or _cu_dan_by_id.is_empty():
		return
	var muon: String = _ba_lich_cho()
	var n = nha_ba.get("ba", null)
	var co: bool = n != null and is_instance_valid(n)
	if not bool(nha_ba.get("ba_khoi", false)):
		# lần dựng đầu (vào game / nạp màn): đặt ngay đúng chỗ, cửa theo lịch
		nha_ba["ba_khoi"] = true
		_ba_ra_pho = muon == "ra_pho"
		nha_ba["cua_mo"] = muon != "ra_pho" and muon != "ngu"
		if nha_ba["cua_mo"]:
			_ba_tao(muon)
			nha_ba["ba_den"] = muon
		nha_ba.erase("_khoa")
		return
	if co and bool(nha_ba.get("ba_ban", false)):
		return
	if muon == "ngu" or muon == "ra_pho":
		if not co:
			if muon == "ngu":
				_ba_ra_pho = false
			return
		var ra: bool = muon == "ra_pho"
		# ra phố: bước ra ngoài rồi kéo cửa sau lưng; đi ngủ: kéo cửa từ trong rồi lên gác
		var dau: String = "keo_ngoai_trai" if ra else "keo_trong_trai"
		_ba_di_toi(dau, func():
			_ba_keo_cua(dau, "keo_ngoai_phai" if ra else "keo_trong_phai", true, func():
				if ra:
					_ba_huy()
					_ba_ra_pho = true
					return
				_ba_di_toi("gac", func(): _ba_huy())))
		return
	# bà cần ở trong nhà / trước cửa
	if not co:
		if _ba_ra_pho:
			# đi phố về: đợi bóng đi bộ của bà khuất hẳn rồi bà mới xuất hiện ở bậc cửa (chỗ người chơi không nhìn)
			for wk in walkers:
				if str(wk.get("id", "")) == "nam":
					return
			if _thay_duoc(_ba_g(BA_LOI["keo_ngoai_phai"][-1]), 30.0):
				return
			_ba_ra_pho = false
			var b: Node3D = _ba_tao("keo_ngoai_phai")
			if b == null:
				return
			_ba_keo_cua("keo_ngoai_phai", "keo_ngoai_trai", false, func(): _ba_di_toi(muon))
			return
		# sáng dậy: từ trên gác đi xuống, ra kéo cửa xếp mở rồi mới đi nấu
		var b2: Node3D = _ba_tao("gac")
		if b2 == null:
			return
		_ba_di_toi("keo_trong_phai", func():
			_ba_keo_cua("keo_trong_phai", "keo_trong_trai", false, func(): _ba_di_toi(muon)))
		return
	if str(nha_ba.get("ba_o", "")) != muon:
		_ba_di_toi(muon)


## Người bán hàng: đứng cạnh hàng / cửa quán, quay mặt ra đường.
func _spawn_ban_hang(c: Dictionary, noi: String, khuat: bool = false) -> void:
	var p: Vector3
	var yaw: float = 0.0
	if noi == "tra_da":
		p = _m(255, 240) + Vector3(-1.3, 0, 0.9)
		yaw = PI * 0.75
	elif door_spots.has(noi):
		var sp: Dictionary = door_spots[noi]
		yaw = float(sp["yaw"])
		var f: Vector3 = Vector3(-sin(yaw), 0, -cos(yaw))
		var side: Vector3 = Vector3(f.z, 0, -f.x)
		p = Vector3(sp["pos"].x, 0.0, sp["pos"].z) + (f * 0.2 + side * 0.5 if noi == "nha_chu_tro" else f * 0.6 + side * 1.7)
	else:
		p = _cho_dung_quanh(noi, 0.6)
	if khuat and _thay_duoc(p):
		return   # đợi người chơi nhìn đi chỗ khác mới bày hàng
	var n: StaticBody3D = _make_cu_dan(p, c)
	n.rotation.y = yaw
	n.set_meta("don_vi", "ban:" + noi)
	n.set_meta("in_group", false)
	n.set_meta("khong_o", true)   # đứng dưới mái hiên quán
	n.set_meta("idle_anim", "dung")
	_walk_anim(n, false)
	groups.append([n])


## Tạo một người (StaticBody để nhìn vào và bấm E nói chuyện được)
func _make_npc(pos: Vector3) -> StaticBody3D:
	var rng: RandomNumberGenerator = GameState.rng
	var b: StaticBody3D = StaticBody3D.new()
	b.position = pos
	if absf(pos.y) < 0.001:
		b.position = _tranh_xe(b.position)
		b.position.y = _cao_dat(b.position)   # đứng trên lòng đường / dốc: chân chạm mặt đất
	var role0: String = str(NPC_ROLES[rng.randi_range(0, NPC_ROLES.size() - 1)])
	var hat: bool = role0 in ["bán xôi", "bà nội trợ", "công nhân"] and rng.randf() < 0.7
	var female: bool = role0 in ["bán xôi", "bà nội trợ"] or (role0 != "xe ôm" and rng.randf() < 0.45)
	var pool: Array = PHO_NU if female else PHO_NAM
	var model: String = str(pool[rng.randi_range(0, pool.size() - 1)])
	if ResourceLoader.exists(NGUOI + model + ".glb"):
		street_items.add_child(b)
		var ai: int = rng.randi_range(0, AO_PHO.size() - 1)
		var qi: int = rng.randi_range(0, QUAN_PHO.size() - 1)
		var q = QUAN_PHO[qi]
		var tp: Dictionary = {"ao": [AO_PHO[ai], 0.12], "quan": (q if q is Vector3 else [q, 0.3])}
		_gan_nguoi(b, model, 0.0, "dung", tp, "%s_%d_%d" % [model, ai, qi])
		street_items.remove_child(b)
	else:
		var parts: Dictionary = town.humanoid(b, {"rng": rng, "hat": hat, "female": female})
		b.set_meta("parts", parts)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: CapsuleShape3D = CapsuleShape3D.new()
	sh.radius = 0.26
	sh.height = 1.6
	cs.shape = sh
	cs.position = Vector3(0, 0.8, 0)
	b.add_child(cs)
	var names: Array = NPC_NAMES_F if female else NPC_NAMES_M
	var nm: String = str(names[rng.randi_range(0, names.size() - 1)])
	var role: String = role0
	b.set_meta("npc_name", nm)
	b.set_meta("npc_role", role)
	_mark(b, "npc", "Nói chuyện với %s (%s)" % [nm, role])
	street_items.add_child(b)
	return b


func _corr_world(i: int) -> Array:
	var r: Array = CORRIDORS[i]
	var a: Vector3 = _m(float(r[0]), float(r[1]))
	var b: Vector3 = _m(float(r[2]), float(r[3]))
	return [a.x, a.z, b.x, b.z]


func _corr_of(p: Vector3) -> int:
	for i in CORRIDORS.size():
		var w: Array = _corr_world(i)
		if p.x >= w[0] and p.x <= w[2] and p.z >= w[1] and p.z <= w[3]:
			return i
	return 0


func _rand_in_corr(i: int) -> Vector3:
	var w: Array = _corr_world(i)
	var p: Vector3 = Vector3(GameState.rng.randf_range(w[0] + 0.6, w[2] - 0.6), 0.0, GameState.rng.randf_range(w[1] + 0.6, w[3] - 0.6))
	p.y = _cao_dat(p)
	return p


## Điểm ngẫu nhiên trong phần giao nhau của hai ô đi lại
func _overlap_point(a: int, b: int) -> Vector3:
	var wa: Array = _corr_world(a)
	var wb: Array = _corr_world(b)
	var x0: float = maxf(wa[0], wb[0]) + 0.8
	var z0: float = maxf(wa[1], wb[1]) + 0.8
	var x1: float = minf(wa[2], wb[2]) - 0.8
	var z1: float = minf(wa[3], wb[3]) - 0.8
	return Vector3(GameState.rng.randf_range(x0, maxf(x0, x1)), 0.0, GameState.rng.randf_range(z0, maxf(z0, z1)))


## Đường đi từ p đến d, chỉ đi thẳng trong từng ô (không xuyên nhà): tìm chuỗi ô nối nhau (BFS),
## mỗi lần sang ô kế thì đi qua một điểm trong phần giao nhau của hai ô.
func _plan_path(p: Vector3, d: Vector3) -> Array:
	var ci: int = _corr_of(p)
	var cj: int = _corr_of(d)
	if ci == cj:
		return [d]
	var prev: Dictionary = {ci: -1}
	var q: Array = [ci]
	while not q.is_empty():
		var c: int = q.pop_front()
		if c == cj:
			break
		for k in CORRIDORS.size():
			if not prev.has(k) and _corr_overlap(c, k):
				prev[k] = c
				q.append(k)
	if not prev.has(cj):
		return [d]
	var chain: Array = []
	var cur: int = cj
	while cur != -1:
		chain.push_front(cur)
		cur = prev[cur]
	var out: Array = []
	for i in range(1, chain.size()):
		out.append(_overlap_point(chain[i - 1], chain[i]))
	out.append(d)
	return out


func _corr_overlap(a: int, b: int) -> bool:
	if a == b:
		return false
	var ra: Array = CORRIDORS[a]
	var rb: Array = CORRIDORS[b]
	return minf(ra[2], rb[2]) - maxf(ra[0], rb[0]) > 20.0 and minf(ra[3], rb[3]) - maxf(ra[1], rb[1]) > 20.0


## Chọn điểm đến mới: 25% vào quán ăn / tiệm vàng, còn lại đi dạo
func _walker_new_goal(wk: Dictionary) -> void:
	var n: Node3D = wk["node"]
	var rng: RandomNumberGenerator = GameState.rng
	var shop: String = ""
	var c: Dictionary = _cu_dan_by_id.get(str(wk.get("id", "")), {})
	var thich: Array = c.get("hay_den", ["food", "jewelry_shop"])
	if wk.has("roi_di"):
		thich = []
	if not thich.is_empty() and rng.randf() < 0.35:
		shop = str(thich[rng.randi_range(0, thich.size() - 1)])
	if str(wk.get("id", "")) == "nam":
		# bà Năm: hết giờ đi thì về thẳng nhà, vào cửa; đi siêu thị thì vào siêu thị
		var lb: Array = _lich_ba_nam()
		if wk.has("roi_di") and door_spots.has("nha_chu_tro"):
			shop = "nha_chu_tro"
		elif lb.size() == 2 and lb[1] == "sieu_thi" and door_spots.has("sieu_thi"):
			shop = "sieu_thi"
	var dest: Vector3
	if shop == "tra_da":
		dest = _m(255, 240) + Vector3(rng.randf_range(-2.0, 2.0), 0, rng.randf_range(1.6, 2.6))
		shop = ""
	elif shop != "" and door_spots.has(shop):
		dest = door_spots[shop]["pos"]
		dest.y = 0.0
	else:
		dest = _rand_in_corr(rng.randi_range(0, CORRIDORS.size() - 1))
	wk["path"] = _plan_path(n.position, dest)
	wk["shop"] = shop


func _spawn_walker() -> Dictionary:
	var n: StaticBody3D = _make_npc(_rand_in_corr(GameState.rng.randi_range(0, CORRIDORS.size() - 1)))
	var wk: Dictionary = {"node": n, "path": [], "shop": "", "wait": GameState.rng.randf_range(0.0, 3.0), "speed": GameState.rng.randf_range(1.0, 1.5)}
	_walker_new_goal(wk)
	return wk


## Nhóm 2-3 người đứng nói chuyện trên vỉa hè
func _spawn_group() -> void:
	var rng: RandomNumberGenerator = GameState.rng
	var cnt: int = rng.randi_range(2, 3)
	# chọn chỗ đứng đủ xa tường nhà, cửa nhà, gốc cây (trước đây có người đứng lọt vào tường)
	var center: Vector3 = _random_sidewalk_pos()
	for _try in 40:
		if _cho_trong(center, 0.75 + 0.55):
			break
		center = _random_sidewalk_pos()
	var members: Array = []
	for i in cnt:
		var ang: float = TAU * float(i) / float(cnt) + rng.randf() * 0.4
		var p: Vector3 = center + Vector3(cos(ang), 0, sin(ang)) * 0.75
		var n: StaticBody3D = _make_npc(p)
		var to_c: Vector3 = center - p
		n.rotation.y = atan2(-to_c.x, -to_c.z)
		n.set_meta("in_group", true)
		n.set_meta("idle_anim", "dung_noi" if i == 0 else "dung")   # một người đang kể, những người khác nghe
		_walk_anim(n, false)
		members.append(n)
	groups.append(members)


## Đẩy điểm p (người đứng / đi, bán kính ~0,3 m) ra khỏi chỗ xe máy đang dựng (hộp 0,64 x 1,9 m quanh xe).
func _tranh_xe(p: Vector3) -> Vector3:
	for xe in xe_may:
		var n: Node3D = xe
		if not is_instance_valid(n):
			continue
		var l: Vector3 = n.global_transform.affine_inverse() * p
		var hx: float = 0.32 + 0.3
		var hz: float = 0.95 + 0.3
		if absf(l.x) >= hx or absf(l.z) >= hz:
			continue
		# ra phía gần nhất
		if hx - absf(l.x) < hz - absf(l.z):
			l.x = signf(l.x if l.x != 0.0 else 1.0) * hx
		else:
			l.z = signf(l.z if l.z != 0.0 else 1.0) * hz
		var y: float = p.y
		p = n.global_transform * l
		p.y = y
	return p


## Điểm p (mặt đất) có cách mọi khối nhà ít nhất r mét, không chắn cửa nhà, gốc cây và xe máy không.
func _cho_trong(p: Vector3, r: float) -> bool:
	for xe in xe_may:
		if is_instance_valid(xe) and _flat_dist(p, (xe as Node3D).global_position) < r + 1.1:
			return false
	for b in BUILDINGS:
		var rr: Array = b["r"]
		var a: Vector3 = _m(rr[0], rr[1])
		var c: Vector3 = _m(rr[2], rr[3])
		if p.x > a.x - r and p.x < c.x + r and p.z > a.z - r and p.z < c.z + r:
			return false
	for k in door_spots.keys():
		if _flat_dist(p, door_spots[k]["pos"]) < 2.0:
			return false
	for t in TREE_PIXELS:
		if _flat_dist(p, _m(t[0], t[1])) < r + 0.4:
			return false
	return true


## Trời mưa: người ngoài phố (đi bộ, đứng nói chuyện, trấn lột) giương ô. Mỗi người một ngưỡng mưa riêng
## (mưa lắc rắc chỉ vài người mở ô, mưa to thì ai cũng che) và mở / gập ô lệch nhau một chút.
func _cap_nhat_o() -> void:
	if tt == null:
		return
	var mua: float = float(tt.troi.get("mua", 0.0))
	var ds: Array = []
	for wk in walkers:
		ds.append(wk["node"])
	for g in groups:
		ds.append_array(g)
	for rb in robbers:
		ds.append(rb["node"])
	for n in ds:
		if not is_instance_valid(n) or not (n as Node3D).has_meta("npc"):
			continue
		var nn: Node3D = n
		var bo: SkeletonModifier3D = nn.get_meta("o_mod") if nn.has_meta("o_mod") else null
		if bo == null:
			if mua <= 0.0 or nn.has_meta("khong_o") or bool(nn.get_meta("ngoi", false)):
				continue
			bo = _gan_o(nn)
			if bo == null:
				nn.set_meta("khong_o", true)
				continue
		bo.bat = mua > float(nn.get_meta("nguong_o", 0.1))


func _gan_o(n: Node3D) -> SkeletonModifier3D:
	var outer: Node3D = n.get_meta("npc")
	if not is_instance_valid(outer):
		return null
	var sks: Array = outer.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return null
	var h: int = absi(hash(str(n.get_meta("cu_dan", n.get_instance_id()))))
	var bo: SkeletonModifier3D = NPC_O.new()
	bo.toc_do = 0.7 + float(h % 7) * 0.08
	(sks[0] as Skeleton3D).add_child(bo)
	var o: Node3D = NPC_O.tao_o(h % 8)
	outer.add_child(o)
	bo.o = o
	bo.tan = o.get_node("Tan")
	n.set_meta("o_mod", bo)
	n.set_meta("nguong_o", 0.04 + float((h / 8) % 10) * 0.025)
	return bo


func _clear_groups() -> void:
	for g in groups:
		for n in g:
			(n as Node).queue_free()
	groups.clear()


## Trấn lột: lảng vảng trên mặt đường sau 23:00
func _spawn_robber() -> Dictionary:
	var r: Array = ROADS[GameState.rng.randi_range(0, ROADS.size() - 1)]
	var n: Node3D = _person_mesh(Color(0.12, 0.1, 0.1), "Trấn lột")
	n.position = _rand_in_rect(r, 10.0)
	return {"node": n, "rect": r, "target": _rand_in_rect(r, 10.0), "robbed": false, "speed": 2.0}


func _clear_robbers() -> void:
	for rb in robbers:
		(rb["node"] as Node).queue_free()
	robbers.clear()


func _move_walkers(delta: float) -> void:
	# hết giờ ra phố: đi tiếp cho tới khi khuất tầm nhìn / đủ xa rồi mới biến mất
	for i in range(walkers.size() - 1, -1, -1):
		var w0: Dictionary = walkers[i]
		if not w0.has("roi_di"):
			continue
		var n0: Node3D = w0["node"]
		if not _thay_duoc(n0.global_position):
			n0.queue_free()
			walkers.remove_at(i)
	for wk in walkers:
		var n: StaticBody3D = wk["node"]
		if hud.menu_open and is_instance_valid(_dang_noi_voi) and n == _dang_noi_voi:
			wk["noi_chuyen"] = maxf(float(wk.get("noi_chuyen", 0.0)), 1.5)   # thoại chưa xong thì còn đứng nói
		if float(wk.get("noi_chuyen", 0.0)) > 0.0:
			wk["noi_chuyen"] = float(wk["noi_chuyen"]) - delta   # đang dừng lại nói chuyện với mình
			_walk_anim(n, false)
			continue
		if float(wk["wait"]) > 0.0:
			wk["wait"] = float(wk["wait"]) - delta
			_walk_anim(n, false)
			if float(wk["wait"]) <= 0.0 and not n.visible:
				_set_active(n, true)  # đi ra khỏi quán
			continue
		var path: Array = wk["path"]
		if path.is_empty():
			if str(wk["shop"]) == "nha_chu_tro" and wk.has("roi_di"):
				_set_active(n, false)  # bà về tới nhà, vào trong (lịch ở nhà sẽ dựng bà trong nhà)
				wk["wait"] = 9999.0
				continue
			if str(wk["shop"]) != "":
				_set_active(n, false)  # vào quán ăn / tiệm vàng một lúc
				wk["wait"] = GameState.rng.randf_range(15.0, 40.0)
				wk["shop"] = ""
			else:
				wk["wait"] = GameState.rng.randf_range(0.5, 4.0)
			_walker_new_goal(wk)
			continue
		var tgt: Vector3 = path[0]
		var dir: Vector3 = tgt - n.position
		dir.y = 0.0
		if dir.length() < 0.3:
			path.pop_front()
			continue
		var buoc: Vector3 = _buoc_ne(n, wk, dir, float(wk["speed"]) * delta)
		if buoc == Vector3.ZERO:
			# phía trước kín (người chắn ngang, góc hẹp): đứng chờ, không chen lấn; chờ lâu thì đổi đường
			wk["vuong_xe"] = float(wk.get("vuong_xe", 0.0)) + delta
			_walk_anim(n, false)
			if float(wk["vuong_xe"]) > 2.5:
				wk["vuong_xe"] = 0.0
				wk["wait"] = GameState.rng.randf_range(0.3, 1.0)
				_walker_new_goal(wk)
			continue
		n.position += buoc
		n.position.y = move_toward(n.position.y, _cao_dat(n.position), delta * 1.4)   # bước lên / xuống dốc vỉa hè
		# đang lách quanh vật cản mà điểm đến lại nằm sát / sau vật đó: bỏ qua điểm ấy đi tiếp
		if buoc.normalized().dot(dir.normalized()) < 0.7:
			wk["vuong_xe"] = float(wk.get("vuong_xe", 0.0)) + delta
			if dir.length() < 1.2:
				path.pop_front()
			if float(wk["vuong_xe"]) > 4.0:
				wk["vuong_xe"] = 0.0
				_walker_new_goal(wk)
		else:
			wk["vuong_xe"] = 0.0
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-buoc.x, -buoc.z), minf(1.0, delta * 8.0))
		wk["phase"] = float(wk.get("phase", 0.0)) + delta * float(wk["speed"]) * 5.0
		_walk_anim(n, true, float(wk["speed"]), float(wk["phase"]))
	for rb in robbers:
		var rn: Node3D = rb["node"]
		var d2: Vector3 = rb["target"] - rn.position
		if d2.length() < 0.5:
			rb["target"] = _rand_in_rect(rb["rect"], 10.0)
			continue
		d2.y = 0.0
		var bb: Vector3 = _buoc_ne(rn, rb, d2, float(rb["speed"]) * delta)
		if bb == Vector3.ZERO:
			rb["target"] = _rand_in_rect(rb["rect"], 10.0)
			continue
		rn.position += bb
		rn.position.y = move_toward(rn.position.y, _cao_dat(rn.position), delta * 1.4)
		rn.rotation.y = atan2(-d2.x, -d2.z)
		rb["phase"] = float(rb.get("phase", 0.0)) + delta * 9.0
		_walk_anim(rn, true, float(rb["speed"]), float(rb["phase"]))


## Né vật cản cho người đi bộ (NPC là StaticBody3D, dời vị trí trực tiếp — nếu lấn vào nhân vật chính thì
## CharacterBody bị vật lý đẩy bật ra). Dò bằng chính khối va chạm của người (con nhộng 0,26 m) nhấc khỏi mặt
## đất 0,35 m để không vướng bó vỉa: thử thẳng hướng đi rồi lệch dần ±25°.. ±110°, ưu tiên phía đã chọn lần
## trước để khỏi lắc qua lắc lại. Né được mọi thứ có va chạm: nhân vật chính, người khác, xe máy, cây, cột
## điện, biển quảng cáo, bàn ghế quán. Trả về bước di chuyển, hoặc ZERO nếu phía trước kín hết.
var _q_ne: PhysicsShapeQueryParameters3D = null
const NE_GOC: Array = [0.0, 0.44, 0.87, 1.31, 1.92]
func _buoc_ne(n: Node3D, wk: Dictionary, dir: Vector3, buoc: float) -> Vector3:
	var d: Vector3 = Vector3(dir.x, 0, dir.z).normalized()
	if _q_ne == null:
		_q_ne = PhysicsShapeQueryParameters3D.new()
		var cap: CapsuleShape3D = CapsuleShape3D.new()
		cap.radius = 0.27
		cap.height = 1.25
		_q_ne.shape = cap
		_q_ne.collide_with_areas = false
	_q_ne.exclude = [(n as CollisionObject3D).get_rid()] if n is CollisionObject3D else []
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ben: float = float(wk.get("ben_ne", 1.0 if GameState.rng.randf() < 0.5 else -1.0))
	var tam: float = 0.35 + 0.625   # tâm con nhộng: đáy cách chân 0,35 m
	# đang đứng lọt sẵn trong vật tĩnh (xuất hiện đè lên cột, xe vừa dựng...): cứ đi thẳng ra, không thì kẹt mãi.
	# Riêng khi chạm nhân vật chính thì không: người chơi tự bước vào mình, mình đứng yên chờ
	_q_ne.transform = Transform3D(Basis(), n.global_position + Vector3(0, tam, 0))
	var dang_cham: Array = space.intersect_shape(_q_ne, 4)
	for hit in dang_cham:
		if hit["collider"] == player:
			dang_cham = []
			break
	if not dang_cham.is_empty():
		return d * buoc
	for i in NE_GOC.size():
		for s in ([1.0] if i == 0 else [ben, -ben]):
			var h: Vector3 = d.rotated(Vector3.UP, float(NE_GOC[i]) * s)
			# nhìn trước 0,55 m: thấy vật cản từ xa để lượn mềm, rồi kiểm tra cả chỗ đặt chân thật
			_q_ne.transform = Transform3D(Basis(), n.global_position + h * 0.55 + Vector3(0, tam, 0))
			if not space.intersect_shape(_q_ne, 1).is_empty():
				continue
			_q_ne.transform = Transform3D(Basis(), n.global_position + h * buoc + Vector3(0, tam, 0))
			if not space.intersect_shape(_q_ne, 1).is_empty():
				continue
			if i > 0:
				wk["ben_ne"] = s
			elif float(wk.get("vuong_xe", 0.0)) <= 0.0:
				wk.erase("ben_ne")
			return h * buoc * (1.0 if i < 3 else 0.6)   # lách gắt thì bước chậm lại
	return Vector3.ZERO


## Trong tầm 3 m của trấn lột thì bị trấn 5% tiền mặt (mỗi tên một lần mỗi đêm)
func _check_robbers() -> void:
	if in_room or hud.menu_open:
		return
	for rb in robbers:
		if bool(rb["robbed"]):
			continue
		if _flat_dist(player.global_position, (rb["node"] as Node3D).position) < 3.0:
			rb["robbed"] = true
			var amt: int = GameState.rob()
			_show_result("Bị trấn lột!", "Một gã từ trong bóng tối chặn đường, dí sát vào người bạn: \"Có bao nhiêu đưa đây.\"\nBạn mất %s (5%% tiền mặt).\n\nĐường khuya nguy hiểm, nên về nhà trước 23:00." % GameState.fmt_money(amt), [])
			return


# ====================================================================== cốt truyện theo ngày

func _story_once(key: String) -> bool:
	if GameState.flags.has(key):
		return false
	GameState.flags[key] = true
	return true


## Các cảnh cố định theo ngày (theo sheet xương sống). Trả về true nếu đã mở một cảnh.
func _story_poll() -> bool:
	var g = GameState
	var d: int = g.day
	var m: float = g.minutes
	if g.MILESTONES.has(d) and d < g.TOTAL_DAYS and m >= float(g.COLLECT_HOUR * 60) and _story_once("collect_%d" % d):
		_collect_start()
		return true
	if m < float(7 * 60):
		return false
	if d == 32 and _story_once("story_32"):
		_say("Tin nhắn từ chú Tư ve chai", "Cháu ơi, chú mới về được ít \"đồ nghề đặc biệt\", cái loại mở được ổ khóa ấy. Cần thì qua chỗ chú. (Chú Tư giờ có bán lockpick.)", _noop, "day32_hint")
		return true
	if d == 36 and _story_once("story_36"):
		_say("Tin trong xóm", "Loa phường thông báo: ngày mai cả khu phố đi lễ hội ở nhà văn hóa, mời bà con tham gia. Nghe nói bảo vệ công trường bỏ hoang cũng đi, ngày mai cổng không có ai canh...", _noop, "day36_news")
		return true
	if d == 37 and _story_once("story_37"):
		_say("Tôi (nghĩ thầm)", "Hôm nay cả xóm đi lễ hội, cổng công trường không có ai gác. Bên trong chắc vẫn còn tay bảo vệ đi tuần... Nếu có lockpick thì đây là cơ hội.", _noop, "day37_think")
		return true
	if d == 46 and m >= float(9 * 60) and _story_once("story_46"):
		_ai_offer()
		return true
	if d == 56 and _story_once("story_56"):
		_say("Nhắc nhở", "Chỉ còn 4 ngày nữa là hết hạn. Bạn còn nợ %s. Hết ngày 60 phải trả đủ." % g.fmt_money(g.remaining_debt()), _noop, "")
		return true
	return false


# --- ngày 13 / 40 / 50: chủ nợ đến nhà thu tiền lúc 20:00

func _collect_start() -> void:
	game_live = false
	var need: int = int(GameState.MILESTONES[GameState.day]) - GameState.paid
	var t: String = "Điện thoại rung. Giọng chủ nợ: \"Tao đang đứng trước cửa nhà mày. Hôm nay là ngày đóng %s đấy.\"" % GameState.fmt_money(maxi(0, need))
	hud.show_menu("Chủ nợ gọi", t, [{"label": "Về nhà ra mở cửa", "cb": func(): hud.transition(_collect_door, 0.8)}], t, "")


func _collect_door() -> void:
	var spot: Dictionary = door_spots["door_old" if not GameState.new_house else "door_new"]
	if not cua_tro.is_empty() and not GameState.new_house:
		cua_tro["mo"] = true
	var yaw: float = float(spot["yaw"])
	player.teleport(spot["pos"], yaw)
	player.set_pitch(0.02)
	_chu_no_doi_dien()
	in_room = false
	var g = GameState
	var r: Dictionary = g.creditor_collect()
	var t: String = ""
	if int(r["need"]) <= 0:
		t = "Chủ nợ liếc sổ: \"Mày đóng đủ trước rồi. Được, biết điều đấy.\" Hắn bỏ đi."
	elif int(r["short"]) <= 0:
		t = "Bạn đưa %s. Chủ nợ đếm tiền, gật gù: \"Được, mày biết điều đấy. Lần sau cũng vậy nhé.\"" % g.fmt_money(int(r["paid"]))
	else:
		t = "Bạn chỉ đưa được %s, còn thiếu %s.\nChủ nợ hất hàm, đàn em xông vào nhà đập phá góc stream. Máy tính, đèn, mic vỡ tung tóe. Vợ đứng nép ở góc, run bần bật." % [g.fmt_money(int(r["paid"])), g.fmt_money(int(r["short"]))]
		if g.flags.has("creditor_rude"):
			t += "\n\nChủ nợ cười khẩy: \"Còn nhớ hôm trước mày bảo tao biến mẹ về không? Tao bảo rồi, nhớ đấy.\" Lần này chúng đập nát hơn."
		t += "\n\nPhải mang ra cửa hàng đồ máy tính sửa (%s) mới stream tiếp được." % g.fmt_money(g.repair_cost())
	hud.show_menu("Chủ nợ đến thu tiền · Ngày %d" % g.day, t, [{"label": "Tiếp tục", "cb": _collect_end}], t, "")


func _collect_end() -> void:
	creditor_npc.visible = false
	game_live = true


# --- ngày 19: vợ không ngủ được vì đèn stream

func _day19_2() -> void:
	_say("Tôi", "Ừ... anh xin lỗi. Để anh tính. Đầu ngõ có căn nhà cho thuê rộng hơn, anh sẽ cố thuê bằng được.", _day19_3, "day19_02")


func _day19_3() -> void:
	var g = GameState
	_say("MỤC TIÊU MỚI", "Thuê căn NHÀ CHO THUÊ (màu vàng, giữa khu phố) trước khi hết ngày %d. Tiền cọc %s.\nNếu không, vợ sẽ không chịu được nữa." % [g.NEW_HOUSE_DEADLINE, g.fmt_money(g.NEW_HOUSE_DEPOSIT)], _noop, "")
	hud.set_objective("Thuê nhà mới trước hết ngày %d (cọc %s)" % [g.NEW_HOUSE_DEADLINE, g.fmt_money(g.NEW_HOUSE_DEPOSIT)])


# --- ngày 31: gặp lại Linh ở quán ăn

func _linh_scene() -> void:
	if not _story_once("story_31"):
		return
	_say("Linh", "Ơ, anh! Lâu lắm mới gặp. Em ra đây ăn trưa... Từ hôm anh nghỉ, công ty dùng AI loạn hết cả lên, giờ đến lượt em cũng sắp bị cắt rồi.", _linh_2, "day31_01")


func _linh_2() -> void:
	_say("Linh", "À mà anh ở xóm này đúng không? Người ta đồn cái công trường bỏ hoang ấy, ông chủ thầu ôm tiền bỏ trốn, còn giấu cả đống đồ trong đó. Có cuộn dây đồng to lắm, bán phải chục triệu.", _linh_3, "day31_02")


func _linh_3() -> void:
	if is_instance_valid(linh_npc):
		_set_active(linh_npc, false)
	_say("Tôi (nghĩ thầm)", "Cuộn dây đồng chục triệu... Nhưng công trường lúc nào cũng có bảo vệ.", _noop, "day31_03")


# --- ngày 46: công ty cũ muốn mua giọng nói và khuôn mặt

func _ai_offer() -> void:
	game_live = false
	var t: String = "Một người đàn ông mặc vest gõ cửa, đưa danh thiếp của chính công ty cũ của bạn.\n\n\"Chúng tôi đang làm streamer AI. Kênh của anh có chất riêng. Công ty muốn mua bản quyền giọng nói và khuôn mặt của anh: %s, trả ngay hôm nay. Từ nay AI sẽ live thay anh.\"" % GameState.fmt_money(GameState.AI_DEAL_MONEY)
	hud.show_menu("Người từ công ty cũ", t, [
		{"label": "Bán (nhận %s, người xem và thu nhập stream giảm một nửa đến hết game)" % GameState.fmt_money(GameState.AI_DEAL_MONEY), "cb": _ai_sell},
		{"label": "Từ chối", "cb": _ai_refuse}], "Công ty muốn mua bản quyền giọng nói và khuôn mặt của anh.", "day46_offer")


func _ai_sell() -> void:
	GameState.ai_deal(true)
	_say("Tôi (nghĩ thầm)", "Hai mươi triệu. Món nợ nhẹ đi một chút. Còn mình... từ giờ là ai?", _resume_play, "day46_sell")


func _ai_refuse() -> void:
	GameState.ai_deal(false)
	_say("Tôi", "Cảm ơn, nhưng tôi không bán chính mình. Bị AI cướp việc một lần là đủ rồi.", _resume_play, "day46_refuse")


# ====================================================================== công trường: lén lút

func _in_site(p: Vector3) -> bool:
	return absf(p.x - site_c.x) < site_w / 2.0 and absf(p.z - site_c.z) < site_d / 2.0


func _update_site(delta: float) -> void:
	var g = GameState
	var guard_gate: bool = g.day < g.SITE_DAY
	_set_active(gate_guard, guard_gate)
	var free_site: bool = g.flags.has("site_free")
	var patrolling: bool = (not guard_gate) and not free_site
	patrol_guard.visible = patrolling
	_set_active(coil_node, patrolling and not g.has_item("copper_coil"))
	for p in site_digs:
		_set_active(p, free_site)
	if not patrolling:
		return
	# đi tuần
	var tgt: Vector3 = patrol_pts[patrol_i]
	var dir: Vector3 = tgt - patrol_guard.position
	dir.y = 0.0
	if dir.length() < 0.4:
		patrol_i = (patrol_i + 1) % patrol_pts.size()
	else:
		patrol_guard.position += dir.normalized() * 1.6 * delta
		patrol_phase += delta * 8.0
		_walk_anim(patrol_guard, true, 1.6, patrol_phase)
		var want: float = atan2(-dir.x, -dir.z)
		patrol_guard.rotation.y = lerp_angle(patrol_guard.rotation.y, want, minf(1.0, delta * 4.0))
	# phát hiện
	var pp: Vector3 = player.global_position
	if in_room or not _in_site(pp):
		detect = maxf(0.0, detect - delta)
		if g.has_item("copper_coil") and not in_room and not _in_site(pp) and _flat_dist(pp, site_c) < site_d:
			_site_escaped()
		return
	var to_p: Vector3 = pp - patrol_guard.position
	to_p.y = 0.0
	var dist: float = to_p.length()
	var fwd: Vector3 = -patrol_guard.global_transform.basis.z
	fwd.y = 0.0
	var rng_lim: float = 4.5 if player.crouching else 8.5
	var seen: bool = false
	if dist < 1.3:
		seen = true
	elif dist < rng_lim and fwd.normalized().angle_to(to_p.normalized()) < deg_to_rad(45.0):
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(patrol_guard.position + Vector3(0, 1.6, 0), pp + Vector3(0, 0.3, 0))
		q.exclude = [player.get_rid()]
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		seen = hit.is_empty()
	if seen:
		detect += delta * 2.0
		hud.set_hint("Bảo vệ đang nhìn về phía bạn!  %d%%" % int(minf(detect, 1.0) * 100.0))
	else:
		detect = maxf(0.0, detect - delta * 0.7)
		hud.set_hint("Ctrl: cúi người  ·  Tránh ánh đèn pin của bảo vệ" if detect <= 0.0 else "Bảo vệ đang nghi ngờ...  %d%%" % int(detect * 100.0))
	if detect >= 1.0:
		detect = 0.0
		game_live = false
		hud.set_hint("")
		hud.transition(_caught_mid, 0.6)


func _caught_mid() -> void:
	var r: Dictionary = GameState.site_caught()
	var spot: Dictionary = door_spots["site"]
	player.teleport(spot["pos"], float(spot["yaw"]))
	patrol_i = 0
	patrol_guard.position = patrol_pts[0]
	hud.show_menu("BỊ BẢO VỆ BẮT · lần %d/3" % int(r["n"]), str(r["text"]), [{"label": "Tiếp tục", "cb": _after_collapse}], str(r["text"]), "")


func _take_coil() -> void:
	if GameState.add_item("copper_coil", 1) <= 0:
		_show_result("Cuộn dây đồng", "Túi đồ đầy rồi, không mang được.", [])
		return
	_set_active(coil_node, false)
	hud.set_objective("Mang cuộn dây đồng ra khỏi công trường mà không bị phát hiện")
	hud.toast("Đã lấy cuộn dây đồng! Ra ngoài thật cẩn thận.", 3.0)


func _site_escaped() -> void:
	GameState.flags["site_free"] = true
	hud.set_objective("")
	hud.set_hint("")
	_show_result("Thoát ra an toàn!", "Bạn ôm cuộn dây đồng ra khỏi công trường mà không ai hay biết. Mang bán cho chú Tư ve chai được 10 triệu.\n\nTừ giờ bảo vệ bỏ đi, công trường bỏ ngỏ. Bạn có thể vào đào bới đống phế liệu tìm vụn dây đồng (100k–500k).", [])


func _menu_site_dig() -> void:
	var g = GameState
	var key: String = "site_dig_%d" % g.day
	var used: int = int(g.flags.get(key, 0))
	if used >= 2:
		_show_result("Đống phế liệu", "Hôm nay bạn đào đủ rồi, tay rát hết cả. Mai quay lại.", [])
		return
	hud.show_menu("Đống phế liệu", "Đào tìm vụn dây đồng? (30 phút, còn %d lần hôm nay)" % (2 - used), [
		{"label": "Đào", "cb": _do_site_dig},
		{"label": "Thôi", "cb": _noop}])


func _do_site_dig() -> void:
	var g = GameState
	var key: String = "site_dig_%d" % g.day
	g.flags[key] = int(g.flags.get(key, 0)) + 1
	var r: Dictionary = g.dig_site()
	_show_result("Đào phế liệu", str(r["text"]), r["lines"])


# ====================================================================== màn hình livestream

func _play_live(res: Dictionary, done: Callable) -> void:
	var g = GameState
	var info: Dictionary = {"viewers": int(res.get("viewers", 0)), "day": g.day, "chat_good": g.data.get("chat_good", []), "chat_bad": g.data.get("chat_bad", []), "popups": []}
	if g.day <= 2:
		# kênh mới tinh: 0-1 người xem, ai vào cũng chê
		info["chat_good"] = []
		info["chat_bad"] = g.viec_db.get("chat_che", [])
	var pops: Array = []
	if bool(res.get("first_donate", false)):
		g.flags["first_donate_shown"] = true
		pops.append({"t": 5.0, "text": "💛 Donate %s: \"Donate đầu tiên của kênh nè, cố gắng bạn nhé, đừng bỏ cuộc\"" % g.fmt_money(int(res.get("donate", 10000)))})
	elif int(res.get("rally", 0)) > 0:
		pops.append({"t": 3.0, "text": "💛 Người donate đầu tiên: \"Anh em ơi, ủng hộ streamer thật của chúng ta đi!\""})
		pops.append({"t": 6.0, "text": "Donate dồn dập: +%s" % g.fmt_money(int(res["rally"]))})
	elif int(res.get("donate", 0)) > 0 and g.day > 2:
		var n: int = mini(3, 1 + int(res["viewers"]) / 40)
		for i in n:
			pops.append({"t": 2.5 + float(i) * 2.5, "text": "Donate %s: \"%s\"" % [g.fmt_money(int(res["donate"]) / n), str(info["chat_good"].pick_random()) if info["chat_good"].size() > 0 else "Cố lên!"]})
	info["popups"] = pops
	hud.show_live(info, done)


# ====================================================================== lưu / tải / menu

const TitleMenu = preload("res://scripts/title_menu.gd")
const OptionsPanel = preload("res://scripts/options_panel.gd")
const UIStyle = preload("res://scripts/ui_style.gd")
var title_menu: CanvasLayer = null
var title_cam: Camera3D = null
var _title_saved_min: float = -1.0


## Màn hình vào game: cảnh phố chiều tà, camera trôi chậm dọc phố, menu bên trái.
func _show_title() -> void:
	hud.show_panels(false)
	hud.hide_menu()
	in_room = false
	game_live = false
	_title_saved_min = GameState.minutes
	GameState.minutes = 17.0 * 60.0 + 20.0   # nắng chiều
	_apply_time()
	_update_world_force()
	title_cam = Camera3D.new()
	title_cam.fov = 62
	add_child(title_cam)
	title_cam.current = true
	var base: Vector3 = _m(150, 280)
	var p0: Vector3 = base + Vector3(4.2, 1.75, 18.0)
	var p1: Vector3 = base + Vector3(3.2, 1.65, 5.0)
	title_cam.global_position = p0
	title_cam.look_at(base + Vector3(-0.5, 3.0, -8.0))
	var tw: Tween = create_tween().set_loops()
	tw.tween_property(title_cam, "global_position", p1, 38.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(title_cam, "global_position", p0, 38.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	title_cam.set_meta("tw", tw)
	hud.fade_from_black(1.2)
	title_menu = TitleMenu.new()
	add_child(title_menu)
	title_menu.start_game.connect(_title_start)
	title_menu.load_slot.connect(func(i: int): _close_title(); _load_from(i))
	title_menu.quit_game.connect(_quit)


func _close_title() -> void:
	if is_instance_valid(title_menu):
		title_menu.dismiss()
	title_menu = null


func _end_title_cam() -> void:
	if is_instance_valid(title_cam):
		var tw: Tween = title_cam.get_meta("tw") as Tween
		if tw != null:
			tw.kill()
		title_cam.queue_free()
	title_cam = null
	if _title_saved_min >= 0.0:
		GameState.minutes = _title_saved_min
		_title_saved_min = -1.0
		_apply_time()


func _title_start() -> void:
	_close_title()
	hud.transition(func():
		_end_title_cam()
		_show_intro(), 0.8)


var pause_menu: CanvasLayer = null


## ESC: menu tạm dừng phủ kín màn hình (scripts/pause_menu.gd), dừng cả game.
func _menu_pause() -> void:
	if GameState.finished or title_menu != null:
		return
	if pause_menu == null:
		_tao_pause_menu()
	pause_menu.mo(game_live)


func _tao_pause_menu() -> void:
	pause_menu = preload("res://scripts/pause_menu.gd").new()
	add_child(pause_menu)
	pause_menu.tiep_tuc.connect(func(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	pause_menu.luu.connect(_save_to)
	pause_menu.tai.connect(_load_from)
	pause_menu.tuy_chon.connect(_pause_options)
	pause_menu.ve_menu.connect(_to_title)
	pause_menu.thoat.connect(_quit)


## Tùy chọn mở từ menu tạm dừng (game vẫn dừng); đóng thì quay lại menu tạm dừng.
func _pause_options() -> void:
	pause_menu.an_tam()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 30
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	layer.add_child(UIStyle.backdrop(0.68))
	var p: PanelContainer = OptionsPanel.new()
	layer.add_child(p)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	p.closed.connect(func():
		layer.queue_free()
		pause_menu.hien_lai())


func _save_to(slot: int) -> void:
	var extra: Dictionary = {"in_room": in_room, "pos": [player.global_position.x, player.global_position.y, player.global_position.z], "yaw": player.rotation.y}
	if GameState.save_game(slot, extra):
		hud.toast(Settings.t("saved_ok") % slot, 2.5)
	else:
		hud.toast(Settings.t("saved_fail"), 2.5)


func _load_from(slot: int) -> void:
	GameState.pending_load = slot
	hud.transition(_reload_scene, 0.6)


func _to_title() -> void:
	GameState.pending_load = 0
	hud.transition(_reload_scene, 0.6)


func _reload_scene() -> void:
	_tai_lai_canh()


## Dựng lại cả thế giới (về màn hình chính / chơi lại / tải save). Mất vài giây và màn hình đứng hình,
## nên: giữ tham chiếu mọi model đang dùng để lần dựng sau lấy từ bộ nhớ (không đọc lại đĩa), ánh sáng
## gián tiếp các phòng dùng lại bản đã nướng (AnhSang.nuong_gi), và hiện chữ "Đang tải..." trên màn đen.
func _tai_lai_canh() -> void:
	for n in find_children("*", "", true, false):
		var f: String = n.scene_file_path
		if f != "" and not GameState.tai_nguyen_giu.has(f) and ResourceLoader.exists(f):
			GameState.tai_nguyen_giu[f] = load(f)
	hud.loading_lbl.visible = true
	await get_tree().process_frame
	await get_tree().process_frame   # cho khung hình có chữ kịp hiện trước khi đứng hình
	get_tree().reload_current_scene()


func _resume_from_save(extra: Dictionary) -> void:
	var g = GameState
	hud.show_panels(true)
	if g.flags.has("site_open") and is_instance_valid(site_gate):
		_set_active(site_gate, false)
		site_gate.remove_meta("interact")
	_spawn_street_items()
	in_room = bool(extra.get("in_room", true))
	if in_room:
		_enter_room(g.new_house)
	else:
		var p: Array = extra.get("pos", [0, 1, 0])
		player.teleport(Vector3(float(p[0]), float(p[1]) + 0.1, float(p[2])), float(extra.get("yaw", 0.0)))
	game_live = true
	_reset_wives()
	_update_world()
	_apply_time()
	hud.fade_from_black(0.8)
	hud.toast("Đã tải game: ngày %d, %s" % [g.day, g.clock_str()], 3.0)


# ====================================================================== phòng & di chuyển

func _enter_room(new_h: bool) -> void:
	var origin: Vector3 = NEW_ORIGIN if new_h else OLD_ORIGIN
	var sz: Vector3 = NEW_SIZE if new_h else OLD_SIZE
	var spot: Dictionary = door_spots["door_new" if new_h else "door_old"]
	exit_pos = spot["pos"]
	exit_yaw = float(spot["yaw"])
	if not new_h and pt_root != null:
		player.teleport(_pt_g(Vector3(-0.55, 1.0, 2.0)), _pt_yaw(0.0))   # ngay sau cửa, nhìn vào phòng
	else:
		player.teleport(origin + Vector3(0, 1.0, sz.z / 2.0 - 1.4), 0.0)
	in_room = true


func _go_room(new_h: bool) -> void:
	hud.transition(_enter_room.bind(new_h))


func _exit_room() -> void:
	player.teleport(exit_pos, exit_yaw)
	in_room = false


func _noop() -> void:
	pass


# ====================================================================== luồng ngày

# ---------------------------------------------------------------------- INTRO
# Văn phòng -> (Linh báo lên gặp giám đốc) -> lên luôn / lên sau (nhặt báo cáo)
# -> phòng giám đốc nghe bị đuổi việc -> nhận giấy cho nghỉ việc -> vào game.

const MOVE_HINT: String = "Di chuyển: W A S D  ·  Nhìn: chuột  ·  Chạy: Shift  ·  Nhặt / tương tác: E"


## Hiện một câu thoại ở khung dưới màn hình, đọc thành tiếng (vid = tên file giọng trong res://voice/).
func _say(speaker: String, text: String, next: Callable, vid: String = "") -> void:
	hud.show_menu(speaker, text, [{"label": "Tiếp tục", "cb": next}], text, vid)


func _show_intro() -> void:
	in_room = true
	_dang_ngoi = false
	_intro_light(env_vp)
	intro_took_report = false
	hud.show_panels(false)
	player.teleport(OFFICE_ORIGIN + Vector3(-3.0, 1.0, -2.25), 0.0)
	# Linh từ cửa đi tới chỗ mình trong lúc mình đang nói
	linh.visible = true
	linh.position = Vector3(0, 0, OFFICE_SIZE.z / 2.0 - 0.4)
	linh.rotation.y = 0.0
	_office_door(true)
	_linh_walk([Vector3(0, 0, -1.45), Vector3(-2.2, 0, -1.9)], _intro_linh_arrived)
	intro_linh_ready = false
	intro_line_done = false
	_say("Tôi", "Cuối cùng cũng làm xong bản báo cáo rồi, mệt ghê.", _intro_line_done, "intro_01")


var intro_linh_ready: bool = false
var intro_line_done: bool = false


## Đổi sang môi trường trong nhà của intro; nắng sớm chiếu xiên qua cửa sổ văn phòng (tường -Z).
func _intro_light(e: Environment) -> void:
	if e == null:
		return
	world_env.environment = e
	intro_trong_nha = true
	player.can_jump = false
	sun.light_energy = 2.4
	sun.light_color = Color(1.0, 0.9, 0.76)
	sun.light_volumetric_fog_energy = 1.5
	sun.rotation = Vector3.ZERO
	sun.look_at(sun.global_position + Vector3(0.45, -0.42, 0.79), Vector3.UP)


func _office_door(open: bool) -> void:
	if office_door == null:
		return
	var tw: Tween = create_tween()
	tw.tween_property(office_door, "rotation:y", 1.5 if open else 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	if open:
		tw.tween_interval(2.2)
		tw.tween_property(office_door, "rotation:y", 0.0, 1.2).set_trans(Tween.TRANS_SINE)


## Quay đầu nhân vật về phía Linh.
func _turn_to_linh(dur: float = 1.1) -> void:
	var to: Vector3 = linh.global_position - player.global_position
	var want: float = atan2(-to.x, -to.z)
	var from: float = player.rotation.y
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float): player.rotation.y = v, from, from + wrapf(want - from, -PI, PI), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_method(player.set_pitch, player.pitch, -0.08, dur)


func _intro_line_done() -> void:
	intro_line_done = true
	if intro_linh_ready:
		_intro_linh()


func _intro_linh_arrived() -> void:
	intro_linh_ready = true
	_turn_to_linh()
	if intro_line_done:
		get_tree().create_timer(0.9).timeout.connect(_intro_linh)


func _intro_linh() -> void:
	linh.visible = true
	var t: String = "Anh ơi! Giám đốc bảo anh lên phòng gặp ông ấy ngay ạ."
	hud.show_menu("Linh (đồng nghiệp)", t, [
		{"label": "Lên gặp giám đốc luôn", "cb": _intro_go_now},
		{"label": "Để mình lên sau một chút", "cb": _intro_go_later}], t, "intro_02")


func _intro_go_now() -> void:
	_say("Linh (đồng nghiệp)", "Dạ, em báo lại với sếp nhé. Anh lên phòng giám đốc đi ạ.", _intro_boss, "intro_03")


func _intro_go_later() -> void:
	_say("Linh (đồng nghiệp)", "Dạ... anh nhớ lên sớm nhé. Nhìn sếp có vẻ không vui lắm.", _intro_think, "intro_04")


func _intro_think() -> void:
	# Linh quay về chỗ ngồi
	_linh_walk([Vector3(-0.6, 0, -1.4), Vector3(-0.6, 0, 2.6), Vector3(-1.2, 0, 2.6)], func(): linh.visible = false)
	_say("Tôi (nghĩ thầm)", "Chắc là cần mình nộp báo cáo đây.", _intro_report_task, "intro_05")


func _intro_report_task() -> void:
	hud.set_hint(MOVE_HINT)
	hud.set_objective("Nhìn xuống bàn làm việc của bạn và bấm E để nhặt bản báo cáo")
	office_report.set_meta("interact", "report")


func _intro_take_report(t: Node) -> void:
	t.remove_meta("interact")
	(t as CollisionObject3D).collision_layer = 0
	intro_took_report = true
	hud.set_objective("")
	hud.set_hint("")
	# bước lại sát bàn (nếu đang đứng xa) rồi cúi nhặt bản báo cáo
	var obj: Node3D = t as Node3D
	var stand: Vector3 = OFFICE_ORIGIN + Vector3(-3.4, 0, -2.66)
	var after: Callable = func(): player.pick_up(obj, "report", func():
		_say("Tôi (nghĩ thầm)", "Đủ rồi. Mang lên phòng giám đốc thôi.", _intro_boss, "intro_06"))
	if _flat_dist(player.global_position, stand) > 0.25:
		player.walk_path([stand], after)
	else:
		after.call()


func _intro_boss() -> void:
	hud.set_hint("")
	hud.set_objective("")
	hud.transition(_intro_boss_enter)


func _intro_boss_enter() -> void:
	_intro_light(env_gd)
	linh.visible = false
	player.hold_document("report" if intro_took_report else "")   # vẫn cầm bản báo cáo trên tay
	player.teleport(BOSS_ORIGIN + Vector3(0, 1.0, 1.2), 0.0)
	if boss_head != null:
		boss_head.rotation.x = -0.38
	_npc_play(boss_npc, "ngoi_cui", 0.0)
	boss_looked_up = false
	if boss_paper != null:
		boss_paper.position = BOSS_PAPER_START
		boss_paper.rotation.y = PI
	_say("Tôi (nghĩ thầm)", "Sao trông sếp nghiêm trọng vậy nhỉ, có gì không ổn rồi.", _intro_boss_1, "intro_07")


func _intro_boss_1() -> void:
	_boss_look_up()
	get_tree().create_timer(1.0).timeout.connect(func(): _boss_lam("moi_ngoi"))
	# nghe "Ngồi đi" xong thì mình tự đi lại ghế khách, bấm E vào ghế để ngồi (_intro_cho_ngoi)
	if intro_took_report:
		_say("Giám đốc", "Ngồi đi. Tôi sẽ nói thẳng, vì tôi biết cậu không thích vòng vo. Báo cáo cậu cứ để đó, có lẽ cũng không cần đọc nữa.", _intro_cho_ngoi, "intro_08b")
	else:
		_say("Giám đốc", "Ngồi đi. Tôi sẽ nói thẳng, vì tôi biết cậu không thích vòng vo.", _intro_cho_ngoi, "intro_08")


## Chờ mình ngồi xuống ghế khách: đi lại tự do, nhìn vào ghế bấm E. Ngồi xong giám đốc mới nói tiếp.
func _intro_cho_ngoi() -> void:
	if player.seated or boss_ghe == null:
		if not player.seated:
			_intro_ngoi_xuong(_intro_boss_2)
		else:
			_intro_boss_2()
		return
	_mark(boss_ghe, "ghe_khach", "Ngồi xuống")
	hud.set_hint("Đi: WASD  ·  Nhìn: chuột  ·  Ngồi: E")
	hud.set_objective("Ngồi xuống ghế trước bàn giám đốc (nhìn vào ghế, bấm E)")


const GHE_KHACH: Vector3 = Vector3(0.55, 0, 0.25)       # ghế khách (bên trái giám đốc): nhìn thẳng ông, màn hình không che
const GHE_KHACH_YAW: float = -0.15
const CHO_DUNG_CAM_GIAY: Vector3 = Vector3(0.38, 0, -0.42)   # đứng dậy bước lên sát mép bàn (mép bàn z = -0,875)
const BAO_CAO_TREN_BAN: Vector3 = Vector3(0.95, 0.772, -1.06)
var boss_report: StaticBody3D


var _dang_ngoi: bool = false
var _boss_bat_dau_noi: bool = false   # ngồi lần đầu thì giám đốc mới nói tiếp; đứng lên ngồi lại thì thôi


## Đi tới TRƯỚC mặt ghế khách (đứng phía sau / bên cạnh thì vòng qua hông ghế, không xuyên ghế),
## quay lưng vào ghế rồi ngồi xuống (lùi vào chỗ ngồi). Có báo cáo thì đặt lên bàn. Xong gọi cb.
func _intro_ngoi_xuong(cb: Callable = Callable()) -> void:
	if _dang_ngoi or player.seated:
		return
	_dang_ngoi = true
	var seat: Vector3 = BOSS_ORIGIN + GHE_KHACH
	var mat_ghe: Vector3 = Basis(Vector3.UP, GHE_KHACH_YAW) * Vector3(0, 0, -1)    # ghế quay mặt về bàn
	var hong: Vector3 = Basis(Vector3.UP, GHE_KHACH_YAW) * Vector3(1, 0, 0)
	var truoc: Vector3 = seat + mat_ghe * 0.62
	var dd: Array = []
	var tu: Vector3 = player.global_position - seat
	tu.y = 0.0
	if tu.dot(mat_ghe) < 0.35:
		# đang ở sau / ngang ghế: đi vòng qua hông ghế phía gần mình
		var ben: float = 1.0 if tu.dot(hong) >= 0.0 else -1.0
		dd.append(seat + hong * ben * 0.72 - mat_ghe * 0.1)
		dd.append(seat + hong * ben * 0.72 + mat_ghe * 0.62)
	dd.append(truoc)
	for i in dd.size():
		dd[i] = Vector3((dd[i] as Vector3).x, seat.y, (dd[i] as Vector3).z)
	# camera xoay một mạch về phía giám đốc trong lúc đi (không quay theo từng khúc đường rồi quay lại)
	var to: Vector3 = BOSS_ORIGIN + Vector3(0, 0, -2.2) - seat
	var yaw_ngoi: float = atan2(-to.x, -to.z)
	player.walk_path(dd, func():
		player.sit_at(seat, yaw_ngoi, -0.16, func():
			if intro_took_report and player.doc_kind == "report":
				var xf: Transform3D = Transform3D(Basis(Vector3.UP, -0.25), BOSS_ORIGIN + BAO_CAO_TREN_BAN)
				get_tree().create_timer(0.4).timeout.connect(func(): player.place_doc(xf, func():
					_intro_bao_cao_tren_ban()
					if cb.is_valid():
						cb.call()))
			elif cb.is_valid():
				cb.call()), yaw_ngoi, -0.16)


## Thay khối hộp trắng bằng model giấy/bìa nằm phẳng trên bàn (chữ quay về phía người đọc).
func _giay_model(body: Node3D, model: String) -> void:
	# cùng hình với giấy cầm trên tay (có chữ, con dấu), nằm phẳng sát mặt bàn
	var m: Node3D = preload("res://scripts/player.gd").build_doc_visual("report" if model == "bia_bao_cao" else "paper")
	for ch in body.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).visible = false
	m.basis = Basis(Vector3.RIGHT, -PI / 2.0)
	m.position = Vector3(0, 0.0, 0)
	body.add_child(m)


## Bản báo cáo nằm trên bàn giám đốc (sau khi đặt xuống).
func _intro_bao_cao_tren_ban() -> void:
	if boss_report == null:
		boss_report = _box(self, Vector3(0.21, 0.014, 0.297), BOSS_ORIGIN + BAO_CAO_TREN_BAN, Color(0.97, 0.97, 0.94), false)
		_giay_model(boss_report, "bia_bao_cao")
	boss_report.global_position = BOSS_ORIGIN + BAO_CAO_TREN_BAN
	boss_report.rotation = Vector3(0, -0.25, 0)
	boss_report.visible = true
	# đặt xong thì ngẩng lên nhìn giám đốc
	get_tree().create_timer(0.9).timeout.connect(func():
		if player.seated and not player.busy:
			player._look_at_point(BOSS_ORIGIN + Vector3(0, 1.05, -2.1), 0.9))


func _intro_boss_2() -> void:
	_say("Giám đốc", "Tuần trước công ty đã đưa hệ thống AI mới vào vận hành. Nó làm việc của cậu nhanh hơn, rẻ hơn, và không bao giờ xin nghỉ phép.", _intro_boss_3, "intro_09")


func _intro_boss_3() -> void:
	_say("Tôi", "Ý sếp là... tôi bị cho nghỉ việc?", _intro_boss_4, "intro_10")


func _intro_boss_4() -> void:
	if _boss_dua_giay():
		_say("Giám đốc", "Tôi rất tiếc. Hôm nay là ngày làm việc cuối cùng của cậu. Giấy cho nghỉ việc đây, cậu nhận đi.", _intro_paper_task, "intro_11b")
		return
	# (model giám đốc cũ không có động tác đưa giấy) với tay đẩy tờ giấy qua bàn về phía mình
	_boss_lam("day_giay")
	if boss_paper != null:
		var tw: Tween = create_tween()
		tw.tween_interval(1.05)
		tw.tween_property(boss_paper, "position", BOSS_PAPER_END, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(boss_paper, "rotation:y", -0.3, 0.85)
	_say("Giám đốc", "Tôi rất tiếc. Hôm nay là ngày làm việc cuối cùng của cậu. Giấy cho nghỉ việc để trên bàn, cậu nhận đi.", _intro_paper_task, "intro_11")


func _intro_paper_task() -> void:
	if not player.seated and not player.busy and _giay_sk == null:
		_intro_ngoi_xuong()
	hud.set_hint("Nhìn: chuột  ·  Nhận giấy: E")
	if _giay_sk != null:
		# đứng dậy khỏi ghế, đi lại gần bàn mà cầm giấy từ tay giám đốc (ngồi xa thì chỉ thấy mỗi bàn tay với ra)
		if player.seated:
			player.stand_up_to(BOSS_ORIGIN + CHO_DUNG_CAM_GIAY)
		hud.set_hint("Đi: WASD  ·  Nhìn: chuột  ·  Cầm giấy: E")
		hud.set_objective("Đứng dậy lại gần, bấm E để cầm tờ giấy trên tay giám đốc")
	else:
		hud.set_objective("Nhìn tờ giấy giám đốc vừa đẩy tới và bấm E để nhận")
	boss_paper.set_meta("interact", "paper")


## Giám đốc nhón góc dưới tờ quyết định trên bàn, nhấc lên và lật dựng tờ giấy (xoay quanh mép dưới)
## cho mặt chữ quay về phía mình, rồi chìa ra giữ yên chờ mình cầm. Mỗi khung hình đặt đúng góc giấy vào
## giữa ngón cái và ngón trỏ (không gắn cứng vào xương), hướng tờ giấy đi dần từ nằm phẳng sang dựng đứng
## theo nhịp động tác dua_giay — nên tay không bao giờ xuyên qua tờ giấy, giấy không lún xuống bàn.
## Trả về false nếu model giám đốc không có động tác này (model cũ) để dùng cách đẩy giấy qua bàn.
var _giay_sk: Skeleton3D = null
var _giay_ap: AnimationPlayer = null
var _giay_lech: Vector3 = Vector3.ZERO        # lệch nhỏ lúc mới nhón (tay IK lệch ~1 cm), tan dần trong 0,2 s
var _giay_lech_t: float = 0.0
const GIAY_NHON_LUC: float = 25.0 / 24.0     # ngón đã khép vào góc giấy (khung 25 của dua_giay)
const GIAY_CHECH: float = 0.2    # độ chếch lên của tờ giấy khi chìa ra (rad): gần song song mặt bàn
const GIAY_LAT_TU: float = 30.0 / 24.0       # bắt đầu nhấc lên
const GIAY_LAT_DEN: float = 54.0 / 24.0      # đã chìa ra hết tầm tay


func _boss_dua_giay() -> bool:
	if boss_npc == null or boss_paper == null or not boss_npc.has_meta("anim"):
		return false
	var ap: AnimationPlayer = boss_npc.get_meta("anim")
	var sks: Array = boss_npc.find_children("*", "Skeleton3D", true, false)
	if not ap.has_animation("dua_giay") or not ap.has_animation("giu_giay") or sks.is_empty():
		return false
	var sk: Skeleton3D = sks[0]
	for b in ["thumb_02_r", "thumb_03_r", "index_03_r"]:
		if sk.find_bone(b) < 0:
			return false
	ap.play("dua_giay", 0.3)
	_boss_mot_lan_until = INF      # giữ tay chìa ra cho tới khi mình cầm giấy (_process không đè động tác khác)
	get_tree().create_timer(GIAY_NHON_LUC + 0.05).timeout.connect(func():
		_giay_sk = sk
		_giay_ap = ap
		_giay_lech = boss_paper.global_position - _giay_vi_tri(0.0).origin
		_giay_lech_t = 0.2)
	get_tree().create_timer(ap.get_animation("dua_giay").length).timeout.connect(func():
		if _giay_sk != null:
			ap.play("giu_giay", 0.3)
		# chìa giấy xong thì mình đứng dậy bước lên sát bàn luôn (không chờ hết câu thoại)
		if player.seated:
			player.stand_up_to(BOSS_ORIGIN + CHO_DUNG_CAM_GIAY))
	return true


## Chỗ đặt tờ giấy theo tay giám đốc; lat: 0 = còn nằm trên bàn, 1 = đã chìa ra (gần nằm ngang, chếch ~11 độ, đầu trang
## hướng về chỗ mình đứng). Góc nhón luôn nằm giữa ngón cái và ngón trỏ ông.
func _giay_vi_tri(lat: float) -> Transform3D:
	var p = func(b: String) -> Vector3:
		return _giay_sk.global_transform * _giay_sk.get_bone_global_pose(_giay_sk.find_bone(b)).origin
	# chỗ kẹp: giữa đầu ngón cái và đốt cuối ngón trỏ (khớp _diem_kep trong tripo_nhan_vat.py)
	var c3: Vector3 = p.call("thumb_03_r")
	var kep: Vector3 = (c3 + (c3 - p.call("thumb_02_r")) * 0.9 + p.call("index_03_r")) * 0.5
	var nam: Basis = Basis(Vector3.UP, PI)
	var chia: Basis = Basis(Vector3.UP, PI + 0.21) * Basis(Vector3.RIGHT, GIAY_CHECH)
	var t: float = lat * lat * (3.0 - 2.0 * lat)
	var b: Basis = nam.slerp(chia, t)
	return Transform3D(b, kep - b * GIAY_GOC_CAM)


func _cap_nhat_giay_tay(delta: float) -> void:
	if _giay_sk == null or not is_instance_valid(boss_paper):
		return
	var lat: float = 1.0
	if _giay_ap.current_animation == "dua_giay":
		lat = clampf((_giay_ap.current_animation_position - GIAY_LAT_TU) / (GIAY_LAT_DEN - GIAY_LAT_TU), 0.0, 1.0)
	var xf: Transform3D = _giay_vi_tri(lat)
	_giay_lech_t = maxf(0.0, _giay_lech_t - delta)
	xf.origin += _giay_lech * (_giay_lech_t / 0.2)
	boss_paper.global_transform = xf


func _intro_take_paper(t: Node) -> void:
	t.remove_meta("interact")
	(t as CollisionObject3D).collision_layer = 0
	hud.set_objective("")
	hud.set_hint("")
	# đã cầm giấy khỏi tay giám đốc: tờ giấy thôi đi theo tay ông, ông thu tay về
	var tu_tay: bool = _giay_sk != null
	_giay_sk = null
	player.pick_up(t as Node3D, "paper", _intro_doc_giay)
	if tu_tay:
		get_tree().create_timer(0.5).timeout.connect(func(): _boss_mot_lan_until = 0.0)


func _intro_doc_giay() -> void:
	_say("Tôi (nghĩ thầm)", "Tôi mất việc chỉ vì AI sao?", _intro_end, "intro_12")


func _intro_end() -> void:
	hud.transition(_intro_end_mid, 1.2)


func _intro_end_mid() -> void:
	intro_trong_nha = false
	player.can_jump = true
	world_env.environment = env
	_apply_time()
	player.stand_up()
	_dang_ngoi = false
	if boss_report != null:
		boss_report.visible = false
	player.hold_document("")
	_start_day()


# ---------------------------------------------------------------------- NGÀY 1
# Độc thoại về khoản nợ -> chuyển cảnh đến máy tính ở góc phòng -> quyết định
# ở nhà lướt web tìm việc vặt -> hiện giao diện chơi, thẻ "NGÀY 1", bắt đầu chơi bình thường.

func _day1_opening() -> void:
	hud.show_panels(false)
	for w in wives:
		(w as Node3D).visible = false
	_say("Tôi (độc thoại)", "Bị đuổi việc rồi... Phải làm gì để trả hết số nợ này đây?", _day1_to_pc, "day1_01")


func _day1_to_pc() -> void:
	hud.transition(_day1_at_pc, 0.8)


func _day1_at_pc() -> void:
	var origin: Vector3 = NEW_ORIGIN if GameState.new_house else OLD_ORIGIN
	var sz: Vector3 = NEW_SIZE if GameState.new_house else OLD_SIZE
	if not GameState.new_house and pt_root != null:
		player.teleport(_pt_g(Vector3(0.85, 1.0, 0.4)), _pt_yaw(-PI / 2.0))     # trước bàn máy (tường bên trái)
	else:
		player.teleport(origin + Vector3(sz.x / 2.0 - 1.2, 1.0, -sz.z / 2.0 + 2.0), 0.0)
	player.set_pitch(-0.3)
	_say("Tôi (độc thoại)", "Chắc mình ở nhà lướt web để tìm việc vặt trong lúc tìm công việc mới vậy.", _day1_begin, "day1_02b")


func _day1_begin() -> void:
	hud.transition(_day1_wife_home, 0.8)


## Vợ đi làm về: đứng ngoài mở cửa, bước vào, quay lại khép cửa, đi tới đứng trước mặt (cách ~1,5 m) rồi mới nói
func _day1_wife_home() -> void:
	var w: Node3D = wives[0]
	var d: float = OLD_SIZE.z
	player.teleport(_pt_g(Vector3(-0.2, 1.0, 0.4)), _pt_yaw(PI))      # giữa phòng, nhìn ra cửa
	player.set_pitch(-0.05)
	var co_cua: bool = not cua_tro.is_empty()
	if co_cua:
		cua_tro["mo"] = false
		(cua_tro["node"] as Node3D).rotation.y = 0.0
	w.visible = true
	w.position = Vector3(-0.55, 0.8, d / 2.0 + 0.75 if co_cua else d / 2.0 - 0.45)     # đứng ngoài bậc cửa
	w.rotation = Vector3.ZERO      # mặt hướng vào phòng (-Z)
	var npc = w.get_meta("npc") if w.has_meta("npc") else null
	_npc_nhin(npc, false)
	var vao_noi: Callable = func():
		_npc_di(w, [Vector3(-0.45, 0.8, 1.7), Vector3(-0.3, 0.8, 1.25)], 1.05, func():
			_npc_quay_ve(w, player.global_position)
			_npc_nhin(npc, true)
			_say("Vợ", "Tiền nhà tháng này sắp phải đóng rồi, mà giờ không có tiền thì chúng mình làm sao đây?", _day1_knock, "day1_03"))
	if not co_cua:
		vao_noi.call()
		return
	await get_tree().create_timer(0.5).timeout
	cua_tro["mo"] = true                      # vợ đẩy cửa vào
	await get_tree().create_timer(0.7).timeout
	_npc_di(w, [Vector3(-0.5, 0.8, d / 2.0 - 0.75)], 1.0, func():
		# quay lại khép cửa sau lưng
		_npc_quay_ve(w, _pt_g(Vector3(-0.55, 1.0, d / 2.0 + 1.0)))
		await get_tree().create_timer(0.5).timeout
		cua_tro["mo"] = false
		await get_tree().create_timer(0.8).timeout
		vao_noi.call())


## Có người đập cửa: vợ giật mình quay ra cửa, lùi sang một bên; mình cũng nhìn ra cửa
func _day1_knock() -> void:
	var w: Node3D = wives[0]
	hud.play_sfx("res://sfx/knock.wav")
	_npc_nhin(w.get_meta("npc") if w.has_meta("npc") else null, false)
	var cua: Vector3 = _pt_g(Vector3(-0.55, 1.5, OLD_SIZE.z / 2.0))
	_npc_di(w, [Vector3(0.35, 0.8, 1.4)], 1.2, func(): _npc_quay_ve(w, cua))
	player._look_at_point(cua, 0.6)
	_say("Tôi (nghĩ thầm)", "Ai mà đập cửa mạnh thế này?", _day1_door, "day1_04")


## NPC (thân StaticBody có meta "npc") tự đi qua các điểm (toạ độ trong node cha), quay mặt theo hướng đi.
func _npc_di(n: Node3D, pts: Array, speed: float = 1.1, cb: Callable = Callable()) -> void:
	if n.has_meta("di_tw"):
		var old: Tween = n.get_meta("di_tw")
		if old != null and old.is_valid():
			old.kill()
	var tw: Tween = create_tween()
	n.set_meta("di_tw", tw)
	var cur: Vector3 = n.position
	var yaw: float = n.rotation.y
	_walk_anim(n, true, speed)
	var mx: bool = n.has_meta("anim_map")
	for p in pts:
		var q: Vector3 = p
		var dv: Vector3 = q - cur
		var want: float = atan2(-dv.x, -dv.z)
		var goc: float = wrapf(want - yaw, -PI, PI)
		var to_yaw: float = yaw + goc
		if mx:
			# người có động tác Mixamo: bước chân tại chỗ khi đổi hướng (góc càng lớn quay càng lâu),
			# lên / xuống cầu thang thì đổi sang động tác bước bậc
			var buoc: String = "mx/len_thang" if dv.y > 0.3 else ("mx/xuong_thang" if dv.y < -0.3 else "")
			# rẽ: góc lớn (> 130°) dùng bước quay ngược khi đang đi, góc vừa dùng bước rẽ trái / phải,
			# thời gian xoay theo độ dài động tác để chân bước khớp với thân
			var re: String = ""
			var t_re: float = maxf(0.25, absf(goc) / 2.4)
			if absf(goc) > 2.3:
				re = "mx/quay_lai_di"
			elif absf(goc) > 0.6:
				re = "mx/re_trai" if goc > 0.0 else "mx/re_phai"
			var ap_n: AnimationPlayer = null
			if n.has_meta("npc") and (n.get_meta("npc") as Node3D).has_meta("anim"):
				ap_n = (n.get_meta("npc") as Node3D).get_meta("anim")
			if re != "" and ap_n != null and ap_n.has_animation(re):
				var dai: float = ap_n.get_animation(re).length
				t_re = clampf(dai * (absf(goc) / (PI if re == "mx/quay_lai_di" else PI / 2.0)), 0.5, dai * 1.3)
			else:
				re = ""
			var re_c: String = re
			tw.tween_callback(func():
				var m: Dictionary = n.get_meta("anim_map", {})
				m["di_bo"] = re_c if re_c != "" else str(m.get("di_bo_goc", m.get("di_bo", "")))
				n.set_meta("anim_map", m)
				_walk_anim(n, true, speed))
			tw.tween_property(n, "rotation:y", to_yaw, t_re).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func():
				var m2: Dictionary = n.get_meta("anim_map", {})
				m2["di_bo"] = buoc if buoc != "" else str(m2.get("di_bo_goc", ""))
				n.set_meta("anim_map", m2)
				_walk_anim(n, true, speed))
		else:
			tw.tween_property(n, "rotation:y", to_yaw, 0.3).set_trans(Tween.TRANS_SINE)
		tw.tween_property(n, "position", q, (Vector2(dv.x, dv.z).length() + absf(dv.y) * 0.6) / speed)
		cur = q
		yaw = to_yaw
	tw.tween_callback(func():
		_walk_anim(n, false)
		if cb.is_valid():
			cb.call())


## Quay thân NPC (mặt nhìn về -Z khi yaw = 0) về phía một điểm thế giới, xoay mượt.
func _npc_quay_ve(n: Node3D, p: Vector3) -> void:
	var dv: Vector3 = p - n.global_position
	var want: float = atan2(-dv.x, -dv.z) - (n.get_parent() as Node3D).global_rotation.y
	var tw: Tween = create_tween()
	tw.tween_property(n, "rotation:y", n.rotation.y + wrapf(want - n.rotation.y, -PI, PI), 0.45).set_trans(Tween.TRANS_SINE)


func _day1_door() -> void:
	hud.transition(_day1_door_mid, 0.6)


func _day1_door_mid() -> void:
	var spot: Dictionary = door_spots["door_old"]
	if not cua_tro.is_empty() and not GameState.new_house:
		cua_tro["mo"] = true
	player.teleport(spot["pos"], float(spot["yaw"]))
	player.set_pitch(0.02)
	_chu_no_doi_dien()
	_say("Chủ nợ", "Còn 2 tháng nữa phải đóng hết số tiền 100 triệu. Lo mà trả đi, không thì mày và vợ mày tới công chuyện với tao.", _day1_reply, "day1_05")


## Chủ nợ đứng chắn trước mặt (cách ~1,2 m), mặt hằm hằm nhìn thẳng vào mình, tay chỉ thẳng mặt.
func _chu_no_doi_dien() -> void:
	var f: Vector3 = -player.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var p: Vector3 = player.global_position + f * 1.2
	creditor_npc.global_position = Vector3(p.x, 0.8, p.z)
	var dv: Vector3 = player.global_position - creditor_npc.global_position
	creditor_npc.rotation.y = atan2(-dv.x, -dv.z)
	creditor_npc.visible = true
	for c in creditor_npc.get_children():
		if c is Label3D:
			(c as Label3D).visible = false   # đang đối mặt: không cần bảng tên lơ lửng
	var o: Node3D = creditor_npc.get_meta("npc") if creditor_npc.has_meta("npc") else null
	if o == null:
		return
	_npc_nhin(o, true)
	creditor_npc.set_meta("idle_anim", "dung_noi")
	_npc_play(o, "dung_noi", 0.3)
	if not o.has_meta("mat"):
		# nhíu mày, mắt híp gườm gườm, môi mím trễ xuống, nhếch môi trên (hằm hằm)
		_npc_face(o, "Chủ nợ", {"browDownLeft": 1.0, "browDownRight": 1.0, "eyeSquintLeft": 0.5, "eyeSquintRight": 0.5,
			"mouthFrownLeft": 0.7, "mouthFrownRight": 0.7, "mouthPressLeft": 0.35, "mouthPressRight": 0.35,
			"mouthUpperUpLeft": 0.18, "cheekSquintLeft": 0.25, "cheekSquintRight": 0.15, "eyeWideLeft": 0.0})


func _day1_reply() -> void:
	var t: String = "Bạn trả lời thế nào?"
	hud.show_menu("Tôi", t, [
		{"label": "\"Em biết rồi, anh đi về đi, đừng đập nữa. Em sẽ trả đủ cho anh trong vòng 2 tháng.\"", "cb": _day1_polite},
		{"label": "\"Biến mẹ về đi, tao khắc trả, lèo nhèo.\"", "cb": _day1_rude}])


func _day1_polite() -> void:
	GameState.flags["creditor_polite"] = true
	_say("Chủ nợ", "Mày nên giữ lời hứa thì tốt hơn.", _day1_end, "day1_06")


func _day1_rude() -> void:
	GameState.flags["creditor_rude"] = true
	GameState.debt_total += GameState.RUDE_PENALTY
	GameState.danger = mini(100, GameState.danger + 10)
	GameState.changed.emit()
	_say("Chủ nợ", "Á à, mày thích thái độ với tao à? Nhớ đấy.", _day1_rude_notice, "day1_07")


func _day1_rude_notice() -> void:
	hud.show_menu("NỢ TĂNG", "Chủ nợ cộng thêm 10 triệu tiền lãi vì thái độ của bạn.\nTổng nợ bây giờ: %s." % GameState.fmt_money(GameState.debt_total), [{"label": "Tiếp tục", "cb": _day1_end}])


func _day1_end() -> void:
	hud.transition(_day1_begin_mid, 0.8)


func _day1_begin_mid() -> void:
	creditor_npc.visible = false
	_enter_room(false)
	hud.show_panels(true)
	hud.show_day_card(GameState.day, GameState.TOTAL_DAYS, GameState.ngay_duong() + "  ·  " + str(GameState.thoi_tiet()["ten"]))
	hud.set_hint("Q: đồng hồ  ·  E: tương tác  ·  Tab: túi đồ  ·  1-5: chọn đồ  ·  F: dùng  ·  Ngồi vào bàn máy tính để stream")
	get_tree().create_timer(12.0).timeout.connect(hud.set_hint.bind(""))
	game_live = true


func _start_day() -> void:
	_apply_time()
	_spawn_street_items()
	_enter_room(GameState.new_house)
	if GameState.day == 1:
		_day1_opening()
		return
	game_live = true


func _show_event(ev: Dictionary, head: String) -> void:
	var opts: Array = []
	for ch in ev.get("choices", []):
		var choice: Dictionary = ch
		var req: int = int(choice.get("requires_money", 0))
		var lab: String = str(choice.get("label", "OK"))
		if req > 0:
			lab += "  (%s)" % GameState.fmt_money(req)
		opts.append({"label": lab, "disabled": GameState.money < req, "cb": func(): _resolve_choice(ev, choice)})
	var title: String = str(ev.get("title", ""))
	if head != "":
		title = head + "  ·  " + title
	hud.show_menu(title, str(ev.get("text", "")), opts, str(ev.get("text", "")), "ev_" + str(ev.get("id", "")))


func _resolve_choice(ev: Dictionary, choice: Dictionary) -> void:
	var lines: Array = GameState.apply(choice.get("effects", {}))
	_show_result(str(ev.get("title", "")), str(choice.get("result", "")), lines)


func _show_result(title: String, text: String, lines: Array = []) -> void:
	var body: String = text
	if lines.size() > 0:
		body += "\n\n" + "\n".join(PackedStringArray(lines))
	hud.show_menu(title, body, [{"label": "Tiếp tục", "cb": _after_result}], text)


func _after_result() -> void:
	if GameState.finished:
		_show_ending()


func _show_ending() -> void:
	if ending_shown:
		return
	ending_shown = true
	game_live = false
	var all: Dictionary = GameState.data.get("endings", {})
	var e: Dictionary = all.get(GameState.ending_id, {"title": "Kết thúc", "text": ""})
	var g = GameState
	var epi: String = ""
	for k in ["sold_to_ai", "refused_ai"]:
		if g.flags.has(k):
			epi += "\n\n" + str(g.data.get("epilogue", {}).get(k, ""))
	var stats: String = epi + "\n\nNgày %d/%d  ·  Nợ còn lại: %s  ·  Tình cảm vợ: %d\nTổng thu từ stream: %s  ·  Follower: %d" % [
		g.day, g.TOTAL_DAYS, g.fmt_money(g.remaining_debt()), g.wife, g.fmt_money(g.total_stream_income), int(g.followers)]
	hud.show_menu(str(e["title"]), str(e["text"]) + stats, [
		{"label": "Chơi lại", "cb": _restart},
		{"label": "Thoát game", "cb": _quit}], str(e["text"]), "end_" + GameState.ending_id)


func _restart() -> void:
	hud.transition(_reload)


func _reload() -> void:
	GameState.reset()
	_tai_lai_canh()


func _quit() -> void:
	get_tree().quit()


# ====================================================================== tương tác

func _on_interact(t: Node) -> void:
	var kind: String = str(t.get_meta("interact"))
	if kind in ["casino", "jewelry_shop", "shop", "creditor", "junk_npc"] and not _shops_open():
		_show_result("Đóng cửa", "Đã đóng cửa. Mở lại lúc 07:00 sáng. (Sau 23:00 chỉ còn quán cơm mở.)", [])
		return
	match kind:
		"door_old":
			if GameState.new_house:
				hud.toast("Bạn đã dọn sang nhà mới.")
			else:
				_go_room(false)
		"door_new":
			if GameState.new_house:
				_go_room(true)
			else:
				_menu_rent()
		"door_exit":
			hud.transition(_exit_room)
		"cua_tro":
			_dong_mo_cua_tro()
		"cua_bep":
			_dong_mo_cua_bep()
		"desk":
			_mo_may_tinh()
		"bed":
			_menu_bed()
		"wife":
			if GameState.wife_asleep():
				_show_result("Vợ", "Vợ đang ngủ say. Đừng đánh thức cô ấy.", [])
			else:
				_menu_wife()
		"shop":
			_menu_shop("")
		"food":
			if GameState.day == 31 and not GameState.flags.has("story_31"):
				_linh_scene()
			else:
				_menu_food()
		"pho":
			_menu_pho()
		"creditor":
			_menu_creditor("")
		"casino":
			_menu_casino()
		"pile":
			_dig_start(t)
		"kitchen":
			_menu_kitchen()
		"dinner":
			var r: Dictionary = GameState.eat_dinner()
			_update_world()
			_show_result("Cơm vợ nấu", str(r["text"]), r["lines"])
		"junk_npc":
			_menu_junk("")
		"gate_guard":
			_show_result("Bảo vệ", "Công trường cấm vào. Cậu lảng vảng ở đây làm gì?", [])
		"coil":
			_take_coil()
		"site_dig":
			_menu_site_dig()
		"linh":
			_linh_scene()
		"npc":
			_talk_npc(t)
		"bui_cay":
			_ngo_bui_cay()
		"bui_cay2":
			_ngo_bui_cay2()
		"photo_chu":
			_noi_chu_photo()
		"kho_dong", "kho_ke", "kho_quay":
			if viec_kho != null:
				viec_kho.tuong_tac(t)
		"photo_tram":
			if viec_tram != null:
				viec_tram.tuong_tac(t)
		"jewelry_shop":
			_menu_jewelry("")
		"site_gate":
			_menu_gate()
		"report":
			_intro_take_report(t)
		"paper":
			_intro_take_paper(t)
		"ghe_khach":
			t.remove_meta("interact")
			hud.set_hint("")
			hud.set_objective("")
			_intro_ngoi_xuong(func():
				if not _boss_bat_dau_noi:
					_boss_bat_dau_noi = true
					get_tree().create_timer(0.5).timeout.connect(_intro_boss_2))


func _menu_rent() -> void:
	var g = GameState
	var body: String = "Căn nhà rộng, có góc stream đẹp. Đặt cọc %s, tiền nhà %s/tháng (phòng trọ hiện tại: %s/tháng). Stream trong studio mới được thêm khoảng 30%% view." % [
		g.fmt_money(g.NEW_HOUSE_DEPOSIT), g.fmt_money(g.RENT_NEW), g.fmt_money(g.RENT_OLD)]
	hud.show_menu("Nhà mới cho thuê", body, [
		{"label": "Thuê ngay", "disabled": g.money < g.NEW_HOUSE_DEPOSIT, "cb": _do_rent},
		{"label": "Để sau", "cb": _noop}])


func _do_rent() -> void:
	var r: Dictionary = GameState.rent_new_house()
	if bool(r["ok"]):
		hud.set_objective("")
	hud.toast(str(r["text"]), 3.0)
	if bool(r["ok"]):
		_go_room(true)


# ====================================================================== máy tính ở nhà + việc làm

func _mo_may_tinh() -> void:
	if not GameState.can_stream():
		_show_result("Máy hỏng", "Máy tính đã hỏng hẳn, không bật được. Hãy mang ra cửa hàng đồ máy tính sửa.", [])
		return
	game_live = false
	hud.set_prompt("")
	may_tinh.mo()


func _dong_may_tinh() -> void:
	game_live = true
	_cap_nhat_muc_tieu_viec()


## Bấm Ops (phần mềm livestream). Kênh mới tinh ngày 1-2: chỉ lên sóng giờ vàng 20:00 - 23:30, ngoài giờ tự nói.
func _bam_ops() -> void:
	var g = GameState
	if g.day <= 2:
		var key: String = ""
		if g.minutes < float(g.PEAK_START):
			key = "stream_som"
		elif g.minutes >= float(23 * 60 + 30):
			key = "stream_khuya"
		if key != "":
			var ds: Array = g.viec_db.get(key, [])
			_say("Tôi (nghĩ thầm)", str(ds.pick_random()) if ds.size() > 0 else "Giờ này chưa ai xem đâu.", _noop, "")
			return
	_menu_desk()


func _da_nhan_viec(info: Dictionary) -> void:
	var g = GameState
	var hom_nay: bool = int(g.viec()["bat_dau_ngay"]) == g.day
	hud.toast("Đã nhận việc: %s. %s" % [str(info["ten"]), ("Đến %s trước %s." % [_thuong_dau(str(info["ten_quan"])), g.clock_of(int(info["co_mat"][1]))]) if hom_nay
		else ("Sáng mai có mặt %s – %s." % [g.clock_of(int(info["co_mat"][0])), g.clock_of(int(info["co_mat"][1]))])], 4.5)


## Mục tiêu trên màn hình cho việc đã nhận (chỉ ghi đè / xoá mục tiêu do chính hệ thống việc làm đặt).
func _cap_nhat_muc_tieu_viec() -> void:
	var g = GameState
	var tt: String = g.viec_trang_thai()
	if tt == "dang_lam":
		return
	var m: Dictionary = g.viec_dang()
	var txt: String = ""
	if tt == "hom_nay":
		txt = "Đến %s trước %s, gặp %s" % [_thuong_dau(str(m["ten_quan"])), g.clock_of(int(m["co_mat"][1])), _thuong_dau(str(m["chu"]))]
	elif tt == "cho":
		txt = "Ngày %d, %s – %s: có mặt ở %s" % [int(g.viec()["bat_dau_ngay"]), g.clock_of(int(m["co_mat"][0])), g.clock_of(int(m["co_mat"][1])), _thuong_dau(str(m["ten_quan"]))]
	if txt == _muc_tieu_viec:
		return
	if txt != "" or hud.objective_label.text == "► " + _muc_tieu_viec:
		hud.set_objective(txt)
	_muc_tieu_viec = txt


## "Quán photocopy..." -> "quán photocopy..." (giữa câu), giữ nguyên tên riêng phía sau.
func _thuong_dau(t: String) -> String:
	return t.substr(0, 1).to_lower() + t.substr(1)


## Mỗi nửa giây khi đang chơi: dời lịch việc nếu lỡ giờ, bật / tắt dấu ! trên máy tính và người chỉ đường, mục tiêu.
func _viec_tick(delta: float) -> void:
	_viec_t += delta
	if _viec_t < 0.5:
		return
	_viec_t = 0.0
	var g = GameState
	if g.viec_kiem_tra_tre():
		var m: Dictionary = g.viec_dang()
		hud.toast("Đã quá %s mà chưa đến %s. Việc dời sang sáng mai." % [g.clock_of(int(m["co_mat"][1])), _thuong_dau(str(m["ten_quan"]))], 4.5)
	var co_tin: bool = g.viec_co_tin_moi()
	for d in ban_may_tinh:
		if is_instance_valid(d) and d.has_meta("cham_than"):
			(d.get_meta("cham_than") as Node3D).visible = co_tin
	for n in street_items.get_children():
		if n.has_meta("cham_than") and n.has_meta("cu_dan"):
			(n.get_meta("cham_than") as Node3D).visible = _can_chi_duong(str(n.get_meta("cu_dan"))) != ""
	if viec_kho != null:
		viec_kho.tick_nua_giay()
	if viec_tram != null:
		viec_tram.tick_nua_giay()
	_cap_nhat_muc_tieu_viec()


## Dấu ! vàng nhấp nhô phía trên một vật / người (ẩn sẵn, bật bằng .visible).
func _gan_cham_than(n: Node3D, off: Vector3) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = "!"
	l.font = Settings.font(800)
	l.font_size = 120
	l.pixel_size = 0.0024
	l.modulate = Color(1.0, 0.8, 0.12)
	l.outline_size = 22
	l.outline_modulate = Color(0.22, 0.12, 0.0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	l.position = off
	l.visible = false
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(l)
	n.set_meta("cham_than", l)
	var tw: Tween = l.create_tween().set_loops()
	tw.tween_property(l, "position:y", off.y + 0.08, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(l, "position:y", off.y, 0.6).set_trans(Tween.TRANS_SINE)
	return l


## Người chỉ đường (data/viec_lam.json "chi_duong"): từ ngày 2 có dấu ! cho tới khi nói chuyện, tối đa đến ngày 4.
## Trả về câu chỉ đường, "" nếu không.
func _can_chi_duong(id: String) -> String:
	var g = GameState
	if g.day < 2 or g.day > 4 or g.flags.has("chi_duong_" + id):
		return ""
	for e in g.viec_db.get("chi_duong", []):
		if str(e["cu_dan"]) == id:
			return str(e["cau"])
	return ""


## Bắt đầu làm việc đã nhận (nói chuyện với chủ quán đúng khung giờ).
var viec_kho = null   # scripts/viec_kho_photo.gd (việc bưng bê, sắp kho ở quán photo)
var viec_tram = null  # scripts/viec_tram_photo.gd (scan hồ sơ, dán banner, cắt giấy ở quán photo)


func _bat_dau_viec(m: Dictionary) -> void:
	match str(m["id"]):
		"photo_kho":
			if viec_kho == null:
				viec_kho = preload("res://scripts/viec_kho_photo.gd").new()
				add_child(viec_kho)
			GameState.viec_bat_dau()
			_muc_tieu_viec = ""
			viec_kho.bat_dau(self, m)
		"photo_scan", "photo_banner", "photo_cat":
			if viec_tram == null:
				viec_tram = preload("res://scripts/viec_tram_photo.gd").new()
				add_child(viec_tram)
			GameState.viec_bat_dau()
			_muc_tieu_viec = ""
			viec_tram.bat_dau(self, m)
		_:
			_say("Anh Thắng", "Việc này anh chưa chuẩn bị xong, mai em quay lại nhé.", _xong_chu_photo, "")


func _menu_desk() -> void:
	var g = GameState
	if not g.can_stream():
		_show_result("Máy hỏng", "Máy tính đã hỏng hẳn, không bật được. Hãy mang ra cửa hàng đồ máy tính sửa.", [])
		return
	if g.stream_hours_left() <= 0:
		if g.stream_min_today >= float(g.STREAM_MAX_MIN) - 59.0:
			_show_result("Bàn stream", "Hôm nay bạn đã stream đủ 8 tiếng rồi. Nghỉ thôi.", [])
		else:
			_show_result("Bàn stream", "Sắp nửa đêm rồi, không đủ 1 tiếng để stream nữa.", [])
		return
	var body: String = "Bây giờ là %s. %s, độ bền %d%%. Hôm nay còn stream được %d tiếng.\nGiờ vàng 20:00 - 23:00 đông người xem nhất; ngoài giờ đó người xem ít hơn nhiều.\n\nChọn nội dung:" % [g.clock_str(), g.pc_name(), int(g.pc_dur), g.stream_hours_left()]
	var labels: Dictionary = {
		"game": "Chơi game (ổn định, ít rủi ro)",
		"chat": "Trò chuyện / hài (nhẹ nhàng)",
		"shock": "Thử thách gây sốc (nhiều view, nhưng vợ không thích, dễ bị chửi)",
	}
	var opts: Array = []
	for kind in ["game", "chat", "shock"]:
		opts.append({"label": str(labels[kind]), "cb": func(): _menu_stream_hours(kind)})
	opts.append({"label": "Thôi, chưa stream", "cb": _noop})
	hud.show_menu("Bàn stream", body, opts)


func _menu_stream_hours(kind: String) -> void:
	var g = GameState
	var opts: Array = []
	for h in range(1, mini(4, g.stream_hours_left()) + 1):
		var end_m: int = (int(g.minutes) + h * 60) % 1440
		opts.append({"label": "%d tiếng (đến %02d:%02d)" % [h, end_m / 60, end_m % 60], "cb": func(): _do_stream(kind, float(h))})
	opts.append({"label": "Quay lại", "cb": _menu_desk})
	hud.show_menu("Stream bao lâu?", "Bây giờ là %s. Còn %d tiếng stream hôm nay." % [g.clock_str(), g.stream_hours_left()], opts)


func _do_stream(kind: String, hours: float) -> void:
	var g = GameState
	game_live = false
	stream_kind = kind
	stream_rest = 0.0
	var start: float = g.minutes
	var end: float = start + hours * 60.0
	var at23: float = float(g.WIFE_SLEEP)
	# buổi stream vắt qua 23:00 khi vợ ở nhà -> dừng lại ở 23:00 cho cảnh vợ nhắc
	if start < at23 and end > at23 and start >= float(g.WIFE_HOME) and not g.new_house:
		var h1: float = (at23 - start) / 60.0
		stream_rest = hours - h1
		stream_res = g.do_stream(kind, h1)
		_play_live(stream_res, func(): hud.transition(_stream_2300, 0.8))
	else:
		stream_res = g.do_stream(kind, hours)
		_play_live(stream_res, func(): hud.transition(_stream_done_mid, 0.8))


## 23:00 — vợ đang ngủ trên giường lên tiếng
func _stream_2300() -> void:
	var w: Node3D = wives[1 if GameState.new_house else 0]
	w.visible = true
	w.position = w.get_meta("bed_pos")
	w.rotation = Vector3(0, 0, PI / 2.0)
	var origin: Vector3 = NEW_ORIGIN if GameState.new_house else OLD_ORIGIN
	var sz: Vector3 = NEW_SIZE if GameState.new_house else OLD_SIZE
	if not GameState.new_house and pt_root != null:
		player.teleport(_pt_g(Vector3(0.85, 1.0, 0.4)), _pt_yaw(0.58))    # ở bàn máy, nhìn về giường
	else:
		player.teleport(origin + Vector3(sz.x / 2.0 - 1.2, 1.0, -sz.z / 2.0 + 1.6), PI / 2.0)
	var t: String = "Anh ơi nghỉ đi, em không ngủ được đâu, sáng quá."
	hud.show_menu("Vợ (từ trên giường)  ·  23:00", t, [
		{"label": "Tắt stream", "cb": _stream_off},
		{"label": "Phớt lờ lời vợ, stream tiếp %s tiếng" % _fmt_h(stream_rest), "cb": _stream_ignore}], t, "stream_wife")


func _fmt_h(h: float) -> String:
	return str(int(h)) if absf(h - round(h)) < 0.01 else ("%.1f" % h).replace(".", ",")


func _stream_off() -> void:
	_say("Tôi", "Tôi off stream ở đây nhé anh em, hẹn gặp lại anh em vào ngày mai.", _stream_done, "stream_off")


func _stream_ignore() -> void:
	var g = GameState
	var extra: Dictionary = g.do_stream(stream_kind, stream_rest)
	g.apply({"wife": -g.IGNORE_WIFE_LOSS})
	for k in ["income", "donate", "ads", "growth"]:
		stream_res[k] = int(stream_res.get(k, 0)) + int(extra.get(k, 0))
	stream_res["hours"] = float(stream_res.get("hours", 0.0)) + float(extra.get("hours", 0.0))
	stream_res["extra_income"] = int(extra["income"])
	hud.transition(_stream_ignored_mid, 0.8)


func _stream_ignored_mid() -> void:
	var arr: Array = GameState.data.get("wife_ignore", [])
	var cmt: String = str(arr.pick_random()) if arr.size() > 0 else "\"Anh cứ làm đi.\""
	var t: String = "Bạn đeo tai nghe, stream tiếp (thêm %s). Vợ trùm chăn, quay mặt vào tường.\n\nTình cảm vợ -%d (còn %d)\n\nVợ: %s" % [
		GameState.fmt_money(int(stream_res.get("extra_income", 0))), GameState.IGNORE_WIFE_LOSS, GameState.wife, cmt]
	hud.show_menu("Phớt lờ lời vợ", t, [{"label": "Tiếp tục", "cb": _stream_done}], "Vợ: " + cmt, "")


func _stream_done() -> void:
	hud.transition(_stream_done_mid, 0.6)


## Bảng kết quả buổi stream
func _stream_done_mid() -> void:
	_reset_wives()
	var r: Dictionary = stream_res
	var g = GameState
	var lines: Array = []
	lines.append("Thời lượng: %s tiếng  ·  Bây giờ là %s" % [_fmt_h(float(r.get("hours", 0.0))), g.clock_str()])
	lines.append("Người xem đông nhất: %d" % int(r.get("viewers", 0)))
	lines.append("Donate: %s  ·  Quảng cáo: %s  ·  Tổng: %s" % [g.fmt_money(int(r.get("donate", 0))), g.fmt_money(int(r.get("ads", 0))), g.fmt_money(int(r.get("income", 0)))])
	lines.append("Follower mới: +%d (tổng %d)" % [int(r.get("growth", 0)), int(g.followers)])
	if r.has("chat") and r["chat"].size() > 0:
		lines.append("Chat: " + "  ·  ".join(PackedStringArray(r["chat"])))
	for n in r.get("notes", []):
		lines.append(str(n))
	if r.has("lines") and r["lines"].size() > 0:
		lines.append(", ".join(PackedStringArray(r["lines"])))
	hud.show_menu("KẾT THÚC BUỔI STREAM", "\n".join(PackedStringArray(lines)), [{"label": "Tiếp tục", "cb": _resume_play}])


func _menu_bed() -> void:
	var g = GameState
	var body: String = "Bây giờ là %s. Đi ngủ luôn đến 06:00 sáng mai?\n(Nếu không, 00:00 bạn sẽ tự đi ngủ.)" % g.clock_str()
	hud.show_menu("Đi ngủ", body, [
		{"label": "Ngủ đến 06:00", "cb": _sleep_now},
		{"label": "Chưa ngủ", "cb": _noop}])


func _sleep_now() -> void:
	game_live = false
	hud.transition(_sleep_mid, 1.0)


func _sleep_mid() -> void:
	_clear_robbers()
	_reset_wives()
	var lines: Array = GameState.sleep_early()
	_show_night_panel(lines, false)


func _menu_wife() -> void:
	var left: int = GameState.WIFE_TALK_MAX - GameState.talks_today
	var opts: Array = [{"label": "Nói chuyện (còn %d lần hôm nay)" % left, "disabled": left <= 0, "cb": _do_talk}]
	var has_j: bool = not _owned_of_type("jewelry").is_empty()
	opts.append({"label": "Tặng quà (trang sức)" if has_j else "Tặng quà (chưa có trang sức)", "disabled": not has_j, "cb": _menu_gift})
	opts.append({"label": "Thôi", "cb": _noop})
	hud.show_menu("Vợ", "Vợ đang ngồi nghỉ sau giờ làm, nhìn bạn. Tình cảm hiện tại: %d/100." % GameState.wife, opts)


func _owned_of_type(t: String) -> Array:
	var g = GameState
	var out: Array = []
	for id in g.items_db.get("items", {}).keys():
		if str(g.item_info(id).get("type", "")) == t and g.has_item(id):
			out.append(id)
	return out


func _menu_gift() -> void:
	var g = GameState
	var opts: Array = []
	for id in _owned_of_type("jewelry"):
		opts.append({"label": "%s (x%d)" % [g.item_name(id), g.count_item(id)], "cb": func(): _do_gift(id)})
	opts.append({"label": "Thôi", "cb": _noop})
	hud.show_menu("Tặng quà cho vợ", "Chọn món trang sức muốn tặng:", opts)


func _do_gift(id: String) -> void:
	var r: Dictionary = GameState.gift_wife(id)
	_show_result("Tặng quà", str(r["text"]), r["lines"])


func _do_talk() -> void:
	var r: Dictionary = GameState.talk_wife()
	_show_result("Vợ", str(r["text"]), r["lines"])


# ---------------------------------------------------------------- cửa hàng đồ máy tính

func _menu_shop(note: String) -> void:
	var g = GameState
	var body: String = (note + "\n\n") if note != "" else ""
	body += "Chủ cửa hàng: \"Đồ nghề xịn thì stream mới có người xem, donate mới về.\"\nĐang dùng: %s (độ bền %d%%), %d món đồ stream." % [g.pc_name(), int(g.pc_dur), g.gear.size()]
	hud.show_menu("Cửa hàng đồ máy tính", body, [
		{"label": "Xem dàn máy tính", "cb": _menu_shop_pc},
		{"label": "Xem đồ stream (mic, webcam, đèn, phông xanh, game)", "cb": _menu_shop_gear},
		{"label": "Sửa máy (800k, độ bền +40)", "disabled": g.money < 800000 or g.pc_dur >= 100.0, "cb": _shop_repair},
		{"label": "Hỏi xem cửa hàng có cần thợ không", "cb": func(): _hoi_viec("linh_kien")},
		{"label": "Rời đi", "cb": _noop}])


func _menu_shop_pc() -> void:
	var g = GameState
	var opts: Array = []
	var p: Array = g.pcs()
	for i in range(1, p.size()):
		var tier: int = i + 1
		var price: int = int(p[i]["price"])
		var lab: String = "%s — %s (+%d%% người xem)" % [str(p[i]["name"]), g.fmt_money(price), int(p[i]["view"])]
		if tier <= g.pc_level:
			lab = "%s — đã có" % str(p[i]["name"])
		opts.append({"label": lab, "disabled": tier <= g.pc_level or g.money < price, "cb": func(): _shop_after(g.buy_pc_tier(tier), _menu_shop_pc)})
	opts.append({"label": "Quay lại", "cb": func(): _menu_shop("")})
	hud.show_menu("Dàn máy tính", "Máy mạnh hơn: stream mượt, ít treo, nhiều người xem hơn. Bạn có %s." % g.fmt_money(g.money), opts)


func _menu_shop_gear() -> void:
	var g = GameState
	var opts: Array = []
	var all: Dictionary = g.items_db.get("gear", {})
	for id in all.keys():
		var it: Dictionary = all[id]
		var price: int = int(it["price"])
		var owned: bool = g.gear.has(id)
		var lab: String = "%s — %s (+%d%% xem, +%d%% donate)" % [str(it["name"]), g.fmt_money(price), int(it.get("view", 0)), int(it.get("donate", 0))]
		if owned:
			lab = "%s — đã có" % str(it["name"])
		var locked: bool = it.has("needs") and not g.gear.has(str(it["needs"]))
		if locked and not owned:
			lab += " (cần %s)" % str(all[str(it["needs"])]["name"])
		opts.append({"label": lab, "disabled": owned or locked or g.money < price, "cb": func(): _shop_after(g.buy_gear(id), _menu_shop_gear)})
	opts.append({"label": "Quay lại", "cb": func(): _menu_shop("")})
	hud.show_menu("Đồ stream", "Bạn có %s." % g.fmt_money(g.money), opts)


func _shop_repair() -> void:
	_shop_after(GameState.repair_pc(), func(): _menu_shop(""))


func _shop_after(r: Dictionary, back: Callable) -> void:
	hud.toast(str(r.get("text", "")), 2.5)
	back.call()


# ---------------------------------------------------------------- quán ăn

func _menu_food() -> void:
	var g = GameState
	var opts: Array = []
	for id in g.items_db.get("food_shop", []):
		var info: Dictionary = g.item_info(id)
		var price: int = int(info.get("buy", 0))
		opts.append({"label": "Mua %s (%s)" % [g.item_name(id).to_lower(), g.fmt_money(price)], "disabled": g.money < price, "cb": func(): _food_buy(id)})
	opts.insert(0, {"label": "Ăn suất cơm bình dân tại quán (35k)", "disabled": g.money < 35000, "cb": func(): _do_eat("com_suat", "Quán cơm")})
	opts.append({"label": "Rủ vợ đi ăn (600k, tăng tình cảm)", "disabled": g.money < 600000, "cb": func(): _do_eat("date", "Quán cơm")})
	opts.append({"label": "Hỏi xem quán có cần người làm không", "cb": func(): _hoi_viec("com")})
	opts.append({"label": "Rời đi", "cb": _noop})
	hud.show_menu("Quán cơm", "Cơm bình dân ăn tại chỗ, hoặc mua mang về (vào túi đồ, chọn trên thanh nhanh 1-5 rồi bấm F để ăn uống). Bạn có %s." % g.fmt_money(g.money), opts)


# ---------------------------------------------------------------- quán phở (A2 + A3)
func _menu_pho() -> void:
	var g = GameState
	var h: int = g.hour()
	if h < 6 or h >= 22:
		_show_result("Quán phở", "Quán đã dọn hàng. Phở bán từ 6 giờ sáng đến 10 giờ tối.", [])
		return
	var opts: Array = [
		{"label": "Ăn bát phở tái (45k)", "disabled": g.money < 45000, "cb": func(): _do_eat("pho_tai", "Quán phở")},
		{"label": "Ăn bát phở đặc biệt, thêm quẩy (70k)", "disabled": g.money < 70000, "cb": func(): _do_eat("pho_db", "Quán phở")},
		{"label": "Rủ vợ đi ăn phở (140k, tăng tình cảm)", "disabled": g.money < 140000, "cb": func(): _do_eat("pho_vo", "Quán phở")},
		{"label": "Hỏi xem quán có cần người làm không", "cb": func(): _hoi_viec("pho")},
		{"label": "Rời đi", "cb": _noop},
	]
	hud.show_menu("Quán phở", "Phở bò gia truyền, nồi nước dùng ninh xương từ 3 giờ sáng. Bạn có %s." % g.fmt_money(g.money), opts)


func _food_buy(id: String) -> void:
	var r: Dictionary = GameState.buy_item(id)
	hud.toast(str(r["text"]), 2.0)
	_menu_food()


# ---------------------------------------------------------------- chú Tư ve chai

func _menu_junk(note: String) -> void:
	var g = GameState
	var body: String = (note + "\n\n") if note != "" else ""
	body += "Chú Tư: \"Ve chai, đồng nát chú mua hết. Vàng bạc thì cháu mang sang tiệm vàng cạnh quán cơm ấy. À, chú còn có lockpick nếu cháu cần.\""
	var junk_n: int = 0
	for id in _owned_of_type("junk"):
		junk_n += g.count_item(id)
	var opts: Array = [{"label": "Bán hết ve chai (%d món)" % junk_n, "disabled": junk_n == 0, "cb": func(): _junk_after(g.sell_all_junk())}]
	for id in _owned_of_type("valuable"):
		var price: int = int(g.item_info(id).get("sell", 0))
		opts.append({"label": "Bán %s (%s/cái, có %d)" % [g.item_name(id).to_lower(), g.fmt_money(price), g.count_item(id)], "cb": func(): _junk_after(g.sell_items(id, 1))})
	var lp: int = int(g.item_info("lockpick").get("buy", 150000))
	if g.day >= g.LOCKPICK_DAY:
		opts.append({"label": "Mua lockpick (%s)" % g.fmt_money(lp), "disabled": g.money < lp, "cb": func(): _junk_after(g.buy_item("lockpick"))})
	opts.append({"label": "Rời đi", "cb": _noop})
	hud.show_menu("Chú Tư ve chai", body, opts)


# ---------------------------------------------------------------- nói chuyện với người đi đường

func _talk_npc(t: Node) -> void:
	var g = GameState
	var who: String = "%s (%s)" % [str(t.get_meta("npc_name", "Người qua đường")), str(t.get_meta("npc_role", ""))]
	var text: String = ""
	var id: String = str(t.get_meta("cu_dan", ""))
	var chi: String = _can_chi_duong(id) if id != "" else ""
	if chi != "":
		text = chi
		g.flags["chi_duong_" + id] = g.day
		if t.has_meta("cham_than"):
			(t.get_meta("cham_than") as Node3D).visible = false
	elif id != "" and _cu_dan_by_id.has(id):
		text = _cau_cu_dan(_cu_dan_by_id[id], bool(t.get_meta("in_group", false)))
	else:
		var lines: Dictionary = g.data.get("npc_lines", {})
		var pool: Array = lines.get("general", [])
		text = str(pool.pick_random()) if pool.size() > 0 else "Chào cậu."
	if t is Node3D and not t.has_meta("ngoi"):
		var to_p: Vector3 = player.global_position - (t as Node3D).global_position
		# người chơi ở lệch ít so với hướng mặt (trong ~50°) và NPC có động tác quay đầu thì chỉ quay đầu;
		# đứng sau lưng / lệch nhiều mới xoay cả người (xoay mượt)
		var lech: float = wrapf(atan2(-to_p.x, -to_p.z) - (t as Node3D).global_rotation.y, -PI, PI)
		var chi_quay_dau: bool = t.has_meta("npc") and (t.get_meta("npc") as Node3D).has_meta("nhin") and absf(lech) <= deg_to_rad(50.0)
		if not chi_quay_dau:
			var tw_q: Tween = create_tween()
			tw_q.tween_property(t, "rotation:y", (t as Node3D).rotation.y + lech, 0.45).set_trans(Tween.TRANS_SINE)
		_walk_anim(t as Node3D, false)
	if t is Node3D:
		if t.has_meta("npc"):
			_npc_nhin(t.get_meta("npc"), true)
		_dang_noi_voi = t
		for wk in walkers:
			if wk["node"] == t:
				wk["noi_chuyen"] = 2.0     # dừng lại nói chuyện (giữ nguyên khi thoại còn mở), xong mới đi tiếp
	_say(who, text, _noop, "")


## Câu thoại của một cư dân: lần đầu gặp thì tự giới thiệu; sau đó ưu tiên chuyện "nóng" (mình đang bị đòi nợ,
## mình nổi tiếng) mỗi thứ một lần mỗi ngày, rồi lần lượt hết các câu riêng (theo buổi) trước khi lặp lại.
func _cau_cu_dan(c: Dictionary, trong_nhom: bool) -> String:
	var g = GameState
	var id: String = str(c["id"])
	var k: String = "cd_" + id
	if not g.flags.has(k + "_gap"):
		g.flags[k + "_gap"] = true
		return str(c["gioi_thieu"])
	if id == "nam":
		var con: int = _gan_ngay_tien_nha()
		if con >= 0 and not g.flags.has(k + "_tien_%d" % g.day):
			g.flags[k + "_tien_%d" % g.day] = true
			var gia: String = g.fmt_money(g.RENT_NEW if g.new_house else g.RENT_OLD)
			if g.rent_owed > 0:
				return "Cháu còn nợ bà %s tiền nhà đấy. Bà thương cháu, nhưng bà già rồi cũng phải sống, cháu ạ." % g.fmt_money(g.rent_owed)
			if con == 0:
				return "Hôm nay là ngày đóng tiền nhà rồi đấy cháu. %s, tối nay bà trừ luôn nhé." % gia
			return "Còn %d ngày nữa là đóng tiền nhà đấy cháu, %s. Nhớ chuẩn bị cho bà nhé." % [con, gia]
		var lb: Array = _lich_ba_nam()
		if lb.size() == 2 and lb[0] == "o_nha" and lb[1] in ["bep", "an"]:
			var kb: String = k + "_" + str(lb[1]) + "_%d_%d" % [g.day, g.hour()]
			if not g.flags.has(kb):
				g.flags[kb] = true
				var cn: Array = BA_NAM_NAU if lb[1] == "bep" else BA_NAM_AN
				return str(cn[g.rng.randi_range(0, cn.size() - 1)])
	if g.danger >= 50 and str(c.get("nguy_hiem", "")) != "" and not g.flags.has(k + "_nh_%d" % g.day):
		g.flags[k + "_nh_%d" % g.day] = true
		return str(c["nguy_hiem"])
	if g.followers >= 100.0 and str(c.get("fan", "")) != "" and not g.flags.has(k + "_fan_%d" % g.day):
		g.flags[k + "_fan_%d" % g.day] = true
		return str(c["fan"])
	var pool: Array = (c.get("thoai", []) as Array).duplicate()
	var h: int = g.hour()
	if h < 11:
		pool.append_array(c.get("sang", []))
	elif h >= 18:
		pool.append_array(c.get("toi", []))
	if pool.is_empty():
		return "Chào cháu."
	var da: Array = g.flags.get(k + "_da", [])
	var chua: Array = []
	for i in pool.size():
		if not da.has(str(pool[i]).md5_text().substr(0, 8)):
			chua.append(pool[i])
	if chua.is_empty():
		da = []
		chua = pool
	var cau: String = str(chua[g.rng.randi_range(0, chua.size() - 1)])
	da.append(cau.md5_text().substr(0, 8))
	g.flags[k + "_da"] = da
	return cau


# ---------------------------------------------------------------- tiệm vàng bạc

func _menu_jewelry(note: String) -> void:
	var g = GameState
	var body: String = (note + "\n\n") if note != "" else ""
	body += "Chủ tiệm: \"Vàng bạc thật thì tiệm mua giá tốt. Muốn mua quà tặng vợ cũng có đây.\" Bạn có %s." % g.fmt_money(g.money)
	hud.show_menu("Tiệm vàng bạc", body, [
		{"label": "Bán trang sức", "disabled": _owned_of_type("jewelry").is_empty(), "cb": _menu_jewelry_sell},
		{"label": "Mua trang sức (để tặng vợ)", "cb": _menu_jewelry_buy},
		{"label": "Hỏi xem tiệm có cần người làm không", "cb": func(): _hoi_viec("vang")},
		{"label": "Rời đi", "cb": _noop}])


func _menu_jewelry_sell() -> void:
	var g = GameState
	var opts: Array = []
	for id in _owned_of_type("jewelry"):
		var price: int = int(g.item_info(id).get("sell", 0))
		opts.append({"label": "Bán %s (%s, có %d)" % [g.item_name(id).to_lower(), g.fmt_money(price), g.count_item(id)], "cb": func(): _jewelry_after(g.sell_items(id, 1), _menu_jewelry_sell)})
	opts.append({"label": "Quay lại", "cb": func(): _menu_jewelry("")})
	hud.show_menu("Bán trang sức", "Chọn món muốn bán:", opts)


func _menu_jewelry_buy() -> void:
	var g = GameState
	var opts: Array = []
	for id in g.items_db.get("items", {}).keys():
		var info: Dictionary = g.item_info(id)
		if str(info.get("type", "")) != "jewelry":
			continue
		var price: int = int(info.get("buy", 0))
		opts.append({"label": "%s — %s (+%d tình cảm khi tặng)" % [g.item_name(id), g.fmt_money(price), int(info.get("gift", 0))], "disabled": g.money < price, "cb": func(): _jewelry_after(g.buy_item(id), _menu_jewelry_buy)})
	opts.append({"label": "Quay lại", "cb": func(): _menu_jewelry("")})
	hud.show_menu("Mua trang sức", "Bạn có %s. Đồ mua sẽ vào túi đồ." % g.fmt_money(g.money), opts)


func _jewelry_after(r: Dictionary, back: Callable) -> void:
	hud.toast(str(r.get("text", "")), 2.5)
	if _owned_of_type("jewelry").is_empty() and back == Callable(self, "_menu_jewelry_sell"):
		_menu_jewelry(str(r.get("text", "")))
		return
	back.call()


func _junk_after(r: Dictionary) -> void:
	if hud.menu_open:
		return
	_menu_junk(str(r.get("text", "")))


# ---------------------------------------------------------------- cổng công trường

func _menu_gate() -> void:
	var g = GameState
	if g.flags.has("site_open"):
		return
	if g.day < g.SITE_DAY:
		_show_result("Bảo vệ", "Này! Công trường cấm vào, đi chỗ khác chơi!", [])
		return
	if not g.has_item("lockpick"):
		_show_result("Cổng công trường", "Cánh cổng tôn bị khóa bằng một ổ khóa rỉ sét. Cần lockpick để cạy.", [])
		return
	hud.show_menu("Cổng công trường", "Ổ khóa rỉ sét. Bạn có %d lockpick. Thử cạy? (khoảng 15 phút, lockpick có thể gãy)\nBên trong vẫn có bảo vệ đi tuần với đèn pin. Giữ Ctrl để cúi người, khó bị phát hiện hơn." % g.count_item("lockpick"), [
		{"label": "Cạy khóa", "cb": _do_pick},
		{"label": "Thôi", "cb": _noop}])


func _do_pick() -> void:
	var r: Dictionary = GameState.pick_lock()
	if bool(r["ok"]) and is_instance_valid(site_gate):
		site_gate.visible = false
		site_gate.collision_layer = 0
		site_gate.remove_meta("interact")
		hud.set_objective("")
	_show_result("Cạy khóa", str(r["text"]), [])


# ---------------------------------------------------------------- dùng đồ, hướng dẫn

func _use_item() -> void:
	if hud.menu_open or hud.fading or not game_live or using_item or digging:
		return
	var id: String = GameState.selected_id()
	var info: Dictionary = GameState.item_info(id) if id != "" else {}
	if info.has("use"):
		# đưa lên miệng ăn / uống rồi mới tính
		using_item = true
		var drink: bool = str(info.get("type", "")) == "drink"
		player.play_use("drink" if drink else "eat", 1.6)
		await get_tree().create_timer(1.6).timeout
		using_item = false
	var r: Dictionary = GameState.use_selected()
	var t: String = str(r["text"])
	if r.has("lines") and r["lines"].size() > 0:
		t += "  (" + ", ".join(PackedStringArray(r["lines"])) + ")"
	hud.toast(t, 3.0)


func _on_item_first(id: String) -> void:
	if id != "lockpick":
		return
	call_deferred("_lockpick_tutorial")


func _lockpick_tutorial() -> void:
	var t: String = "Bạn vừa có một chiếc lockpick — dụng cụ cạy khóa.\n\nKhu CÔNG TRƯỜNG BỎ HOANG (hàng rào tôn, cạnh nhà cho thuê) có cổng đang khóa và bảo vệ canh suốt ngày đêm. Phải chờ thời cơ khi bảo vệ không gác cổng, rồi đến nhìn vào ổ khóa và bấm E để cạy."
	if hud.menu_open:
		await get_tree().create_timer(0.1).timeout
		while hud.menu_open:
			await get_tree().process_frame
	hud.show_menu("HƯỚNG DẪN: LOCKPICK", t, [{"label": "Đã hiểu", "cb": _noop}], t, "tut_lockpick")
	hud.set_objective("Chờ thời cơ cạy cổng công trường bỏ hoang")


func _menu_kitchen() -> void:
	var g = GameState
	hud.show_menu("Góc bếp", "Bình nước lọc và vài gói mì tôm trong tủ.", [
		{"label": "Uống nước (miễn phí, 5 phút)", "cb": func(): _do_eat("water")},
		{"label": "Nấu mì tôm (15k, 20 phút)", "disabled": g.money < 15000, "cb": func(): _do_eat("noodle")},
		{"label": "Thôi", "cb": _noop}])


func _do_eat(kind: String, quan: String = "Quán ăn") -> void:
	var r: Dictionary = GameState.eat(kind)
	_show_result(quan, str(r["text"]), r["lines"])


func _menu_creditor(note: String) -> void:
	var g = GameState
	var m: Dictionary = g.next_milestone()
	var body: String = ""
	if note != "":
		body = note + "\n\n"
	body += "Nợ còn lại: %s\nĐã trả: %s\nMốc kế tiếp: ngày %d, cần tổng đã trả %s (còn thiếu %s)\nTiền trong túi: %s" % [
		g.fmt_money(g.remaining_debt()), g.fmt_money(g.paid), int(m["day"]), g.fmt_money(int(m["need"])),
		g.fmt_money(maxi(0, int(m["need"]) - g.paid)), g.fmt_money(g.money)]
	var opts: Array = []
	for amt in [1_000_000, 5_000_000, 10_000_000]:
		opts.append({"label": "Trả %s" % g.fmt_money(amt), "disabled": g.money < amt, "cb": func(): _pay(amt)})
	opts.append({"label": "Trả hết số tiền đang có", "disabled": g.money <= 0, "cb": func(): _pay(GameState.money)})
	opts.append({"label": "Rời đi", "cb": _noop})
	hud.show_menu("Nhà chủ nợ", body, opts)


func _pay(amount: int) -> void:
	var a: int = GameState.pay_debt(amount)
	if GameState.finished:
		_show_ending()
		return
	_menu_creditor("Bạn đã trả %s." % GameState.fmt_money(a))


func _menu_casino() -> void:
	var g = GameState
	if g.hour() < 14:
		_show_result("Đóng cửa", "Chỗ này chỉ mở từ 14:00 trở đi. Bây giờ mới %s." % g.clock_str(), [])
		return
	var body: String = "Đỏ đen: cược gấp đôi, nhưng xác suất thắng chỉ khoảng 47%. Mỗi ván mất khoảng 30 phút, việc chạy hàng mất 3 tiếng, và vợ có thể phát hiện."
	var opts: Array = []
	for bet in [200_000, 1_000_000, 5_000_000]:
		opts.append({"label": "Cược %s" % g.fmt_money(bet), "disabled": g.money < bet, "cb": func(): _menu_color(bet)})
	opts.append({"label": "All-in (tất cả tiền đang có)", "disabled": g.money <= 0, "cb": func(): _menu_color(GameState.money)})
	opts.append({"label": "Nhận việc chạy hàng lạ (+1,5–3tr, rủi ro bị đánh)", "cb": _do_gray})
	opts.append({"label": "Vay nóng 10tr (nợ tăng thêm 13tr, nguy hiểm tăng)", "cb": _do_loan})
	opts.append({"label": "Hỏi xem có cần người trông bàn không", "cb": func(): _hoi_viec("bida")})
	opts.append({"label": "Rời đi", "cb": _noop})
	hud.show_menu("Chỗ đỏ đen", body, opts)


func _menu_color(bet: int) -> void:
	hud.show_menu("Chọn màu", "Bạn cược %s. Chọn màu:" % GameState.fmt_money(bet), [
		{"label": "ĐỎ", "cb": func(): _do_gamble(bet, true)},
		{"label": "ĐEN", "cb": func(): _do_gamble(bet, false)},
		{"label": "Thôi, không cược", "cb": _noop}])


func _do_gamble(bet: int, red: bool) -> void:
	var r: Dictionary = GameState.gamble(bet, red)
	_show_result("Đỏ đen", str(r["text"]), r["lines"])


func _do_gray() -> void:
	var r: Dictionary = GameState.gray_job()
	_show_result("Việc xám", str(r["text"]), r["lines"])


func _do_loan() -> void:
	var r: Dictionary = GameState.take_loan()
	_show_result("Vay nóng", str(r["text"]), r["lines"])


const DIG_SECONDS: float = 5.0
var digging: bool = false
var using_item: bool = false


## Bấm E vào đụn rác / đụn lá: hai tay bới trong 5 giây rồi ra kết quả (không hỏi lại).
func _dig_start(t: Node) -> void:
	if digging or not is_instance_valid(t):
		return
	digging = true
	player.locked = true
	var tp: Vector3 = (t as Node3D).global_position
	var d: Vector3 = tp - player.global_position
	var yaw: float = player.rotation.y + wrapf(atan2(-d.x, -d.z) - player.rotation.y, -PI, PI)
	var dist: float = Vector2(d.x, d.z).length()
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(player, "rotation:y", yaw, 0.3)
	tw.tween_method(player.set_pitch, player.pitch, -clampf(atan2(1.1, maxf(dist, 0.3)), 0.6, 1.1), 0.3)
	player.play_dig(DIG_SECONDS)
	var fx: CPUParticles3D = _dig_fx(t)
	var vis: Node3D = (t as Node).get_node_or_null("vis") as Node3D
	var shake: Tween = null
	if vis != null:
		shake = create_tween().set_loops()
		shake.tween_property(vis, "scale", Vector3(1.04, 0.93, 1.04), 0.22)
		shake.tween_property(vis, "scale", Vector3(0.98, 1.02, 0.98), 0.22)
	await get_tree().create_timer(DIG_SECONDS).timeout
	if shake != null:
		shake.kill()
	player.stop_dig()
	if is_instance_valid(fx):
		fx.emitting = false
		get_tree().create_timer(1.2).timeout.connect(fx.queue_free)
	digging = false
	player.locked = false
	if not is_instance_valid(t):
		return
	var kind: String = str(t.get_meta("pile", "trash"))
	piles.erase(t)
	t.remove_meta("interact")
	if vis != null:
		var tw2: Tween = create_tween()
		tw2.tween_property(vis, "scale", Vector3(1.25, 0.08, 1.25), 0.4)
		tw2.tween_callback(t.queue_free)
	else:
		t.queue_free()
	var r: Dictionary = GameState.dig_pile(kind)
	_show_result(str(r["title"]), str(r["text"]), r["lines"])


## Lá vụn / rác bắn tung lên khi bới.
func _dig_fx(t: Node) -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.06, 0.04)
	p.mesh = q
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	p.material_override = m
	p.amount = 40
	p.lifetime = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.22
	p.direction = Vector3(0, 1, 0)
	p.spread = 55.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.2
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(0.55, 0.36, 0.2))
	g.set_color(1, Color(0.78, 0.6, 0.35))
	p.color_initial_ramp = g
	p.position = (t as Node3D).global_position + Vector3(0, 0.25, 0)
	add_child(p)
	p.emitting = true
	return p
