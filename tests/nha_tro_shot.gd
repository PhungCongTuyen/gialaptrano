extends Node
## Nhà cấp 4 mình thuê: chính diện, chéo, xa bên kia đường, ban đêm, trên cao.
func _dir() -> String:
	var d: String = ProjectSettings.globalize_path("res://_tam/shots/")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png(_dir() + "%s.png" % n)
	print("saved ", n)

func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

var m
var cam: Camera3D

func cam_at(pos: Vector3, at: Vector3, fov: float = 60.0) -> void:
	if cam == null:
		cam = Camera3D.new()
		m.add_child(cam)
	cam.fov = fov
	cam.global_position = pos
	cam.look_at(at)
	cam.current = true

func gio(h: float) -> void:
	GameState.minutes = h * 60.0
	m._apply_time()
	m._update_world_force()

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
	m.hud.visible = false
	GameState.day = 3
	gio(9.5)
	m._exit_room()
	await wait(1.0)
	var sp: Dictionary = m.door_spots["door_old"]
	var p: Vector3 = sp["pos"]
	var yaw: float = float(sp["yaw"])
	var f: Vector3 = -Vector3(-sin(yaw), 0, -cos(yaw))   # hướng nhìn từ chỗ đứng vào cửa (chỗ đứng quay mặt ra phố)
	var side: Vector3 = Vector3(f.z, 0, -f.x)
	var cua: Vector3 = p + f * 1.5
	print("CUA ", cua, " f ", f)
	cam_at(cua - f * 9.0 + Vector3(0, 1.65, 0), cua + Vector3(0, 2.0, 0), 62)
	await wait(0.5)
	shot("nt1_chinh_dien")
	cam_at(cua - f * 4.5 + side * 3.5 + Vector3(0, 1.65, 0), cua + Vector3(0, 1.6, 0), 60)
	await wait(0.4)
	shot("nt2_cheo_phai")
	cam_at(cua - f * 4.0 - side * 4.5 + Vector3(0, 1.65, 0), cua + Vector3(0, 1.6, 0), 60)
	await wait(0.4)
	shot("nt3_cheo_trai")
	cam_at(cua - f * 2.2 + Vector3(0, 1.6, 0), cua + Vector3(0, 1.3, 0), 60)
	await wait(0.4)
	shot("nt4_gan_cua")
	cam_at(cua - f * 14.0 + side * 2.0 + Vector3(0, 9.0, 0), cua + Vector3(0, 2.5, 0), 55)
	await wait(0.4)
	shot("nt5_tren_cao")
	# nhà hàng xóm bên phải (về phía -side)
	var nb: Vector3 = cua - side * 3.45
	cam_at(nb - f * 10.0 + Vector3(0, 1.65, 0), nb + Vector3(0, 4.0, 0), 66)
	await wait(0.4)
	shot("nb1_chinh_dien")
	cam_at(nb - f * 5.0 + side * 6.0 + Vector3(0, 1.65, 0), nb + Vector3(0, 4.5, 0), 66)
	await wait(0.4)
	shot("nb2_tu_ben_trai")
	cam_at(nb - f * 3.2 - side * 1.0 + Vector3(0, 1.6, 0), nb + Vector3(0, 1.2, 0), 62)
	await wait(0.4)
	shot("nb3_tang_tret")
	cam_at(nb - f * 16.0 + side * 3.0 + Vector3(0, 14.0, 0), nb + Vector3(0, 7.0, 0), 55)
	await wait(0.4)
	shot("nb4_tren_cao")
	gio(20.5)
	await wait(0.6)
	cam_at(cua - f * 7.0 + side * 1.5 + Vector3(0, 1.65, 0), cua + Vector3(0, 1.8, 0), 62)
	await wait(0.5)
	shot("nt6_dem")
	print("XONG_NT")
	get_tree().quit()
