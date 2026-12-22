# Quy ước của repo claude-kit

Mọi quy ước dưới đây được `scripts/validate.sh` kiểm tra tự động (chạy trong CI). Sửa quy ước thì sửa cả script.

## 1. Cấu trúc

- **Marketplace:** `yn-tools` (`.claude-plugin/marketplace.json`).
- **Ba loại plugin**, mỗi loại một chỗ:
  - `plugins/core/`: nền dùng chung cho mọi role và mọi product.
  - `plugins/roles/<role>/`: quy trình của một role. Không nhắc tới product nào, để dùng lại được ở mọi dự án.
  - `plugins/products/<product>/`: kiến thức của một product line (quy ước code, môi trường, luồng release, thuật ngữ), mọi role cùng dùng.
- **Không tạo plugin role × product.** Skill của role lấy phần riêng của product từ `.yn/` của project hoặc từ plugin product.
- Thứ chỉ đúng cho một khách hàng hay một repo thì nằm ở `.claude/skills/` của repo đó, không vào kit.
- **Skill theo công việc:** bên trong plugin, mỗi skill là `skills/<tool>-<verb>/SKILL.md`.

```
plugins/core/  |  plugins/roles/<role>/  |  plugins/products/<product>/
  .claude-plugin/plugin.json
  skills/<tool>-<verb>/SKILL.md
  agents/<tên>.md            # tùy chọn
  hooks/hooks.json           # tùy chọn
  scripts/<tool>/            # script dùng chung của tool
  presets/<tool>/  templates/<tool>/
  README.md  CHANGELOG.md
```

## 2. Đặt tên

| Thành phần | Quy tắc | Ví dụ |
|---|---|---|
| Plugin | `core`, `<role>` hoặc `<product>` thuộc danh sách bên dưới, không tiền tố | `core`, `qc`, `phpfox` |
| Skill | `<tool>-<verb>`, chữ thường, gạch ngang | `queue-add`, `checklist-gen` |
| Lệnh gọi | `/<plugin>:<tool>-<verb>` | `/qc:checklist-gen` |
| Agent | tên ngắn, trùng tên file | `queue-worker` |
| Dữ liệu trong project | `.yn/<tool>/` | `.yn/queue/` |
| Biến môi trường | `YN_<TOOL>_*` | `YN_QUEUE_DIR` |

**Role** (chọn theo người dùng chính; từ hai vai trò trở lên dùng thì vào `core`):
`dev`, `qc`, `lead`, `pm`, `ui`, `ops`. Tester dùng `qc`. Thêm role mới = sửa `ROLES` trong `scripts/validate.sh` và tài liệu này.

**Product:** `phpfox`, `voiceshare`, `phpfox-clients`. Thêm product mới = sửa `PRODUCTS` trong `scripts/validate.sh` và tài liệu này.

Tên plugin ngắn nên dễ trùng plugin của marketplace khác (lệnh `/<plugin>:` dùng chung một không gian tên). Trước khi thêm tên mới, kiểm tra nó chưa có trong các marketplace team đang dùng; vì lý do này role thiết kế là `ui`, không phải `design`.

Tên marketplace `yn-tools`, thư mục dữ liệu `.yn/` và biến môi trường `YN_*` giữ tiền tố: không ai phải gõ chúng, và đổi sẽ làm hỏng cấu hình đang có trong các project.

**Động từ chuẩn** (cuối tên skill): `init`, `add`, `triage`, `run`, `status`, `list`, `review`, `gen`, `fix`, `report`, `import`.

Tool là **danh từ** mô tả thứ nó quản lý. Không ghi version hay ngày vào tên.

## 3. Skill

- `name` trong frontmatter trùng tên thư mục.
- `description` ngắn (một câu), vì mô tả của mọi skill đã bật đều nạp vào context mỗi phiên.
- Skill có tác dụng phụ (ghi file, commit, chạy nền, đổi cấu hình) đặt `disable-model-invocation: true`.
- **Ngoại lệ cho skill điều phối:** một skill điều phối (ví dụ `copilot-run`) được tự chạy các skill có tác dụng phụ **trong cùng plugin** bằng cách đọc `SKILL.md` của chúng qua `${CLAUDE_SKILL_DIR}/../<skill>/SKILL.md` và làm theo. Bản thân skill điều phối không đặt `disable-model-invocation`, nhưng trước mỗi bước ghi nó phải nói rõ sẽ tạo hoặc sửa gì, ở đâu; và phải dừng hỏi khi yêu cầu không đòi kết quả đó, khi bước đó ghi đè file không do phiên này tạo, hoặc khi site/tài khoản đích không phải thứ người dùng đã nêu. Các skill có tác dụng phụ vẫn giữ `disable-model-invocation: true` để không bị kích hoạt trực tiếp từ câu nói thông thường.
- Gọi script của plugin qua `${CLAUDE_SKILL_DIR}/../../scripts/<tool>/...`.
- Nội dung SKILL.md và agent viết bằng tiếng Anh (hướng dẫn cho model); tài liệu cho người đọc (README, CONVENTIONS) viết bằng tiếng Việt.

## 4. Phiên bản

- Semver, ghi trong `plugin.json` và `marketplace.json`, hai nơi phải khớp.
- Mỗi plugin có `CHANGELOG.md`. Đổi hành vi hoặc tên skill thì tăng minor (khi < 1.0) hoặc major (từ 1.0).
- Không phụ thuộc chéo giữa các plugin: mỗi plugin được cache riêng. Script dùng chung thì copy vào từng plugin.

## 5. An toàn

- Script không push, không merge, không ghi ngoài thư mục project.
- Hook phải là no-op rẻ ở project không dùng tool (kiểm tra file cờ trước).
- Cấu hình quyền (`permissions`) ghi vào `.claude/settings.json` của project chỉ sau khi người dùng đồng ý.

## 6. Phát hành

1. Sửa code, cập nhật `CHANGELOG.md`, tăng version ở cả hai file.
   Đổi tên hoặc bỏ một plugin thì thêm tên cũ vào map `renames` trong `marketplace.json` (tên mới, hoặc `null` nếu bỏ) để máy đã cài tự chuyển. Map này chỉ thêm, không sửa dòng cũ.
2. `bash scripts/validate.sh && bash tests/run.sh`.
3. PR vào `main`, CI phải xanh.
