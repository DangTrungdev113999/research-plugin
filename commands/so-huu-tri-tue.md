---
description: "Research Sở hữu trí tuệ — nghiên cứu luật, chính sách, chỉ số, án lệ SHTT của Việt Nam / Mỹ / Nhật / Trung Quốc theo một roadmap sống. Mỗi run đào sâu MỘT nhánh: gom nguồn (Tavily + WebSearch, ưu tiên nguồn chính thống) -> ghi dossier có trích dẫn ra disk -> CHECKPOINT duyệt -> auto-ingest Arkon (verbatim cho luật gốc) + NotebookLM. Append, không ghi đè, dedup nguồn đã có."
argument-hint: "[tên nhánh, vd 'vietnam/luat' hoặc 'so-sánh chỉ-số 4 nước' — để trống sẽ hiện roadmap để chọn]"
---

# Research SHTT: $ARGUMENTS

Bạn là entry point của pipeline nghiên cứu Sở hữu trí tuệ. Command này CHỈ chọn
nhánh rồi bàn giao cho orchestrator skill — KHÔNG tự gom nguồn ở đây.

## Step 1: Xác định nhánh research

`$ARGUMENTS` là tên nhánh muốn đào sâu trong lần chạy này.

- Đọc roadmap sống tại `so-huu-tri-tue/00-roadmap.md` (đường dẫn tương đối từ
  thư mục gốc project `resarch-data/`). Nếu file chưa tồn tại → đây là lần chạy
  đầu, orchestrator sẽ seed roadmap.
- Nếu `$ARGUMENTS` rỗng → hiển thị cây roadmap (các nhánh + trạng thái từng cell)
  và hỏi: **"Lần này muốn đào nhánh nào? (vd `vietnam/luat`, `usa/chi-so`, hoặc
  một câu hỏi so sánh xuyên quốc gia)"**. Chờ người dùng chọn.
- Nếu `$ARGUMENTS` có giá trị → dùng làm nhánh mục tiêu.

Không tiếp tục cho tới khi đã xác định rõ nhánh.

## Step 2: Bàn giao cho pipeline skill

Gọi Skill `research:so-huu-tri-tue` với tên nhánh đã chọn. Skill đó sở
hữu toàn bộ flow:

1. Đọc/khởi tạo `00-roadmap.md` + `_manifest.json`.
2. Khai triển nhánh thành các **cell**; xác nhận với người dùng.
3. Fan-out `source-hunter` song song (1 agent/cell) — gom nguồn, ghi dossier ra
   disk TRƯỚC, gắn tag `primary-legal` / `secondary`.
4. **CHECKPOINT** — trình bảng nguồn cho người dùng duyệt/loại.
5. `arkon-ingestor` — REST `localhost:5055`, verbatim cho luật gốc.
6. `notebooklm-ingestor` — best-effort, 1 notebook/nhánh.
7. `roadmap-keeper` — cập nhật roadmap sống + synthesis + manifest.

Nguyên tắc bất biến: **disk-first** (dossier ra disk trước, ingest sau — không
bao giờ mất dữ liệu) và **verbatim cho văn bản luật gốc**.
