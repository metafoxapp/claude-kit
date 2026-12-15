# phpfox-claude-kit

Bộ công cụ Claude Code dùng chung của team (marketplace `yn-tools`). Plugin chia theo role, skill đặt theo công việc.

> Repo này trước đây tên là `claude-tools`. Tên marketplace `yn-tools` và tên các plugin không đổi; máy đã cài theo tên cũ xem mục [Chuyển từ tên cũ](#chuyển-từ-tên-cũ).

## Cài đặt

```
/plugin marketplace add metafoxapp/phpfox-claude-kit
/plugin install yn-core@yn-tools
/plugin install yn-qc@yn-tools
```

Chỉ cài plugin đúng role của bạn. Gõ `/yn-` để xem mọi lệnh, gõ `/yn-core:` để xem lệnh của một plugin.

Cài từ dòng lệnh, ví dụ trên máy chạy agent không có người ngồi:

```bash
claude plugin marketplace add metafoxapp/phpfox-claude-kit
claude plugin install yn-core@yn-tools
claude plugin install yn-qc@yn-tools
```

### Yêu cầu

- Quyền đọc repo này trên GitHub.
- `yn-qc` cần `python3` và thư viện `openpyxl` (`python3 -m pip install openpyxl`) cho các skill dựng checklist.
- `yn-core` chỉ cần `bash` và `git`; `chat-*` cần thêm `curl` và một webhook cá nhân.

### Cập nhật

```
/plugin marketplace update yn-tools
```

Plugin được cache theo version. Bản mới chỉ về máy khi version trong `plugin.json` tăng, nên sửa thẳng trong thư mục cache sẽ mất ở lần cập nhật sau.

### Chuyển từ tên cũ

GitHub tự chuyển hướng tên cũ `claude-tools` sang tên mới, nên máy đã cài vẫn chạy. Để cấu hình trỏ đúng tên mới, gỡ marketplace rồi thêm lại và cài lại plugin:

```
/plugin marketplace remove yn-tools
/plugin marketplace add metafoxapp/phpfox-claude-kit
/plugin install yn-core@yn-tools
```

## Plugin hiện có

| Plugin | Role | Version | Nội dung |
|---|---|---|---|
| [`yn-core`](plugins/yn-core/README.md) | dùng chung | 0.2.0 | `queue-*`: hàng đợi task cục bộ, tự phân nhóm, tự implement. `chat-*`: gửi tin vào channel chat của project |
| [`yn-qc`](plugins/yn-qc/README.md) | qc | 0.3.0 | Vòng đời QC từ requirement tới quyết định release, checklist + RTM bằng Excel |
| [`yn-dev`](plugins/yn-dev/README.md) | dev | 0.1.0 | `app-release-run`: chuẩn bị release cho một add-on app |

Các role `pm`, `design`, `ops` đã có trong quy ước nhưng chưa có plugin.

### `yn-core`

| Lệnh | Việc |
|---|---|
| `/yn-core:queue-init` | Thiết lập `.yn/queue/` trong project, tạo `config.yaml` từ preset |
| `/yn-core:queue-add` | Thêm task vào `inbox` |
| `/yn-core:queue-triage` | Phân nhóm task, chuyển sang `ready` |
| `/yn-core:queue-run` | Làm các task `ready`: theo nhóm, song song mỗi nhóm một worktree, hoặc autorun |
| `/yn-core:queue-status` | Số task theo trạng thái và theo nhóm |
| `/yn-core:chat-init` | Ghi channel chat của bạn cho project (thiết lập cá nhân, không commit) |
| `/yn-core:chat-add` | Gửi một tin vào channel chat đã cấu hình cho project hoặc cho phiên |

Kèm agent `queue-worker` và một Stop hook cho chế độ autorun.

### `yn-qc`

| Lệnh | Việc |
|---|---|
| `/yn-qc:copilot-run` | Điểm vào: xác định feature đang ở bước nào rồi chạy skill tương ứng |
| `/yn-qc:requirement-review` | Phân tích requirement, thiết kế scenario |
| `/yn-qc:checklist-gen` | Dựng và cập nhật checklist + RTM cho một feature |
| `/yn-qc:checklist-import` | Dựng checklist từ cả bộ tài liệu |
| `/yn-qc:retest-run` | Chạy vòng retest qua UI |
| `/yn-qc:testrun-report` | Tóm tắt kết quả một lần chạy test tự động |
| `/yn-qc:ticket-review` | Viết và rà nội dung ticket Jira |
| `/yn-qc:release-review` | Kết luận GO / GO WITH RISK / NO-GO, danh sách regression |

Quy trình tám bước và cách dùng checklist: [README của `yn-qc`](plugins/yn-qc/README.md) và [hướng dẫn checklist](plugins/yn-qc/docs/checklist-guide.md).

### `yn-dev`

| Lệnh | Việc |
|---|---|
| `/yn-dev:app-release-run` | Chuẩn bị release cho một add-on app: chốt QC, version, đóng gói, ảnh chụp, release note, bàn giao. Không tự publish |

Chi tiết: [README của `yn-dev`](plugins/yn-dev/README.md).

## Cấu trúc repo

```
.claude-plugin/marketplace.json   danh sách plugin của marketplace yn-tools
plugins/yn-<role>/                mỗi role một plugin
  .claude-plugin/plugin.json
  skills/<tool>-<verb>/SKILL.md
  agents/  hooks/  scripts/  presets/  templates/
  README.md  CHANGELOG.md
docs/CONVENTIONS.md               quy ước đặt tên, version, an toàn, phát hành
scripts/validate.sh               kiểm tra quy ước
scripts/build-zips.sh             đóng gói skill thành zip để tải lên claude.ai
tests/                            test của từng tool
```

## Phát triển

Thử plugin từ bản đang sửa, không qua marketplace:

```bash
claude --plugin-dir ./plugins/yn-core
```

Trước khi mở PR:

```bash
python3 -m pip install openpyxl   # test của yn-qc cần
bash scripts/validate.sh
bash tests/run.sh
```

CI (`.github/workflows/validate.yml`) chạy đúng hai lệnh này trên mọi PR và trên `main`.

Thêm skill hoặc plugin mới thì theo [docs/CONVENTIONS.md](docs/CONVENTIONS.md): plugin là `yn-<role>`, skill là `<tool>-<verb>`, đổi hành vi thì tăng version ở cả `plugin.json` và `marketplace.json` và ghi `CHANGELOG.md`. Thay đổi đi qua PR vào `main`.

Đóng gói skill của một plugin để dùng trên claude.ai:

```bash
bash scripts/build-zips.sh yn-qc   # ghi ra dist/yn-qc/<skill>.zip
```
