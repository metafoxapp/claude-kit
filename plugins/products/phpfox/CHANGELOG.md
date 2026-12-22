# Changelog: phpfox

## 0.2.0

- Plugin `yn-dev` trở thành plugin product `phpfox`: skill `app-release-run` chỉ dùng cho add-on app của MetaFox nên thuộc về product, không thuộc role dev. Lệnh giờ là `/phpfox:app-release-run`. Máy đã cài `yn-dev` được tự chuyển sang `phpfox` qua map `renames` của marketplace.
- Thư mục plugin chuyển từ `plugins/yn-dev` sang `plugins/products/phpfox`. Bước dựng lại checklist gọi `/qc:checklist-gen`.

## 0.1.0

- Plugin mới cho role dev (khi đó tên là `yn-dev`).
- Skill mới `app-release-run`: chuẩn bị release cho một add-on app `younet/<slug>` của MetaFox, gồm chốt QC, version và khoảng version MetaFox, đóng gói zip, chụp màn hình, viết release note, đồng bộ Drive và bàn giao. Skill không tự publish và không tự merge.
