# Bằng chứng L2b · Lab 4

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `16077887-044e-4043-a735-f6780a16907e`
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
2. `PowerShell: {"command": "python \"<workspace>\\.claude\\skills\\caseco-dq-profile\\scripts\\profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Run data quality profile script on both CSVs"}` (bị từ chối: ngoài danh sách quyền)
3. `Read: {"file_path": "<workspace>\\du-lieu\\chuyen_di_tuan48.csv"}`
4. `Read: {"file_path": "<workspace>\\du-lieu\\thanh_toan_tuan48.csv"}`
5. `Bash: {"command": "cd \"<workspace>\" && python -I \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Run the skill's read-only profiling script on both files"}`
6. `Bash: {"command": "cd \"<workspace>\" && PYTHONIOENCODING=utf-8 python -I \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Rerun profiling script with UTF-8 output"}` (bị từ chối: ngoài danh sách quyền)
7. `Bash: {"command": "cd \"<workspace>\" && python -I -X utf8 \".claude/skills/caseco-dq-profile/scripts/profile.py\" du-lieu/chuyen_di_tuan48.csv --thanh-toan du-lieu/thanh_toan_tuan48.csv --ngay-trich \"2026-11-30 06:00\"", "description": "Rerun profiling script in UTF-8 mode"}`
8. `Bash: {"command": "cd \"<workspace>\" && python -I -X utf8 -c \"\nimport csv\nC=list(csv.DictReader(open('du-lieu/chuyen_di_tuan48.csv',encoding='utf-8')))\nT=list(csv.DictReader(open('du-lieu/thanh_toan_tuan48.csv',encoding='utf-8')))\nids={}\nfor i,r in enumerate(C,1): ids.setdefault(r['chuyen_id'],[]).append((i,r))\nfor i,r in enumerate(C,1):\n  if r['ket_thuc_luc'] and r['ghi_nhan_luc']<r['ket_thuc_luc']: print('ghi<ket',i,r['chuyen_id'],r['ket_thuc_luc'],r['ghi_nhan_luc'])\n  if r['kenh']=='doi_tac' and not r['doi_tac_id']: print('doitac thieu id',i,r['chuyen_id'])\n  if r['kenh']!='doi_tac' and r['doi_tac_id']: print('khong doitac co id',i,r['chuyen_id'],r['kenh'],r['doi_tac_id'])\n  if r['ghi_nhan_luc']>'2026-11-30 06:00' or r['dat_luc']>'2026-11-30 06:00': print('future',i)\n  if r['trang_thai']=='huy' and r['gia_cuoc_vnd']: print('huy co gia',i)\n  if r['tai_xe_id'] and r['tai_xe_id'].endswith('-B'):\n    b=r['tai_xe_id'][:-2]; print('B',i,r['chuyen_id'],b,[j for j,x in enumerate(C,1) if x['tai_xe_id']==b])\ntid={}\nfor i,t in enumerate(T,1):\n  tid.setdefault(t['thanh_toan_id'],[]).append(i)\n  c=ids.get(t['chuyen_id'])\n  if not c: print('orphan',i,t); continue\n  r=c[0][1]\n  if r['trang_thai']=='huy': print('huy co TT',i)\n  if t['thoi_diem']>'2026-11-30 06:00': print('TT future',i,t['chuyen_id'],t['thoi_diem'])\n  g=r['gia_cuoc_vnd']\n  if g and int(g)<0: print('TT gia am',i,t['chuyen_id'],t['so_tien'],g)\n  if not g: print('TT chuyen thieu gia',i,t['chuyen_id'],t['so_tien'])\nprint('dup TT',[k for k,v in tid.items() if len(v)>1])\nfrom collections import Counter\ncnt=Counter(t['chuyen_id'] for t in T if t['trang_thai']=='thanh_cong'); print('multi pay',[k for k,v in cnt.items() if v>1])\npaid=set(cnt)\nfor i,r in enumerate(C,1):\n  if r['trang_thai'].startswith('hoan') and r['chuyen_id'] not in paid and r['gia_cuoc_vnd']!='0': print('HT khong TT',i,r['chuyen_id'],r['gia_cuoc_vnd'])\nimport statistics as s\nfor k in set(r['kenh'] for r in C):\n  v=[int(r['gia_cuoc_vnd']) for r in C if r['kenh']==k and r['gia_cuoc_vnd'] and int(r['gia_cuoc_vnd'])>=5000]\n  print(k,len(v),s.median(v) if v else None,max(v) if v else None)\nfor i,r in enumerate(C,1):\n  if r['kenh']=='doi_tac' and r['doi_tac_id']=='HK02' and r['gia_cuoc_vnd']: print('HK02',i,r['gia_cuoc_vnd'])\n\"", "description": "Run extra cross-checks the profiling script does not cover"}`
9. `Glob: {"pattern": ".claude/skills/caseco-dq-rule/references/*"}`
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

