extends SceneTree
## Độ phân giải ở cả ba chế độ màn hình: -- <thư mục ảnh>. Trả lại cài đặt cũ khi xong.
func _initialize() -> void:
	var a: String = OS.get_cmdline_user_args()[0]
	var cd: Node = root.get_node("CaiDat")
	var cu: Dictionary = cd.da_luu.duplicate()
	cd.cho_doi_cua_so = true
	var bd: Node = load("res://scenes/ban_do.tscn").instantiate()
	root.add_child(bd)
	cd.gan(bd)
	bd.toi("Phòng trọ - giữa phòng")
	print("XONG_DT ds=", cd.muc("phan_giai")["gt"])
	for c in [[1, 0], [1, 1], [1, 3], [2, 1], [0, 1], [0, 0]]:
		cd.gt["man_hinh"] = c[0]
		cd.gt["phan_giai"] = c[1]
		cd.luu()
		for i in 50: await process_frame
		print("XONG_DT che do=%d pg=%s -> mode=%d cua so=%s ti le 3D=%.3f" % [c[0], cd.muc("phan_giai")["gt"][c[1]], root.mode, root.size, root.scaling_3d_scale])
	var o: Control = load("res://scripts/giao_dien/tuy_chon.gd").new()
	cd.gt["man_hinh"] = 1
	cd.gt["phan_giai"] = 3
	cd.luu()
	root.add_child(o)
	for i in 20: await process_frame
	o._ds.get_child(2).grab_focus()
	for i in 30: await process_frame
	root.get_texture().get_image().save_png(a + "/pg.png")
	for k in cu: cd.gt[k] = cu[k]
	cd.cho_doi_cua_so = false
	cd.luu()
	quit()
