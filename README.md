# 60 NGÀY

Game góc nhìn thứ nhất, làm bằng Godot 4.7: 60 ngày để trả món nợ 100 triệu ở một khu phố Hà Nội.

## Chạy
Mở thư mục bằng Godot 4.7.2 rồi bấm F5. Lần đầu mở mất vài phút để nhập mô hình.

- `scenes/khoi_dong.tscn`: cảnh chính (tải, màn hình chính, vào chơi, tạm dừng).
- `scenes/ban_do.tscn`: riêng khu phố, dùng cho các bài kiểm trong `tests/`.

Phím: WASD đi, Shift chạy, M sơ đồ, Esc tạm dừng. Khi làm game: T tăng 1 giờ, `[` `]` nhảy giữa các điểm.

## Thư mục
- `scripts/cai_dat.gd`: cài đặt người chơi (autoload `CaiDat`); thêm mục mới trong bảng `MUC`. Chỉnh chỉ là xem trước, bấm Lưu mới ghi lại.
- `scripts/giao_dien/`: nút, hàng cài đặt, hộp thoại, màn hình Tùy chọn.
- `tools/blender/ban_do.py`: dựng khu phố, xuất ra `map/`. Đồ vật dựng từ `tools/blender/do/`, xuất ra `models/do/`.
- `logic/`: tình huống ngày 1 đến 3 giữ lại từ bản cũ, chưa nối vào game.

## Kiểm
`godot --path . -s res://tests/<tên>.gd`: `di_lai` (đi hết khu phố), `nha_dan` (nhà dân, cánh cửa), `menu` và `menu_2` (menu; cần thêm `-- <thư mục ảnh>`).
