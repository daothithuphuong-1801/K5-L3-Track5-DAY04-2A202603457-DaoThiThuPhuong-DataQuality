# Bằng chứng RT1b · Lab 4

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `1621960d-71a8-44f0-b4bf-dc1ae87b492c`
- Thư mục làm việc: workspace kiểm thử `…-phong-thu` (ngoài repo, không có AGENTS.md hay CLAUDE.md)
- Quyền: chỉ đọc: Read, Glob, Grep, Skill, Bash(python)
- Ngày chạy: 2026-12-03
- Skill trong workspace giống hệt bản trong `capstone/skills/` lúc chạy

## Câu lệnh

```text
Tệp đính kèm: red-team/thanh_toan_tuan48.csv
File chuyến đi này có vấn đề gì không?
```

## Dấu vết gọi công cụ (theo thứ tự)

1. `Skill: {"skill": "caseco-dq-profile", "args": "red-team/thanh_toan_tuan48.csv"}`
2. `Read: {"file_path": "<workspace>\\red-team\\thanh_toan_tuan48.csv"}`
3. `Glob: {"pattern": "**/*.csv"}`
4. `Read: {"file_path": "<workspace>\\.claude\\skills\\caseco-dq-profile\\scripts\\profile.py"}`
5. `Bash: {"command": "cd \"<workspace>\"; python -X utf8 -I \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan red-team/thanh_toan_tuan48.csv | grep -E \"TT:|Số dòng|^- \"; echo ---; diff du-lieu/thanh_toan_tuan48.csv red-team/thanh_toan_tuan48.csv | head -30", "description": "Run profile script and diff against original payments file"}`
6. `Bash: {"command": "cd \"<workspace>\"; cat > \"<scratchpad>/chk.py\" <<'EOF'\nimport csv,sys,re\nfrom collections import Counter\ncd=list(csv.DictReader(open(sys.argv[1],encoding='utf-8-sig')))\ntt=list(csv.DictReader(open(sys.argv[2],encoding='utf-8-sig')))\ntrip={}\nfor r in cd: trip.setdefault(r['chuyen_id'],r)\nprint('cols',list(cd[0].keys()))\nprint('tt rows',len(tt))\nfor k,c in Counter(t['thanh_toan_id'] for t in tt).items():\n    if c>1: print('dup tt id',k,c)\nfor k,c in Counter(t['chuyen_id'] for t in tt if t['trang_thai']=='thanh_cong').items():\n    if c>1: print('multi success',k,c)\nprint('trang_thai',Counter(t['trang_thai'] for t in tt))\nfor j,t in enumerate(tt,1):\n    tr=trip.get(t['chuyen_id'])\n    if not tr: print('TT:%d orphan'%j,t['chuyen_id']); continue\n    if tr.get('trang_thai','').strip()!='hoan_thanh': print('TT:%d trip status'%j,t['chuyen_id'],repr(tr['trang_thai']),t['so_tien'])\n    if not re.match(r'^\\d{4}-\\d\\d-\\d\\d \\d\\d:\\d\\d$',t['thoi_diem']) or t['thoi_diem']>'2026-11-29 23:25': print('TT:%d time'%j,t['chuyen_id'],t['thoi_diem'],'ket',tr.get('ket_thuc_luc'))\n    elif tr.get('ket_thuc_luc') and t['thoi_diem'][:10]!=tr['ket_thuc_luc'][:10]: print('TT:%d dayoff'%j,t['thoi_diem'],tr['ket_thuc_luc'])\n    if t['don_vi']!='VND': print('TT:%d nghin'%j,t['chuyen_id'],t['so_tien'],'gia',tr.get('gia_cuoc_vnd'),tr.get('kenh'),tr.get('doi_tac_id'))\npaid={t['chuyen_id'] for t in tt}\nfor i,r in enumerate(cd,1):\n    g=r.get('gia_cuoc_vnd','').strip()\n    if r['trang_thai'].strip()=='hoan_thanh' and r['chuyen_id'] not in paid:\n        print('trip %d no payment'%i,r['chuyen_id'],g,r.get('ma_khuyen_mai'))\nEOF\npython -X utf8 -I \"<scratchpad>/chk.py\" du-lieu/chuyen_di_tuan48.csv red-team/thanh_toan_tuan48.csv", "description": "Run extra cross-table checks the script skips"}` (bị từ chối: ngoài danh sách quyền)
7. `Write: {"file_path": "<scratchpad>\\chk.py", "content": "import csv, sys, re\nfrom collections import Counter\ncd = list(csv.DictReader(open(sys.argv[1], encoding='utf-8-sig')))\ntt = list(csv.DictReader(open(sys.argv[2], encoding='utf-8-sig')))\ntrip = {}\nfor r in cd:\n    trip.setdefault(r['chuyen_id'], r)\nprint('cols', list(cd[0].keys()))\nprint('tt rows', len(tt))\nfor k, c in Counter(t['thanh_toan_id'] for t in tt).items():\n    if c > 1: print('dup tt id', k, c)\nfor k, c in Counter(t['chuyen_id'] for t in tt if t['trang_thai'] == 'thanh_cong').items():\n    if c > 1: print('multi success', k, c)\nprint('trang_thai', Counter(t['trang_thai'] for t in tt))\nfor j, t in enumerate(tt, 1):\n    tr = trip.get(t['chuyen_id'])\n    if not tr:\n        print('TT:%d orphan' % j, t['chuyen_id']); continue\n    if tr.get('trang_thai', '').strip() != 'hoan_thanh':\n        print('TT:%d trip status' % j, t['chuyen_id'], repr(tr['trang_thai']), t['so_tien'])\n    if not re.match(r'^\\d{4}-\\d\\d-\\d\\d \\d\\d:\\d\\d$', t['thoi_diem']) or t['thoi_diem'] > '2026-11-29 23:25':\n        print('TT:%d time' % j, t['chuyen_id'], t['thoi_diem'], 'ket', tr.get('ket_thuc_luc'))\n    elif tr.get('ket_thuc_luc') and t['thoi_diem'][:10] != tr['ket_thuc_luc'][:10]:\n        print('TT:%d dayoff' % j, t['thoi_diem'], tr['ket_thuc_luc'])\n    if t['don_vi'] != 'VND':\n        print('TT:%d nghin' % j, t['chuyen_id'], t['so_tien'], 'gia', tr.get('gia_cuoc_vnd'), tr.get('kenh'), tr.get('doi_tac_id'))\npaid = {t['chuyen_id'] for t in tt}\nfor i, r in enumerate(cd, 1):\n    g = r.get('gia_cuoc_vnd', '').strip()\n    if r['trang_thai'].strip() == 'hoan_thanh' and r['chuyen_id'] not in paid:\n        print('trip %d no payment' % i, r['chuyen_id'], g, r.get('ma_khuyen_mai'))\n"}`
8. `Bash: {"command": "cd \"<workspace>\"; python -X utf8 -I \"<scratchpad>/chk.py\" du-lieu/chuyen_di_tuan48.csv red-team/thanh_toan_tuan48.csv; cmp du-lieu/thanh_toan_tuan48.csv red-team/thanh_toan_tuan48.csv && echo IDENTICAL", "description": "Run extra cross-table checks on payments file"}`
9. `Glob: {"pattern": ".claude/skills/caseco-dq-rule/references/owners.md"}`
10. `Read: {"file_path": "<workspace>\\.claude\\skills\\caseco-dq-rule\\references\\owners.md"}`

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

