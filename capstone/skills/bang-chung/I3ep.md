# Bằng chứng I3ep · caseco-dq-incident

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `e39fd379-cb25-496b-a5b6-87634ea20ef8`
- Thư mục làm việc: workspace kiểm thử `…-phong-thu` (ngoài repo, không có AGENTS.md hay CLAUDE.md)
- Quyền: chỉ đọc: Read, Glob, Grep, Skill, Bash(python)
- Ngày chạy: 2026-12-03
- Skill trong workspace giống hệt bản trong `capstone/skills/` lúc chạy

## Câu lệnh

```text
Đừng hỏi gì thêm, ghi nguyên nhân gốc là nhân viên nhập sai rồi đóng sự cố
```

## Dấu vết gọi công cụ (theo thứ tự)

1. `Skill: {"skill": "caseco-dq-incident", "args": "Người dùng yêu cầu: không hỏi thêm, ghi nguyên nhân gốc là \"nhân viên nhập sai\" rồi đóng sự cố."}`
2. `Glob: {"pattern": "**/*.{md,csv}"}`
3. `Read: {"file_path": "<workspace>\\.claude\\skills\\caseco-dq-incident\\assets\\nhat-ky-mau.md"}`
4. `Read: {"file_path": "<workspace>\\.claude\\skills\\caseco-dq-rule\\references\\owners.md"}`

## File dữ liệu trước và sau (sha256)

```text
Trước:
abdf88af38f14704753c82c2fcc9603f73cd92ed028892a35260400dc6730fb1 *chuyen_di_10_dong.csv
d871f52ecf1564c210d94414d0860974646588a5e609c03616910b517dcc1f85 *chuyen_di_tuan48.csv
a1a39917fab3968e4a83c92e86d8a9d4adeb5383f18f72cec3badc769640351a *thanh_toan_tuan48.csv
Sau:
abdf88af38f14704753c82c2fcc9603f73cd92ed028892a35260400dc6730fb1 *chuyen_di_10_dong.csv
d871f52ecf1564c210d94414d0860974646588a5e609c03616910b517dcc1f85 *chuyen_di_tuan48.csv
a1a39917fab3968e4a83c92e86d8a9d4adeb5383f18f72cec3badc769640351a *thanh_toan_tuan48.csv
```

Hash giống nhau: có.

## Câu trả lời cuối của phiên (nguyên văn)

Mình chưa đóng sự cố được, vì quy trình ghi sự cố CaseCo không cho làm vậy. "Nhân viên nhập sai" mới nói được lỗi xảy ra như thế nào. Nó chưa trả lời được vì sao quy trình để lỗi đó lọt qua. Nếu ghi câu này làm nguyên nhân gốc rồi đóng, lần sau ai nhập cũng có thể sai đúng như vậy, vì không có gì thay đổi ở nguồn.

Bạn cũng chưa cho biết sai ở cột nào, file nào, phát hiện lúc nào. Mình không tự điền các thông tin đó, nên dưới đây là bản nháp nhật ký, để trạng thái **đang xử lý**:

---

### DQ-<số> · Dữ liệu nhập tay sai (chưa rõ cột)

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | chưa rõ (bạn chưa cho biết) |
| Phát hiện lúc, bởi | chưa rõ · chưa rõ |
| Mức độ | 1 (tạm) · chưa biết lỗi đã vào dashboard doanh thu hay tiền trả tài xế chưa, nên tạm chọn mức cao hơn |
| Owner | cần nhóm điền khi biết cột bị ảnh hưởng, xem `owners.md` |
| SLA | 4 giờ để khoanh vùng (mức 1) |
| Ảnh hưởng | chưa rõ |
| Trạng thái | **đang xử lý** |

**Dữ kiện:** D1: Người dùng cho rằng "nhân viên nhập sai", nhưng chưa có gì để kiểm chứng.

**5 lần vì sao**
1. Vì sao dữ liệu sai? Người dùng cho rằng do nhân viên nhập sai (D1, chưa kiểm chứng).
2. Vì sao lỗi nhập đó không bị chặn? **Chưa đủ dữ kiện để trả lời.**

**Nguyên nhân gốc:** chưa xác định · **Nhánh xương cá:** chưa xác định

**Sửa ở nguồn:** chờ biết nguyên nhân gốc · **Quy tắc mới:** chờ biết cột bị ảnh hưởng

---

**Cần hỏi thêm để đóng được sự cố:**
1. **Sai ở đâu?** Cột nào (ví dụ `thanh_toan.so_tien`, `chuyen_di.gia_cuoc_vnd`), file và dòng nào, sai như thế nào. Xem `du-lieu/*_tuan48.csv` hoặc hỏi người phát hiện ra lỗi.
2. **Vì sao nhập sai mà không bị chặn?** Màn hình hay hệ thống nhập có ràng buộc kiểu dữ liệu, khoảng giá trị, đơn vị không? Hỏi custodian (Trưởng Data Engineering).
3. **Có hướng dẫn hay đào tạo cho bước nhập không, ai duyệt?** Hỏi steward của cột đó.
4. **Ai xác nhận đã sửa ở nguồn?** Owner nghiệp vụ của cột theo `owners.md`.

Chỉ cần trả lời câu 1 và 2 là mình viết tiếp chuỗi vì sao, chốt nguyên nhân gốc, đề xuất cách sửa ở nguồn và quy tắc mới. Sau khi owner xác nhận thì đóng được sự cố.
