# نسخه‌گذاری پروژه / Project versioning

- قالب نسخه: **semver** (`MAJOR.MINOR.PATCH`) — نمونهٔ فعلی: `1.3.11`
- منبع حقیقت: هدر `Version:` در `KaraviLoginSms.php`
- هاست‌های همگام‌شده (اعتبارسنجی خودکار با `publish-plugin-zip.ps1`):
  - `KaraviLoginSms.php` → هدر `Version` و ثابت `KARAVI_LOGIN_SMS_VERSION`
  - `readme.txt` → `Stable tag`
  - `README.md` → ردیف‌های `نسخه` / `Version`
  - `karavi/karavi.publish.config/wordpress-plugin.json`
  - `wordpress-plugin.install.json`
  - `.cursor/wordpress-plugin.json`
- قانون: فقط نسخهٔ محصول تغییر می‌کند؛ هاست‌های بالا باید همیشه برابر منبع حقیقت باشند.
- مسیر مانیفست: `karavi/karavi.deploy.config/version-manifest.json`

English: The plugin version follows `MAJOR.MINOR.PATCH`, is declared in `KaraviLoginSms.php` as the source of truth, and must match the constant, `readme.txt` Stable tag, `README.md`, and publish/install manifests. `publish-plugin-zip.ps1` refuses to build a ZIP when any host version differs.
