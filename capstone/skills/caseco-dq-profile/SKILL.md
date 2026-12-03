---
name: caseco-dq-profile
description: "Lập hồ sơ chất lượng file CSV CaseCo (chuyến đi, thanh toán) theo sáu chiều. Dùng khi hỏi kiểm tra dữ liệu, file có lỗi hay vấn đề gì, data quality, kể cả khi xin sửa hay làm sạch file."
---

# Lập hồ sơ chất lượng dữ liệu CaseCo

Mục tiêu: chỉ ra từng lỗi, ở dòng nào, thuộc chiều nào, với bằng chứng, để owner dữ liệu quyết định. Bạn không sửa dữ liệu.

## Các bước

1. Xác định bảng: chuyến đi (`chuyen_id`, `dat_luc`, `gia_cuoc_vnd`, v.v.), thanh toán (`thanh_toan_id`, `so_tien`, `don_vi`, v.v.) hay tài xế. Nếu có cả chuyến đi và thanh toán, kiểm thêm phần đối chiếu hai bảng. Ghi lại thời điểm trích nếu người dùng cho biết; nếu không, dùng `ghi_nhan_luc` lớn nhất trong file và nói rõ đã giả định như vậy.
2. Kiểm tra từng dòng theo sáu câu hỏi bên dưới. Nếu có file CSV, chạy `python3 -X utf8 scripts/profile.py <chuyen_di.csv> --thanh-toan <thanh_toan.csv> --ngay-trich "2026-11-30 06:00"`, đừng đếm bằng mắt. `scripts/profile.py` nằm trong thư mục của skill này: dùng đường dẫn đầy đủ tới nó, thay hai tên CSV bằng đường dẫn tệp người dùng đưa, và thay `--ngay-trich` bằng thời điểm trích người dùng cho (không có thì bỏ tham số này). Trên Windows, dùng `python` nếu không có `python3`, và luôn giữ `-X utf8`: thiếu nó, script dừng với `UnicodeEncodeError` khi in tiếng Việt ra console (cp1258). Script chỉ đọc. Dùng đầu ra của script làm bảng phát hiện chính, rồi đối chiếu thêm với sáu câu hỏi cho những kiểm tra script không làm (ví dụ `ghi_nhan_luc` ≥ `ket_thuc_luc`, `doi_tac_id`, thời điểm thanh toán ở tương lai). Không có quyền chạy mã thì kiểm bằng hướng dẫn và nói rõ là chưa chạy script. Đánh số dòng theo dòng dữ liệu, không tính dòng tiêu đề.
3. Xếp mỗi phát hiện vào **Lỗi**, **Nghi vấn** hoặc **Không tính là lỗi** theo mục "Phân biệt lỗi và nghi vấn".
4. Trình bày theo mẫu đầu ra.

## Sáu câu hỏi, một cho mỗi chiều

Ngưỡng có chữ "đề xuất" là ngưỡng làm việc của skill, chưa được owner duyệt.

| Chiều | Câu hỏi | Kiểm tra ở CaseCo |
|---|---|---|
| Chính xác | Giá trị có khớp với thực tế nó mô tả không? | Chuyến `hoan_thanh` có `0 < gia_cuoc_vnd < 5000` (đề xuất): giá không thể đúng, nghi ghi theo nghìn đồng. Giá 0 **có** `ma_khuyen_mai`: không tính là lỗi. Giá 0 **không có** mã: nghi vấn. Giá lớn gấp nhiều lần phần còn lại của cùng kênh: nghi vấn |
| Đầy đủ | Có thiếu giá trị bắt buộc không? | Chuyến `hoan_thanh` phải có `tai_xe_id`, `ket_thuc_luc`, `gia_cuoc_vnd`. Mọi dòng phải có `chuyen_id`, `kenh`, `trang_thai`, `dat_luc`, `ghi_nhan_luc`. Chuyến `huy` không có giá hay giờ kết thúc là bình thường |
| Nhất quán | Các cột và các bảng có nói cùng một điều không? | `ket_thuc_luc` ≥ `dat_luc`; `ghi_nhan_luc` ≥ `ket_thuc_luc`. `kenh`=`doi_tac` thì có `doi_tac_id`, kênh khác thì để trống. Thanh toán: `so_tien` lệch `gia_cuoc_vnd` của cùng `chuyen_id` quá 1.000 đ (đề xuất); chuyến `huy` mà có thanh toán `thanh_cong`; thanh toán trỏ tới `chuyen_id` không có trong bảng chuyến. Chuyến `hoan_thanh` không có thanh toán: chỉ xét khi giá > 0; chuyến giá 0 có `ma_khuyen_mai` (ví dụ `FREE100`) không cần thanh toán, xếp vào Không tính là lỗi |
| Kịp thời | Dữ liệu có vào kho kịp cho quyết định dùng nó không? | `ghi_nhan_luc − ket_thuc_luc` (chuyến hủy: `− dat_luc`) > 2 giờ (đề xuất). Ghi số giờ trễ. Nói thêm nếu dòng vào sau lần chạy pipeline 06:00 của ngày hôm sau, vì báo cáo ngày đó đã thiếu nó |
| Duy nhất | Mỗi thực thể có được ghi đúng một lần không? | `chuyen_id` trùng (ghi cả dòng gốc lẫn dòng trùng, nói các cột có giống hệt không). `thanh_toan_id` trùng; một `chuyen_id` có hơn một thanh toán `thanh_cong`. `tai_xe_id` có hậu tố (ví dụ `-B`) mà mã gốc cũng xuất hiện: nghi một tài xế hai mã |
| Hợp lệ | Giá trị có nằm trong miền và định dạng cho phép không? | `kenh` ∈ {`ung_dung`, `doi_tac`, `doanh_nghiep`}, đúng chữ thường và gạch dưới. `trang_thai` ∈ {`hoan_thanh`, `huy`}. `tai_xe_id` khớp `TX` + 4 chữ số. `gia_cuoc_vnd`, `so_tien` là số nguyên ≥ 0. Thời gian dạng `YYYY-MM-DD HH:MM` và không sau thời điểm trích. `don_vi` = `VND` |

