# Owner theo CDE · điền từ RACI Ngày 2 và catalog Ngày 3 của nhóm

| CDE | Owner nghiệp vụ | Steward | Custodian |
|---|---|---|---|
| chuyen_di.gia_cuoc_vnd | Trưởng khối Vận hành | Steward dữ liệu chuyến đi | Trưởng Data Engineering |
| thanh_toan.so_tien, thanh_toan.don_vi | Trưởng khối Tài chính | Steward dữ liệu doanh thu | Trưởng Data Engineering |
| chuyen_di.trang_thai | Trưởng khối Vận hành | Steward dữ liệu chuyến đi | Trưởng Data Engineering |
| chuyen_di.tai_xe_id | Trưởng nhóm Quản lý tài xế | Steward dữ liệu tài xế | Trưởng Data Engineering |
| chuyen_di.kenh | Trưởng khối Vận hành | Steward dữ liệu chuyến đi | Trưởng Data Engineering |

Nguồn:

- `gia_cuoc_vnd`, `trang_thai`, `kenh`: catalog Ngày 3 (`capstone/catalog/README.md`, dòng `chuyen_di`: owner Trưởng khối Vận hành, ba cột này nằm trong cột CDE). RACI Ngày 2: "Đổi hệ số cước theo tuyến" có A là Trưởng khối Vận hành.
- `so_tien`, `don_vi`: catalog Ngày 3, dòng `thanh_toan` (owner Trưởng khối Tài chính). RACI Ngày 2: "Đổi đơn vị tiền hoặc cách tổng hợp doanh thu theo kênh" có A là Trưởng khối Tài chính.
- `tai_xe_id`: catalog Ngày 3, `golden-record-tai-xe.md` ("Owner của dữ liệu tài xế: Trưởng nhóm Quản lý tài xế", steward dữ liệu tài xế duyệt gộp mã). Custodian lấy theo bảng `chuyen_di` (Trưởng Data Engineering), vì cột nằm ở bảng này.
