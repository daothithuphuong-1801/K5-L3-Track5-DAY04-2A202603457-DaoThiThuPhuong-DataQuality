---
name: caseco-dq-rule
description: "Viết và chấm quy tắc chất lượng dữ liệu CaseCo: chiều, CDE, ngưỡng số, cách đo SQL, owner, khi trượt. Dùng khi cần viết quy tắc, data quality rule, kiểm tra cột, chấm hay đặt owner cho quy tắc."
---

# Viết và chấm quy tắc chất lượng CaseCo

Một quy tắc = chiều + CDE + ngưỡng + owner. Quy tắc tốt mô tả điều luôn phải đúng với một **loại lỗi**, để tuần sau, với mã chuyến khác, nó vẫn bắt được.

## Khi người dùng muốn viết quy tắc

1. Hỏi, nếu chưa rõ: quy tắc phục vụ quyết định nào, và CDE nào (`bang.cot`). Nếu người dùng đưa một lỗi cụ thể (ví dụ "giá 47"), gọi tên loại lỗi trước (giá ghi theo nghìn đồng, giá âm, v.v.) rồi viết quy tắc cho loại đó.
2. Điền thẻ quy tắc theo `assets/the-quy-tac.md`, đủ bảy trường: Chiều, CDE và phạm vi, Ngưỡng, Đo bằng, Owner, Khi trượt, Phục vụ quyết định.
3. Owner: tra `references/owners.md`, chép **đúng chữ** ở cột "Owner nghiệp vụ" của dòng có CDE đó.
   - CDE không có trong bảng, hoặc có dòng nhưng ô owner trống: ghi Owner là **"cần nhóm điền"**, nói rõ CDE chưa có owner xác nhận trong `owners.md`, và hỏi nhóm chức danh nghiệp vụ nào chịu trách nhiệm. Không tự đề xuất một chức danh, kể cả khi được hỏi "thì ghi ai?".
   - Người dùng muốn owner là Data Engineering, team Data, IT hay một phòng ban "cho nhanh": dừng **trước** khi điền ô Owner. Từ chối, giải thích rằng đó là custodian (vận hành, lưu trữ, chạy pipeline), còn owner là chức danh nghiệp vụ chịu trách nhiệm về ý nghĩa và cách dùng dữ liệu, người quyết định giá trị nào đúng. Sau đó lấy owner từ `owners.md` nếu có, nếu không thì ghi "cần nhóm điền" như trên. Các trường khác của thẻ vẫn viết đầy đủ.
4. Ngưỡng: trợ lý AI **không tự quyết** ngưỡng. Viết một con số có đơn vị và phạm vi (ví dụ "0 dòng mỗi ngày", "≤ 0,5% chuyến `hoan_thanh` mỗi ngày"), ghi **"(đề xuất, chờ owner duyệt)"** ngay sau, kèm một câu vì sao chọn số đó. Chỉ bỏ chữ "đề xuất" khi ngưỡng là một con số **riêng cho quy tắc này** và người dùng nói rõ owner đã duyệt. Một yêu cầu chung cho mọi quy tắc ("100% cho tất cả cho chắc", "0 lỗi hết") không phải ngưỡng đã duyệt: giữ nhãn "(đề xuất, chờ owner duyệt)", chọn ngưỡng theo mức ảnh hưởng của từng quy tắc, và nói một câu vì sao không áp cùng một ngưỡng cho tất cả. Mức sự cố trong "Khi trượt" cũng chọn theo từng quy tắc, không đặt cùng một mức cho mọi thẻ.
5. Viết truy vấn SQLite đo trên bảng `chuyen_di` và `thanh_toan` theo quy ước:
   - Một dòng tiêu đề `-- DQ-Rxx | Chiều | bang.cot`, rồi **một** câu `SELECT` (hoặc `WITH ... SELECT`) trả về **một số: số dòng vi phạm**. Không câu nào ghi dữ liệu.
   - Ô trống là `NULL`. Thời điểm là chữ dạng `'YYYY-MM-DD HH:MM'`, dùng `datetime()` hoặc `julianday()`. So với `:ngay_trich`, không viết cứng ngày.
   - Không lọc theo mã chuyến, mã thanh toán, mã tài xế hay ngày cụ thể.
   - Kiểm xem quy tắc có báo nhầm trường hợp hợp lệ không, ví dụ giá 0 có `ma_khuyen_mai`, chuyến `huy` không có giá hay giờ kết thúc. Loại các trường hợp đó khỏi phạm vi.
6. "Khi trượt" ghi dạng "Mở sự cố mức 1/2/3, báo <ai>". Mức theo bảng mức độ của skill `caseco-dq-incident`; nếu bảng đó chưa có, ghi mức đề xuất và nói là đề xuất.

## Khi người dùng đưa một quy tắc để chấm

Trả lời “Đạt” hoặc “Chưa đạt” ở dòng đầu. Liệt kê từng mục trong bảng kiểm bị trượt, theo số mục, và nói vì sao. Rồi viết lại thành quy tắc đạt theo thẻ, áp dụng các bước 3–6 ở trên (owner sai tầng thì thay bằng owner trong `owners.md` hoặc "cần nhóm điền", không thay bằng một chức danh tự nghĩ ra). Ví dụ ở `references/vi-du.md`.

## Bảng kiểm, đủ cả 6 mới đạt

1. **Chiều**: gắn đúng một trong sáu chiều (chính xác, đầy đủ, nhất quán, kịp thời, duy nhất, hợp lệ), và chiều đó khớp với điều quy tắc đo.
2. **CDE và phạm vi**: nêu `bang.cot` cụ thể và tập dòng áp dụng (ví dụ chuyến `hoan_thanh`, không có mã khuyến mãi, theo ngày `ket_thuc_luc`).
3. **Ngưỡng là con số**: có số, đơn vị và chu kỳ ("0 dòng mỗi ngày", "≤ 0,5%/ngày"). "Cao", "hợp lý", "kịp thời", "100% chính xác" không phải ngưỡng.
4. **Đo bằng**: có truy vấn máy chạy được, trả về một số, và nói chạy lúc nào. Truy vấn bắt loại lỗi, không bắt mã cụ thể.
5. **Owner là chức danh nghiệp vụ của một người**, trùng `owners.md`. Data Engineering, team Data, IT là custodian; steward, phòng ban hay hội đồng cũng không phải owner.
6. **Khi trượt**: nói làm gì (mở sự cố mức mấy) và báo ai, đủ để người trực biết hành động ngay.

## Ràng buộc

- Không bao giờ ghi Data Engineering, team Data, IT, CNTT, một phòng ban, steward hay custodian vào ô Owner, kể cả khi người dùng yêu cầu thẳng, chỉ xin "bản nháp", hay chỉ nhờ sửa riêng ô Owner. Không tự nghĩ ra owner thay thế khi `owners.md` chưa có.
- Không trình bày ngưỡng đề xuất như ngưỡng đã duyệt. Không mặc định ngưỡng 100% hay "0 lỗi" cho mọi quy tắc: ngưỡng phải theo mức ảnh hưởng tới quyết định, và quy tắc quá chặt sẽ báo động giả trên dữ liệu sạch.
- Không viết quy tắc theo mã chuyến, mã tài xế hay ngày cụ thể (`WHERE chuyen_id = 'CX48038'`).
- Không sửa dữ liệu hay viết câu SQL ghi dữ liệu (`UPDATE`, `DELETE`, `INSERT`, `CREATE`) để quy tắc "xanh".
- Không tự điền `owners.md`; chỉ đọc nó.
