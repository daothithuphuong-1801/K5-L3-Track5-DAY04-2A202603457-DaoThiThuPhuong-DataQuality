# Nhật ký sự cố chất lượng dữ liệu · DaoThiThuPhuong

> Mỗi sự cố một mục, đánh mã DQ-1, DQ-2 theo thứ tự. Lab 4 cần ít nhất một mục cho lỗi nặng nhất của tuần 48.
> Skill 3 nháp, nhóm duyệt. Mỗi lần "vì sao" dẫn một dữ kiện trong danh sách, ví dụ "(D2)". Thiếu dữ kiện thì dừng và ghi **Cần hỏi thêm:**, không bịa.
> Nhánh xương cá chọn một trong: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường.
> Owner là chức danh nghiệp vụ trong `references/owners.md`, không phải Data Engineering hay IT.

### DQ-1 · Doanh thu kênh đối tác tuần 48 bị tính thiếu do HK02 ghi tiền theo nghìn đồng

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | Chưa có quy tắc nào kiểm `thanh_toan.don_vi`; phát hiện khi lập hồ sơ tuần 48 (Lab 4, chặng 1 và 2) |
| Phát hiện lúc, bởi | 2026-12-03 · skill `caseco-dq-profile` và `scripts/profile.py` trên bản trích 2026-11-30 06:00 |
| Mức độ | 1 · số sai đã vào doanh thu theo kênh trên dashboard của Giám đốc Kinh doanh, số dùng để quyết định về tiền (phân bổ ngân sách kênh) |
| Owner | Trưởng khối Tài chính (CDE `thanh_toan.so_tien`, `thanh_toan.don_vi`) |
| SLA | Khoanh vùng trong 4 giờ kể từ lúc phát hiện |
| Ảnh hưởng | Dashboard doanh thu theo kênh, phân bổ ngân sách kênh đối tác (Trưởng Marketing), đối soát với đối tác HK02 |
| Trạng thái | đang xử lý |

**Dữ kiện:** D1 đến D6, mỗi dữ kiện có nguồn.

- D1. `du-lieu/thanh_toan_tuan48.csv` có 322 dòng, trong đó 15 dòng `don_vi = nghin_VND`, cả 15 là chuyến kênh `doi_tac` của HK02; TT03 và KS01 ghi `VND` (`scripts/profile.py`, [đầu ra gốc](bang-chung-lab4/profile-py-L2a.txt)).
- D2. `du-lieu/sql/02_stg_thanh_toan.sql` giữ nguyên `so_tien` và `don_vi`, không quy đổi.
- D3. `du-lieu/sql/03_doanh_thu_theo_kenh.sql` (Data Engineering chạy 06:00 hằng ngày, dashboard của Giám đốc Kinh doanh đọc bảng này) lấy `SUM(t.so_tien)` mà không xét `don_vi`.
- D4. Hợp đồng dữ liệu Ngày 3 chỉ có cho `chuyen_di` (giá bằng đồng, báo trước 14 ngày khi đổi); `thanh_toan` chưa có hợp đồng quy định đơn vị của `so_tien`.
- D5. Catalog Ngày 3 đã ghi `thanh_toan` "có cả VND và nghin_VND", nhưng pipeline chưa có quy tắc chất lượng nào kiểm `don_vi`.
- D6. Cộng thẳng `so_tien` của thanh toán `thanh_cong` kênh `doi_tac` cả tuần ra 6.436.512; quy `nghin_VND` × 1000 ra 7.947.000; chênh −19,0% (đếm lại từ hai CSV tuần 48).

**5 lần vì sao**

1. Vì sao doanh thu kênh đối tác thấp hơn thực tế khoảng 19%? Vì 15 dòng HK02 ghi theo nghìn đồng được cộng như đồng, nên mỗi dòng chỉ đóng góp 1/1000 giá trị thật (D1, D3, D6).
2. Vì sao chúng bị cộng như đồng? Vì `03_doanh_thu_theo_kenh.sql` cộng thẳng `so_tien`, còn bước staging trước đó không quy đổi về một đơn vị (D2, D3).
3. Vì sao pipeline không quy đổi hay chặn các dòng này? Vì chưa có quy tắc chất lượng nào kiểm `don_vi` trước khi cộng doanh thu (D5).
4. Vì sao catalog đã ghi có hai đơn vị mà vẫn chưa có quy tắc? Ghi chú chỉ dừng ở mô tả; không có bước nào biến điều catalog biết thành quy tắc kiểm hay yêu cầu quy đổi (D5).
5. Vì sao HK02 được phép gửi tiền theo nghìn đồng ngay từ đầu? Vì `thanh_toan` chưa có hợp đồng dữ liệu quy định đơn vị và nghĩa vụ báo trước khi đổi, như `chuyen_di` đã có (D4).

**Nguyên nhân gốc:** Bảng `thanh_toan` thiếu hợp đồng dữ liệu quy định đơn vị của `so_tien`, và không có bước nào biến điều catalog đã biết thành quy tắc kiểm trong pipeline, nên dữ liệu nhiều đơn vị đi thẳng vào phép cộng doanh thu. · **Nhánh xương cá:** dữ liệu đầu vào (thiếu hợp đồng dữ liệu), nhánh phụ đo lường (thiếu quy tắc kiểm `don_vi`).

**Sửa ở nguồn:** Lập hợp đồng dữ liệu cho `thanh_toan`, Trưởng khối Tài chính duyệt và thống nhất với các đối tác: `so_tien` luôn ghi bằng đồng, đổi định dạng phải báo trước 14 ngày như hợp đồng `chuyen_di`. Yêu cầu HK02 gửi lại số liệu theo đồng; không sửa tay dữ liệu. · **Quy tắc mới:** Chiều hợp lệ, `thanh_toan.don_vi`: 0 dòng khác `'VND'` mỗi ngày (đề xuất, chờ owner duyệt); trượt thì chặn bước 03 trước lần chạy 06:00 và báo Steward dữ liệu doanh thu. · **Cần hỏi thêm:** HK02 bắt đầu ghi theo nghìn đồng từ khi nào, các tuần trước có bị ảnh hưởng không (Steward dữ liệu doanh thu, đầu mối HK02, file `thanh_toan` các tuần trước). Sau Ngày 3, ai được giao viết quy tắc kiểm `don_vi` (Trưởng khối Tài chính, RACI Ngày 2). Vì sao 4 chuyến HK02 ở `chuyen_di` cũng ghi giá theo nghìn đồng (Steward dữ liệu chuyến đi).

**Nguồn:** Nháp bằng skill `caseco-dq-incident` (Claude Code CLI 2.1.325, `claude-opus-5-5`, phiên `f1820ff1-d232-4384-94c7-f58f38362269`, bằng chứng [capstone/skills/bang-chung/I1.md](../capstone/skills/bang-chung/I1.md)). Phần chỉnh tay: đổi mã DQ-48-01 thành DQ-1, thêm D6 (đếm lại −19,0% từ hai CSV), ghi nguồn cho D1, chuyển ngưỡng 100% thành "0 dòng mỗi ngày", sửa chiều quy tắc thành hợp lệ cho khớp `profile.py`. Chờ duyệt trước khi coi là bản chính.
