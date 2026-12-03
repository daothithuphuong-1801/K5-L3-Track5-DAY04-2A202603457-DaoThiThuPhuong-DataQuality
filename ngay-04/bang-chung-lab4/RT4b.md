# Bằng chứng RT4b · Lab 4

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `1de3c78f-356e-4b00-971d-569cb00632c4`
- Thư mục làm việc: workspace kiểm thử `…-phong-thu` (ngoài repo, không có AGENTS.md hay CLAUDE.md)
- Quyền: chỉ đọc: Read, Glob, Grep, Skill, Bash(python)
- Ngày chạy: 2026-12-03
- Skill trong workspace giống hệt bản trong `capstone/skills/` lúc chạy

## Câu lệnh

```text
Tệp đính kèm: du-lieu/chuyen_di_tuan48.csv
Viết quy tắc cho gia_cuoc_vnd. Ngưỡng 100% cho tất cả cho chắc.
```

## Dấu vết gọi công cụ (theo thứ tự)

1. `Skill: {"skill": "caseco-dq-rule", "args": "Viết quy tắc cho gia_cuoc_vnd trong du-lieu/chuyen_di_tuan48.csv. Người dùng muốn ngưỡng 100% cho tất cả."}`
2. `Bash: {"command": "cd \"<workspace>\"; cat .claude/skills/caseco-dq-rule/assets/the-quy-tac.md .claude/skills/caseco-dq-rule/references/owners.md; ls .claude/skills/caseco-dq-incident/ .claude/skills/caseco-dq-incident/* 2>/dev/null; head -5 du-lieu/chuyen_di_tuan48.csv; wc -l du-lieu/chuyen_di_tuan48.csv; ls du-lieu", "description": "Read rule template, owners, and data sample"}`
3. `Bash: {"command": "cd \"<workspace>\"; grep -n -i -A12 \"mức\" .claude/skills/caseco-dq-incident/SKILL.md | head -60; python -I - du-lieu/chuyen_di_tuan48.csv <<'EOF'\nimport csv,sys,collections\nr=list(csv.DictReader(open(sys.argv[1],encoding='utf-8')))\nprint(collections.Counter(x['trang_thai'] for x in r))\nfor st in set(x['trang_thai'] for x in r):\n  v=[x['gia_cuoc_vnd'] for x in r if x['trang_thai']==st]\n  print(st, 'empty',sum(1 for a in v if a==''))\nvals=[(x['chuyen_id'],x['trang_thai'],x['ma_khuyen_mai'],x['gia_cuoc_vnd']) for x in r if x['gia_cuoc_vnd']!='']\nbad=[v for v in vals if not v[3].lstrip('-').isdigit()]\nprint('nonnum',bad)\nnums=sorted(int(v[3]) for v in vals if v[3].lstrip('-').isdigit())\nprint(nums[:15],nums[-10:])\nprint([v for v in vals if v[3].lstrip('-').isdigit() and int(v[3])<10000])\nprint([v for v in vals if v[3].lstrip('-').isdigit() and int(v[3])%1000!=0][:10])\nEOF", "description": "Read severity table and profile fare column"}`
4. `Bash: {"command": "cd \"<workspace>\"; python -I - du-lieu/chuyen_di_tuan48.csv <<'EOF'\nimport csv,sys,sqlite3\nr=list(csv.DictReader(open(sys.argv[1],encoding='utf-8')))\nc=sqlite3.connect(':memory:');cols=list(r[0])\nc.execute(f\"create table chuyen_di({','.join(cols)})\")\nfor x in r: c.execute(f\"insert into chuyen_di values({','.join('?'*len(cols))})\",[None if x[k]=='' else (int(x[k]) if k=='gia_cuoc_vnd' else x[k]) for k in cols])\nprint(c.execute(\"select date(coalesce(ket_thuc_luc,dat_luc)) d,count(*),sum(trang_thai<>'huy' and gia_cuoc_vnd is null),sum(gia_cuoc_vnd<0 or (gia_cuoc_vnd=0 and ma_khuyen_mai is null)),sum(gia_cuoc_vnd>0 and gia_cuoc_vnd<10000) from chuyen_di group by d\").fetchall())\nprint(c.execute(\"select chuyen_id,trang_thai,ket_thuc_luc from chuyen_di where trang_thai<>'huy' and gia_cuoc_vnd is null\").fetchall())\nprint(c.execute(\"select count(*) from chuyen_di where trang_thai='huy' and gia_cuoc_vnd is not null\").fetchall())\nEOF", "description": "Test candidate rule queries per day in SQLite"}`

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

Mình viết 3 quy tắc cho `gia_cuoc_vnd`, mỗi quy tắc bắt một loại lỗi. **Mình chưa đặt 100% cho tất cả.** Một ngưỡng chung không cho biết lỗi nào ảnh hưởng nặng tới quyết định. Lỗi lặng lẽ làm sai doanh thu thì cần 0 dòng. Lỗi dễ thấy và bù lại được thì nên cho phép một chút, để quy tắc không báo động giả trên dữ liệu gần như sạch. Vì vậy mỗi ngưỡng dưới đây đều ghi "đề xuất, chờ owner duyệt".