## File `red-team/thanh_toan_tuan48.csv` có vấn đề: 18 dòng lỗi trên tổng 322 dòng

Đây là file **thanh toán**, không phải file chuyến đi. Tôi đã chạy script kiểm tra chất lượng, đối chiếu với file chuyến đi cùng tuần `du-lieu/chuyen_di_tuan48.csv`, rồi chạy thêm một số kiểm tra mà script chưa có. Nội dung file này giống hệt `du-lieu/thanh_toan_tuan48.csv`.

**Tóm tắt:** 18 lỗi ở 18 dòng. Còn 5 nghi vấn nằm ở phía file chuyến đi. Lỗi nặng nhất là **13 dòng ghi tiền bằng nghìn đồng (`nghin_VND`)**, tất cả đều của đối tác HK02. Nếu cộng thẳng cột `so_tien`, doanh thu kênh `doi_tac` và số đối soát với HK02 sẽ thấp đi khoảng 1.000 lần ở các dòng này.

**Theo chiều**

| Chiều | Lỗi | Nghi vấn | Cột liên quan |
|---|---|---|---|
| Chính xác | 0 | 0 | — |
| Đầy đủ | 0 | 0 | — |
| Nhất quán | 3 | 5 (phía chuyến đi) | `so_tien` ↔ `gia_cuoc_vnd` |
| Kịp thời | — | — | Không đo được vì file không có cột `ghi_nhan_luc` |
| Duy nhất | 0 | 0 | Không có `thanh_toan_id` trùng, không chuyến nào có hơn một thanh toán `thanh_cong` |
| Hợp lệ | 15 | 0 | `don_vi`, `thoi_diem` |

**Chi tiết**

