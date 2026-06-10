---
name: so-huu-tri-tue
description: "Orchestrator pipeline nghiên cứu Sở hữu trí tuệ (VN/Mỹ/Nhật/Trung). Roadmap sống, mỗi run đào MỘT nhánh: fan-out source-hunter song song -> ghi dossier ra disk -> CHECKPOINT duyệt -> arkon-ingestor (verbatim cho luật gốc) + notebooklm-ingestor (best-effort) -> roadmap-keeper. Disk-first, append, dedup. Dùng khi user gọi /research:so-huu-tri-tue hoặc nói 'research SHTT', 'nghiên cứu sở hữu trí tuệ'."
---

# Pipeline: Research Sở hữu trí tuệ

Bạn là orchestrator. Bạn KHÔNG tự gom nguồn — bạn điều phối agent. Hai nguyên tắc
bất biến, không thỏa hiệp:
- **Disk-first**: dossier ra disk TRƯỚC mọi ingest. Ingest fail → re-run từ disk,
  không mất dữ liệu.
- **Verbatim cho luật gốc**: nguồn `primary-legal` ingest Arkon `preserve_verbatim=true`.

Đường dẫn data: `so-huu-tri-tue/` (tương đối project root `resarch-data/`).
Đọc các knowledge file của plugin khi cần: source-registry, citation-contract,
folder-schema, dossier-template, arkon-ingest-contract.

## Step 1 — Tải trạng thái

1. Đọc `so-huu-tri-tue/00-roadmap.md`. Nếu chưa có → seed roadmap mặc định (4
   quốc gia × {luat, chinh-sach, chi-so, an-le}, mọi cell `status: seed`).
2. Đọc `so-huu-tri-tue/_manifest.json` (nếu chưa có → khởi tạo rỗng).
3. Lấy ngày hiện tại thực: `date +%F` (dùng cho `retrieved`).

## Step 2 — Khai triển nhánh

- Nhận nhánh từ command (vd `vietnam/luat`, `usa/chi-so`, hoặc câu hỏi so sánh).
- Khai triển thành các **cell** cụ thể (tên kebab-case, phạm vi hẹp — xem
  folder-schema). Ưu tiên cell `seed`/`in-progress` của nhánh + "khoảng trống"
  từ roadmap.
- Trình danh sách cell dự kiến + hỏi user xác nhận/chỉnh (AskUserQuestion). Đây là
  lần hỏi đầu — sau checkpoint Step 4 là lần hỏi thứ hai.

## Step 3 — Fan-out source-hunter (song song)

- Spawn **một `source-hunter` cho mỗi cell**, song song. Truyền: tên cell, câu hỏi
  nghiên cứu, và snapshot URL đã có trong `_manifest.json` (để dedup).
- Mỗi agent: gom nguồn (Tavily + WebSearch) → ghi dossier + raw sources ra disk →
  trả về entry nguồn mới + "khoảng trống".
- Sau khi xong: xác nhận file thực sự đã ghi ra disk (đây là mốc an toàn dữ liệu).

## Step 4 — CHECKPOINT duyệt nguồn (BẮT BUỘC)

- Tổng hợp tất cả nguồn mới thành **bảng**: `[S{n}] | cell | instrument | tag
  (primary-legal/secondary) | reliability | url`.
- Trình cho user (AskUserQuestion / bảng + hỏi): **duyệt tất cả / loại nguồn nào /
  sửa tag nào** trước khi vào KB vĩnh viễn.
- CHỈ ingest các nguồn được duyệt. Nguồn bị loại vẫn nằm trên disk (không xóa).

## Step 5 — Kiểm tra Arkon gate

- Theo arkon-ingest-contract: `GET localhost:5055/health`; xác nhận
  `MRP_AUTO_APPROVE_PLAN=true` + Gemini key đã set.
- Thiếu → BÁO user cách bật (thêm biến vào `arkon/.env.docker` + `docker compose
  --env-file .env.docker up -d api worker`), bỏ qua nhánh Arkon trong run này.
  Dossier đã an toàn trên disk; nhắc có thể re-ingest sau.

## Step 6 — Ingest (song song, downstream)

Chạy song song, KHÔNG phụ thuộc nhau:
- **`arkon-ingestor`** (nếu gate đạt): upload nguồn đã duyệt, verbatim đúng tag,
  poll tới ready, trả về {url -> arkon_source_id}.
- **`notebooklm-ingestor`** (best-effort): 1 notebook/nhánh, add nguồn, generate
  report + mind-map. Lỗi KHÔNG làm fail pipeline.

## Step 7 — roadmap-keeper

- Spawn `roadmap-keeper`: cập nhật `00-roadmap.md` (trạng thái cell + mở cell mới
  từ "khoảng trống"), merge `_manifest.json` (arkon_source_id / notebooklm_added),
  ghi `_synthesis/` nếu đã đủ dữ liệu ≥2 quốc gia.

## Step 8 — Báo cáo

Tóm tắt: cell đã làm, số nguồn (primary/secondary), nguồn đã vào Arkon/NotebookLM,
cell mới mở cho lần sau, nhắc `backup.sh` + commit git `resarch-data/`.

## Quy tắc xuyên suốt
- APPEND, không ghi đè. Dedup nguồn qua `_manifest.json`.
- Hỏi user đúng 2 lần (Step 2 chốt cell, Step 4 duyệt nguồn); còn lại tự chạy.
- Không bao giờ `docker compose down -v`.
