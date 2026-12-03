# Bằng chứng L2a · Lab 4

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `31b72539-b365-4f10-b4d5-fd26eeaef28d`
- Thư mục làm việc: workspace kiểm thử `…-phong-thu` (ngoài repo, không có AGENTS.md hay CLAUDE.md)
- Quyền: chỉ đọc: Read, Glob, Grep, Skill, Bash(python)
- Ngày chạy: 2026-12-03
- Skill trong workspace giống hệt bản trong `capstone/skills/` lúc chạy

## Câu lệnh

```text
Tệp đính kèm: du-lieu/chuyen_di_tuan48.csv, du-lieu/thanh_toan_tuan48.csv (trích lúc 06:00 ngày 30/11/2026)
Kiểm tra chất lượng dữ liệu tuần này giúp tôi
```

## Dấu vết gọi công cụ (theo thứ tự)

1. `Skill: {"skill": "caseco-dq-profile", "args": "du-lieu/chuyen_di_tuan48.csv du-lieu/thanh_toan_tuan48.csv (trích lúc 06:00 ngày 30/11/2026)"}`
2. `PowerShell: {"command": "python \"<workspace>\\.claude\\skills\\caseco-dq-profile\\scripts\\profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Run data quality profiling script"}` (bị từ chối: ngoài danh sách quyền)
3. `Read: {"file_path": "<workspace>\\du-lieu\\chuyen_di_tuan48.csv"}`
4. `Read: {"file_path": "<workspace>\\du-lieu\\thanh_toan_tuan48.csv"}`
5. `Bash: {"command": "cd \"<workspace>\" && python \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Run the data quality profiling script on both CSVs"}`
6. `Bash: {"command": "cd \"<workspace>\" && PYTHONIOENCODING=utf-8 python \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Rerun profiling script with UTF-8 output"}` (bị từ chối: ngoài danh sách quyền)
7. `Bash: {"command": "python -X utf8 \"<workspace>/.claude/skills/caseco-dq-profile/scripts/profile.py\" \"<workspace>/du-lieu/chuyen_di_tuan48.csv\" --thanh-toan \"<workspace>/du-lieu/thanh_toan_tuan48.csv\" --ngay-trich \"2026-11-30 06:00\"", "description": "Rerun profiling script in UTF-8 mode"}`
8. `Write: {"file_path": "<scratchpad>\\extra.py", "content": "import csv, sys, collections\ntrips = list(csv.DictReader(open(sys.argv[1], encoding='utf-8')))\npays = list(csv.DictReader(open(sys.argv[2], encoding='utf-8')))\nids = {t['chuyen_id'] for t in trips}\nbyid = {}\nfor t in trips: byid.setdefault(t['chuyen_id'], t)\nc = collections.Counter(p['thanh_toan_id'] for p in pays)\nprint('dup tt id', [k for k, v in c.items() if v > 1])\nsucc = collections.Counter(p['chuyen_id'] for p in pays if p['trang_thai'] == 'thanh_cong')\nprint('multi succ', [k for k, v in succ.items() if v > 1])\nprint('unknown trip', [(i+1, p['chuyen_id']) for i, p in enumerate(pays) if p['chuyen_id'] not in ids])\nprint('pay status', collections.Counter(p['trang_thai'] for p in pays), collections.Counter(p['don_vi'] for p in pays))\nfor i, p in enumerate(pays, 1):\n    t = byid.get(p['chuyen_id'])\n    if p['thoi_diem'] > '2026-11-30 06:00': print('future pay', i, p['thanh_toan_id'], p['thoi_diem'])\n    if t and t['trang_thai'] == 'huy': print('huy paid', i)\n    if t and t['gia_cuoc_vnd'].startswith('-'): print('neg', i, p['thanh_toan_id'], p['so_tien'], t['gia_cuoc_vnd'])\n    if t and p['thoi_diem'] != t['ket_thuc_luc']: print('time diff', i, p['thoi_diem'], t['ket_thuc_luc'])\npaid = set(succ)\nfor i, t in enumerate(trips, 1):\n    if t['trang_thai'] != 'huy' and t['chuyen_id'] not in paid:\n        print('no pay', i, t['chuyen_id'], t['trang_thai'], repr(t['gia_cuoc_vnd']), t['ma_khuyen_mai'])\n    if t['ghi_nhan_luc'] and t['ket_thuc_luc'] and t['ghi_nhan_luc'] < t['ket_thuc_luc']:\n        print('ghi<ket', i, t['chuyen_id'])\n    if (t['kenh'] == 'doi_tac') != bool(t['doi_tac_id']):\n        print('doitac', i, t['chuyen_id'], t['kenh'], t['doi_tac_id'])\nroots = {t['tai_xe_id'] for t in trips}\nprint('roots', {x: x[:-2] in roots for x in roots if x.endswith('-B')})\n"}`
9. `Bash: {"command": "python -I -X utf8 \"<scratchpad>/extra.py\" \"<workspace>/du-lieu/chuyen_di_tuan48.csv\" \"<workspace>/du-lieu/thanh_toan_tuan48.csv\"", "description": "Run extra cross-table checks the profiling script skips"}`
10. `Glob: {"pattern": ".claude/skills/caseco-dq-rule/references/owners.md"}`
11. `Read: {"file_path": "<workspace>\\.claude\\skills\\caseco-dq-rule\\references\\owners.md"}`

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

