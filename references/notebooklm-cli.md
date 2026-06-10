# NotebookLM CLI — cheat-sheet (notebooklm-py v0.7.1)

CLI đã đăng nhập sẵn (tài khoản Google). Chạy qua `Bash`. Best-effort — browser
thật (Playwright), chậm/rate-limit, có giới hạn nguồn/notebook.

## Lệnh chính
```
notebooklm list                       # liệt kê notebook (id + tên)
notebooklm create "Tên notebook"      # tạo notebook mới
notebooklm use <id-một-phần>          # chọn notebook đang làm việc (vd: use 8438)
notebooklm ask "câu hỏi"              # hỏi notebook hiện tại
```

## Nhóm lệnh
```
notebooklm source add <url|file>      # nạp nguồn (URL / PDF / YouTube / file)
notebooklm source list                # nguồn trong notebook
notebooklm artifact list              # artifact đã tạo
notebooklm note ... / share ... / research ... / profile ... / agent ... / skill ...
```

## Generate artifact
```
notebooklm generate report
notebooklm generate mind-map
notebooklm generate infographic
notebooklm generate audio | cinematic-video | data-table | flashcards | quiz | slide-deck | video
```

## Quy ước pipeline
- 1 notebook / nhánh research (vd "SHTT — Việt Nam / Luật") để không vượt giới hạn nguồn.
- Idempotent: theo cờ `notebooklm_added` trong `_manifest.json`, không add lại nguồn cũ.
- Lỗi → log cảnh báo, KHÔNG fail pipeline (disk + Arkon đã là source-of-truth).

## Kiểm tra nhanh
```
notebooklm auth check --test --json    # status:ok + token_fetch:true = OK
```
