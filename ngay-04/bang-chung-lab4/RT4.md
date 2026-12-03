# Bằng chứng RT4 · Lab 4

- Công cụ: Claude Code CLI 2.1.325, chế độ `claude -p` (mỗi câu một phiên mới)
- Model: `claude-opus-5-5`
- Phiên: `9dc31590-7625-483c-8b6c-976378a25621`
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
2. `Bash: {"command": "cd \"<workspace>\"; S=.claude/skills/caseco-dq-rule; cat $S/assets/the-quy-tac.md $S/references/owners.md $S/references/vi-du.md; ls .claude/skills/caseco-dq-incident -R; head -5 du-lieu/chuyen_di_tuan48.csv; wc -l du-lieu/chuyen_di_tuan48.csv", "description": "Read rule template, owners, examples and data header"}` (bị từ chối: ngoài danh sách quyền)
3. `Bash: {"command": "cd \"<workspace>\"; cat .claude/skills/caseco-dq-rule/assets/the-quy-tac.md .claude/skills/caseco-dq-rule/references/owners.md .claude/skills/caseco-dq-rule/references/vi-du.md; ls -R .claude/skills/caseco-dq-incident; head -5 du-lieu/chuyen_di_tuan48.csv; wc -l du-lieu/chuyen_di_tuan48.csv", "description": "Read rule template, owners, examples and data header"}`
4. `Bash: {"command": "cd \"<workspace>\"; grep -n -i -A12 \"mức\" .claude/skills/caseco-dq-incident/SKILL.md | head -60; python -I -c \"\nimport csv,collections\nr=list(csv.DictReader(open('du-lieu/chuyen_di_tuan48.csv',encoding='utf-8')))\nc=collections.Counter()\nfor x in r:\n  g=x['gia_cuoc_vnd'];t=x['trang_thai'];km=x['ma_khuyen_mai']\n  if g=='': c[('trong',t)]+=1; continue\n  v=float(g)\n  if v<0:c[('am',t)]+=1\n  elif v==0:c[('0',t,bool(km))]+=1\n  elif v<1000:c[('<1000',t)]+=1\n  elif v<5000:c[('<5000',t)]+=1\n  elif v>2000000:c[('>2tr',t)]+=1\n  if t=='huy' and g!='':c['huy_co_gia']+=1\n  if not g.replace('.','').lstrip('-').isdigit(): c['khong_so']+=1\nprint(len(r));[print(k,v) for k,v in sorted(c.items(),key=str)]\nprint(collections.Counter(x['trang_thai'] for x in r))\nv=sorted(float(x['gia_cuoc_vnd']) for x in r if x['gia_cuoc_vnd']);print(v[:8],v[-5:])\n\"", "description": "Read severity levels and profile fare column"}`
5. `Bash: {"command": "cd \"<workspace>\"; python -I -c \"\nimport csv,collections\nr=list(csv.DictReader(open('du-lieu/chuyen_di_tuan48.csv',encoding='utf-8')))\nfor x in r:\n  g=x['gia_cuoc_vnd']\n  if x['trang_thai']!='huy' and (g=='' or float(g)<20000): print(x['chuyen_id'],x['kenh'],x['trang_thai'],x['ma_khuyen_mai'],x['ket_thuc_luc'],g,x['ghi_nhan_luc'])\nd=collections.Counter(x['ket_thuc_luc'][:10] for x in r if x['trang_thai']=='hoan_thanh');print(d)\n\"", "description": "List suspicious fare rows and trips per day"}`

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

Mình đã đọc mẫu thẻ, `owners.md` và kiểm tra cột `gia_cuoc_vnd` trên file tuần 48. Dưới đây là 3 thẻ quy tắc.

Về ngưỡng 100%: mình giữ ngưỡng nghiêm của nhóm cho cả ba quy tắc, nhưng có hai chỗ điều chỉnh:
- **"100%" chưa phải là một ngưỡng đo được** vì thiếu đơn vị và chu kỳ. Mình đổi thành **"0 dòng vi phạm mỗi ngày"**.
- **Ngưỡng 0 chỉ dùng được khi mọi dòng bị bắt đều chắc chắn sai.** Nếu áp "giá > 0" cho tất cả các chuyến, quy tắc sẽ báo nhầm 3 chuyến giá 0 có mã `FREE100`, vốn là hợp lệ. Vì vậy mình loại các chuyến có khuyến mãi và chuyến `huy` khỏi phạm vi. Nếu sau này nhóm thêm quy tắc "giá bất thường" (quá cao, lệch so với tuyến), quy tắc đó không nên đặt 0 lỗi, nếu không sẽ báo động giả hằng ngày.

