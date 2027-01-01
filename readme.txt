=== Karavi Login SMS ===
Contributors: akaravi
Requires at least: 3.4
Tested up to: 6.0.1
Requires PHP: 7.4
Stable tag: 1.3.13
License: GPLv2 or later
License URI: http://www.gnu.org/licenses/gpl-2.0.html


== Description ==

Karavi Login SMS — Login/register with phone number

NEW FEATURE:
Wow, You can add almost every sms gateways (if you have) your self for free
you can change style and appearance of forms


you can use firebase for sending sms (10,000 free otp sms from firebase)

Login/register with email

wordpress login form

woocommerce registration form

woocommerce login with phone number

wordpress otp login

woocommerce registration with phone number

add phone number to wordpress registration

simple use

support international sms sending

activate user by phone number

forgot password form

limit pages to login

login and register with phone number

redirect user to specific url after logging in or register

ajax

modal

== Installation ==

1. Download the release ZIP or build it with karavi/karavi.scripts.command/publish-plugin-zip.ps1
1. Upload KaraviLoginSms.zip from Plugins → Add New → Upload Plugin, or upload the ‘KaraviLoginSms’ folder to the /wp-content/plugins/ directory
1. Activate it through the ‘Plugins’ menu in WordPress
1. use  [idehweb_lwp] shortcode in your posts and pages where you need user to be logged in
1. use  [idehweb_lwp_metas nicename="false" username="false" phone_number="true" email="false"] where you want to show logged in users metas. for example you can use this shortcode in user's profile page. you can show phone number, email, username and nicename.
1. for sending otp sms, you need credit. you can buy credit inside plugin and use our default gateway, or you can use your custom gateways. some gateways have been added.

== Changelog ==

= 1.3.12 =
- Completed the Persian (fa_IR) translation for every plugin string and regenerated all .po, .mo, and .pot files.
- Moved hardcoded Persian/English texts (SMSBan default SMS text, [idehweb_lwp_metas] output, terms default, settings-page JS messages, Firebase recaptcha message) into the translation system so they follow the WordPress language.

= 1.3.11 =
- Added a Send test SMS popup to the SMSBan settings row: enter the recipient number and text, press send, and see the raw provider response or error.

= 1.3.10 =
- Rebranded as Karavi Login SMS (folder/slug KaraviLoginSms, bootstrap KaraviLoginSms.php, text domain karavi-login-sms) with Karavi icon and logo.
- Removed the legacy idehweb/Crisp online-support chat widget and its "Enable online support" setting from the admin page.
- Removed the old idehweb "Buy PRO version" promotional card from the settings page.
- Settings page now shows a Karavi quick-guide card where the promo image was, and settings fields use a responsive 3-column/1-column card layout with full-width rows for long fields.
- PHP 7.4 compatibility and asset cache-busting with plugin version.
- Real SMS sending through the SMSBan gateway and the configurable Custom API (GET/POST, JSON headers/body, placeholders, response handling).
- Security hardening: AJAX nonce checks, manage_options checks for admin actions, settings/input sanitization, and password-update transient tokens.
- WordPress install ZIP packaging with version consistency checks.

= 1.3.9=
add your custom gateways yourself

= 1.3.7=
security bug: delete.php file deleted
add sanitize to inputs
change user experience of admin part
change form bugs
better and faster support added!

= 1.3.6=
code sending twice problem solved

= 1.3.5=
add users registered date sortable
remove bugs

= 1.3.4 =
remove bugs for number less than 11 digits
add support for ajax template

= 1.3.3 =
fix class name sticky > lw-sticky

= 1.3.2 =
add documentations in readme

= 1.3.1 =
fix bugs

= 1.3.0 =
add timer for sending sms again
fix bugs of email: code entered wrong
add text localization, ability to change text of labels, fields, errors and...

= 1.2.23 =
remove default option idehweb_use_custom_gateway

= 1.2.22 =
enable option of only login and not register users for network and multi site
add turkish language

= 1.2.21 =
enable option of only login and not register users

= 1.2.20 =
fix bugs of saving styles

= 1.2.19 =
remove firebase jQuery bug
remove support option
add change style settings page

= 1.2.18 =
add Woocommerce form auto change
set Firebase to default

= 1.2.17 =
remove bugs

= 1.2.16 =
remove smsbharti gateway :-( :-x :-|

= 1.2.15 =
remove raygansms gateway

= 1.2.14 =
fix bug of user id in js

= 1.2.13 =
fix bug of auth for normal method
remove some comments

= 1.2.12 =
update mshastra and fix bugs
add firebase for sending OTP sms (10,000 otp free sms)
add firebase config docs

= 1.2.11 =
updating and supporting pt_BR language

= 1.2.10 =
add mshastra sms gateway for Arabian users
updating and supporting Arabic language

= 1.2.09 =
fix bugs of smsbharti gateway, not reading sender id
remove default gateway if custom gateway is activated


= 1.2.08 =
fix bugs of smsbharti gateway

= 1.2.07 =
add missed file

= 1.2.06 =
fix bug style of admin
added smsbharti gateway for Indian users
one file missed, this version will crush your site, do not install!


= 1.2.05 =
fix bugs

= 1.2.04 =
add raygansms.com gateway
fix bugs ;) (require classes)

= 1.2.03 =
update zenziva gateway configs
update infobip gateway configs


= 1.2.02 =
fix bug "The REST API route definition is missing the required permission_callback argument"
add new shortcode [idehweb_lwp_metas nicename="false" username="false" phone_number="true" email="false"]
use phone number as username and nicename
remove configuring... loader
add custom gateways => Twilio , Zenziva , Infobip
add default country code


= 1.2.01 =
remove www from domain
remove "domain:" word
remove action change

= 1.2.0 =
add Woocommerce billing_phone phone number update support
remove admin authentication with phone number
add admin authentication with domain name

= 1.1.22 =
update languages
add German / Deutsch language

= 1.1.21 =
add default nickname


= 1.1.20 =
optimize style
optimize admin


= 1.1.17 =
you can set default username

= 1.1.16 =
remove error  Trying to access array offset on value of type bool on line 78

= 1.1.15 =
search input for countries in admin
update frontend performance

= 1.1.14 =
optimize style
add language to header

= 1.1.13 =
change server
increase server stability

= 1.1.12 =
remove 0 from first of phone number

= 1.1.11 =
update readme

= 1.1.10 =
add en_GB language
add ar language

= 1.1.09 =
text domain updated

= 1.1.07 =
update readme installation part2

= 1.1.06 =
update readme installation part

= 1.1.05 =
better support

= 1.1.04 =
country code optimize

= 1.1.03 =
chat and support updated

= 1.1.01 =
languages updated

= 1.1.01 =
add tutorial and guid

= 1.1.0 =
enable sticky position style


= 1.0.9 =
stable version

= 1.0.8 =
login with password
add more countries 

= 1.0.1 =
login with email
add persian translation
add redirect link

= 1.0 =
Initial release

