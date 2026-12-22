# phpfox

Công cụ riêng cho product line phpFox / MetaFox, mọi role cùng dùng. Hiện có một skill: **app-release-run**, chuẩn bị release cho một add-on app của YouNet trên MetaFox (`younet/<slug>` trong `metafox-apps/backend` và `metafox-apps/frontend`).

## Cài đặt

```
/plugin marketplace add metafoxapp/claude-kit
/plugin install phpfox@yn-tools
```

## Lệnh

| Lệnh | Việc |
|---|---|
| `/phpfox:app-release-run <slug> <version>` | Đi qua 9 bước chuẩn bị release của một app |
| `/phpfox:app-release-run <slug> <version> bundle` | Chỉ làm một bước, ví dụ đóng gói |

Skill chỉ chạy khi bạn gõ lệnh; Claude không tự kích hoạt nó từ câu nói thông thường, vì nó ghi file, đóng gói và đẩy nhánh.

## Các bước

| # | Bước | Xong khi |
|---|---|---|
| 0 | Điều kiện đầu | Feature đã merge vào `origin/master` ở cả hai repo app |
| 1 | Chốt QC | Mọi test case Critical và High đều PASS trong workbook dựng lại |
| 2 | Version và khoảng version | `5.x.y` trong `composer.json` và `package.json`, MR đã mở |
| 3 | Đóng gói | `younet-<slug>-<ver>.zip` đã kiểm tra, có SHA-256 |
| 4 | Ảnh chụp màn hình | File WebP trong `qc/Release/screenshots/` |
| 5 | Tài liệu release | Release note công khai và bản ghi nội bộ |
| 6 | Đồng bộ Drive | `rclone check` báo 0 khác biệt |
| 7 | Commit, PR, MR | PR ở workspace và MR ở hai repo app, chưa merge |
| 8 | Bàn giao | Owner có release note; owner merge và upload |

## Giới hạn có chủ ý

- Không chạy `package:publish --release`. Việc đưa lên store là của owner.
- Không sửa code MetaFox (`backend`, `frontend` và hai repo `packages/metafox`).
- Không đẩy thẳng vào `master` hay `main`, không merge khi owner chưa đồng ý.
- Không in secret, token hay log của lần đóng gói.

## Yêu cầu

- Chạy trong workspace MetaFox có stack Docker đang chạy và đã clone hai repo `packages/younet`.
- Plugin `qc` cho bước 1 (dựng lại checklist bằng `/qc:checklist-gen`).
- `rsync` và `rclone` đã cấu hình remote `gdrive` cho bước 6.
- Playwright cho bước 4.
