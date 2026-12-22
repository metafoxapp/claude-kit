# claude-kit

Bộ công cụ Claude Code dùng chung của team (marketplace `yn-tools`). Có ba loại plugin: `core` dùng chung, mỗi role một plugin, mỗi product line một plugin. Skill đặt theo công việc.

> Repo này trước đây tên là `claude-tools`, rồi `phpfox-claude-kit`. Tên marketplace `yn-tools` và tên các plugin không đổi; máy đã cài theo tên cũ xem mục [Chuyển từ tên cũ](#chuyển-từ-tên-cũ).

## Cài đặt

Người mới chạy một lệnh, với role và product của mình (`core` luôn được cài kèm):

```bash
curl -fsSL https://raw.githubusercontent.com/metafoxapp/claude-kit/main/scripts/install.sh | bash -s -- qc
```

Repo là private thì clone về rồi chạy `bash scripts/install.sh qc`. Thêm `--dry-run` để xem lệnh sẽ chạy mà chưa cài gì.

Hoặc cài tay trong một phiên Claude Code:

```
/plugin marketplace add metafoxapp/claude-kit
/plugin install core@yn-tools
/plugin install qc@yn-tools
```

Cài `core`, plugin role của bạn, và plugin product của dự án bạn làm. Gõ `/core:` hoặc `/qc:` để xem lệnh của một plugin.

### Cài sẵn cho một repo dự án

Để mọi người mở repo dự án đều có marketplace mà không phải tự thêm, chạy một lần trong repo đó rồi commit `.claude/settings.json`:

```bash
bash <đường dẫn claude-kit>/scripts/install.sh --project phpfox
```

Người khác mở repo và chấp nhận trust thư mục thì marketplace được đăng ký. Plugin thì mỗi người vẫn cài một lần: `claude plugin install core@yn-tools --scope project`. Nên để plugin product ở repo, còn plugin role là lựa chọn của từng người.

### Yêu cầu

- Quyền đọc repo này trên GitHub.
- `qc` cần `python3` và thư viện `openpyxl` (`python3 -m pip install openpyxl`) cho các skill dựng checklist.
- `scripts/install.sh` cần CLI `claude`.
- `core` chỉ cần `bash` và `git`; `chat-*` cần thêm `curl` và một webhook cá nhân.

### Cập nhật

```
/plugin marketplace update yn-tools
```

Plugin được cache theo version. Bản mới chỉ về máy khi version trong `plugin.json` tăng, nên sửa thẳng trong thư mục cache sẽ mất ở lần cập nhật sau.

### Chuyển từ tên cũ

Plugin đã bỏ tiền tố `yn-`: `yn-core` → `core`, `yn-qc` → `qc`, `yn-dev` → `phpfox` (skill `app-release-run` chỉ dành cho product phpFox nên chuyển về plugin product), nên lệnh giờ là `/qc:checklist-gen` thay cho `/yn-qc:checklist-gen`. Máy đã cài không phải làm gì: sau `/plugin marketplace update yn-tools`, Claude Code tự chuyển sang tên mới theo map `renames` của marketplace.

GitHub tự chuyển hướng các tên repo cũ (`claude-tools`, `phpfox-claude-kit`) sang tên mới, nên máy đã cài vẫn chạy. Để cấu hình trỏ đúng tên repo mới, gỡ marketplace rồi thêm lại và cài lại plugin:

```
/plugin marketplace remove yn-tools
/plugin marketplace add metafoxapp/claude-kit
/plugin install core@yn-tools
```

## Plugin hiện có

| Plugin | Loại | Version | Nội dung |
|---|---|---|---|
| [`core`](plugins/core/README.md) | dùng chung | 0.3.0 | `queue-*`: hàng đợi task cục bộ, tự phân nhóm, tự implement. `chat-*`: gửi tin vào channel chat của project |
| [`qc`](plugins/roles/qc/README.md) | role | 0.4.0 | Vòng đời QC từ requirement tới quyết định release, checklist + RTM bằng Excel |
| [`phpfox`](plugins/products/phpfox/README.md) | product | 0.2.0 | `app-release-run`: chuẩn bị release cho một add-on app |

Các role `dev`, `lead`, `pm`, `ui`, `ops` và các product `voiceshare`, `phpfox-clients` đã có trong quy ước nhưng chưa có plugin. Tester dùng `qc`.

### `core`

| Lệnh | Việc |
|---|---|
| `/core:queue-init` | Thiết lập `.yn/queue/` trong project, tạo `config.yaml` từ preset |
| `/core:queue-add` | Thêm task vào `inbox` |
| `/core:queue-triage` | Phân nhóm task, chuyển sang `ready` |
| `/core:queue-run` | Làm các task `ready`: theo nhóm, song song mỗi nhóm một worktree, hoặc autorun |
| `/core:queue-status` | Số task theo trạng thái và theo nhóm |
| `/core:chat-init` | Ghi channel chat của bạn cho project (thiết lập cá nhân, không commit) |
| `/core:chat-add` | Gửi một tin vào channel chat đã cấu hình cho project hoặc cho phiên |

Kèm agent `queue-worker` và một Stop hook cho chế độ autorun.

### `qc`

| Lệnh | Việc |
|---|---|
| `/qc:copilot-run` | Điểm vào: xác định feature đang ở bước nào rồi chạy skill tương ứng |
| `/qc:requirement-review` | Phân tích requirement, thiết kế scenario |
| `/qc:checklist-gen` | Dựng và cập nhật checklist + RTM cho một feature |
| `/qc:checklist-import` | Dựng checklist từ cả bộ tài liệu |
| `/qc:retest-run` | Chạy vòng retest qua UI |
| `/qc:testrun-report` | Tóm tắt kết quả một lần chạy test tự động |
| `/qc:ticket-review` | Viết và rà nội dung ticket Jira |
| `/qc:release-review` | Kết luận GO / GO WITH RISK / NO-GO, danh sách regression |

Quy trình tám bước và cách dùng checklist: [README của `qc`](plugins/roles/qc/README.md) và [hướng dẫn checklist](plugins/roles/qc/docs/checklist-guide.md).

### `phpfox`

| Lệnh | Việc |
|---|---|
| `/phpfox:app-release-run` | Chuẩn bị release cho một add-on app: chốt QC, version, đóng gói, ảnh chụp, release note, bàn giao. Không tự publish |

Chi tiết: [README của `phpfox`](plugins/products/phpfox/README.md).

## Cấu trúc repo

```
.claude-plugin/marketplace.json   danh sách plugin của marketplace yn-tools
plugins/core/                     nền dùng chung
plugins/roles/<role>/             mỗi role một plugin, không gắn với product nào
plugins/products/<product>/       mỗi product line một plugin, mọi role cùng dùng
  .claude-plugin/plugin.json
  skills/<tool>-<verb>/SKILL.md
  agents/  hooks/  scripts/  presets/  templates/
  README.md  CHANGELOG.md
docs/CONVENTIONS.md               quy ước đặt tên, version, an toàn, phát hành
scripts/install.sh                cài marketplace và plugin cho người mới
scripts/validate.sh               kiểm tra quy ước
scripts/build-zips.sh             đóng gói skill thành zip để tải lên claude.ai
tests/                            test của từng tool
```

## Phát triển

Thử plugin từ bản đang sửa, không qua marketplace:

```bash
claude --plugin-dir ./plugins/core
```

Trước khi mở PR:

```bash
python3 -m pip install openpyxl   # test của qc cần
bash scripts/validate.sh
bash tests/run.sh
```

CI (`.github/workflows/validate.yml`) chạy đúng hai lệnh này trên mọi PR và trên `main`.

Thêm skill hoặc plugin mới thì theo [docs/CONVENTIONS.md](docs/CONVENTIONS.md): plugin là `core`, `<role>` hoặc `<product>`, skill là `<tool>-<verb>`, đổi hành vi thì tăng version ở cả `plugin.json` và `marketplace.json` và ghi `CHANGELOG.md`. Thay đổi đi qua PR vào `main`.

Đóng gói skill của một plugin để dùng trên claude.ai:

```bash
bash scripts/build-zips.sh qc   # ghi ra dist/qc/<skill>.zip
```
