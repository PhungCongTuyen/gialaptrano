# Quần áo học từ mô phỏng vải
1. `tests/thu_dang.gd -- <việc>`: ghi dáng thật trong game ra /tmp/dang_*.bin
2. `than.py` (Blender), `chuan.py`: thân đầy đủ, khớp hệ của dong.glb
3. `chon.py`: chọn 230 dáng tiêu biểu; `chay.py 0`, `chay.py 1`: mô phỏng vải (vai.c) cho từng dáng
4. `hoc.py`: rút thành phần nếp từng vùng + hàm dáng -> trọng số; `xuat.py <thư mục>`: ghi dong.glb, vai.json
Lúc chơi: `NguoiDong._nep_vai()`. dong.glb gốc (trước khi thay vải) phải giữ làm đầu vào (doc.py: F).
