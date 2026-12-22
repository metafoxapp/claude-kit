# Changelog: core

## 0.3.0

- Plugin đổi tên từ `yn-core` thành `core`: lệnh giờ là `/core:queue-add`, `/core:chat-add`… Máy đã cài được tự chuyển sang tên mới qua map `renames` của marketplace. Thư mục dữ liệu `.yn/` và biến `YN_*` không đổi.
- Thư mục plugin chuyển từ `plugins/yn-core` sang `plugins/core`.

## 0.2.0

- Tool mới **chat**: mỗi project bắt buộc có một channel chat, do từng người dùng hoặc từng phiên tự cấu hình. Claude gửi tin vào đó.
- `chat-init <channel>` ghi channel của người dùng cho project vào `.yn/chat/config.yaml`. File này là của riêng từng người: được thêm vào `.git/info/exclude`, không commit.
- `chat-add [--channel <channel>] <message>` gửi một tin. Thứ tự chọn channel: `--channel` (phiên này), `YN_CHAT_CHANNEL`, rồi `.yn/chat/config.yaml`. Chưa có channel thì lệnh dừng với mã 2, không tự chọn channel khác.
- Webhook là của từng người và không bao giờ nằm trong project: đọc từ `YN_CHAT_WEBHOOK` hoặc `BITRIX_WEBHOOK` trong môi trường, hoặc từ `~/private-env.env`. Script không in webhook ra.
- `chat-add` không đặt `disable-model-invocation`, để Claude tự báo vào chat khi người dùng hoặc hướng dẫn của project yêu cầu. Đây là ngoại lệ có chủ ý so với `docs/CONVENTIONS.md` mục 3.

## 0.1.1

- Sửa race của khóa trong `add.sh` và `worker.sh`: khóa giờ thuộc về tiến trình tạo được file `owner` bằng redirect độc quyền (noclobber), không chỉ dựa vào `mkdir`. Một số bản `mkdir` báo thành công khi tiến trình khác vừa tạo thư mục trước, làm hai lệnh `add` song song lấy trùng ID (CI trên Ubuntu 26.04 đỏ ở `test_add.sh`).

## 0.1.0

- Khung đầu tiên: `queue-init`, `queue-add`, `queue-triage`, `queue-run`, `queue-status`.
- Agent `queue-worker` (một nhóm một worktree), Stop hook tùy chọn (`.yn/queue/.autorun`).
- Worker headless `worker.sh` (verify độc lập, retry, không push).
- Preset: generic, laravel, node, java-e2e.
