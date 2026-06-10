# Folder Schema + Dedup Manifest (LOCKED)

Đường dẫn gốc data: `resarch-data/so-huu-tri-tue/` (tương đối từ project root).
**Disk là source-of-truth bền vững.** Mọi thứ ghi ra disk TRƯỚC khi ingest.

## Cây thư mục

```
so-huu-tri-tue/
├── 00-roadmap.md              # cây sống: nhánh × cell × trạng thái
├── _manifest.json             # mọi URL đã gom (khóa dedup)
├── _synthesis/                # ghi chú tổng hợp xuyên quốc gia
│   └── <chủ-đề-so-sánh>.md
├── vietnam/
│   ├── luat/        <cell>.md          + sources/<cell>/<slug>.{md,pdf}
│   ├── chinh-sach/  <cell>.md          + sources/...
│   ├── chi-so/      <cell>.md          + sources/...
│   └── an-le/       <cell>.md          + sources/...
├── usa/    {luat|chinh-sach|chi-so|an-le}/...
├── japan/  ...
└── china/  ...
```

- `<cell>.md` = một **dossier** (theo `dossier-template.md`).
- `sources/<cell>/` = bản trích full-text / file gốc của từng nguồn (raw, để
  re-ingest và đối chiếu verbatim).
- Tên cell dùng kebab-case, mô tả phạm vi hẹp, vd `luat-shtt-2022-sua-doi`,
  `sang-che-dieu-kien-bao-ho`, `chi-so-gii-2024`.

## Quy tắc append (KHÔNG ghi đè)

- Chạy lại một cell đã có → **append** mục mới vào dossier dưới heading ngày, KHÔNG
  xóa nội dung cũ. Mỗi lần đào sâu là một lớp bồi thêm.
- Mỗi nguồn mới ghi raw vào `sources/<cell>/` (không đụng file cũ).

## _manifest.json (khóa dedup)

```json
{
  "topic": "so-huu-tri-tue",
  "updated": "<YYYY-MM-DD>",
  "sources": {
    "<url>": {
      "id": "S<n>",
      "cell": "vietnam/luat/luat-shtt-2022-sua-doi",
      "instrument": "Luật",
      "tag": "primary-legal",
      "retrieved": "<YYYY-MM-DD>",
      "arkon_source_id": "<uuid|null>",
      "notebooklm_added": false
    }
  }
}
```

- **Trước khi gom một URL**, `source-hunter` phải kiểm tra URL đã có trong
  `sources` chưa. Nếu có → bỏ qua (dedup), trừ khi cố tình re-fetch để cập nhật.
- `arkon_source_id` / `notebooklm_added` được các ingestor cập nhật sau, để biết
  nguồn đã vào KB chưa (idempotent re-run).
