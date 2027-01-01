# history 2027-01-01

## Version bump + Karavi branding + WordPress release ZIP (1.3.10)

- Bumped version **1.3.9 → 1.3.10** in `KaraviLoginSms.php` header and `KARAVI_LOGIN_SMS_VERSION`, `readme.txt` Stable tag/changelog, `README.md` (fa/en), `karavi/karavi.publish.config/wordpress-plugin.json`, `wordpress-plugin.install.json`, `.cursor/wordpress-plugin.json`.
- Rebranded product as **Karavi Login SMS** (Persian: **کاروی ورود پیامکی**): renamed main bootstrap `KaraviLoginSms.php`, slug/folder/zip `KaraviLoginSms`, text domain `karavi-login-sms`, language files `karavi-login-sms-*`.
- Added Karavi brand icon/logo from `Karavi.AiAssistant.Wordpress.Plugin.Private` at `images/karavi-icon.png` and `images/karavi-logo.png`; used icon in the admin menu and logo in plugin admin page headers.
- Added version manifest `karavi/karavi.deploy.config/version-manifest.json` with all version hosts; publish script validates every host before packaging.
- Added `karavi/karavi.publish.config/` (`wordpress-plugin.json`, `zip-naming.json`, `publish-targets.json`, `skip-flags.json`), `wordpress-plugin.install.json`, `.cursor/wordpress-plugin.json`, `karavi/karavi.doc/versioning.md`.
- Added `karavi/karavi.scripts.command/publish-plugin-zip.ps1` (local-only WordPress ZIP builder; stages runtime files, validates version, writes canonical ZIP + timestamped archive + `INSTALL-wordpress.txt`).
- Added plugin asset cache-busting with `KARAVI_LOGIN_SMS_VERSION` for admin/frontend scripts and styles.
- Removed legacy idehweb/Crisp online-support chat (`scripts/chat.js`), its `idehweb_online_support` option, and related admin settings/enqueues.
- Removed the legacy idehweb "Buy PRO version" image card from the settings page and deleted the promo image asset.
- Added a Karavi quick-guide card in the former promo slot (logo, version, shortcode, quick links) and converted settings fields to responsive 3-column/1-column card layout with full-width rows for long fields.
- Ignored publish/deploy/build output and `*.zip` in `.gitignore`.

**Verify:** ZIP `karavi/karavi.publish.files/KaraviLoginSms.zip` (30 files, 0.28 MB) · version 1.3.10 in header/readme/archive · no dev/karavi files in ZIP.

## GitHub Actions publish on "publish" commit

- Added `.github/workflows/publish-release.yml`: runs on push to `main`; gate job publishes only when the commit subject starts with the word `publish` (`publish`, `publish: ...`, `Publish ...`; rejects `publisher`, `republish`, body-only mentions).
- `validate` job (read-only token): PHP 7.4 lint (`php -l`) on all PHP files, `node --check` on `scripts/*.js`, `jq empty` on JSON configs, runs `publish-plugin-zip.ps1` (version-host validation + ZIP build), verifies ZIP entries (`KaraviLoginSms/` only, required files, no dev files), uploads `KaraviLoginSms.zip` artifact.
- `release` job (`contents: write`, uses only `GITHUB_TOKEN`): builds release notes (version changelog from `readme.txt` with fallback, ZIP name/size, SHA-256, WP/PHP requirements, install steps, source commit), creates tag `v<version>` release with `KaraviLoginSms.zip` or updates existing release idempotently (`gh release edit` + `upload --clobber`).
- Made `karavi/karavi.scripts.command/publish-plugin-zip.ps1` path-separator portable (`/` in Join-Path/required paths) so it runs under `pwsh` on the Linux runner and unchanged on Windows PowerShell 5.1.
- Documented trigger and release details in `README.md` (fa/en), `karavi/karavi.doc/github-release.md`, and this history.

**Verify:** workflow YAML parses; build capture under pwsh 7 and Windows PowerShell 5.1 → `PLUGIN_VERSION=1.3.13`, 30 files; gate regex matrix 13/13; ZIP verify step rc=0; release step simulated with stub `gh` (create and update branches, notes + summary match, changelog extraction with CRLF). Local PHP binary absent → `php -l` executed by the workflow on PHP 7.4 only.