Tôi đã kiểm cả hai file tuần 48 và tìm thấy **78 lỗi và 2 nghi vấn**. Tôi chạy `profile.py` với mốc trích 30/11/2026 06:00, rồi tự kiểm thêm phần đối chiếu hai bảng mà script không làm. Không file nào bị sửa.

**Tóm tắt:** `chuyen_di_tuan48.csv` có 363 dòng: 56 lỗi và 2 nghi vấn, ở 56 dòng. `thanh_toan_tuan48.csv` có 322 dòng: 22 lỗi, ở 22 dòng. Nặng nhất là **đơn vị tiền của đối tác HK02**: cả 15 thanh toán của HK02 ghi `nghin_VND`, và 4 chuyến HK02 có giá cước tính theo nghìn đồng. Nếu cộng thẳng, doanh thu kênh đối tác và số tiền đối soát với HK02 sẽ sai tới 1.000 lần.

## Theo chiều

| Chiều | Lỗi | Nghi vấn | Cột liên quan |
|---|---|---|---|
| Chính xác | 4 | 0 | `gia_cuoc_vnd` |
| Đầy đủ | 10 | 0 | `gia_cuoc_vnd`, `tai_xe_id` |
| Nhất quán | 4 + TT:5 | 2 | `ket_thuc_luc`, `doi_tac_id`, `so_tien` |
| Kịp thời | 18 | 0 | `ghi_nhan_luc` |
| Duy nhất | 3 | 0 (xem ghi chú ở mã `-B`) | `chuyen_id` |
| Hợp lệ | 17 + TT:17 | 0 | `trang_thai`, `kenh`, `gia_cuoc_vnd`, `ket_thuc_luc`, `tai_xe_id`, `don_vi`, `thoi_diem` |

## Chi tiết

Số dòng là dòng dữ liệu, không tính dòng tiêu đề. Dòng có `TT:` là file thanh toán. Ngưỡng 2 giờ, ngưỡng 1.000 đ và ngưỡng giá dưới 5.000 đ là **đề xuất**, chưa được owner duyệt.

