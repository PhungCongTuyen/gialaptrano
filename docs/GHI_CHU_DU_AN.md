# 60 NGÀY: ghi chú dự án (đọc trước mỗi phiên làm việc)

File này giữ các tiêu chí đã chọn, cách làm, kế hoạch và trạng thái hiện tại, để phiên chat mới vẫn đủ ngữ cảnh.
Sửa file này mỗi khi có quyết định mới. Mục "Trạng thái" và "Việc tiếp theo" cập nhật cuối mỗi đợt làm.

## 1. Người dùng muốn gì

- Trả lời tiếng Việt, ngắn gọn, luôn kèm ảnh chụp kết quả chạy thật trong Godot. Chất lượng "dev game 20 năm".
- Chân thực kiểu phố Việt Nam / Hà Nội là ưu tiên số một. Dựng thứ mới thì tìm ảnh tham khảo trước.
- Thoại kiểu phụ đề phim: chữ trắng viền đen, tên người nói vàng, không nền, không nút "Tiếp tục". Câu nào cũng phải có tiếng
  (edge-tts; cần người dùng cho phép chạy mạng).
- Đi lại không kẹt, nhặt được mọi đồ cần nhặt: tự chạy thử trước khi báo xong.
- Chỉ commit / push khi người dùng bảo. Commit kết thúc bằng 2 dòng Co-Authored-By / Claude-Session; tác giả
  `PhungCongTuyen <PhungCongTuyen@users.noreply.github.com>`.
- Khi người dùng nói "không đúng / chưa được": bỏ hướng sai, làm lại từ chỗ đúng gần nhất, không vá chồng lên.
- Không ghi API key / mật khẩu thay người dùng; không đăng nhập thay.

## 2. Máy và đồng bộ

| Nơi | Đường dẫn | Ghi chú |
|---|---|---|
| GitHub | PhungCongTuyen/gialaptrano, nhánh main | Push từ Mac bị từ chối (tài khoản `tuyenpc-tom` không có quyền): tạo `git bundle` trên Mac, đưa về container, push từ container |
| Mac | /Users/tuyenpc/gialaptrano | Godot 4.7.2 `/Users/tuyenpc/Downloads/Godot.app/Contents/MacOS/Godot`, Blender 5.3 có MCP |
| Windows | E:\gialaptrano | git qua Blender MCP: stash `*.import` + project.godot → pull --ff-only → stash pop |
| Container | /home/claude/No60Ngay | có thêm phần thử nghiệm MPFB giám đốc: KHÔNG commit (giam_doc_mpfb.py, tests/mat_gd_shot.*, các hunk main.gd có giam_doc_model / giam_doc_mpfb / high-poly / "roughness_texture != null") |

- Đưa file sang Mac: tar vào /mnt/user-data/outputs/sync → device_commit_files vào `_cap_nhat/` → giải nén trong Blender Python
  (mode 0o755 cho thư mục, 0o644 cho file).
- main.gd cho Mac = `git show HEAD:scripts/main.gd` + patch đã lọc bỏ các hunk MPFB.
- Chạy Godot trên Mac qua subprocess trong Blender: `--headless --path R --import`, rồi chạy test `res://tests/<test>.tscn`,
  đợi ~90 giây (stdout bị đệm tới khi thoát), ảnh ở `_tam/shots/<test>/`. `_tam/` có `.gdignore`.
- Blender MCP hay tắt: mở lại bằng computer_open_application `org.blenderfoundation.blender`, đợi 15 giây.

## 3. Quy ước kỹ thuật

- Toạ độ Blender (x, y, z) → Godot (x, z, -y). Mặt trước đồ vật quay về Blender -Y.
- Xuất mô hình bằng `write_glb` (tools/blender/no60_lib.py), không dùng exporter glTF của Blender (treo).
  `write_glb` không mang texture: texture gắn trong Godot theo TÊN VẬT LIỆU (town.gd `_nha_mat`, `_vp_fix`, ...).
- Tấm phẳng một lớp: write_glb có thể lật pháp tuyến → vật liệu Godot dùng `CULL_DISABLED`.
- Va chạm: hộp theo toạ độ model (town.gd `_nha_model` danh sách `khoi`, main.gd `COL_BOXES`), không dùng bao lồi.
- Nhà bà Năm (tools/blender/nha_chu_tro.py): W 4,2; F1 3,5; F2 6,7; F3 9,9; phòng khách tới y 6,4; bếp y 6,6..10;
  cầu thang x 0,85..1,75; chiếu nghỉ + cửa phòng ngủ tầng 2.

## 4. Tripo (tạo mô hình 3D)

- Kết nối qua connector Tripo Studio MCP (dùng credit Studio của người dùng). Credit API riêng đang = 0, không dùng.
- Quy trình: `tripo_text_to_model` → chờ task → `tripo_export_model` glb → `tripo_get_model_export` lấy link →
  tải bằng `curl` trên Mac (urllib bị chặn 403) vào `_tam/tripo/`.
