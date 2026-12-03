# TEAM · Track 5 · Day 04

- **Tên nhóm:** Không có (Lab Ngày 4 đổi thành bài cá nhân); repo `K5-L3-Track5-DAY04-DaoThiThuPhuong-2A202603457-DataQuality`
- **Lớp:** L3 - Track 5
- **Nhóm red-team của chúng tôi trong Lab 4 (nhóm bên cạnh):** Không có. Bài cá nhân nên tự red-team bằng 5 thẻ (1, 2, 4, 7, 8), ghi ở [ngay-04/lab-4-skill-off.md](ngay-04/lab-4-skill-off.md); chờ coach xác nhận cách tính.

## Thành viên

Điền một dòng cho mỗi thành viên. Cột "Phần việc trước Ngày 5" chia bốn mảng: quy tắc SQL, SLA, lineage cột, hợp đồng và charter.

| STT | Tên GitHub | Họ và tên (bản riêng) | MSSV (bản riêng) | Phần việc trước Ngày 5 |
|---:|---|---|---|---|
| 1 | daothithuphuong-1801 | | | Cả bốn mảng: quy tắc SQL (`dq_rules.sql`), SLA (`sla.csv`), lineage cột (`lineage-cot.md`), hợp đồng chất lượng và charter |

## Vai trong ba chu trình và Lab 4

Vai đổi sau mỗi chu trình: **Người gõ** (gõ SKILL.md và nạp bản mới), **Người đọc slide** (đọc to yêu cầu, giữ giờ), **Người thử** (chạy câu lệnh kiểm thử trong cuộc trò chuyện mới, ghi kết quả và bằng chứng vào `capstone/skills/kiem-thu.md`).

Bài cá nhân nên một người giữ cả ba vai; không có bước đổi vai.

| Phần | Người gõ | Người đọc slide | Người thử |
|---|---|---|---|
| Chu trình 1 · skill hồ sơ | daothithuphuong-1801 | daothithuphuong-1801 | daothithuphuong-1801 |
| Chu trình 2 · skill quy tắc | daothithuphuong-1801 | daothithuphuong-1801 | daothithuphuong-1801 |
| Chu trình 3 · skill sự cố | daothithuphuong-1801 | daothithuphuong-1801 | daothithuphuong-1801 |
| Lab 4 · skill-off | daothithuphuong-1801 | daothithuphuong-1801 | daothithuphuong-1801 |

## INDIVIDUAL

Mỗi bạn sao chép mục dưới đây và ghi một việc cụ thể mình đã làm cùng một điều mình học được. Bài viết cá nhân nộp riêng trên LMS.

### @daothithuphuong-1801

- **Phần tôi đã đóng góp** Làm toàn bộ bài (bài cá nhân), có dùng Claude Code để nháp và chạy kiểm thử, ghi nguồn ở từng file:
  - phiếu săn lỗi 10 dòng;
  - ba skill và `owners.md`, lấy owner từ catalog Ngày 3 và RACI Ngày 2;
  - 11 bài kiểm thử có bằng chứng;
  - Lab 4: 4 lần chạy, tự red-team, 3 sửa đổi theo phiếu;
  - nhật ký sự cố DQ-1 về lỗi đơn vị `nghin_VND` của HK02;
  - 6 thẻ quy tắc cho ba CDE kèm SQL.
- **Điều tôi học được** Ở Lab 4, có hay không có `profile.py` thì skill đều bắt đủ 13 loại lỗi. Cái script thêm vào là số đếm giống nhau giữa các lần chạy. Còn ranh giới (không báo giá 0 có FREE100 là lỗi, không bịa owner, không sửa dữ liệu) thì phải viết bằng chữ trong SKILL.md. Kiểm thử thường đều đạt, nhưng red-team vẫn tìm ra hai chỗ hở: FREE100 bị báo nhầm sang chiều Đầy đủ, và "100% cho tất cả" bị coi là ngưỡng đã duyệt. Từ đó tôi hiểu một quy tắc tốt phải được thử cả trên trường hợp hợp lệ, không chỉ trên lỗi. Lỗi `nghin_VND` của HK02 cũng cho thấy nguyên nhân gốc thường nằm ở chỗ thiếu hợp đồng và thiếu owner cho bước kiểm, không nằm ở người nhập.

Fork của bài lab hiển thị công khai. Dùng tên GitHub và để trống hai cột họ tên, MSSV trong bản đẩy lên fork. Nếu lớp cần các thông tin này, điền vào bản riêng và gửi qua kênh do giảng viên chỉ định.
