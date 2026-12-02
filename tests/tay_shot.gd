extends Node
## Góc thứ nhất có thân đầy đủ: lúc thường không có tay nổi; xem đồng hồ / cầm đồ thì tay mới hiện.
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
	GameState.minutes = 10.0 * 60.0
	m._apply_time()
	m._update_world_force()
	m._exit_room()
	await wait(1.0)
	var pl = m.player
	pl.held_id = ""
	pl.set_pitch(0.0)
	await wait(0.6)
	shot("tay1_thang")
	pl.set_pitch(-0.7)
	await wait(0.4)
	shot("tay2_cui_vua")
	pl.set_pitch(-1.15)
	await wait(0.4)
	shot("tay3_cui_han")
	pl.set_physics_process(false)
	pl._cap_nhat_than(1.4)
	await wait(0.55)
	shot("tay4_di_cui")
	pl._cap_nhat_than(0.0)
	pl.set_pitch(-0.25)
	pl.watch_raised = true
	await wait(0.7)
	shot("tay5_xem_dong_ho")
	pl.watch_raised = false
	await wait(0.5)
	shot("tay6_ha_tay")
	print("tay_r visible=", pl.arm_r.visible, " wrist visible=", pl.wrist.visible)
	get_tree().quit()