- Godot KHÔNG đọc được glb nén meshopt của Tripo → nhập vào Blender, chỉnh cỡ / hướng (Tripo nhìn về +X), xuất lại bằng
  write_glb; tách 3 texture (màu / pháp tuyến / nhám-kim loại: kênh G nhám, B kim loại). JPG do Blender ghi có khi Godot
  không đọc được: ghi PNG rồi chuyển bằng `sips -s format jpeg`.
- Gắn vào game: main.gd `_gan_mo_hinh_tripo(n, ten, tex, pos, duoi, hai_mat)`.
- Viết prompt rõ hình dáng và tỉ lệ ("ONE bay", "4 m wide 12 m tall", "flat facade") + negative_prompt, vì Tripo hay tự
  làm rộng / lõm.
- Đồ nhỏ: `tools/blender/tripo_nhap.py` `nhap_tripo(R, SRC, TEN, NHOM, NHOM_TEX, KICH, XOAY)` (quay mặt trước về -Y,
  co theo kích thước thật, gốc tâm đáy). Godot: `_pt_tripo(root, cols, tp, pos, yaw)` cho phòng trọ; vải / nhựa / gỗ
  để metallic = 0 (Tripo hay đánh dấu nhầm là kim loại).
- Đã có: tivi CRT (`models/nha/tivi_tripo.glb`), mặt tiền nhà ống (`models/nha/mat_tien_ba_tripo.glb`,
  tools/blender/tripo_mat_tien.py), phòng trọ: tp_tu_vai, tp_ban_an, tp_tu_nhua, tp_ban_may (models/phong_tro).
- Mô hình người dùng tự làm trên web Tripo (vd. ghế văn phòng) KHÔNG hiện qua MCP: nhờ người dùng tải glb bỏ vào
  `_tam/tripo/` trên Mac.

## 5. Đã làm (tóm tắt)

- Quán photocopy: 4 minigame, ảnh nền Blender (commit 6ee623d).
- Nhà bà Năm (commit 0ba51b9): vào trong nhà, cầu thang (bà gọi xuống), bếp + cửa bếp, lịch sinh hoạt (nấu 3 bữa, ăn ở bàn
  bếp, đi chợ / siêu thị / đi dạo khoá cửa, xem tivi, 20h ngủ), tư thế nấu ăn, tranh ảnh, đồng hồ + lịch bloc theo giờ game,
  nội thất vân gỗ / vôi / gạch men.
- Sau 0ba51b9, chưa commit: tivi CRT Tripo, mặt tiền nhà ống Tripo (tầng 2, 3, mái), tầng trệt đổi sang vữa vàng nhạt
  (`vua_vang_nhat.png`) cho cùng màu mặt tiền; phòng trọ: tủ vải, bàn inox, tủ nhựa, thân bàn máy bằng Tripo, quạt cây
  dùng chung mô hình quạt nhà bà (quat_cay_than / _dau / _canh, quay khi ở trong phòng); docs/GHI_CHU_DU_AN.md.
  Tủ vải + bàn inox làm lại bằng image-to-model theo ảnh mẫu người dùng (upload grant + curl PUT từ Mac).
  Quạt trần phòng trọ dùng chung quat_tran_than + quat_tran_canh của nhà bà (quay khi ở trong phòng).
  Hai ghế đẩu cạnh bàn inox dùng models/ban_ghe/ghe_nhua_xanh.glb / ghe_nhua_do.glb (ghế quán trà đá).

## 6. Kế hoạch còn lại

1. Siêu thị lớn gộp 4 căn F10–F13 (dãy F, phía đông), có nội thất; bà Năm đi siêu thị vào đó (`door_spots["sieu_thi"]`).
2. Nội thất quán phở (A2+A3) và quán cơm (A5+A6): người dân và người chơi vào ngồi ăn; cần tư thế ngồi ăn
   (SkeletonModifier3D như npc_nau_an.gd).
3. Toàn bộ cư dân sống độc lập: đi siêu thị, vào quán, làm việc trong quán thay vì chỉ đi dạo.
4. Giọng đọc cho các câu thoại mới (cần cho phép chạy edge-tts).
5. Có thể thay thêm đồ bằng Tripo: ghế bành, tủ lạnh, quạt.

## 7. Trạng thái / việc tiếp theo