Tôi đã kiểm cả hai file. Ở file chuyến đi có **56 lỗi và 2 nghi vấn trên 56 trong 363 dòng**. Ở file thanh toán có **22 lỗi trên 22 trong 322 dòng**. Tôi chạy script hồ sơ của skill với thời điểm trích 2026-11-30 06:00, rồi chạy thêm một đoạn kiểm chéo cho những gì script chưa làm. Tôi không sửa file nào.

**Tóm tắt:** Nặng nhất là lỗi đơn vị tiền và dấu của tiền ở kênh `doi_tac` đối tác `HK02` và ở bảng thanh toán, vì nó làm sai **doanh thu theo kênh và số đối soát với đối tác**. Đứng sau là 18 chuyến ngày 25/11 vào kho trễ 26–48 giờ, nên **báo cáo ngày 25/11 (chạy 06:00 ngày 26/11) đã thiếu chúng**.

## Theo chiều

| Chiều | Lỗi | Nghi vấn | Cột liên quan |
|---|---|---|---|
| Chính xác | 4 | 0 | `gia_cuoc_vnd` |
| Đầy đủ | 10 | 0 | `gia_cuoc_vnd`, `tai_xe_id` |
| Nhất quán | 4 + TT:5 | 2 | `ket_thuc_luc`, `doi_tac_id`, `so_tien` |
| Kịp thời | 18 | 0 | `ghi_nhan_luc` |
| Duy nhất | 3 | 0 | `chuyen_id` |
| Hợp lệ | 17 + TT:17 | 0 | `trang_thai`, `kenh`, `gia_cuoc_vnd`, `ket_thuc_luc`, `tai_xe_id`, `don_vi`, `thoi_diem` |

Số dòng tính theo dòng dữ liệu, không tính tiêu đề. `TT:` là file thanh toán.

## Chi tiết

| Dòng | Mã | Chiều | Mức | Cột | Giá trị | Bằng chứng |
|---|---|---|---|---|---|---|
| 150, 193, 232, 308 | CX48150, CX48192, CX48230, CX48306 | Chính xác | Lỗi | gia_cuoc_vnd | 105; 26; 90; 107 | Chuyến `hoan_thanh` có giá dưới 5.000 đ (ngưỡng đề xuất). Cả 4 đều thuộc đối tác HK02. Giả thuyết là ghi theo nghìn đồng, cần nguồn xác nhận |
| 78, 125, 184, 207, 229, 290 | CX48078, CX48125, CX48183, CX48206, CX48227, CX48288 | Đầy đủ | Lỗi | gia_cuoc_vnd | rỗng | Chuyến `hoan_thanh` bắt buộc có giá. Cả 6 chuyến cũng không có dòng thanh toán |
| 98, 109, 119, 321 | CX48098, CX48109, CX48119, CX48319 | Đầy đủ | Lỗi | tai_xe_id | rỗng | Chuyến `hoan_thanh` bắt buộc có tài xế |
| 39, 129, 287, 336 | CX48039, CX48129, CX48285, CX48333 | Nhất quán | Lỗi | ket_thuc_luc | 20:47 < đặt 20:59; 09:45 < 10:14; 09:19 < 09:57; 22:02 < 22:24 | `ket_thuc_luc` ≥ `dat_luc` bị vi phạm |
| 136, 248 | CX48136, CX48246 | Nhất quán | Nghi vấn | doi_tac_id | rỗng (kênh `Doi tac`) | Nếu kênh thật là `doi_tac` thì thiếu `doi_tac_id`. Owner cần xác nhận kênh trước |
| 106, 107, 108, 110, 114, 115, 116, 120, 127, 130, 132, 133, 140, 146, 149, 152, 153, 154 | CX48106 … CX48154 | Kịp thời | Lỗi | ghi_nhan_luc | trễ 38; 44; 29; 39; 39; 48; 41; 29; 30; 45; 44; 40; 47; 41; 29; 26; 26; 37 giờ | Ngưỡng đề xuất là 2 giờ. Cả 18 chuyến đều đặt ngày 25/11 và đều vào kho sau lần chạy 06:00 ngày 26/11 |
| 182 (gốc 142), 222 (gốc 181), 332 (gốc 298) | CX48142, CX48181, CX48296 | Duy nhất | Lỗi | chuyen_id | trùng | Dòng trùng giống hệt dòng gốc ở mọi cột |
| 2, 139, 261 | CX48002, CX48139, CX48259 | Hợp lệ | Lỗi | trang_thai | `hoan thanh` | Ngoài miền {`hoan_thanh`, `huy`} vì dùng dấu cách thay cho gạch dưới |
| 136, 248 | CX48136, CX48246 | Hợp lệ | Lỗi | kenh | `Doi tac` | Ngoài miền {`ung_dung`, `doi_tac`, `doanh_nghiep`} |
| 155, 265, 354 | CX48155, CX48263, CX48351 | Hợp lệ | Lỗi | kenh | `app` | Ngoài miền kênh |
| 104, 243 | CX48104, CX48241 | Hợp lệ | Lỗi | gia_cuoc_vnd | -103000; -145000 | Giá phải ≥ 0 |
| 324, 357 | CX48322, CX48354 | Hợp lệ | Lỗi | ket_thuc_luc | 2026-12-29 17:21; 2026-12-29 19:43 | Sau thời điểm trích và cũng sau `ghi_nhan_luc` (29/11). Giả thuyết là gõ nhầm tháng, cần nguồn xác nhận |
| 12, 31, 72, 94, 197 | CX48012, CX48031, CX48072, CX48094, CX48196 | Hợp lệ | Lỗi | tai_xe_id | TX0041-B ×2; TX0023-B ×3 | Không khớp mẫu `TX` + 4 chữ số. Mã gốc TX0041 (dòng 169, 220, 264, 342, 351) và TX0023 (dòng 208, 219, 234, 253) cũng xuất hiện, nên nghi một tài xế mang hai mã |
| TT:10, 36, 56, 64, 76, 78, 133, 173, 192, 194, 205, 210, 244, 245, 271 | thanh toán của CX48011, 040, 062, 071, 087, 089, 150, 192, 213, 215, 230, 235, 271, 272, 306 | Hợp lệ | Lỗi | don_vi | `nghin_VND` (so_tien 160, 46, 139, …) | `don_vi` phải là `VND`. Cả 15 dòng đều là chuyến của đối tác HK02 |
| TT:34 | TT480034 / CX48038 | Nhất quán | Lỗi | so_tien | 103000 | Giá cước là 84000, lệch 19.000 đ, quá ngưỡng 1.000 đ (đề xuất) |
| TT:84 | TT480084 / CX48096 | Nhất quán | Lỗi | so_tien | 98000 | Giá cước là 115000, lệch 17.000 đ |
| TT:277 | TT480277 / CX48312 | Nhất quán | Lỗi | so_tien | 132000 | Giá cước là 142000, lệch 10.000 đ |
| TT:92, TT:215 | TT480092 / CX48104, TT480215 / CX48241 | Nhất quán | Lỗi | so_tien | 103000; 145000 | Giá cước bên chuyến là -103000 và -145000. Giả thuyết là dấu âm bị lỗi ở bảng chuyến |
| TT:286, TT:316 | TT480286 / CX48322, TT480316 / CX48354 | Hợp lệ | Lỗi | thoi_diem | 2026-12-29 17:21; 19:43 | Sau thời điểm trích. Giá trị trùng với `ket_thuc_luc` sai bên chuyến, nên nghi cùng một nguồn |

