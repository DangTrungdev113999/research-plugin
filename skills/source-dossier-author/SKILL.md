---
name: source-dossier-author
description: "Playbook nội bộ cho source-hunter: cách gom nguồn chất lượng và viết dossier pháp lý đáng tin. KHÔNG gọi trực tiếp — là tài liệu tham chiếu cho agent."
---

# Playbook: Gom nguồn & viết dossier pháp lý

Tài liệu cố vấn cho `source-hunter`. Mục tiêu: dossier mà một luật sư đọc được và
tin được — mọi khẳng định truy về nguồn gốc.

## Nguyên tắc

1. **Official-first.** Bắt đầu từ văn bản gốc (source-registry), không từ bài blog.
   Một cell chưa có nguồn primary = chưa xong, dù đã có 10 bài bình luận.
2. **Nguyên văn > diễn giải.** Trích đúng câu chữ điều luật vào blockquote. Diễn
   giải để riêng, gắn nhãn rõ "phân tích".
3. **Truy vết.** Mỗi con số, mỗi "Điều X quy định..." phải có [S{n}]. Không chắc
   nguồn → không viết.

## Chiến lược tìm (Tavily + WebSearch)

- `tavily_search` với `include_domains` = domain chính thống của quốc gia (vd
  `thuvienphapluat.vn`, `uspto.gov`, `wipolex.wipo.int`) để ép ra nguồn primary.
- `tavily_extract` / `tavily_crawl` để lấy FULL nội dung văn bản luật (không chỉ
  snippet) → lưu raw vào `sources/<cell>/`.
- `tavily_research` cho câu hỏi tổng hợp/đa nguồn (vd "so sánh điều kiện bảo hộ").
- `WebSearch` + `WebFetch` bổ trợ khi Tavily thiếu hoặc cần kiểm chứng chéo.
- Kiểm chứng chéo: số liệu/điều luật quan trọng nên có ≥2 nguồn, ít nhất 1 official.

## Tag & độ tin cậy

- `primary-legal` + `official`: trang cơ quan nhà nước, văn bản gốc, bản dịch chính
  thức (WIPO Lex, japaneselawtranslation).
- `secondary` + `reputable`: hãng luật lớn, học thuật, báo uy tín, báo cáo chỉ số.
- `unverified`: blog/forum → chỉ làm gợi ý, không làm căn cứ pháp lý duy nhất.

## Checklist trước khi báo xong
- [ ] ≥1 nguồn primary-legal cho cell.
- [ ] Mỗi khẳng định pháp lý có [S{n}]; số điều chỉ từ primary.
- [ ] Văn bản luật quan trọng có blockquote nguyên văn.
- [ ] Raw full-text đã lưu `sources/<cell>/`.
- [ ] Dossier theo dossier-template (frontmatter + đủ section).
- [ ] Dedup: không URL trùng manifest.
- [ ] "Khoảng trống" đã ghi để feed roadmap.
- [ ] `retrieved` = ngày thực, không đoán.
