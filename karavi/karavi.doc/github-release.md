# انتشار خودکار افزونه در GitHub Releases / Automatic plugin release

## Persian

گردش‌کار `.github/workflows/publish-release.yml` با push روی شاخهٔ `main` اجرا می‌شود و فقط زمانی منتشر می‌کند که عنوان commit (خط اول پیام) با کلمهٔ `publish` شروع شود؛ نمونه‌ها: `publish`، `publish: release 1.3.13`، `Publish v1.3.13`. عبارت‌هایی مثل `publisher`، `republish` یا commitهایی که فقط در بدنهٔ پیام `publish` دارند اجرا نمی‌شوند.

| Job | نقش |
|---|---|
| `gate` | بررسی عنوان commit و تعیین `publish=true/false` |
| `validate` | تست و ساخت بسته با دسترسی فقط خواندنی: `php -l` روی PHP 7.4 برای همهٔ فایل‌های PHP، `node --check` برای `scripts/*.js`، اعتبارسنجی JSONها، اجرای `karavi/karavi.scripts.command/publish-plugin-zip.ps1` (اعتبارسنجی همهٔ هاست‌های نسخه و ساخت ZIP)، بازبینی محتوای ZIP (فقط مسیر `KaraviLoginSms/` و فایل‌های لازم) و بارگذاری ZIP به‌عنوان artifact |
| `release` | ساخت یا به‌روزرسانی release با تگ `v<version>` و پیوست `KaraviLoginSms.zip` |

مشخصات release: عنوان `Karavi Login SMS <version>`، بدنه شامل تغییرات همان نسخه از `readme.txt` (در صورت نبود بخش، متن جایگزین)، نام و اندازهٔ ZIP، SHA-256، پیش‌نیازهای وردپرس/PHP از `readme.txt`، مراحل نصب و SHA کامیت مبدأ. اگر release همان تگ وجود داشته باشد، فقط body و asset به‌روزرسانی می‌شوند (`--clobber`) تا اجرای مجدد idempotent باشد.

نسخه از هدر `Version` در `KaraviLoginSms.php` خوانده می‌شود؛ برای انتشار نسخهٔ جدید ابتدا نسخه را با `_update-ver.ps1` (یا ویرایش همان هاست‌های manifest) افزایش دهید، بخش تغییرات را در `readme.txt` بنویسید و با عنوانی که با `publish` شروع می‌شود push کنید. فقط `GITHUB_TOKEN` استفاده می‌شود و نیازی به secret دستی نیست؛ job انتشار `contents: write` دارد و job تست فقط خواندنی است.

## English

Workflow `.github/workflows/publish-release.yml` runs on pushes to `main` and publishes only when the commit subject (first message line) starts with the word `publish`: `publish`, `publish: release 1.3.13`, `Publish v1.3.13`. `publisher`, `republish`, or commits that only mention `publish` in the body are skipped.

| Job | Role |
|---|---|
| `gate` | Check commit subject and set `publish=true/false` |
| `validate` | Read-only test and build: `php -l` on PHP 7.4 for every PHP file, `node --check` on `scripts/*.js`, JSON validation, run `karavi/karavi.scripts.command/publish-plugin-zip.ps1` (validates all version hosts and builds the ZIP), verify ZIP contents (only `KaraviLoginSms/` entries and required files), upload the ZIP as an artifact |
| `release` | Create or update the `v<version>` GitHub release attached to `KaraviLoginSms.zip` |

Release details: title `Karavi Login SMS <version>`, body with the version's changelog from `readme.txt` (fallback text if missing), ZIP name and size, SHA-256, WordPress/PHP requirements from `readme.txt`, install steps, and source commit SHA. When a release for the same tag exists, only body and asset are updated (`--clobber`) so reruns are idempotent.

The version comes from the `Version` header in `KaraviLoginSms.php`; to publish a new version, bump it with `_update-ver.ps1` (or edit every manifest host), add its `readme.txt` changelog section, and push a commit whose subject starts with `publish`. Only `GITHUB_TOKEN` is used (no manual secrets); the release job has `contents: write` and the test job is read-only.