- ĐANG LÀM: phòng trọ liền mạch (người dùng chọn "làm liền mạch luôn"). Bố cục (bản 2, đã đối chiếu mặt tiền) chờ
  duyệt: _tam/bo_cuc_phong_tro_moi.png. Mặt tiền nhà trọ A14 (nha_tro_tripo.glb, rộng 4,0 sâu 12,8, tường cao 3,8,
  chắn mái 4,6): CỬA ĐI x -1,09..0 (rộng 1,1, cao 2,7, trên bậc thềm 0,3 m), CỬA SỔ MẶT TIỀN x 0,49..1,44, bệ 1,47 m,
  cao 1,37 m (có mái tôn nhỏ, quần áo phơi). Cả hai hiện chỉ vẽ trên texture.
  Phòng 3,7 x 6,0 m, trần 3,3 m. HƯỚNG: toạ độ nhà x âm = bên trái khi nhìn TỪ PHỐ = bên PHẢI khi đứng trong phòng
  nhìn ra; nhà bà Năm ở x âm. Bố cục (theo toạ độ nhà): cửa đi x -1,09..0 mở vào trong, bản lề phía x -1,09;
  bàn inox dưới cửa sổ x 0,52..1,42 sát mặt tiền, 2 ghế đẩu hai bên; kệ bếp + bình nước tường x âm (tường chung nhà
  bà Năm, sau tầm cửa quét); bàn máy tính + ghế tường x dương (tường hàng xóm) giữa phòng; giường góc sau x âm,
  tủ nhựa, quạt cây, tủ vải góc sau x dương; quạt trần giữa phòng; sau phòng là vách ngăn.
  Mặt bằng vẽ phải đứng TRONG phòng nhìn ra phố (đã bị người dùng sửa một lần vì vẽ ngược).
  Việc cần làm: khoét cửa đi + cửa sổ thật trên lưới Tripo (xoá mặt trong hai hình chữ nhật), cánh cửa xoay bằng E,
  khung + kính/song sắt cửa sổ nhìn ra phố, dựng lại pt_phong theo kích thước mới, kê lại đồ, va chạm trong nhà thay
  khối thân nhà, bỏ _go_room / hud.transition, xử lý env ánh sáng trong nhà khi vào/ra, in_room, ngủ qua đêm, vợ,
  intro trong phòng, mưa / trong_nha cho thời tiết.
- Đang chờ: người dùng gửi file glb ghế văn phòng Tripo (thay ghế nhân viên văn phòng intro, tools/blender/van_phong.py).
- Phòng trọ còn có thể làm bằng Tripo: giường, kệ bếp, bình nước, ghế nhựa, ghế đẩu.
- Commit khi người dùng bảo.

## Cập nhật 15/12 (máy Windows)
- Mặt tiền nhà trọ A14 dựng tay: `tools/blender/nha_tro_mat_tien.py` -> `models/nha/nha_tro_mt.glb` + cánh cửa `nha_tro_cua.glb` (bỏ bản Tripo và nha_tro_khoet_cua.py). Tường mặt tiền dày 0,15 (y 0,18..0,345), tường trước phòng trọ dày 0,2 (y 0,34..0,54), vật liệu `VoiXanhNgoc` (son_kem nhuộm xanh). Song sắt hoa cửa sổ nằm ở mặt tiền, phòng chỉ có khung + cánh kính.
- Phòng trọ liền mạch dùng chung môi trường ngoài trời (không đổi env khi vào phòng -> trời ngoài cửa không đổi màu).
- Đầu game: vợ đứng ngoài mở cửa, bước vào, quay lại khép cửa rồi mới nói; chủ nợ đập cửa không làm cửa tự đóng.
- Bà Năm: một thân người đi lại liên tục (`_ba_nam_dieu_khien`, BA_LOI / BA_TU_THE trong main.gd): đứng dậy rồi mới đi, đi theo lối giữa nhà, tự ra kéo cửa xếp (mở 6h, đóng khi đi vắng / 20h), lên gác ngủ bằng cầu thang, đi phố về thì xuất hiện ở bậc cửa chỗ khuất. Nội thất: bỏ ghế bành đơn và quạt cây, bà ngồi trường kỷ xem tivi, tủ tivi ngắn sát góc cửa (chừa lối cầu thang).
- Test: `tests/ba_di_lai_test.tscn` (bà đi lại, kéo cửa, mặt tiền trọ, vợ về).
- Động tác Mixamo: FBX tải về `_tam/dong_tac/` (không commit), `tools/blender/mixamo_dong_tac.py` chuyển sang khung xương game_engine của người MPFB (bù chữ T / chữ A theo hướng từng xương, bỏ độ nâng hông ở cầu thang, bỏ xoay thân ở động tác rẽ) -> `models/nguoi/dong_tac_mx.glb`. main.gd `_mx_thu_vien` nạp thành thư viện "mx" cho mọi NPC MPFB; NPC dùng qua meta `anim_map` (bà Năm: đi Female Walk, ngồi / đứng dậy, kéo cửa xếp, lên xuống cầu thang, rẽ trái / phải / quay ngược khi đi).
- Kế hoạch tiếp: cân đối cầu thang nhà bà (18 bậc cao 0,194, sâu 0,226), tốc độ đi khớp bước chân, chiều cao đồ vật chuẩn, áp động tác cho người đi đường và quán trà đá.
