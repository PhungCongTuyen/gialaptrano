# -*- coding: utf-8 -*-
# Đồ nhỏ phòng trọ làm bằng Tripo (text -> model, Smart Mesh Nexus v2): dàn máy tính hiện đại, đồ bếp, bình nước, mâm cơm.
# glb gốc ở _tam/tripo/pt/<ten>.glb (tải từ Tripo Studio). Chạy: R = ".../gialaptrano/"; exec(no60_lib.py);
#   exec(tripo_nhap.py); exec(phong_tro_tripo.py)  -> models/phong_tro/tp_<ten>.glb + textures/phong_tro/tp_<ten>_*.png
# Phần tử thứ 4 (nếu có) = NGHIENG (lật quanh Y, cho mô hình Tripo bị dựng đứng như bàn phím).
# KICH: (rộng X, sâu Y, cao Z) tính bằng mét, 0 = để tự theo tỉ lệ (co giãn đều theo trục đã cho).
DO_PT = [
    ("man_hinh", (0.62, 0, 0), 1024), ("ban_phim", (0.36, 0, 0), 1024, -1.5708), ("chuot", (0, 0.125, 0), 512),
    ("case_pc", (0, 0, 0.46), 1024), ("tai_nghe", (0.19, 0, 0), 512), ("mic", (0, 0, 0.22), 512),
    ("webcam", (0.095, 0, 0), 512), ("coc", (0, 0, 0.1), 512), ("o_cam", (0.32, 0, 0), 512),
    ("bep_ga", (0.34, 0, 0), 1024), ("noi_com", (0, 0, 0.25), 1024), ("am", (0, 0, 0.25), 512),
    ("ro_bat", (0, 0, 0.3), 1024), ("binh_ga", (0, 0, 0.58), 1024), ("mam_com", (0.55, 0, 0), 2048),
    ("binh_nuoc", (0, 0, 0.95), 1024), ("giuong", (2.0, 1.4, 0), 2048),
]
# góc xoay thêm (giường: giữ đầu giường ở -X như pt_giuong)
XOAY_PT = {"giuong": 1.5708}
import os
CHI = globals().get("PT_CHI")
LOG_PT = []
for ten, kich, co, *ng in DO_PT:
    if CHI and ten not in CHI: continue
    src = R + "_tam/tripo/pt/" + ten + ".glb"
    if not os.path.exists(src): LOG_PT.append(ten + ": thieu"); continue
    tri = nhap_tripo(R, src, "tp_" + ten, "phong_tro", "phong_tro", kich, XOAY_PT.get(ten, 0.0), co, ng[0] if ng else 0.0)
    LOG_PT.append("tp_%s: %s" % (ten, tri))
