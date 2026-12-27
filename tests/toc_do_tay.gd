extends SceneTree
## Việc nào của bà làm khựng khung hình: in các khung tính lâu hơn 8 ms. -- <việc>
func _initialize() -> void:
	var bd: BaiGia = BaiGia.new()
	root.add_child(bd)
	var q: QuanTra = QuanTra.new()
	bd.add_child(q)
	await process_frame
	q.dung(bd)
	q.dat_gio(9.0, true)
	for i in 5: await process_frame
	q.goi(0, OS.get_cmdline_user_args()[0])
	var cu: int = Time.get_ticks_usec()
	var n: int = 0
	var tong: int = 0
	while q.khach[0]["tt"] != "co":
		await process_frame
		var t: int = Time.get_ticks_usec()
		tong += t - cu
		if t - cu > 8000: print("khung ", n, " ", q.dang, " %.1f ms" % ((t - cu) / 1000.0))
		cu = t
		n += 1
	print("tb %.2f ms" % (tong / 1000.0 / n))
	quit()
