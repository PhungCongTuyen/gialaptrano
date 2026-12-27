extends SceneTree
## Ghi lại dáng thật của bà (vị trí, xoay từng xương, hệ người) -> /tmp/dang_<việc>.bin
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
	var het: Callable
	if v == "sang":
		q.dat_gio(4.9, true)
		await process_frame
		q.dat_gio(5.9, false)
		het = func() -> bool: return q.trang == "mo"
	elif v == "toi":
		q.dat_gio(21.6, false)
		het = func() -> bool: return q.trang == "dong"
	else:
		var c: int = int(v.right(1))
		q.goi(c, v.left(-1))
		while q.khach[c]["tt"] != "co" or q.viec:
			await process_frame
			ghi(q)
		q.uong_xong(c)
		await process_frame
		await process_frame
		het = func() -> bool: return q.hang_doi.size() == 0 and not q.viec
	while not het.call() and n < 30000:
		await process_frame
		ghi(q)
	var f: FileAccess = FileAccess.open("/tmp/dang_%s.bin" % v, FileAccess.WRITE)
	f.store_buffer(o.to_byte_array())
	f.close()
	var t: FileAccess = FileAccess.open("/tmp/dang_ten.json", FileAccess.WRITE)
	t.store_string(JSON.stringify({"ten": ten, "J": ten.map(func(x: String) -> Array: return [q.ba.J[x].x, q.ba.J[x].y, q.ba.J[x].z])}))
	t.close()
	print("DONG ", v, " ", n)
	quit()
var n: int = 0
var o: PackedFloat32Array = PackedFloat32Array()
var ten: Array = []
func ghi(q: QuanTra) -> void:
	n += 1
	var g: NguoiDong = q.ba
	if ten.size() == 0:
		for t in g._i: ten.append(t)
	if n % 5: return
	var gh: Transform3D = g.global_transform.affine_inverse() * g.ghe
	o.append_array([n, g.ngoi_w, gh.origin.x, gh.origin.y, gh.origin.z, gh.basis.get_euler().y, g.toc, 0.0])
	for t in ten:
		var p: Vector3 = g._P[t]
		var d: Quaternion = g._D[t]
		o.append_array([p.x, p.y, p.z, d.x, d.y, d.z, d.w])
