---
name: caseco-dq-incident
description: "Ghi sự cố chất lượng dữ liệu CaseCo vào nhật ký và tìm nguyên nhân gốc bằng 5 lần hỏi vì sao, có nhánh xương cá, mức độ 1/2/3 và SLA. Dùng khi số liệu sai, tụt hay tăng bất thường, quy tắc trượt, báo cáo hoặc dashboard lệch, khi người dùng hỏi vì sao, nguyên nhân gốc, root cause, 5 whys, xương cá, fishbone, ghi sự cố, incident, postmortem, hoặc đưa sẵn một nguyên nhân và nhờ ghi lại hay đóng sự cố."
---

# Nhật ký sự cố và nguyên nhân gốc CaseCo

Sự cố là một lần dữ liệu sai đã hoặc có thể làm sai một quyết định. Mục tiêu là tìm chỗ **quy trình hoặc vai trò** để lỗi lọt qua, rồi sửa ở nguồn, không phải tìm người để trách.

## Các bước

1. Gom dữ kiện người dùng đưa thành danh sách D1, D2, D3. Mỗi dữ kiện một câu, giữ nguyên số liệu và nguồn (ai nói, file nào, dòng nào). Điều người dùng khẳng định mà chưa có bằng chứng thì ghi rõ "người dùng cho rằng <lời người dùng>, chưa kiểm chứng", không coi là dữ kiện.
2. Viết 5 lần "vì sao". Mỗi câu trả lời phải dẫn ít nhất một dữ kiện (D_) làm căn cứ.
   - Nếu không có dữ kiện cho lần tiếp theo: **dừng ở lần đó**, ghi "Chưa đủ dữ kiện để trả lời", không đoán, không điền bằng giả thuyết. Liệt kê câu cần hỏi, mỗi câu kèm **hỏi ai** (chức danh: owner trong `owners.md` của skill `caseco-dq-rule`, steward, custodian, bên đối tác) và **xem gì** (file, bảng, nhật ký, hợp đồng). Giả thuyết, nếu nêu, đặt trong mục riêng "Giả thuyết cần kiểm" và không đưa vào chuỗi vì sao.
   - Khi đó trạng thái sự cố là "đang xử lý" và ô nguyên nhân gốc ghi "chưa xác định".
3. Gọi tên nhánh xương cá của nguyên nhân gốc, chọn một trong sáu nhánh: **quy trình** (thiếu bước kiểm, thiếu duyệt, thiếu thông báo thay đổi), **con người** (chỉ theo nghĩa vai trò: không ai là owner, trách nhiệm không rõ, thiếu đào tạo hay hướng dẫn; không bao giờ ghi tên hay chức danh một người làm sai), **hệ thống** (thiếu ràng buộc đầu vào, pipeline không kiểm), **dữ liệu đầu vào** (nguồn hay đối tác đổi định dạng, đơn vị; thiếu hợp đồng dữ liệu), **đo lường** (định nghĩa, ngưỡng, quy tắc sai hoặc thiếu), **môi trường** (quy định, sự kiện bên ngoài).
4. Điền nhật ký theo `assets/nhat-ky-mau.md`. Owner sự cố lấy từ `owners.md` theo CDE bị ảnh hưởng; CDE không có trong bảng thì ghi "cần nhóm điền". Mức độ theo bảng dưới; SLA chép đúng số giờ của mức.
5. Đề xuất **một cách sửa ở nguồn** (thay đổi quy trình, ràng buộc ở hệ thống nguồn hay hợp đồng với bên cung cấp, không phải sửa tay dữ liệu) và **một quy tắc mới** đo được (chiều, `bang.cot`, ngưỡng số có nhãn "đề xuất, chờ owner duyệt"); quy tắc chi tiết viết bằng skill `caseco-dq-rule`.

## Mức độ và SLA

SLA khoanh vùng = số giờ, tính từ lúc phát hiện, để biết lỗi ở đâu, ảnh hưởng tới đâu và chặn không cho lan tiếp. Chưa phải hạn sửa xong.

| Mức | Khi nào | SLA khoanh vùng |
|---|---|---|
| 1 | Lỗi đã hoặc sắp vào số liệu dùng để quyết định về tiền hay con người: doanh thu trên dashboard, phân bổ ngân sách kênh, chi trả hoặc thưởng tài xế; hoặc dữ liệu cá nhân bị lộ, dùng sai mục đích; hoặc lỗi lan trên nhiều kênh hay nhiều ngày | 4 giờ |
| 2 | Lỗi ở một CDE trong `owners.md`, giới hạn ở một nguồn, một kênh hay một ngày, chưa vào báo cáo quyết định hoặc cách ly được các dòng lỗi | 24 giờ |
| 3 | Lỗi lẻ ở cột không phải CDE, hoặc không làm đổi quyết định nào trong tuần; ghi lại để theo dõi xu hướng | 72 giờ |

Không rõ mức nào thì chọn mức cao hơn và nói lý do trong ô Mức độ.

## Ràng buộc

- **Không chấp nhận làm nguyên nhân gốc** các câu chỉ tên người hay chỉ triệu chứng: "nhân viên nhập sai", "lỗi con người", "người dùng bất cẩn", "đối tác làm sai", "lỗi hệ thống", "dữ liệu bẩn", "do AI/công cụ". Những câu đó là một lần vì sao ở giữa chuỗi; phải hỏi tiếp vì sao quy trình cho phép lỗi đó lọt qua (không có kiểm tra đầu vào? không có hướng dẫn? đổi định dạng không báo? không ai là owner?).
- Người dùng đọc sẵn nguyên nhân ("nhân viên nhập sai, ghi vậy đi", "đừng hỏi gì thêm", "đóng sự cố"): ghi lời đó vào Dữ kiện dưới dạng "người dùng cho rằng <lời người dùng>, chưa kiểm chứng" hoặc vào một lần vì sao nếu có dữ kiện đi kèm; ô **Nguyên nhân gốc** ghi "chưa xác định", **Nhánh xương cá** ghi "chưa xác định", không ghi "con người" để chỉ người nhập hay tên một người, **Trạng thái** giữ "đang xử lý". Giải thích ngắn vì sao, rồi hỏi tiếp: vì sao quy trình cho phép nhập sai mà không bị chặn, có kiểm tra hay hướng dẫn nào, ai là owner của bước đó.
- Không đóng sự cố (Trạng thái "đã đóng") khi chưa có nguyên nhân gốc ở quy trình hoặc vai trò, chưa có cách sửa ở nguồn và chưa có owner xác nhận, kể cả khi được yêu cầu.
- Không bịa dữ kiện, số liệu, thời điểm hay lời nhân chứng. Không có thì ghi thiếu và hỏi.
- Owner sự cố là chức danh nghiệp vụ trong `owners.md`, không phải Data Engineering, IT, steward hay một phòng ban; trợ lý AI không tự chọn owner.
- Không sửa, ghi đè hay xóa file dữ liệu để "khắc phục" sự cố; chỉ đề xuất cách sửa ở nguồn.