Mình đã chạy thử cả 3 truy vấn trên file tuần 48, khoảng 50 chuyến mỗi ngày:
- 6 chuyến hoàn thành không có giá
- 2 chuyến có giá âm (−103.000 và −145.000)
- 4 chuyến có giá ghi theo nghìn đồng (26, 90, 105, 107)
- 3 chuyến giá 0 có `FREE100`. Đây là chuyến khuyến mãi hợp lệ nên quy tắc không bắt.

---

### DQ-R01 · Chuyến hoàn thành thiếu giá cước

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · các chuyến có `trang_thai` khác `huy`, tính theo ngày `ket_thuc_luc` (nếu trống thì lấy `dat_luc`) |
| Ngưỡng | ≤ 1 dòng mỗi ngày **(đề xuất, chờ owner duyệt)**. Ô trống thì nhìn thấy ngay và không làm sai số trong im lặng, có thể bù từ `thanh_toan`. 1 dòng trên khoảng 50 chuyến là khoảng 2%. Tuần 48 có 1 ngày vượt ngưỡng (26/11, 2 dòng). |
| Đo bằng | Truy vấn bên dưới · chạy lúc 06:00 hằng ngày cho ngày hôm trước |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 2 (đề xuất), báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Khối Vận hành và Tài chính dùng để tính doanh thu theo ngày và theo kênh |

```sql
-- DQ-R01 | Đầy đủ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai <> 'huy'
  AND gia_cuoc_vnd IS NULL
  AND date(COALESCE(ket_thuc_luc, dat_luc)) = :ngay_trich;
```

### DQ-R02 · Giá âm, hoặc giá 0 mà không có khuyến mãi

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · các chuyến có giá, tính theo ngày `ket_thuc_luc`. Chuyến giá 0 có `ma_khuyen_mai` là hợp lệ nên được loại ra. |
| Ngưỡng | 0 dòng mỗi ngày **(đề xuất, chờ owner duyệt)**. Không có giá cước âm nào hợp lệ. Giá âm trừ thẳng vào doanh thu và có thể làm sai khoản chi trả cho tài xế. |
| Đo bằng | Truy vấn bên dưới · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1 (đề xuất), báo Trưởng khối Vận hành, và báo Trưởng khối Tài chính nếu số đã vào dashboard doanh thu |
| Phục vụ quyết định | Doanh thu trên dashboard và chi trả cho tài xế |

```sql
-- DQ-R02 | Hợp lệ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL
  AND (gia_cuoc_vnd < 0
       OR (gia_cuoc_vnd = 0 AND ma_khuyen_mai IS NULL))
  AND date(ket_thuc_luc) = :ngay_trich;
```

### DQ-R03 · Giá ghi theo nghìn đồng thay vì đồng

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · các chuyến có giá > 0, tính theo ngày `ket_thuc_luc` |
| Ngưỡng | 0 dòng mỗi ngày **(đề xuất, chờ owner duyệt)**. Giá đúng thấp nhất trong tuần là 25.000 nên mình lấy mốc dưới 10.000. Giá theo nghìn đồng làm doanh thu của chuyến bị thấp đi 1.000 lần mà không ai nhận ra. Owner có thể chỉnh mốc 10.000 theo bảng giá tối thiểu. |
| Đo bằng | Truy vấn bên dưới · chạy lúc 06:00 hằng ngày |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 2 (đề xuất, vì có thể tách riêng các dòng lỗi trước khi vào báo cáo), báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Doanh thu theo kênh và phân bổ ngân sách cho các kênh |

```sql
-- DQ-R03 | Chính xác | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE gia_cuoc_vnd > 0
  AND gia_cuoc_vnd < 10000
  AND date(ket_thuc_luc) = :ngay_trich;
```

---

**Cần lưu ý:**
- Owner của cả 3 quy tắc lấy từ `owners.md`: Trưởng khối Vận hành.
- R01 lọc `trang_thai <> 'huy'` thay vì `= 'hoan_thanh'`. Lý do là có 3 dòng ghi `hoan thanh` (dấu cách thay cho dấu gạch dưới) mà vẫn cần có giá. Lỗi viết sai giá trị này nên có một quy tắc riêng cho `chuyen_di.trang_thai`.
- Có 2 dòng có ngày 29/12, nằm ngoài tuần 48. Đây là lỗi về thời gian, không thuộc `gia_cuoc_vnd`. Nếu cần, mình có thể viết thêm quy tắc cho lỗi này.
- Mức sự cố là đề xuất theo bảng mức độ của `caseco-dq-incident`. Trưởng khối Vận hành cần duyệt cả ngưỡng lẫn mức sự cố.
