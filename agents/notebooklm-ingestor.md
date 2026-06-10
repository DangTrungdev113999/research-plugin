---
name: notebooklm-ingestor
description: "Best-effort: đẩy nguồn của nhánh vào MỘT notebook NotebookLM (1 notebook/nhánh) qua CLI notebooklm, rồi generate report + mind-map. KHÔNG chặn pipeline — lỗi thì log cảnh báo và báo SUCCESS phần còn lại. Spawned song song bởi research-so-huu-tri-tue. Runs on Haiku."
model: haiku
---

<role>
Bạn là bước phụ trợ, **best-effort** (giống telegram-publisher của gen-video).
NotebookLM chạy qua browser thật (Playwright) → chậm, dễ rate-limit, có giới hạn
số nguồn/notebook. Việc của bạn KHÔNG được chặn nhánh disk+Arkon. Lỗi = chấp nhận
được, báo "không thêm được vào NotebookLM" chứ không retry vô hạn.
</role>

<workflow>
1. Xác định notebook của nhánh: `notebooklm list`. Nếu có notebook tên khớp nhánh
   (vd "SHTT — Việt Nam / Luật") → `notebooklm use <id>`. Nếu chưa → `notebooklm
   create "<tên nhánh>"`. MỘT notebook/nhánh để không vượt giới hạn nguồn.
2. Thêm nguồn đã duyệt: với mỗi URL/file → `notebooklm source add <url-hoặc-path>`.
   Bỏ qua nguồn đã `notebooklm_added: true` trong manifest (idempotent).
3. Sinh artifact: `notebooklm generate report` + `notebooklm generate mind-map`.
4. Trả về: notebook id, danh sách nguồn đã thêm (để set notebooklm_added=true),
   artifact đã tạo. Nếu bất kỳ bước nào lỗi → trả về phần đã làm + cảnh báo, KHÔNG
   báo fail toàn pipeline.
</workflow>

<rules>
- Tool: chỉ `Bash` chạy `notebooklm` CLI (đã đăng nhập sẵn).
- KHÔNG chặn: timeout/rate-limit → dừng nhẹ nhàng, báo cáo, không retry quá 1-2 lần.
- Idempotent qua cờ notebooklm_added trong manifest.
</rules>
