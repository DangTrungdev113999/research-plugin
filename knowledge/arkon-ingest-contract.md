# Arkon Ingest Contract (LOCKED)

Arkon = KB tự host, **source-of-truth downstream** (đọc TỪ disk). REST API tại
`http://localhost:5055` (đã xác minh; KHÔNG phải 8000). MCP cũng mount `/mcp` trên
cùng cổng 5055.

## Nguyên tắc verbatim (QUAN TRỌNG NHẤT)

| Tag nguồn | preserve_verbatim | Lý do |
|-----------|-------------------|-------|
| `primary-legal` (luật, nghị định, statute, treaty, công báo, bản án) | **true** | Index nguyên văn, BỎ QUA MRP/LLM → không bị diễn giải sai, không số điều ảo |
| `secondary` (phân tích, chỉ số, bình luận, tóm tắt) | **false** | Qua MRP compile thành wiki page có cấu trúc |

Sai nguyên tắc này = luật bị paraphrase = hỏng cả KB pháp lý. Không thỏa hiệp.

## Tổ chức KB

- **Department**: "Sở hữu trí tuệ" (tạo 1 lần, idempotent — kiểm tra tồn tại trước).
- **KnowledgeType** theo aspect: `luat-shtt`, `chinh-sach`, `chi-so`, `an-le`.
  Tạo 1 lần nếu chưa có.
- Mỗi dossier + mỗi file raw trong `sources/` được upload như một Source, gắn
  `knowledge_type_id` theo aspect + `department_ids` của department SHTT.

## Setup gate (KIỂM TRA TRƯỚC khi ingest — nếu thiếu thì DỪNG, không treo)

1. `GET http://localhost:5055/health` → phải `healthy`.
2. **Gemini/LLM key** đã cấu hình trong Arkon Settings (UI localhost:3119). Không
   có → MRP treo ở `plan_ready`. Probe: upload 1 doc secondary thử, nếu kẹt
   `plan_ready` quá lâu mà `MRP_AUTO_APPROVE_PLAN` đã bật → nghi thiếu key.
3. **`MRP_AUTO_APPROVE_PLAN=true`** trong `.env.docker`. Không có → mỗi doc chờ
   duyệt tay. Nếu chưa bật: hướng dẫn user thêm biến + `docker compose
   --env-file .env.docker up -d api worker` (KHÔNG `down -v`).

Nếu gate chưa đạt → báo user, dossier ĐÃ an toàn trên disk, ingest lại sau.

## REST sequence (script: scripts/arkon_ingest.sh)

1. `POST /api/auth/login` {email,password từ arkon/.env.docker} → JWT.
2. Đảm bảo Department + KnowledgeType (GET list, tạo nếu thiếu).
3. `POST /api/sources/upload` (multipart): `file`, `title`, `knowledge_type_id`,
   `department_ids`, `preserve_verbatim` (theo tag).
4. Poll `GET /api/sources/{id}/progress` tới `status=ready` (verbatim) hoặc qua
   `plan_ready`→auto-approve→`ready` (secondary, khi MRP_AUTO_APPROVE_PLAN=true).
   Nếu MRP_AUTO_APPROVE không bật: `POST /api/sources/{id}/plan/approve`.
5. **Kiểm tra sức khỏe nội dung (BẮT BUỘC sau `ready`).** Arkon có thể NUỐT lỗi LLM
   (vd Gemini `503 UNAVAILABLE — high demand`) vào `content_md` của wiki page mà vẫn
   báo source `ready` → trang rỗng nghĩa, không đọc được. Sau khi ready, kiểm tra các
   wiki page của source KHÔNG chứa: `Page generation failed`, `UNAVAILABLE`,
   `ServerError`, `high demand`. Nếu dính → đó là 503/transient lúc REFINE: **xóa
   source + ingest lại** khi Gemini hồi (hoặc đổi model sang `google/gemini-3.1-pro`
   nếu `gemini-3.5-flash` 503 dai dẳng). KHÔNG coi `ready` = thành công nếu nội dung là lỗi.
   Query nhanh (psql): `select count(*) from wiki_pages where source_ids @> array['<id>']::uuid[] and (content_md ilike '%generation failed%' or content_md ilike '%UNAVAILABLE%');` → phải = 0.
6. Ghi `arkon_source_id` vào `_manifest.json` (idempotent: nếu đã có id → skip).

Auth dùng JWT Bearer cho REST (KHÁC token MCP). Admin seed từ `DEFAULT_ADMIN_EMAIL`
/ `DEFAULT_ADMIN_PASSWORD` trong `arkon/.env.docker`.