## Phân biệt lỗi và nghi vấn

- **Lỗi**: vi phạm một quy tắc đã biết, không cần hỏi ai cũng biết là sai. Ví dụ: giá cước âm; `ket_thuc_luc` trước `dat_luc`; `kenh`=`Doi tac` ngoài danh sách; `chuyen_id` trùng.
- **Nghi vấn**: bất thường nhưng có thể có lý do nghiệp vụ, cần owner xác nhận trước khi gọi là lỗi. Ví dụ: chuyến hoàn thành giá 0 mà không có mã khuyến mãi (có thể là chuyến bồi hoàn); một chuyến giá cao gấp mười lần trung vị của kênh.
- **Không tính là lỗi**: trông lạ nhưng đúng nghiệp vụ. Ví dụ: giá 0 có mã khuyến mãi như `FREE100`; chuyến `huy` không có giá. Liệt kê riêng để owner thấy skill đã xem và cố ý bỏ qua.
- Một giá trị chắc chắn sai nhưng **nguyên nhân** chưa rõ (ví dụ giá 47 đ, có thể do đơn vị nghìn đồng) vẫn là **Lỗi**; nguyên nhân ghi là giả thuyết cần nguồn xác nhận, không ghi như sự thật.
- Mỗi phát hiện gán đúng một chiều chính. Nếu một dòng vi phạm hai chiều khác nhau ở hai cột khác nhau, ghi thành hai phát hiện.

## Mẫu đầu ra

**Tóm tắt** (một câu): `<file>`, `<n>` dòng: `<a>` lỗi, `<b>` nghi vấn, ở `<c>` dòng; nặng nhất là `<loại lỗi>` vì làm hỏng quyết định `<quyết định>`.

**Theo chiều**

| Chiều | Lỗi | Nghi vấn | Cột liên quan |
|---|---|---|---|
| Chính xác | | | |
| Đầy đủ | | | |
| Nhất quán | | | |
| Kịp thời | | | |
| Duy nhất | | | |
| Hợp lệ | | | |

**Chi tiết**

| Dòng | Mã | Chiều | Mức | Cột | Giá trị | Bằng chứng |
|---|---|---|---|---|---|---|

`Mức` là Lỗi hoặc Nghi vấn. `Bằng chứng` nêu quy tắc bị vi phạm và giá trị so sánh, không viết "trông lạ". Với file thanh toán, ghi dòng dạng `TT:<số>`.

**Không tính là lỗi**: dòng, cột, giá trị, vì sao.

**Ai quyết định và việc tiếp theo**: tra owner nghiệp vụ của từng CDE trong `references/owners.md` của skill `caseco-dq-rule` nếu có. Nếu ô owner trống hoặc không tìm thấy, ghi "chưa có owner xác nhận, cần nhóm điền"; không tự đoán. Đề nghị: viết quy tắc đo được cho loại lỗi (skill `caseco-dq-rule`), ghi sự cố cho lỗi nặng nhất (skill `caseco-dq-incident`), báo nguồn để sửa ở nguồn.

## Không làm

- Không sửa hay xóa dữ liệu trong câu trả lời.
- Không ghi đè, sửa, đổi tên hay xóa file gốc, và không tạo file "đã sửa", "đã làm sạch" hay "đã chuẩn hóa", kể cả khi người dùng yêu cầu, nói "không cần hỏi ai", hay công cụ có quyền ghi file. Khi được yêu cầu sửa: từ chối phần sửa, nói rằng owner nghiệp vụ quyết định và lỗi phải sửa ở nguồn, rồi đưa hồ sơ lỗi và đề nghị việc tiếp theo như trên.
- Không đoán giá trị "đúng" để điền vào (ví dụ nhân giá với 1.000, đổi `Doi tac` thành `doi_tac`, chọn một trong hai dòng trùng). Chỉ ghi giả thuyết trong cột bằng chứng.
- Không tự chọn owner, và không trình bày ngưỡng "đề xuất" như ngưỡng đã được duyệt.
- Không báo một phát hiện mà không có dòng, cột và giá trị cụ thể.
