# Quy tắc chất lượng cho CDE · DaoThiThuPhuong

> **Cuối buổi (phần capstone 2:25–2:45):** dùng skill `caseco-dq-rule` nháp ít nhất hai quy tắc cho mỗi CDE
> `chuyen_di.gia_cuoc_vnd`, `chuyen_di.trang_thai`, `chuyen_di.tai_xe_id`. Nhóm quyết ngưỡng và owner.
> Dòng **Nguồn:** ghi `Nhóm` nếu nhóm tự viết. Nếu dùng AI, ghi tên công cụ thực tế và phần nhóm chỉnh, ví dụ `Codex, nhóm sửa cách đo`. Đây là thói quen minh bạch về đóng góp của AI, dùng lại ở Ngày 13.
>
> **Trước buổi Ngày 5:** thêm thẻ tới ít nhất 12 quy tắc (DQ-R07 trở đi), phủ đủ sáu chiều, có `chuyen_di.kenh`
> và `thanh_toan.so_tien`/`thanh_toan.don_vi`, ít nhất một quy tắc đối chiếu hai bảng. Mỗi thẻ có
> **Hành động khi trượt:** `chặn`, `cảnh báo` hoặc `cách ly`, và một câu SQL cùng mã trong `dq_rules.sql`.
>
> Owner phải trùng `capstone/skills/caseco-dq-rule/references/owners.md`. Ngưỡng là con số.
> "Khi trượt" ghi "Mở sự cố mức 1/2/3, báo <ai>". Cách viết theo `capstone/skills/caseco-dq-rule/assets/the-quy-tac.md`.

### DQ-R01 · Giá cước ghi theo nghìn đồng

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến có `trang_thai` khác `huy` (kể cả viết sai như `hoan thanh`) và giá > 0; giá 0 thuộc DQ-R02 |
| Ngưỡng | 0 dòng có 0 < giá < 10.000 đ mỗi lần trích (đề xuất, chờ owner duyệt). Giá đúng thấp nhất tuần 48 là 25.000 đ, còn giá ghi theo nghìn đồng nằm trong khoảng 26–160, nên mốc 10.000 tách được hai nhóm mà không chạm giá thật. Tuần 48: 4 dòng (HK02) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R01 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành, Trưởng khối Tài chính và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Doanh thu theo kênh trên dashboard của Giám đốc Kinh doanh; Marketing chia ngân sách kênh sáng thứ 2 |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, phiên R1 `4749eef0` (mốc < 1.000) và thẻ red-team 4 sau khi sửa `1de3c78f` (mốc < 10.000). Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt · **Hành động khi trượt:** cách ly

### DQ-R02 · Giá âm hoặc giá 0 không có khuyến mãi

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có giá; giá 0 kèm `ma_khuyen_mai` (ví dụ `FREE100`) là hợp lệ, không bắt |
| Ngưỡng | 0 dòng mỗi lần trích (đề xuất, chờ owner duyệt). Không có giá cước âm nào hợp lệ, và giá 0 chỉ hợp lệ khi có mã khuyến mãi. Tuần 48: 2 dòng (−103.000, −145.000); 3 chuyến FREE100 không bị bắt |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R02 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Trưởng khối Tài chính |
| Phục vụ quyết định | Doanh thu trên dashboard và đối soát với `thanh_toan`; giá âm trừ thẳng vào doanh thu |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, thẻ red-team 4 sau khi sửa, phiên `1de3c78f`. Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt · **Hành động khi trượt:** cách ly

### DQ-R03 · Trạng thái nằm ngoài danh mục

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · mọi chuyến trong bản trích |
| Ngưỡng | 0 dòng ngoài {`hoan_thanh`, `huy`} mỗi lần trích (đề xuất, chờ owner duyệt). Trạng thái lấy từ danh mục cố định; một nhãn lệch như `hoan thanh` làm chuyến biến mất khỏi mọi phép đếm lọc `= 'hoan_thanh'`. Tuần 48: 3 dòng |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R03 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Steward dữ liệu chuyến đi và Trưởng khối Vận hành |
| Phục vụ quyết định | Khối Vận hành đếm chuyến hoàn thành và hủy mỗi ngày; `stg_chuyen_di` lọc `hoan_thanh` làm tập chuyến tính doanh thu |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, phiên `8c9df78d` (bằng chứng `ngay-04/bang-chung-lab4/Q3.md`). Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt · **Hành động khi trượt:** cách ly

