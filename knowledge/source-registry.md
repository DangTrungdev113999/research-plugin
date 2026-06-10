# Source Registry — nguồn official-first theo quốc gia (LOCKED)

Quy tắc vàng: **nguồn chính thống trước, nguồn thứ cấp sau.** Mọi cell phải có ít
nhất một nguồn primary (văn bản gốc / cơ quan nhà nước) trước khi nhận nguồn bình
luận. Khi tag một nguồn, đối chiếu danh sách dưới đây để quyết định `primary-legal`
vs `secondary`.

## Phân loại tag

- **primary-legal** — văn bản pháp luật gốc & dữ liệu cơ quan nhà nước: luật,
  bộ luật, nghị định, thông tư, công báo, statute/act, điều ước quốc tế, bản án
  chính thức, công báo sáng chế, số liệu thống kê của cơ quan SHTT. → Ingest Arkon
  với `preserve_verbatim=true` (KHÔNG qua LLM).
- **secondary** — phân tích, bình luận luật, bài báo, báo cáo chỉ số, white paper,
  hướng dẫn của hãng luật, tóm tắt chính sách. → Ingest Arkon `preserve_verbatim=false`
  (qua MRP compile).

## Việt Nam (vietnam/)
- Cục Sở hữu trí tuệ — ipvietnam.gov.vn (primary: công báo SHCN, thống kê)
- Thư Viện Pháp Luật — thuvienphapluat.vn (primary: Luật SHTT 2005, sửa đổi 2009/2019/2022, nghị định/thông tư)
- Công báo Chính phủ — congbao.chinhphu.vn (primary)
- vanban.chinhphu.vn, quochoi.vn (primary)
- WIPO Lex VN profile (primary, bản dịch chính thức)

## Hoa Kỳ (usa/)
- USPTO — uspto.gov (primary: 35 U.S.C., 37 CFR, MPEP, thống kê)
- U.S. Copyright Office — copyright.gov (primary: 17 U.S.C.)
- Cornell LII — law.cornell.edu/uscode (primary: full statute text)
- USPTO Trademark — TMEP (primary)
- govinfo.gov, supremecourt.gov / PACER (primary: án lệ)

## Nhật Bản (japan/)
- JPO — jpo.go.jp (primary: Patent Act, Trademark Act, Design Act, thống kê)
- Japanese Law Translation — japaneselawtranslation.go.jp (primary: bản dịch chính thức)
- WIPO Lex JP profile (primary)

## Trung Quốc (china/)
- CNIPA — cnipa.gov.cn (primary: Patent Law, thống kê)
- NPC — npc.gov.cn (primary: văn bản luật)
- WIPO Lex CN profile (primary, bản dịch tiếng Anh)
- China IP Court — english.court.gov.cn (primary: án lệ)

## Quốc tế / so sánh (dùng cho _synthesis/)
- WIPO — wipo.int (primary: điều ước Paris/Berne/PCT/Madrid; Global Innovation Index = secondary report)
- WTO TRIPS — wto.org (primary: hiệp định TRIPS)
- WIPO Lex — wipolex.wipo.int (primary: tra cứu luật mọi nước)
- US Chamber GIPC International IP Index (secondary: chỉ số xếp hạng)
- OECD, World Bank IP data (secondary)

## Cấm
- Không dùng nội dung do AI tổng hợp không nguồn làm primary.
- Không trích "số điều luật" từ nguồn secondary mà không đối chiếu văn bản gốc.
