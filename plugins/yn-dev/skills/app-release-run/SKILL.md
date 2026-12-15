---
name: app-release-run
description: Use when preparing a release of a YouNet MetaFox add-on app (younet/<slug> in metafox-apps/backend + metafox-apps/frontend) - closing QC, bumping the 5.x.y version and MetaFox ranges, building the package zip with package:publish, capturing screenshots, writing the release note for release.metafox.app, syncing the QC folder to Google Drive, or handing the release to the Product Owner.
argument-hint: "<slug> <version> [step]"
disable-model-invocation: true
---

# YouNet app release

Prepare (never publish) a release of a `younet/<slug>` app. Run every command from the root of
the MetaFox workspace (on the shared dev host: `/home/vhosts/apps-dev.metafox.app`). Full
narrative with the Zalo Login example:
`docs/initiatives/INIT-2026-017-zalo-login/qc/Release/YouNet_App_Release_Flow.md` in that workspace.

This skill writes files, builds a bundle and pushes branches. Before each step that writes, say
what it will create or change and where.

## Hard rules

| Rule | Why |
| --- | --- |
| Never run `package:publish --release` | Uploads to the store — the owner does that |
| Never modify `backend`, `backend/packages/metafox`, `frontend`, `frontend/packages/metafox` | Apps extend MetaFox, never patch it |
| Never push to `master`/`main` directly; never merge without the owner's go-ahead | Owner approves every merge |
| Never stage `.env`, `frontend/app/settings.json`, `*.local.md` | Local secrets |
| Never print app secrets, tokens or the bundle build log (`MFOX_API_SECRET`) | Secrets leak into transcripts |
| Release note: English only, business-friendly, no install steps, commits, test counts or checksums | It is posted on release.metafox.app |
| Work needs an active initiative; branches/commits carry its ID | Workspace governance (CLAUDE.md) |

## Steps

| # | Step | Done when |
| --- | --- | --- |
| 0 | Preconditions | Feature merged on `origin/master` in both app repos; local pulled |
| 1 | Close QC | All Critical + High PASS in the rebuilt workbook |
| 2 | Version + ranges | `5.x.y` in composer.json + package.json, MR open |
| 3 | Bundle | `younet-<slug>-<ver>.zip` verified, SHA-256 recorded |
| 4 | Screenshots | WebP files in `qc/Release/screenshots/` |
| 5 | Release docs | Public note + internal record |
| 6 | Drive sync | `rclone check` → 0 differences |
| 7 | Commit / PR / MR | Workspace PR + app MRs, unmerged |
| 8 | Hand over | Owner has the note; owner merges + uploads |

### 0. Preconditions
```bash
git -C backend/packages/younet fetch && git -C backend/packages/younet log --oneline origin/master -- <slug> | head
git -C frontend/packages/younet fetch && git -C frontend/packages/younet log --oneline origin/master -- <slug> | head
```
Answer "is X in the release?" from `origin/master`, not the local tree. If `git pull` is blocked
by another app's local edits, ask the owner, then stash — never commit them.

### 1. Close QC
1. Edit the yn-qc data file `docs/initiatives/<INIT>/qc/<app>_data.py` (source of truth): result,
   tester, note; owner manual checks as tester `"Owner (manual verify DD/MM/YYYY)"`; changelog
   line; bump `version`.
2. Rebuild the workbook from the data file with `/yn-qc:checklist-gen` (plugin `yn-qc`); it
   runs `build_checklist.py <app>_data.py <App>_QC_Checklist_RTM.xlsx` in the `qc/` folder and
   prints the counts.
3. Copy the printed counts into `test-plan.md` (dated §6.x table) and the initiative `README.md`.
4. BLOCKED is not PASS. Medium/Low NOT TESTED go to open items for owner sign-off.

### 2. Version and MetaFox ranges
- Scheme `5.x.y` (like Donation 5.0.2, Social Circles 5.0.0, User Leveling 5.1.0); same value in
  backend `composer.json` `version` and frontend `package.json` `version`.
- `composer.json` → `extra.metafox.require`, e.g. `"metafox/core": "5.2.4 - 5.2.99"`. Check
  every **upper** bound; record which bounds were actually tested.
- Branch `chore/<INIT>-<slug>-version-range` (backend) / `chore/<INIT>-<slug>-<ver>` (frontend),
  commit `chore(<INIT>): …`, push, open MR.