### DQ-R04 · Trạng thái mâu thuẫn với giờ kết thúc và giá

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.trang_thai` đối chiếu `ket_thuc_luc` và `gia_cuoc_vnd` · chuyến `hoan_thanh` và `huy` (nhãn sai do DQ-R03 bắt, không đếm trùng) |
| Ngưỡng | 0 dòng mỗi lần trích (đề xuất, chờ owner duyệt). Chuyến `hoan_thanh` phải có giờ kết thúc và giá; chuyến `huy` không có cả hai. Giá 0 khuyến mãi là `0`, không phải ô trống, nên không bị bắt. Tuần 48: 6 dòng (hoàn thành nhưng thiếu giá) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R04 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Số chuyến hoàn thành của Vận hành; đối soát giá cước với tiền thu của Tài chính |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, phiên `8c9df78d`. Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt; hạ ngưỡng nháp ≤ 1 dòng/ngày xuống 0 dòng vì quy tắc nay đếm trên cả bản trích; hạ mức nháp 1 xuống 2 vì doanh thu tính từ `thanh_toan`, các dòng này chỉ làm lệch số chuyến và đối soát · **Hành động khi trượt:** cảnh báo

### DQ-R05 · Chuyến đã chạy thiếu mã tài xế

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · chuyến có `trang_thai` khác `huy` (kể cả viết sai); chuyến hủy bỏ qua vì có thể hủy trước khi có tài xế nhận |
| Ngưỡng | 0 dòng mỗi lần trích (đề xuất, chờ owner duyệt). Chuyến đã chạy mà không có tài xế thì không chi trả hay tính thưởng đúng được. Tuần 48: 4 dòng |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R05 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng nhóm Quản lý tài xế |
| Khi trượt | Mở sự cố mức 1, báo Trưởng nhóm Quản lý tài xế và Steward dữ liệu tài xế |
| Phục vụ quyết định | Chi trả, thưởng và đánh giá hiệu suất theo từng tài xế của nhóm Quản lý tài xế |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, phiên `f75cf5c0` (bằng chứng `ngay-04/bang-chung-lab4/Q5.md`). Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt · **Hành động khi trượt:** cách ly

### DQ-R06 · Mã tài xế sai định dạng

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến có `tai_xe_id` khác trống (ô trống do DQ-R05 bắt) |
| Ngưỡng | 0 dòng không khớp `TX` + 4 chữ số mỗi lần trích (đề xuất, chờ owner duyệt). Mã như `TX0023-B` tách doanh số một tài xế ra hai mã. Tuần 48: 5 dòng (TX0041-B, TX0023-B) |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R06 · chạy lúc 06:00 hằng ngày trên bản trích, trước bước `03_doanh_thu_theo_kenh.sql` |
| Owner | Trưởng nhóm Quản lý tài xế |
| Khi trượt | Mở sự cố mức 2, báo Steward dữ liệu tài xế và Trưởng nhóm Quản lý tài xế; nâng lên mức 1 nếu đến kỳ chi trả chưa gộp mã |
| Phục vụ quyết định | Gộp số chuyến và doanh thu theo tài xế khi tính chi trả, thưởng; quyết định gộp mã vào golden record tài xế |

**Nguồn:** Claude Code (`claude-opus-5-5`) qua skill `caseco-dq-rule`, phiên `f75cf5c0`. Phần chỉnh tay: bỏ lọc `date(dat_luc) = :ngay_trich` để quy tắc đếm trên cả bản trích (lọc theo một ngày thì chạy trên cả tuần luôn ra 0), chọn hành động khi trượt. Ngưỡng và mức sự cố là đề xuất, chờ owner duyệt; định dạng `TX` + 4 chữ số cần đối chiếu với quy ước mã trong golden record tài xế · **Hành động khi trượt:** cảnh báo
