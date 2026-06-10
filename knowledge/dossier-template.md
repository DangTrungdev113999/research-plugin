# Dossier Template (LOCKED)

Mỗi `<cell>.md` theo khuôn dưới. Ngôn ngữ: **tiếng Việt** (giữ nguyên thuật ngữ
gốc + số điều luật bằng ngôn ngữ gốc khi cần). Đây vừa là tài liệu người đọc, vừa
là file được ingest vào Arkon.

```markdown
---
cell: vietnam/luat/luat-shtt-2022-sua-doi
title: "Luật Sở hữu trí tuệ sửa đổi 2022 — các điểm chính"
jurisdiction: vietnam
aspect: luat
status: in-progress        # seed | in-progress | reviewed | deep
last_updated: <YYYY-MM-DD>
primary_count: 0
secondary_count: 0
---

# {Tiêu đề cell}

## TL;DR
{3-6 gạch đầu dòng tóm tắt phát hiện chính, mỗi dòng có [S{n}].}

## Bối cảnh
{Vì sao cell này quan trọng trong roadmap; liên hệ nhánh khác.}

## Phát hiện chi tiết
### {Tiểu mục}
{Nội dung. MỌI khẳng định pháp lý có [S{n}] hoặc [S{n} Điều X]. Trích nguyên văn
điều luật quan trọng trong block > blockquote, ghi rõ nguồn.}

## Khoảng trống / câu hỏi mở
{Điều chưa rõ, cần đào sâu lần sau — feed vào roadmap.}

## Nguồn
{Danh sách entry theo citation-contract.md. Mỗi nguồn 1 entry [S{n}].}

## Lịch sử cập nhật
- <YYYY-MM-DD>: {tạo / đào thêm gì}
```

## Ràng buộc

- **Trích nguyên văn** điều luật primary-legal trong blockquote — KHÔNG diễn giải
  rồi gán số điều. Diễn giải để ở phần phân tích, tách khỏi nguyên văn.
- Phần "Khoảng trống / câu hỏi mở" là đầu vào cho `roadmap-keeper` để mở cell mới.
- Khi append lần chạy sau: thêm tiểu mục mới dưới "Phát hiện chi tiết" + dòng mới
  trong "Lịch sử cập nhật" + cập nhật `last_updated`/counts ở frontmatter.