### 3. Bundle (frontend must be mounted)
```bash
cd <workspace root>
mkdir -p backend/storage/app/bundle-tmp && chmod 777 backend/storage/app/bundle-tmp
docker compose run --rm --no-deps -T -udaemon \
  -v "$PWD/frontend:/frontend:ro" \
  -e MFOX_FRONTEND_ROOT=/frontend \
  -e APP_CONFIG_CACHE=/tmp/no-config-cache.php \
  -e TMPDIR=/app/storage/app/bundle-tmp \
  app php artisan package:publish younet/<slug> > /tmp/younet-bundle.log 2>&1   # log holds MFOX_API_SECRET: grep it, never cat or share
```
Copy the zip to `docs/initiatives/<INIT>/qc/Release/`, delete the old version's zip and
`backend/storage/app/bundle-tmp`, then verify:
```bash
Z=docs/initiatives/<INIT>/qc/Release/younet-<slug>-<ver>.zip
unzip -l $Z | tail -1
unzip -l $Z | grep -E '\.env|node_modules|secret' || echo clean
unzip -p $Z '*composer.json' | grep -E '"version"|metafox/'
unzip -p $Z '*package.json'  | grep '"version"'
sha256sum $Z
```
Expect both `backend/packages/younet/<slug>/` (with `checksum`) and
`frontend/packages/younet/<slug>/`. A zip with no `frontend/` = frontend not mounted.

### 4. Screenshots
Playwright on v5-dev → PNG → Chromium canvas `toDataURL('image/webp', 0.9)`. Init script hides
the PWA prompt and the "installation path (public/install)" banner. Admin screens: temporary
admin token only with owner approval, revoke after
(`update oauth_access_tokens set revoked=true where name='<name>'`); mask secrets. Names
`NN-<platform>-<screen>.webp`. Uncapturable shots (mobile app, other languages) → "still to
capture" in the internal record.

### 5. Release documents (`qc/Release/`)
- `<App>_Release_Note.md` — for the PO: "Introducing <App> <ver> for MetaFox", one-line pitch,
  hero shot; Why it matters (3 benefits); Highlights (platforms, rules still apply, safe by
  design, easy setup + AdminCP shot, safe upgrades); What you need; Good to know (limits in
  plain words); Screenshots grid; What's in <ver>.
- `<App>_Release_Internal.md` — "Not for publishing": package table, bundle (size, file count,
  SHA-256, command), quality evidence per `docs/reference/release/release-gate.md`, open items,
  screenshot notes, before-publishing checklist (version, ranges, checksum, CHANGELOG.md,
  screenshots, owner sign-off), references.
- Link both from the initiative README child docs.

### 6. Drive sync
```bash
SRC=docs/initiatives/<INIT>/qc
DST=/home/vhosts/qc-files.metafox.app/gdrive/Metafox_v5/<App>
rsync -a --delete "$SRC/" "$DST/" && rclone sync "$DST" gdrive:<App> && rclone check "$DST" gdrive:<App>
```

### 7. Commit, push, PR/MR — only when the user asks
| Repo | Branch | Content |
| --- | --- | --- |
| workspace (`main`) | `docs/<INIT>-release-note` → PR | `qc/Release/`, workbook, data file, test-plan, README |
| `metafox-apps/backend` (`master`) | `chore/<INIT>-…` → MR | composer.json |
| `metafox-apps/frontend` (`master`) | `chore/<INIT>-…` → MR | package.json |

### 8. Hand over
Send the public note + screenshots to the PO. Owner merges and runs `--release`. After: add
`CHANGELOG.md` to the app folder if missing; record the release in the initiative README.

## Common mistakes
| Mistake | Fix |
| --- | --- |
| `docker compose exec app php artisan package:publish` | Zip lacks frontend — use the one-off `run` above |
| Bundle temp dir not writable | `chmod 777` it (runs as `daemon`) |
| Version/range decided on release day | Agree `5.x.y` and ranges in the implementation plan |
| VI + EN copy, install steps or SHA in the public note | Move technical facts to the internal record |
| Counts in docs typed by hand | Copy them from the `/yn-qc:checklist-gen` output |
| `git mv -k` on untracked files | Silently skipped — use `mv` |
| PHP-CS-Fixer default config | Use `--config .config/lint-staged-phpcs.php` |
