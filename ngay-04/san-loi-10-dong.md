# Phiếu săn lỗi · 10 dòng · Chu trình 1 · Bài cá nhân

> File: `du-lieu/chuyen_di_10_dong.csv`. Làm theo cặp trong 8 phút, rồi đổi phiếu với cặp bên cạnh để chấm chéo.
> Mỗi dòng ghi đúng một trong ba chữ: **Lỗi** (chắc chắn sai theo một quy tắc đã biết), **Nghi vấn** (bất thường, cần nghiệp vụ xác nhận), **Sạch**.
> Dòng Lỗi hoặc Nghi vấn ghi một trong sáu chiều: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ. Bằng chứng là cột và giá trị cụ thể, không viết "trông lạ".
> Cột "Phe thấy đau nhất" ghi Marketing, Tài chính hoặc Data Science: lỗi này làm hỏng quyết định của ai.

Số dòng là dòng dữ liệu, không tính dòng tiêu đề.

| Dòng | Chuyến | Lỗi hay nghi vấn | Chiều | Bằng chứng | Phe thấy đau nhất |
|---|---|---|---|---|---|
| 1 | CX1001 | Sạch | | Đủ cột; `kenh`=`ung_dung` hợp lệ; 08:02 → 08:31 → ghi nhận 08:32; giá 64000 | |
| 2 | CX1002 | Lỗi | Đầy đủ | `trang_thai`=`hoan_thanh` nhưng `gia_cuoc_vnd` rỗng: chuyến hoàn thành phải có giá, doanh thu thiếu một chuyến | Tài chính |
| 3 | CX1003 | Lỗi | Hợp lệ | `kenh`=`Doi tac` (viết hoa, có dấu cách) ngoài danh sách `ung_dung`/`doi_tac`/`doanh_nghiep`; khi nhóm theo kênh, chuyến này bị tách khỏi `doi_tac` | Marketing |
| 4 | CX1004 | Lỗi | Nhất quán | `ket_thuc_luc` 08:05 sớm hơn `dat_luc` 08:20: thời lượng chuyến ra −15 phút | Data Science |
| 5 | CX1005 | Lỗi | Kịp thời | Kết thúc 2026-11-22 09:01 nhưng `ghi_nhan_luc` 2026-11-25 10:15, trễ khoảng 73 giờ; pipeline chạy 06:00 hằng ngày nên báo cáo ngày 22/11 thiếu chuyến này | Tài chính |
| 6 | CX1005 | Lỗi | Duy nhất | `chuyen_id` CX1005 trùng dòng 5 (cùng tài xế, giờ, giá 112000); cộng doanh thu sẽ tính hai lần. Không có CX1006 trong file | Tài chính |
| 7 | CX1007 | Lỗi | Chính xác | `gia_cuoc_vnd`=47, kênh `doi_tac`; các chuyến khác 39000–112000. Giá 47 đồng không thể là giá thật; giả thuyết đối tác gửi theo nghìn đồng, cần đối tác xác nhận | Tài chính |
| 8 | CX1008 | Lỗi | Duy nhất | `tai_xe_id`=`TX0023-B` không đúng mẫu TX + 4 số; TX0023 đã có ở dòng 2, nghi một tài xế có hai mã nên đặc trưng tài xế bị tách đôi | Data Science |
| 9 | CX1009 | Lỗi | Hợp lệ | `ket_thuc_luc`=2026-12-22 09:05: sau thời điểm trích, và sau cả `ghi_nhan_luc` 2026-11-22 09:06; thời lượng chuyến ra khoảng 30 ngày | Data Science |
| 10 | CX1010 | Lỗi | Hợp lệ | `gia_cuoc_vnd`=-45000: giá cước âm nằm ngoài miền giá trị (≥ 0) | Tài chính |

**Cặp chấm chéo là:** …
**Một dòng hai cặp ghi khác nhau, và nhóm chốt thế nào:** …