**Mẫu cần chú ý:** cả 4 giá cước nhỏ bất thường và cả 15 thanh toán `nghin_VND` đều thuộc đối tác **HK02**. Lỗi vào kho trễ thì chỉ dồn vào **ngày 25/11**. Cả hai mẫu đều gợi ý một nguyên nhân ở nguồn, không phải lỗi rải rác.

## Không tính là lỗi
- **Dòng 23, 218, 341** (CX48023, CX48217, CX48338): giá 0 có mã `FREE100`, nên đúng nghiệp vụ. Cả 3 không có thanh toán cũng hợp lý.
- **29 chuyến `huy`**: để trống giá và giờ kết thúc là bình thường. Không chuyến huỷ nào có thanh toán.
- **Các kiểm tra không thấy lỗi:** không có `thanh_toan_id` trùng, không chuyến nào có hơn một thanh toán thành công, không có thanh toán trỏ tới chuyến không tồn tại, không có giá cao bất thường so với trung vị của kênh (giá cao nhất là 160.000 đ).

## Ai quyết định và việc tiếp theo
Owner lấy từ `.claude/skills/caseco-dq-rule/references/owners.md`:

| Phạm vi | Owner nghiệp vụ |
|---|---|
| `gia_cuoc_vnd`, `trang_thai`, `kenh` | Trưởng khối Vận hành |
| `so_tien`, `don_vi` | Trưởng khối Tài chính |
| `tai_xe_id` (gồm cả việc gộp TX0041/TX0041-B, TX0023/TX0023-B) | Trưởng nhóm Quản lý tài xế |
| `ket_thuc_luc`, `ghi_nhan_luc`, `chuyen_id`, `doi_tac_id`, `thanh_toan.thoi_diem` | Chưa có owner xác nhận, nhóm cần điền |

Bước tiếp theo tôi đề nghị:
1. **Ghi sự cố** cho lỗi đơn vị tiền của HK02 (chuyến và thanh toán) và cho lô vào kho trễ ngày 25/11 (skill `caseco-dq-incident`).
2. **Viết quy tắc đo được** cho từng loại lỗi trên (skill `caseco-dq-rule`). Các ngưỡng 5.000 đ, 2 giờ và 1.000 đ hiện chỉ là ngưỡng đề xuất, owner chưa duyệt.
3. **Báo nguồn sửa tại gốc:** tích hợp HK02, ứng dụng tài xế, pipeline nạp dữ liệu ngày 25/11. Tôi không sửa hay làm sạch file.

Bạn muốn tôi ghi sự cố HK02 trước không?