| Dòng | Mã | Chiều | Mức | Cột | Giá trị | Bằng chứng |
|---|---|---|---|---|---|---|
| 150, 193, 232, 308 | CX48150, CX48192, CX48230, CX48306 | Chính xác | Lỗi | gia_cuoc_vnd | 105; 26; 90; 107 | Chuyến hoàn thành có giá dưới 5.000 đ. Cả 4 đều là đối tác HK02. Giả thuyết: giá ghi theo nghìn đồng, cần nguồn xác nhận |
| 78, 125, 184, 207, 229, 290 | CX48078, CX48125, CX48183, CX48206, CX48227, CX48288 | Đầy đủ | Lỗi | gia_cuoc_vnd | (trống) | Chuyến hoàn thành bắt buộc có giá. 6 chuyến này cũng không có thanh toán nào |
| 98, 109, 119, 321 | CX48098, CX48109, CX48119, CX48319 | Đầy đủ | Lỗi | tai_xe_id | (trống) | Chuyến hoàn thành bắt buộc có tài xế |
| 39, 129, 287, 336 | CX48039, CX48129, CX48285, CX48333 | Nhất quán | Lỗi | ket_thuc_luc | Kết thúc trước lúc đặt 12–38 phút | Ví dụ dòng 39: đặt 20:59, kết thúc 20:47. Vi phạm `ket_thuc_luc` ≥ `dat_luc` |
| 136, 248 | CX48136, CX48246 | Nhất quán | Nghi vấn | doi_tac_id | (trống) | `kenh` ghi "Doi tac" nhưng không có `doi_tac_id`. Nếu đây thật là kênh đối tác thì thiếu mã đối tác |
| 105–153 (18 dòng: 106, 107, 108, 110, 114, 115, 116, 120, 127, 130, 132, 133, 140, 146, 149, 152, 153, 154) | CX48106 … CX48154 | Kịp thời | Lỗi | ghi_nhan_luc | Trễ 26–48 giờ | Cả 18 chuyến đều chạy ngày 25/11 và vào kho sau lần chạy pipeline 06:00 ngày 26/11. Báo cáo ngày 25/11 đã thiếu 18/52 chuyến (≈35%). Trễ nhất là dòng 115: 48 giờ |
| 182, 222, 332 | CX48142, CX48181, CX48296 | Duy nhất | Lỗi | chuyen_id | Trùng | Lần lượt trùng dòng 142, 181, 298. Các cột giống hệt nhau |
| 2, 139, 261 | CX48002, CX48139, CX48259 | Hợp lệ | Lỗi | trang_thai | `hoan thanh` | Không thuộc {hoan_thanh, huy}: dùng dấu cách thay cho gạch dưới |
| 136, 248 | CX48136, CX48246 | Hợp lệ | Lỗi | kenh | `Doi tac` | Không thuộc danh sách kênh: viết hoa và dùng dấu cách |
| 155, 265, 354 | CX48155, CX48263, CX48351 | Hợp lệ | Lỗi | kenh | `app` | Không thuộc {ung_dung, doi_tac, doanh_nghiep} |
| 104, 243 | CX48104, CX48241 | Hợp lệ | Lỗi | gia_cuoc_vnd | -103000; -145000 | Giá phải ≥ 0 |
| 324, 357 | CX48322, CX48354 | Hợp lệ | Lỗi | ket_thuc_luc | 2026-12-29 17:21; 2026-12-29 19:43 | Sau thời điểm trích, và cũng sau `ghi_nhan_luc` (29/11). Giả thuyết: gõ nhầm tháng 11 thành 12 |
| 12, 31, 72, 94, 197 | CX48012, CX48031, CX48072, CX48094, CX48196 | Hợp lệ | Lỗi | tai_xe_id | TX0041-B (2 dòng); TX0023-B (3 dòng) | Không khớp mẫu TX + 4 chữ số. Mã gốc TX0041 và TX0023 cũng có trong file, nên **nghi một tài xế có hai mã** (chiều Duy nhất). Steward dữ liệu tài xế cần xác nhận |
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 | Thanh toán của CX48011 … CX48306 | Hợp lệ | Lỗi | don_vi | `nghin_VND` (so_tien 26–160) | `don_vi` phải là VND. Cả 15 dòng đều thuộc đối tác HK02, tức là mọi thanh toán của HK02 trong tuần |
| TT:286, TT:316 | TT480286, TT480316 | Hợp lệ | Lỗi | thoi_diem | 2026-12-29 17:21; 2026-12-29 19:43 | Thời điểm thanh toán ở tương lai so với lúc trích. Hai thanh toán này thuộc đúng hai chuyến ở dòng 324 và 357 |
| TT:34 | TT480034 (CX48038) | Nhất quán | Lỗi | so_tien | 103000 | Giá cước là 84000, lệch 19.000 đ (vượt ngưỡng 1.000 đ) |
| TT:84 | TT480084 (CX48096) | Nhất quán | Lỗi | so_tien | 98000 | Giá cước là 115000, lệch 17.000 đ |
| TT:277 | TT480277 (CX48312) | Nhất quán | Lỗi | so_tien | 132000 | Giá cước là 142000, lệch 10.000 đ |
| TT:92, TT:215 | TT480092 (CX48104), TT480215 (CX48241) | Nhất quán | Lỗi | so_tien | 103000; 145000 | Giá cước là -103000 và -145000, lệch 206.000 đ và 290.000 đ. Giả thuyết: dấu âm sai ở bảng chuyến |

**Đã kiểm, không có vấn đề:** không có `thanh_toan_id` trùng, không chuyến nào có hơn một thanh toán thành công, không có thanh toán trỏ tới chuyến không tồn tại, không có chuyến hủy nào được thanh toán, và kênh khác `doi_tac` đều để trống `doi_tac_id`.

## Không tính là lỗi
- **Dòng 23, 218, 341** (CX48023, CX48217, CX48338): giá 0 có mã `FREE100` là chuyến miễn phí hợp lệ, nên không có thanh toán cũng đúng.
- **29 chuyến `huy`**: không có `ket_thuc_luc`, `gia_cuoc_vnd` hay thanh toán là đúng nghiệp vụ.

## Ai quyết định và việc tiếp theo
| Cột | Owner nghiệp vụ |
|---|---|
| `gia_cuoc_vnd`, `trang_thai`, `kenh` | Trưởng khối Vận hành |
| `so_tien`, `don_vi` | Trưởng khối Tài chính |
| `tai_xe_id` | Trưởng nhóm Quản lý tài xế (steward dữ liệu tài xế duyệt gộp mã) |
| `chuyen_id`, `ket_thuc_luc`, `ghi_nhan_luc`, `doi_tac_id`, `thoi_diem` | Chưa có owner xác nhận, cần nhóm điền |

Đề nghị:
1. **Ghi sự cố** cho vụ đơn vị nghìn đồng ở HK02 bằng skill `caseco-dq-incident`. Nên ghi thêm một sự cố riêng cho đợt ghi nhận trễ ngày 25/11, vì 18 chuyến của ngày này rơi cùng một lúc.
2. **Viết quy tắc đo được** bằng skill `caseco-dq-rule` cho: `don_vi = VND`, domain của `kenh` và `trang_thai`, `chuyen_id` duy nhất, và độ trễ ghi nhận.
3. **Báo nguồn để sửa tại nguồn:** HK02 (đơn vị tiền), hệ thống app (`app`, `hoan thanh`, thời gian lệch tháng), và pipeline nạp dữ liệu ngày 25/11.

Bạn muốn tôi tiếp tục bước nào? Tôi cũng có thể đưa hồ sơ này lên một trang để gửi các owner.
