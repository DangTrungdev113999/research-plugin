# research — Claude Code plugin

Pipeline nghiên cứu chủ đề chuyên sâu cho Claude Code. Mỗi chủ đề là một command riêng. Pipeline đầu tiên: **`/research:so-huu-tri-tue`** — nghiên cứu Sở hữu trí tuệ (VN / Mỹ / Nhật / Trung).

## Cách hoạt động

```
/research:so-huu-tri-tue [nhánh]
  → đọc roadmap sống (00-roadmap.md) → chọn nhánh
  → fan-out source-hunter (song song): Tavily + WebSearch → DOSSIER ra disk
  → CHECKPOINT: bạn duyệt bảng nguồn (primary-legal / secondary)
  → arkon-ingestor (REST localhost:5055, verbatim cho luật gốc)
  + notebooklm-ingestor (best-effort)
  → roadmap-keeper: cập nhật roadmap + synthesis + manifest
```

**2 nguyên tắc bất biến:** *disk-first* (dossier ra disk trước → không mất dữ liệu) và *verbatim cho luật gốc* (văn bản luật ingest Arkon không qua LLM).

## Cài đặt

```
/plugin marketplace add DangTrungdev113999/research-plugin
/plugin install research@research-plugin
```
Rồi gõ `/research:so-huu-tri-tue` (ở bất kỳ thư mục nào — dossier ghi vào `so-huu-tri-tue/` trong thư mục hiện tại).

## Phụ thuộc (tùy chọn theo bước)
- **Tavily MCP** + WebSearch — gom nguồn.
- **Arkon** tự host (REST `localhost:5055`) — ingest KB. Cần nhập API key LLM (Gemini) trong Settings; xem `knowledge/arkon-ingest-contract.md`.
- **notebooklm-py** CLI (đã đăng nhập) — best-effort; xem `references/notebooklm-cli.md`.
Thiếu Arkon/NotebookLM vẫn chạy được phần gom nguồn + dossier ra disk.

## Cấu trúc plugin (chuẩn Claude Code — folder ở GỐC repo, dễ sửa)
```
research-plugin/
├── .claude-plugin/{plugin.json, marketplace.json}
├── commands/so-huu-tri-tue.md          # entry
├── skills/so-huu-tri-tue/SKILL.md      # orchestrator
│       /source-dossier-author/SKILL.md # playbook
├── agents/{source-hunter,arkon-ingestor,notebooklm-ingestor,roadmap-keeper}.md
├── knowledge/*.md                       # hợp đồng khóa cứng (đọc qua ${CLAUDE_PLUGIN_ROOT})
├── references/notebooklm-cli.md
└── scripts/arkon_ingest.sh
```

## Phát triển / sửa plugin
- Test local: `claude --plugin-dir /Users/trungdt/Desktop/research-plugin`
- Sửa file (commands/skills/agents/knowledge ở gốc, hiện rõ trong editor) → `/reload-plugins` (không cần restart).
- Thêm chủ đề mới: tạo `commands/<chu-de>.md` + `skills/<chu-de>/SKILL.md` → restart hoặc reload.
- Phát hành: `git commit && git push` → người dùng `/plugin marketplace update research-plugin` để lấy bản mới.