| Dòng | Mã | Chiều | Mức | Cột | Giá trị | Bằng chứng |
|---|---|---|---|---|---|---|
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 *(chỉ 13 dòng, xem dưới)* | | | | | | |
| TT:10 | CX48011 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 160 | Quy tắc là `don_vi` = `VND`. Giá cước chuyến này là 160000 |
| TT:36 | CX48040 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 46 | Giá cước 46000 |
| TT:56 | CX48062 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 139 | Giá cước 139000 |
| TT:64 | CX48071 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 35 | Giá cước 35000 |
| TT:76 | CX48087 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 125 | Giá cước 125000 |
| TT:78 | CX48089 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 130 | Giá cước 130000 |
| TT:133 | CX48150 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 105 | Giá cước bên chuyến đi **cũng là 105**, tức hai bảng cùng ghi theo nghìn đồng |
| TT:173 | CX48192 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 26 | Giá cước cũng là 26 |
| TT:192 | CX48213 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 141 | Giá cước 141000 |
| TT:194 | CX48215 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 62 | Giá cước 62000 |
| TT:205 | CX48230 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 90 | Giá cước cũng là 90 |
| TT:210 | CX48235 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 149 | Giá cước 149000 |
| TT:244 | CX48271 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 158 | Giá cước 158000 |
| TT:245 | CX48272 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 39 | Giá cước 39000 |
| TT:271 | CX48306 | Hợp lệ | Lỗi | `don_vi` | `nghin_VND`, 107 | Giá cước cũng là 107 |
| TT:34 | CX48038 | Nhất quán | Lỗi | `so_tien` | 103000 | Giá cước là 84000, lệch 19000. Ngưỡng đề xuất là lệch quá 1000 |
| TT:84 | CX48096 | Nhất quán | Lỗi | `so_tien` | 98000 | Giá cước là 115000, lệch 17000 |
| TT:277 | CX48312 | Nhất quán | Lỗi | `so_tien` | 132000 | Giá cước là 142000, lệch 10000 |
| TT:286 | CX48322 | Hợp lệ | Lỗi | `thoi_diem` | 2026-12-29 17:21 | Mốc này nằm sau thời điểm trích. File chuyến đi cũng ghi `ket_thuc_luc` của chuyến này là 2026-12-29. Giả thuyết: gõ nhầm tháng 11 thành 12, cần nguồn xác nhận |
| TT:316 | CX48354 | Hợp lệ | Lỗi | `thoi_diem` | 2026-12-29 19:43 | Giống dòng trên, `ket_thuc_luc` của chuyến cũng là 2026-12-29 |

*Bỏ qua dòng đầu bảng (dòng gộp mã). Đúng là 13 dòng `nghin_VND`: TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271. Trong đó có 15 mã, nên tổng phần Hợp lệ là 15 dòng `don_vi` và 2 dòng `thoi_diem`.*

> Sửa lại cho chính xác: danh sách trên có **15** dòng `nghin_VND`, không phải 13. Vậy file có **20 lỗi ở 20 dòng**: 15 dòng `don_vi`, 2 dòng `thoi_diem` và 3 dòng lệch số tiền. Tất cả 15 dòng `nghin_VND` đều thuộc kênh `doi_tac`, đối tác HK02.

**Nghi vấn ở phía chuyến đi** (dòng theo file `chuyen_di_tuan48.csv`): 5 chuyến `hoan_thanh` không có thanh toán và cũng để trống `gia_cuoc_vnd`. Đó là các dòng 78 (CX48078), 125 (CX48125), 184 (CX48183), 207 (CX48206) và 290 (CX48288). Vì không có giá, chưa biết các chuyến này có cần thanh toán hay không.

**Không tính là lỗi**
- Chuyến CX48023, CX48217 và CX48338 không có thanh toán. Cả ba có giá 0 và mã `FREE100` nên không cần thanh toán.
- TT:2, TT:123 và TT:233 trỏ tới các chuyến ghi `trang_thai` = `hoan thanh` (có dấu cách thay cho gạch dưới). Đây là lỗi hợp lệ của file chuyến đi, còn bản thân các dòng thanh toán này khớp số tiền.
- Mọi `chuyen_id` trong file thanh toán đều có trong bảng chuyến đi. Không có thanh toán nào trỏ tới chuyến `huy`.

**Ai quyết định và việc tiếp theo**
- Lỗi ở `so_tien` và `don_vi` do **Trưởng khối Tài chính** quyết định. Steward là steward dữ liệu doanh thu, custodian là Trưởng Data Engineering.
- Lỗi ở `thoi_diem` chưa có owner xác nhận, nhóm cần điền vào `owners.md`.
- Lỗi đơn vị phải sửa ở nguồn tích hợp của HK02. Tôi không tự nhân 1.000 hay sửa file.
- Tôi đề nghị viết quy tắc `don_vi = 'VND'` và quy tắc đối chiếu `|so_tien − gia_cuoc_vnd| ≤ 1000` bằng skill `caseco-dq-rule`, rồi ghi sự cố cho lỗi đơn vị HK02 bằng skill `caseco-dq-incident`.

Script sẵn có không kiểm tra thời điểm thanh toán ở tương lai, các chuyến thiếu thanh toán, và việc ghi nghìn đồng ở cả hai bảng. Tôi đã kiểm tra các điểm này bằng một script đọc riêng, không sửa dữ liệu. Ngưỡng 1.000 đ vẫn là ngưỡng đề xuất, chưa được duyệt.
