# Citation Contract — định dạng trích dẫn bắt buộc (LOCKED)

Mọi sự kiện/khẳng định trong dossier PHẢI gắn với một nguồn trong block `## Nguồn`.
Không có "fact mồ côi". Số điều luật chỉ được nêu nếu trích từ nguồn `primary-legal`.

## Định dạng một entry nguồn (trong dossier + _manifest.json)

```
- [S{n}] {Tên văn bản / tiêu đề} — {cơ quan/tác giả}
  - instrument: {loại: Luật / Nghị định / Statute / Act / Treaty / Report / Article}
  - jurisdiction: {vietnam | usa | japan | china | international}
  - article: {điều/khoản cụ thể nếu là luật, vd "Điều 4", "35 U.S.C. §101"}
  - date: {ngày ban hành / xuất bản, YYYY-MM-DD nếu biết}
  - url: {URL gốc}
  - retrieved: {ngày truy xuất, YYYY-MM-DD}
  - tag: {primary-legal | secondary}
  - reliability: {official | reputable | unverified}
```

## Quy tắc

1. **`primary-legal` bắt buộc có `instrument`, `jurisdiction`, `url`, `retrieved`.**
   Nếu là luật cụ thể → có `article` + `date`.
2. **Trích dẫn trong thân dossier** dùng `[S{n}]` hoặc `[S{n} Điều X]`.
3. **retrieved date**: KHÔNG đoán. Lấy ngày chạy thực tế (hỏi qua môi trường/
   `date` command nếu cần) — đây là bằng chứng "đã truy xuất khi nào".
4. **reliability**: `official` = trang cơ quan nhà nước / văn bản gốc; `reputable`
   = hãng luật lớn, học thuật, báo uy tín; `unverified` = blog/nguồn chưa kiểm.
   Nguồn `unverified` không được dùng làm căn cứ pháp lý duy nhất.
5. Một URL = một entry duy nhất trong `_manifest.json` (khóa dedup).
