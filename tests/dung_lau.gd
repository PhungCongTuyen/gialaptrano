extends SceneTree
## Tìm chỗ bà đứng đực ra: đang có lộ trình mà gần như không nhúc nhích quá 0,9 giây. -- <sang|toi|tra0...>
func _initialize() -> void:
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	var q: QuanTra = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	var v: String = OS.get_cmdline_user_args()[0]
	if v == "toi": q.dat_gio(21.6, false)
	elif v == "sang":
		q.dat_gio(4.9, true)
		await process_frame
		q.dat_gio(5.9, false)
	else: q.goi(int(v.right(1)), v.left(-1))
	var n: int = 0
	var y: int = 0
	var tong: int = 0
	var cu: Vector3
	var cy: float = 0.0
	while n < 20000 and not ((v == "toi" and q.trang == "dong") or (v == "sang" and q.trang == "mo") or (q.trang == "mo" and v != "toi" and q.khach[int(v.right(1))]["tt"] == "co")):
		await process_frame
		n += 1
		var p: Vector3 = q.ba.global_position
		if p.distance_to(cu) < 0.002 and absf(q.ba.global_rotation.y - cy) < 0.004 and q.ba._lt.size() > 0 and not q.ba._lt.has("ngoi"):
			y += 1
		else:
			if y > 27: print("đứng ", y, " khung @", n, " ", q.dang)
			if y > 27: tong += y
			y = 0
		cu = p
		cy = q.ba.global_rotation.y
	print("XONG ", v, " khung=", n, " đứng thừa=", tong)
	quit()
