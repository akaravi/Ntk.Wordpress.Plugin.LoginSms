<div dir="rtl">

# Karavi Login SMS — کاروی ورود پیامکی

«کاروی ورود پیامکی» افزونهٔ وردپرس برای ورود و ثبت‌نام با شمارهٔ موبایل و کد یک‌بارمصرف پیامکی (OTP)، همراه با ورود با ایمیل و رمز عبور، یکپارچگی با ووکامرس و شخصی‌سازی کامل ظاهر و متن فرم‌ها است.

</div>

[فارسی](#فارسی) · [English](#english)

## شناسنامهٔ پروژه / Project facts

| مورد | مقدار |
|---|---|
| نام افزونه | Karavi Login SMS — کاروی ورود پیامکی |
| Plugin slug | `KaraviLoginSms` |
| نسخه | 1.3.13 |
| مالک / توسعه‌دهنده | Alireza Karavi — NTK ([ntk.ir](https://ntk.ir)) |
| ارتباط | [karavi@ntk.ir](mailto:karavi@ntk.ir) |
| مخزن کد | `github.com/akaravi/Ntk.Wordpress.Plugin.LoginSms` |
| حداقل وردپرس | 3.4 |
| تست‌شده تا | 6.0.1 |
| حداقل PHP | 7.4 |
| Text Domain | `karavi-login-sms` |
| مجوز | GPLv2 or later |

| مورد | مقدار |
|---|---|
| Plugin Name | Karavi Login SMS |
| Plugin slug | `KaraviLoginSms` |
| Version | 1.3.13 |
| Owner / Developer | Alireza Karavi — NTK ([ntk.ir](https://ntk.ir)) |
| Contact | [karavi@ntk.ir](mailto:karavi@ntk.ir) |
| Repository | `github.com/akaravi/Ntk.Wordpress.Plugin.LoginSms` |
| Requires WP | 3.4 |
| Tested up to | 6.0.1 |
| Requires PHP | 7.4 |
| Text Domain | `karavi-login-sms` |
| License | GPLv2 or later |

## ساختار پروژه / Project structure

```text
KaraviLoginSms.php           # فایل اصلی: هوک‌ها، شورت‌کدها، تنظیمات، AJAX، REST و ارسال پیامک
gateways/
  class-lwp-smsban-api.php   # کلاس درگاه SMSBan (LWP_Smsban_Api)
  class-lwp-custom-api.php   # کلاس درگاه سفارشی پیامک (LWP_CUSTOM_Api)
languages/                   # ترجمه‌ها: karavi-login-sms برای ar، de_DE، en_GB، en_US، fa_IR، pt_BR، tr_TR و قالب .pot
scripts/                     # JS فرانت‌اند و ادمین: ورود، firebase-sender، select2، jquery.validate
styles/                      # CSS فرانت‌اند و ادمین
template/woocommerce/        # بازنویسی قالب ووکامرس (myaccount)
images/                      # تصاویر افزونه؛ شامل karavi-icon.png و karavi-logo.png
readme.txt                    # معرفی و تاریخچهٔ نسخه‌ها برای مخزن وردپرس
wordpress-plugin.install.json # راهنمای نصب ZIP و نسخهٔ افزونه
karavi/                       # مستندات، برنامه‌ها، تاریخچه و ابزارهای پروژه
  karavi.deploy.config/      # version-manifest و تنظیمات استقرار
  karavi.publish.config/     # تنظیمات بسته‌بندی ZIP و نصب وردپرس
  karavi.scripts.command/    # publish-plugin-zip.ps1
```

---

<div dir="rtl">

## فارسی

### معرفی

«کاروی ورود پیامکی» (Karavi Login SMS) یک افزونهٔ وردپرس برای ورود و ثبت‌نام کاربران با شمارهٔ موبایل و کد یک‌بارمصرف (OTP پیامکی) است. این افزونه علاوه بر شمارهٔ موبایل، ورود با ایمیل و رمز عبور را هم پشتیبانی می‌کند، با فرم‌های ثبت‌نام و ورود ووکامرس هماهنگ می‌شود، امکان بازیابی رمز عبور را فراهم می‌کند و ظاهر و متن فرم‌ها از پنل مدیریت قابل شخصی‌سازی است.

### امکانات

| دسته | قابلیت |
|---|---|
| ورود و ثبت‌نام | ورود و ثبت‌نام با شمارهٔ موبایل و کد تأیید پیامکی (OTP) از طریق AJAX و قالب مودال |
| فعال‌سازی حساب | فعال‌سازی حساب کاربری با تأیید شمارهٔ موبایل |
| روش‌های ورود | ورود با ایمیل، ورود با رمز عبور، و امکان فعال/غیرفعال کردن ثبت‌نام کاربر جدید |
| بازیابی رمز | جریان فراموشی رمز (`lwp_forgot_password`)، ورود و تغییر رمز |
| ووکامرس | بازنویسی قالب حساب کاربری و ذخیرهٔ شمارهٔ موبایل در `billing_phone` |
| شورت‌کدها | `[idehweb_lwp]` برای نمایش فرم ورود و `[idehweb_lwp_metas]` برای نمایش وضعیت کاربر |
| هدایت‌ها | تنظیم آدرس هدایت پس از ورود و خروج با هدایت به صفحهٔ اصلی |
| شمارهٔ موبایل | کد کشور پیش‌فرض و فهرست کد کشورهای مجاز برای فرم |
| تایمر | تایمر ارسال دوبارهٔ کد پیامکی |
| هویت کاربر | انتخاب نام کاربری و نام نمایشی پیش‌فرض؛ امکان استفاده از شمارهٔ موبایل به‌جای نام کاربری |
| ظاهر | شخصی‌سازی رنگ و حاشیهٔ دکمه‌ها و ورودی‌ها، رنگ و اندازهٔ عنوان‌ها و برچسب‌ها، پس‌زمینهٔ جعبه و حالت چسبان (Sticky) فرم |
| متن‌ها | شخصی‌سازی متن‌ها و برچسب‌های فرم از بخش «Text & localization» |
| درگاه پیامک | درگاه SMSBan، درگاه Firebase، درگاه سفارشی (Custom API)، و سرویس اعتباری پیش‌فرض افزونه |
| چندزبانه | فارسی، انگلیسی، عربی، آلمانی، پرتغالی برزیل و ترکی |
| امنیت | بررسی nonce/توکن در جریان‌های AJAX، بررسی دسترسی `manage_options` برای اکشن‌های مدیریتی، پاک‌سازی تنظیمات و ورودی‌ها، و محافظت مستقیم فایل‌های PHP با `ABSPATH` |

### پیش‌نیازها

| پیش‌نیاز | وضعیت |
|---|---|
| وردپرس | 3.4 یا بالاتر (تست‌شده تا 6.0.1) |
| PHP | 7.4 یا بالاتر |
| ارسال پیامک | حساب SMSBan، حساب Firebase (Cloud Messaging)، یا درگاه سفارشی، یا اعتبار سرویس پیش‌فرض افزونه |
| WooCommerce | اختیاری؛ فقط برای قابلیت‌های فروشگاه |

### نصب و راه‌اندازی

| گام | کار |
|---|---|
| 1 | فایل `KaraviLoginSms.zip` را از مسیر **افزونه‌ها → افزودن ← بارگذاری افزونه** نصب کنید یا پوشهٔ افزونه را با نام `KaraviLoginSms` در مسیر `/wp-content/plugins/` قرار دهید. |
| 2 | افزونه «Karavi Login SMS» را از منوی «افزونه‌ها» فعال کنید. |
| 3 | در پیشخوان وردپرس به منوی **Karavi Login SMS** بروید و تنظیمات شمارهٔ موبایل، کد کشور، آدرس وب‌سایت و کلید API (برای سرویس پیش‌فرض) را کامل کنید. |
| 4 | کد کشورهای مجاز فرم و درگاه پیامک (`SMSBan`، `Firebase` یا `Custom`) را انتخاب کنید. برای SMSBan نام کاربری، رمز عبور، شمارهٔ فرستنده، آدرس API و متن پیامک، و برای Custom آدرس API، متد، هدر JSON، بدنه و متن پیامک را وارد کنید. پس از ذخیرهٔ تنظیمات SMSBan می‌توانید با دکمهٔ **Send test SMS** در همان ردیف، پاپ‌آپ ارسال پیامک آزمایشی را باز کنید. |
| 5 | کلیدهای فعال‌سازی ورود با موبایل، ورود با ایمیل، ثبت‌نام و ورود با رمز عبور را تنظیم کنید. |
| 6 | آدرس هدایت پس از ورود، نام کاربری و نام نمایشی پیش‌فرض، تنظیمات تایمر و چک‌باکس شرایط و قوانین را تعیین کنید. |
| 7 | برای تغییر ظاهر به زیرمنوی **Style Settings** و برای تغییر متن‌ها به زیرمنوی **Text & localization** بروید. |
| 8 | شورت‌کد `[idehweb_lwp]` را در برگه یا نوشته‌ای که فرم ورود باید نمایش داده شود قرار دهید. |

### صفحات مدیریت

| منو / زیرمنو | شناسه (slug) | کاربرد |
|---|---|---|
| Karavi Login SMS | `idehweb-lwp` | تنظیمات اصلی: ورود، ثبت‌نام، درگاه پیامک، تایمر، هدایت‌ها |
| Style Settings | `idehweb-lwp-styles` | رنگ‌ها، حاشیه‌ها، اندازه‌ها، پس‌زمینه و حالت چسبان |
| Text & localization | `idehweb-lwp-localization` | برچسب‌ها، متن دکمه‌ها و پیام‌های خطا |

### شورت‌کدها

| شورت‌کد | ویژگی‌ها | توضیح |
|---|---|---|
| `[idehweb_lwp]` | `redirect_url` (پذیرفته‌شده؛ در این نسخه بدون اثر) | نمایش فرم ورود/ثبت‌نام با شمارهٔ موبایل یا ایمیل؛ آدرس هدایت پس از ورود از تنظیم `idehweb_redirect_url` خوانده می‌شود |
| `[idehweb_lwp_metas email="false" phone_number="true" username="false" nicename="false"]` | `email`، `phone_number`، `username`، `nicename` | نمایش وضعیت ورود کاربر و شمارهٔ تماس ثبت‌شده همراه دکمه‌های خروج و بازگشت به خانه؛ متن‌ها بر اساس زبان وردپرس ترجمه می‌شوند |

### درگاه‌های پیامک

| درگاه | وضعیت | نیازمندی / توضیح |
|---|---|---|
| SMSBan | فعال در فهرست انتخاب | نام کاربری، رمز عبور، شمارهٔ فرستنده، آدرس API (پیش‌فرض `https://smsban.com/api/`) و متن پیامک با متغیرهای `${code}` و `${phone_number}`؛ شمارهٔ گیرنده به فرمت بین‌المللی `+…` نرمال می‌شود و درخواست `SMS_SEND` با متد GET ارسال می‌شود |
| Firebase | فعال در فهرست انتخاب | کلید API و پیکربندی Firebase در تنظیمات افزونه |
| Custom | فعال در فهرست انتخاب | آدرس API، متد (`GET`/`POST`)، هدرها (JSON)، بدنه (JSON یا متن خام) و متن پیامک |
| سرویس پیش‌فرض افزونه | فعال وقتی «use custom sms gateway» غیرفعال باشد | کلید API ذخیره‌شده در تنظیمات |

متغیرهای قابل جایگزینی در آدرس، هدر، بدنه و متن پیامک درگاه Custom:

| متغیر | مقدار |
|---|---|
| `${phone_number}` | شمارهٔ موبایل گیرنده |
| `${code}` | کد تأیید تولیدشده |
| `${message}` | متن کامل پیامک |

درگاه Custom: هدر باید یک شیء JSON معتبر باشد؛ JSON نامعتبر باعث بازگشت خطای صریح و ارسال‌نشدن درخواست می‌شود. در متد GET، بدنهٔ JSON به‌صورت پارامترهای query به آدرس اضافه می‌شود و در POST بدنهٔ خام (پس از جایگزینی متغیرها) ارسال می‌شود.

درخواست درگاه SMSBan و درگاه Custom با HTTP API وردپرس ارسال می‌شود؛ موفقیت بر اساس کد وضعیت HTTP و بدنهٔ پاسخ سنجیده می‌شود و خروجی شامل وضعیت موفق/ناموفق، پیام کاربر و پاسخ درگاه (`devMessage`) است.

دکمهٔ **Send test SMS** در ردیف SMSBan تنظیمات، پاپ‌آپی با شمارهٔ گیرنده (فرمت بین‌المللی مانند `+989121234567`) و متن پیامک باز می‌کند. با زدن دکمهٔ ارسال، اکشن `idehweb_lwp_smsban_test_sms` متن واردشده را بدون جایگزینی متغیرها با تنظیمات ذخیره‌شدهٔ SMSBan ارسال می‌کند و پاسخ خام سرویس‌دهنده، کد وضعیت HTTP یا خطای شبکه/تنظیمات را در همان پاپ‌آپ نمایش می‌دهد.

شاخه‌های کد درگاه‌های قدیمی‌تر (`twilio`، `zenziva`، `infobip`، `raygansms`، `smsbharti`، `mshastra`، `taqnyat`) در تابع `send_sms` باقی مانده‌اند، اما گزینه‌های آن‌ها در فهرست انتخاب تنظیمات نسخهٔ 1.3.13 غیرفعال است و کلاس‌های متناظر در مخزن موجود نیست.

### نقاط اتصال فنی

| نوع | شناسه‌ها |
|---|---|
| اکشن‌های AJAX | `lwp_ajax_login`، `lwp_ajax_login_with_email`، `lwp_ajax_register`، `lwp_forgot_password`، `lwp_update_password_action`، `lwp_enter_password_action`، `lwp_verify_domain`، `idehweb_lwp_auth_customer`، `idehweb_lwp_auth_customer_with_website`، `idehweb_lwp_activate_customer`، `idehweb_lwp_check_credit`، `idehweb_lwp_get_shop`، `idehweb_lwp_smsban_test_sms` |
| مسیر REST | `GET /wp-json/authorizelwp/{accode}` |
| nonce جریان‌های ورود | `ajax-login-nonce` برای `lwp_ajax_login`، `lwp_ajax_login_with_email`، `lwp_ajax_register`، `lwp_forgot_password` و `lwp_enter_password_action` |
| توکن تغییر رمز | transient `lwp_update_password_{user_id}` با عمر ۳۰ دقیقه برای `lwp_update_password_action` |
| اکشن‌های AJAX مدیریتی | `manage_options` برای همه؛ و `lwp_admin_nonce` برای `idehweb_lwp_auth_customer`، `idehweb_lwp_auth_customer_with_website`، `idehweb_lwp_check_credit`، `idehweb_lwp_get_shop`، `idehweb_lwp_smsban_test_sms` و `idehweb_lwp_activate_customer` (`lwp_verify_domain` فقط `manage_options` می‌خواهد) |
| اعتبارسنجی تنظیمات | `settings_validate()` روی گزینه‌های `idehweb_lwp_settings`، `idehweb_lwp_settings_styles` و `idehweb_lwp_settings_localization` از طریق `register_setting` |
| گزینه‌های ذخیره‌شده | `idehweb_lwp_settings`، `idehweb_lwp_settings_styles`، `idehweb_lwp_settings_localization` |
| کلیدهای درگاه SMSBan | `idehweb_smsban_api_url`، `idehweb_smsban_username`، `idehweb_smsban_password`، `idehweb_smsban_from`، `idehweb_smsban_smstext` |
| کلیدهای درگاه سفارشی | `idehweb_custom_api_url`، `idehweb_custom_api_method`، `idehweb_custom_api_header`، `idehweb_custom_api_body`، `idehweb_custom_api_smstext` |
| کلاس اصلی | `idehwebLwp` در `KaraviLoginSms.php` |
| کلاس درگاه SMSBan | `LWP_Smsban_Api` در `gateways/class-lwp-smsban-api.php` |
| کلاس درگاه سفارشی | `LWP_CUSTOM_Api` در `gateways/class-lwp-custom-api.php` |

### زبان‌ها

| زبان | کد | فایل‌ها |
|---|---|---|
| فارسی | `fa_IR` | `.po` / `.mo` |
| انگلیسی (آمریکا) | `en_US` | `.po` / `.mo` |
| انگلیسی (بریتانیا) | `en_GB` | `.po` / `.mo` |
| عربی | `ar` | `.po` / `.mo` |
| آلمانی | `de_DE` | `.po` / `.mo` |
| پرتغالی برزیل | `pt_BR` | `.po` / `.mo` |
| ترکی | `tr_TR` | `.po` / `.mo` |
| قالب ترجمه | — | `karavi-login-sms.pot` |

- پوشش ترجمهٔ فارسی (`fa_IR`) کامل است و همهٔ رشته‌های افزونه به فارسی ترجمه شده‌اند. زبان نمایش افزونه از زبان وردپرس تبعیت می‌کند: در پیشخوان از زبان پروفایل کاربر و در سایت از زبان تنظیمات وردپرس (یا زبان کاربر لاگین‌شده). برای نمایش فارسی، زبان وردپرس را روی فارسی قرار دهید.
- زبان‌های `ar`، `de_DE`، `pt_BR` و `tr_TR` ترجمه‌های قبلی خود را حفظ کرده‌اند و رشته‌های ترجمه‌نشده به انگلیسی برمی‌گردند.

### محدودیت‌های شناخته‌شده

| مورد | توضیح |
|---|---|
| درگاه‌های قدیمی | فقط درگاه‌های SMSBan، Firebase و Custom در تنظیمات قابل انتخاب‌اند؛ کلاس درگاه‌های قدیمی در مخزن موجود نیست |

### بستهٔ انتشار و نصب در وردپرس

- منبع حقیقت نسخه: هدر `Version` در `KaraviLoginSms.php`؛ مقدار `KARAVI_LOGIN_SMS_VERSION`، `Stable tag` در `readme.txt`، `README.md`، `karavi/karavi.publish.config/wordpress-plugin.json`، `wordpress-plugin.install.json` و `.cursor/wordpress-plugin.json` باید همیشه برابر آن باشند.
- مانیفست نسخه و هاست‌ها: `karavi/karavi.deploy.config/version-manifest.json` — اسکریپت انتشار قبل از ساخت ZIP همهٔ هاست‌ها را بررسی می‌کند و در صورت عدم تطابق متوقف می‌شود.
- ساخت بستهٔ نهایی (فقط محلی، بدون FTP یا آپلود):

```powershell
pwsh -File .\karavi\karavi.scripts.command\publish-plugin-zip.ps1
```

- خروجی نهایی برای بارگذاری در وردپرس: `karavi/karavi.publish.files/KaraviLoginSms.zip` (کپی زمان‌دار در `karavi/karavi.publish.files/archive/` و راهنمای نصب در `karavi/karavi.publish.files/INSTALL-wordpress.txt`).
- نصب از پیشخوان: **افزونه‌ها → افزودن ← بارگذاری افزونه → `KaraviLoginSms.zip` → نصب → فعال‌سازی**.
- نصب با WP-CLI: `wp plugin install <absolute-path>/KaraviLoginSms.zip --force --activate`؛ پس از نصب افزونه در مسیر `wp-content/plugins/KaraviLoginSms/KaraviLoginSms.php` قرار می‌گیرد.
- اگر نسخهٔ قدیمی با پوشهٔ `login-with-phone-number` فعال است، پیش از نصب بستهٔ جدید آن را غیرفعال و حذف کنید (یا از `--force` استفاده کنید).
- انتشار خودکار در GitHub Releases: هر push به شاخهٔ `main` که عنوان commit آن با کلمهٔ `publish` شروع شود (نمونه: `publish: release 1.3.13`) گردش‌کار `.github/workflows/publish-release.yml` را اجرا می‌کند؛ این گردش‌کار ابتدا تست‌ها (PHP lint روی PHP 7.4، بررسی نحوی JS، اعتبارسنجی JSON، اعتبارسنجی هاست‌های نسخه و ساخت و بازبینی محتوای ZIP) را اجرا می‌کند و سپس release با تگ `v<version>` شامل `KaraviLoginSms.zip`، تغییرات نسخه از `readme.txt`، پیش‌نیازها، راهنمای نصب و SHA-256 را می‌سازد یا به‌روزرسانی می‌کند.

### تاریخچهٔ نسخه‌ها

| منبع | مسیر |
|---|---|
| فهرست کامل تغییرات | [`readme.txt`](readme.txt) |

</div>

---

## English

### Overview

Karavi Login SMS is a WordPress plugin for phone-number login and registration using one-time SMS codes (OTP). Alongside phone numbers, it supports email and password login, integrates with WooCommerce account/registration forms, provides password recovery, and lets administrators customize form text and styling from the admin panel.

### Features

| Area | Feature |
|---|---|
| Login & registration | Phone-number login and registration with SMS verification codes (OTP) via AJAX and a modal template |
| Account activation | Activate the account by verifying the phone number |
| Login methods | Email login, password login, and toggleable user registration |
| Password recovery | Forgot-password flow (`lwp_forgot_password`) plus password entry/update |
| WooCommerce | `myaccount` template override and saving the phone number to `billing_phone` |
| Shortcodes | `[idehweb_lwp]` for the login form and `[idehweb_lwp_metas]` for the logged-in user's status |
| Redirects | Configurable post-login redirect URL; logout redirects to the site home |
| Phone numbers | Default country code and accepted country-code list for the front-end form |
| Timer | Resend-code timer |
| User identity | Default username and nickname; option to use the phone number as the username |
| Styling | Button/input colors and borders, title/label colors and sizes, box background, sticky form position |
| Texts | Form text and label localization under "Text & localization" |
| SMS gateway | SMSBan gateway, Firebase gateway, custom (Custom API) gateway, and the plugin's own credit-based service |
| Languages | Persian, English, Arabic, German, Brazilian Portuguese, and Turkish |
| Security | AJAX nonce/token verification, `manage_options` capability checks for admin actions, settings/input sanitization, and `ABSPATH` direct-access guards on PHP files |

### Requirements

| Requirement | Value |
|---|---|
| WordPress | 3.4 or higher (tested up to 6.0.1) |
| PHP | 7.4 or higher |
| SMS sending | SMSBan account, Firebase account (Cloud Messaging), a custom gateway, or credit with the plugin's default service |
| WooCommerce | Optional; only for store-related features |

### Installation and setup

| Step | Action |
|---|---|
| 1 | Install `KaraviLoginSms.zip` from **Plugins → Add New → Upload Plugin**, or upload the plugin folder as `KaraviLoginSms` to `/wp-content/plugins/`. |
| 2 | Activate **Karavi Login SMS** from the WordPress Plugins menu. |
| 3 | Open **Karavi Login SMS** in the admin dashboard and fill in phone number, country code, website URL, and API key (for the default service). |
| 4 | Select accepted country codes and the SMS gateway (`SMSBan`, `Firebase`, or `Custom`). For SMSBan fill in username, password, sender number, API URL, and SMS text; for Custom fill in API URL, method, JSON header, body, and SMS text. After saving the SMSBan settings, use the **Send test SMS** button in the same row to open the test SMS popup. |
| 5 | Configure the phone login, email login, registration, and password login toggles. |
| 6 | Set the post-login redirect URL, default username/nickname, timer settings, and terms checkbox. |
| 7 | Use **Style Settings** for form appearance and **Text & localization** for form texts. |
| 8 | Place the `[idehweb_lwp]` shortcode on any page/post where the login form should appear. |

### Admin pages

| Menu / Submenu | Slug | Purpose |
|---|---|---|
| Karavi Login SMS | `idehweb-lwp` | Main settings: login, registration, SMS gateway, timer, redirects |
| Style Settings | `idehweb-lwp-styles` | Colors, borders, sizes, background, sticky mode |
| Text & localization | `idehweb-lwp-localization` | Labels, button texts, error messages |

### Shortcodes

| Shortcode | Attributes | Description |
|---|---|---|
| `[idehweb_lwp]` | `redirect_url` (accepted; no effect in this version) | Renders the phone/email login and registration form; the post-login redirect comes from the `idehweb_redirect_url` setting |
| `[idehweb_lwp_metas email="false" phone_number="true" username="false" nicename="false"]` | `email`, `phone_number`, `username`, `nicename` | Shows the logged-in user's status and phone number with logout and home buttons; the texts are translated through the WordPress locale |

### SMS gateways

| Gateway | Status | Requirement / behavior |
|---|---|---|
| SMSBan | Selectable | Username, password, sender number, API URL (default `https://smsban.com/api/`), and SMS text with `${code}` and `${phone_number}` placeholders; the phone number is normalized to international `+…` format and an `SMS_SEND` GET request is sent |
| Firebase | Selectable | Firebase API key and configuration in plugin settings |
| Custom | Selectable | API URL, method (`GET`/`POST`), headers (JSON), body (JSON or raw text), and SMS text |
| Default plugin service | Active when "use custom sms gateway" is disabled | API key stored in plugin settings |

Placeholders in the Custom gateway URL, headers, body, and SMS text:

| Placeholder | Value |
|---|---|
| `${phone_number}` | Recipient phone number |
| `${code}` | Generated verification code |
| `${message}` | Full SMS message |

Custom gateway: the header must be a valid JSON object; invalid JSON returns an explicit error and no request is sent. In GET mode, a JSON body is appended as query parameters; in POST mode, the raw body is sent after placeholder replacement.

SMSBan and Custom gateway requests are sent through the WordPress HTTP API; success is determined from the HTTP status code and response body, and the result includes success/failure, the user message, and the gateway response (`devMessage`).

The **Send test SMS** button in the SMSBan settings row opens a popup with a recipient phone number (international format such as `+989121234567`) and SMS text. Pressing send calls the `idehweb_lwp_smsban_test_sms` action, sends the entered text verbatim with the saved SMSBan settings, and shows the raw provider response, the HTTP status code, or the network/settings error in the same popup.

Legacy gateway branches (`twilio`, `zenziva`, `infobip`, `raygansms`, `smsbharti`, `mshastra`, `taqnyat`) remain in `send_sms`, but their options are disabled in the 1.3.13 settings dropdown and the matching classes are not shipped in this repository.

### Technical integration points

| Type | Identifiers |
|---|---|
| AJAX actions | `lwp_ajax_login`, `lwp_ajax_login_with_email`, `lwp_ajax_register`, `lwp_forgot_password`, `lwp_update_password_action`, `lwp_enter_password_action`, `lwp_verify_domain`, `idehweb_lwp_auth_customer`, `idehweb_lwp_auth_customer_with_website`, `idehweb_lwp_activate_customer`, `idehweb_lwp_check_credit`, `idehweb_lwp_get_shop`, `idehweb_lwp_smsban_test_sms` |
| REST route | `GET /wp-json/authorizelwp/{accode}` |
| Login-flow nonces | `ajax-login-nonce` for `lwp_ajax_login`, `lwp_ajax_login_with_email`, `lwp_ajax_register`, `lwp_forgot_password`, and `lwp_enter_password_action` |
| Password-update token | transient `lwp_update_password_{user_id}` (30-minute lifetime) for `lwp_update_password_action` |
| Admin AJAX actions | `manage_options` for all; `lwp_admin_nonce` for `idehweb_lwp_auth_customer`, `idehweb_lwp_auth_customer_with_website`, `idehweb_lwp_check_credit`, `idehweb_lwp_get_shop`, `idehweb_lwp_smsban_test_sms`, and `idehweb_lwp_activate_customer` (`lwp_verify_domain` only requires `manage_options`) |
| Settings validation | `settings_validate()` on `idehweb_lwp_settings`, `idehweb_lwp_settings_styles`, and `idehweb_lwp_settings_localization` via `register_setting` |
| Stored options | `idehweb_lwp_settings`, `idehweb_lwp_settings_styles`, `idehweb_lwp_settings_localization` |
| SMSBan gateway keys | `idehweb_smsban_api_url`, `idehweb_smsban_username`, `idehweb_smsban_password`, `idehweb_smsban_from`, `idehweb_smsban_smstext` |
| Custom gateway keys | `idehweb_custom_api_url`, `idehweb_custom_api_method`, `idehweb_custom_api_header`, `idehweb_custom_api_body`, `idehweb_custom_api_smstext` |
| Main class | `idehwebLwp` in `KaraviLoginSms.php` |
| SMSBan gateway class | `LWP_Smsban_Api` in `gateways/class-lwp-smsban-api.php` |
| Custom gateway class | `LWP_CUSTOM_Api` in `gateways/class-lwp-custom-api.php` |

### Languages

| Language | Code | Files |
|---|---|---|
| Persian | `fa_IR` | `.po` / `.mo` |
| English (US) | `en_US` | `.po` / `.mo` |
| English (UK) | `en_GB` | `.po` / `.mo` |
| Arabic | `ar` | `.po` / `.mo` |
| German | `de_DE` | `.po` / `.mo` |
| Brazilian Portuguese | `pt_BR` | `.po` / `.mo` |
| Turkish | `tr_TR` | `.po` / `.mo` |
| Template | — | `karavi-login-sms.pot` |

- The Persian (`fa_IR`) translation is complete for every plugin string. Plugin language follows the WordPress locale: the user profile language in wp-admin and the site language (or logged-in user locale) on the frontend. Set the WordPress language to Persian to show the plugin in Persian.
- The `ar`, `de_DE`, `pt_BR`, and `tr_TR` locales keep their existing translations; untranslated strings fall back to English.

### Known limitations

| Item | Description |
|---|---|
| Legacy gateways | Only SMSBan, Firebase, and Custom are selectable in settings; legacy gateway classes are not shipped in this repository |

### Release package and WordPress installation

- Version source of truth: the `Version` header in `KaraviLoginSms.php`; `KARAVI_LOGIN_SMS_VERSION`, the `Stable tag` in `readme.txt`, `README.md`, `karavi/karavi.publish.config/wordpress-plugin.json`, `wordpress-plugin.install.json`, and `.cursor/wordpress-plugin.json` must always match it.
- Version manifest and hosts: `karavi/karavi.deploy.config/version-manifest.json` — the publish script validates every host before building the ZIP and stops on any mismatch.
- Build the final package (local only, no FTP or upload):

```powershell
pwsh -File .\karavi\karavi.scripts.command\publish-plugin-zip.ps1
```

- Final file for WordPress upload: `karavi/karavi.publish.files/KaraviLoginSms.zip` (timestamped copy in `karavi/karavi.publish.files/archive/` and install notes in `karavi/karavi.publish.files/INSTALL-wordpress.txt`).
- Install from the dashboard: **Plugins → Add New → Upload Plugin → `KaraviLoginSms.zip` → Install → Activate**.
- WP-CLI: `wp plugin install <absolute-path>/KaraviLoginSms.zip --force --activate`; after install the plugin lives at `wp-content/plugins/KaraviLoginSms/KaraviLoginSms.php`.
- If the legacy plugin with folder `login-with-phone-number` is active, deactivate and delete it before installing the new package (or use `--force`).
- Automatic GitHub Release: any push to `main` whose commit subject starts with the word `publish` (for example `publish: release 1.3.13`) runs `.github/workflows/publish-release.yml`; the workflow runs the tests (PHP lint on PHP 7.4, JS syntax check, JSON validation, version-host validation, ZIP build and ZIP content check) and then creates or updates the `v<version>` release with `KaraviLoginSms.zip`, the version changelog from `readme.txt`, requirements, install steps, and SHA-256.

### License and changelog

| Item | Value |
|---|---|
| License | [GPLv2 or later](http://www.gnu.org/licenses/gpl-2.0.html) |
| Changelog | [`readme.txt`](readme.txt) |
| Owner | Alireza Karavi — NTK ([ntk.ir](https://ntk.ir)) |
