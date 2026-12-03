-- Quy tắc chất lượng chạy được · CaseCo · DaoThiThuPhuong
-- Mốc: trước buổi Ngày 5. Chạy thử: python3 -m labkit --chay-luat
--
-- Quy ước (handout 10):
--   * Mỗi quy tắc mở đầu bằng MỘT dòng tiêu đề:  -- DQ-R01 | Chiều | bang.cot
--     Chiều là một trong: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ (và "Hợp lý" nếu cần).
--     Mã và chiều phải trùng thẻ trong quy-tac-cde.md.
--   * Sau tiêu đề là đúng MỘT câu SELECT (hoặc WITH ... SELECT) trả về MỘT số: số dòng vi phạm.
--   * Bảng có sẵn: chuyen_di, thanh_toan (tên cột như file CSV, ô trống là NULL).
--     gia_cuoc_vnd và so_tien là số nguyên; thời điểm là chữ 'YYYY-MM-DD HH:MM'.
--   * :ngay_trich là thời điểm trích dữ liệu ('2026-11-30 06:00'), dùng cho chiều Kịp thời.
--   * Chỉ đọc. Câu INSERT, UPDATE, DELETE, CREATE bị chặn.
--   * Quy tắc phải bắt LOẠI lỗi, không bắt từng mã chuyến. Coach chấm trên một tuần dữ liệu khác mà
--     nhóm không được xem: "WHERE chuyen_id = 'CX48038'" sẽ không bắt được gì ở tuần đó.
--
-- Ví dụ (đã tắt, không được chấm; chữ "VD" đứng trước nên labkit bỏ qua):
-- VD DQ-R00 | Đầy đủ | thanh_toan.chuyen_id
-- SELECT COUNT(*) FROM thanh_toan WHERE chuyen_id IS NULL OR TRIM(chuyen_id) = '';
--
-- Viết quy tắc của nhóm từ dưới dòng này. Xóa chữ "VIẾT TIẾP" khi bắt đầu.

-- DQ-R01 | Chính xác | chuyen_di.gia_cuoc_vnd
-- Giá ghi theo nghìn đồng: chuyến không hủy có giá dương nhưng dưới 10.000 đ.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai <> 'huy'
  AND gia_cuoc_vnd > 0 AND gia_cuoc_vnd < 10000;

-- DQ-R02 | Hợp lệ | chuyen_di.gia_cuoc_vnd
-- Giá âm, hoặc giá 0 mà không có mã khuyến mãi (giá 0 có mã như FREE100 là hợp lệ).
SELECT COUNT(*) FROM chuyen_di
WHERE gia_cuoc_vnd < 0
   OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = ''));

-- DQ-R03 | Hợp lệ | chuyen_di.trang_thai
-- Trạng thái ngoài danh mục {hoan_thanh, huy}, kể cả viết sai như 'hoan thanh'.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai IS NULL OR trang_thai NOT IN ('hoan_thanh', 'huy');

-- DQ-R04 | Nhất quán | chuyen_di.trang_thai
-- Trạng thái mâu thuẫn với chính dòng đó: hoàn thành mà thiếu giờ kết thúc hoặc giá; hủy mà có giờ kết thúc hoặc giá.
SELECT COUNT(*) FROM chuyen_di
WHERE (trang_thai = 'hoan_thanh' AND (ket_thuc_luc IS NULL OR gia_cuoc_vnd IS NULL))
   OR (trang_thai = 'huy' AND (ket_thuc_luc IS NOT NULL OR gia_cuoc_vnd IS NOT NULL));

-- DQ-R05 | Đầy đủ | chuyen_di.tai_xe_id
-- Chuyến không hủy (kể cả trạng thái viết sai) mà không có mã tài xế. Chuyến hủy được bỏ qua vì có thể hủy trước khi có tài xế nhận.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai <> 'huy'
  AND (tai_xe_id IS NULL OR TRIM(tai_xe_id) = '');

-- DQ-R06 | Hợp lệ | chuyen_di.tai_xe_id
-- Mã tài xế phải là TX + 4 chữ số; hậu tố như -B thường là một tài xế mang hai mã.
SELECT COUNT(*) FROM chuyen_di
WHERE tai_xe_id IS NOT NULL AND TRIM(tai_xe_id) <> ''
  AND NOT (tai_xe_id GLOB 'TX[0-9][0-9][0-9][0-9]');