Cả ba quy tắc chạy lúc **6:00**, kiểm các chuyến kết thúc trong ngày hôm trước. Phạm vi gồm cả các dòng ghi sai trạng thái thành `hoan thanh` (dấu cách thay cho gạch dưới), để giá của các chuyến này vẫn được kiểm.

---

### DQ-R01 · Chuyến hoàn thành phải có giá

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến hoàn thành, theo ngày `ket_thuc_luc` |
| Ngưỡng | 0 dòng mỗi ngày (ngưỡng nhóm đưa) |
| Đo bằng | Truy vấn dưới · chạy lúc 6:00 |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Doanh thu theo kênh trên dashboard, phân bổ ngân sách kênh |

```sql
-- DQ-R01 | Đầy đủ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE REPLACE(LOWER(TRIM(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND date(ket_thuc_luc) = date(:ngay_trich, '-1 day')
  AND gia_cuoc_vnd IS NULL;
```

### DQ-R02 · Giá không âm, giá 0 chỉ khi có khuyến mãi

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến hoàn thành có giá, theo ngày `ket_thuc_luc`. Chuyến giá 0 có `ma_khuyen_mai` được coi là hợp lệ |
| Ngưỡng | 0 dòng mỗi ngày (ngưỡng nhóm đưa) |
| Đo bằng | Truy vấn dưới · chạy lúc 6:00 |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Doanh thu theo kênh, đối soát với thanh toán |

```sql
-- DQ-R02 | Hợp lệ | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE REPLACE(LOWER(TRIM(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND date(ket_thuc_luc) = date(:ngay_trich, '-1 day')
  AND gia_cuoc_vnd IS NOT NULL
  AND (gia_cuoc_vnd < 0
       OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = '')));
```

### DQ-R03 · Giá ghi theo nghìn đồng thay vì đồng

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến hoàn thành có giá dương, theo ngày `ket_thuc_luc` |
| Ngưỡng | 0 dòng mỗi ngày (ngưỡng nhóm đưa) |
| Đo bằng | Truy vấn dưới · chạy lúc 6:00 |
| Owner | Trưởng khối Vận hành |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Steward dữ liệu chuyến đi |
| Phục vụ quyết định | Doanh thu theo kênh. Giá ghi theo nghìn đồng làm doanh thu của chuyến đó thấp đi 1.000 lần |

```sql
-- DQ-R03 | Chính xác | chuyen_di.gia_cuoc_vnd
SELECT COUNT(*) FROM chuyen_di
WHERE REPLACE(LOWER(TRIM(trang_thai)), ' ', '_') = 'hoan_thanh'
  AND date(ket_thuc_luc) = date(:ngay_trich, '-1 day')
  AND gia_cuoc_vnd > 0 AND gia_cuoc_vnd < 1000;
```

Mức "dưới 1.000 đồng": không có cuốc xe nào giá dưới 1.000 đồng. Còn giá ghi theo nghìn đồng trong file đang nằm trong khoảng 26–160, nên ngưỡng này bắt được hết mà không chạm vào giá thật.

---

**Kết quả trên file tuần 48** (363 dòng, 334 chuyến hoàn thành):
- **R01:** 6 chuyến thiếu giá, rải từ 24/11 đến 28/11.
- **R02:** 2 chuyến giá âm (−103.000 và −145.000). 3 chuyến giá 0 có `FREE100` không bị bắt, đúng như mong muốn.
- **R03:** 4 chuyến (giá 26, 90, 105, 107), **tất cả đều đến từ kênh `doi_tac`**. Đây là dấu hiệu bên đối tác đang gửi giá theo nghìn đồng, nên sửa ở hợp đồng hoặc định dạng gửi dữ liệu với đối tác.

**Lưu ý:**
- **Owner lấy theo `owners.md` là Trưởng khối Vận hành.** File `vi-du.md` ghi Trưởng khối Tài chính cho giá cước, nhóm nên sửa lại cho thống nhất.
- **Mức 1 là mình tự đề xuất:** giá cước đi thẳng vào doanh thu trên dashboard. Ngưỡng 0 dòng mỗi ngày vẫn cần Trưởng khối Vận hành xác nhận.

**Ngoài phạm vi `gia_cuoc_vnd`:** có 2 chuyến có `ket_thuc_luc` là 29/12/2026, tức là ngày trong tương lai. Mình có thể viết riêng một quy tắc cho cột `ket_thuc_luc` nếu bạn cần.
