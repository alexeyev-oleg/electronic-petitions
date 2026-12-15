# G.E.S.H.E.R. — Interface Glossary

The single list of words the interface uses in Russian, English, Hebrew and Arabic.
Copy for every client (public site, staff portal, resident app, inspector app) follows it.
The automated jargon scanner (`tests/content/glossary.json`) is built from the "Never in the
interface" section.

> **Hebrew and Arabic wording is machine-produced.** It must be reviewed by native speakers
> before the pilot. Reviewers: change the wording here first, then in the apps.

## Voice

- Plain words a resident understands without training. No developer terms.
- Address the reader politely and directly (RU «вы», HE plural forms, AR formal).
- Buttons are verbs: «Подписать», «Отправить», not «ОК».
- One idea per sentence. Explain what happens next, not how the system works.
- No Latin words inside Russian, Hebrew or Arabic text, except the names in
  "Names kept as is".
- Everything about the demo lives in one labelled place per client
  (site notice bar, portal settings «Демо-данные», app section «Демо-режим»).

## Names kept as is

G.E.S.H.E.R. (always left-to-right, never translated) · Google Play · App Store · Android ·
iOS · WhatsApp · Telegram · Email · QR · GPS · FAQ · PDF · Word · Excel

Language names are always written in their own script: English · Русский · עברית · العربية

## Core terms

| Concept | RU | EN | HE | AR |
|---|---|---|---|---|
| Initiative (formerly "petition") | инициатива | initiative | יוזמה | مبادرة |
| Sign an initiative (action) | подписать | sign | לחתום | التوقيع |
| Signatures (count) | подписи | signatures | חתימות | توقيعات |
| Complaint | жалоба | complaint | תלונה | شكوى |
| Violation report | сообщение о нарушении | violation report | דיווח על הפרה | بلاغ عن مخالفة |
| Municipality | мэрия | municipality | העירייה | البلدية |
| City staff member | сотрудник мэрии | city staff member | עובד/ת עירייה | موظف البلدية |
| Staff portal | портал сотрудников | staff portal | פורטל עובדים | بوابة الموظفين |
| Inspector | инспектор | inspector | פקח/ית | مفتش |
| Official response | ответ мэрии | official response | תגובת העירייה | رد البلدية |
| Notifications | уведомления | notifications | התראות | الإشعارات |
| Get the app | скачать приложение | get the app | הורדת האפליקציה | تنزيل التطبيق |

## Identity and sign-in

| Concept | RU | EN | HE | AR |
|---|---|---|---|---|
| Verification code (was "OTP") | код подтверждения | verification code | קוד אימות | رمز التحقق |
| Verify phone number | подтвердить телефон | verify phone number | אימות מספר טלפון | تأكيد رقم الهاتف |
| Identity check (was "KYC") | проверка личности | identity check | אימות זהות | التحقق من الهوية |
| Verified account (was "secure session") | подтверждённый аккаунт | verified account | חשבון מאומת | حساب موثّق |
| Sign in | войти | sign in | כניסה | تسجيل الدخول |
| Create account | создать аккаунт | create account | יצירת חשבון | إنشاء حساب |

## Demo

| Concept | RU | EN | HE | AR |
|---|---|---|---|---|
| Demo version (was "mock beta") | демонстрационная версия | demo version | גרסת הדגמה | نسخة تجريبية |
| Demo data | демо-данные | demo data | נתוני הדגמה | بيانات تجريبية |
| Demo mode (app section) | демо-режим | demo mode | מצב הדגמה | الوضع التجريبي |
| Save demo data to a file (was "export snapshot") | сохранить демо-данные в файл | save demo data to a file | שמירת נתוני ההדגמה לקובץ | حفظ البيانات التجريبية في ملف |
| Load demo data from a file (was "import snapshot") | загрузить демо-данные из файла | load demo data from a file | טעינת נתוני הדגמה מקובץ | تحميل البيانات التجريبية من ملف |
| Show a test notification (was "simulate push") | показать тестовое уведомление | show a test notification | הצגת התראת בדיקה | عرض إشعار تجريبي |
| Pilot participants | участники пилота | pilot participants | משתתפי הפיילוט | المشاركون في التجربة |

## Statuses

One label per status key, shared by initiatives, complaints and reports, so the wording is
gender-neutral (RU neuter «решено», HE/AR impersonal forms).

| Status key | RU | EN | HE | AR |
|---|---|---|---|---|
| `draft` | Черновик | Draft | טיוטה | مسودة |
| `moderation_review` | На проверке | Under review | בבדיקה | قيد المراجعة |
| `published` | Опубликовано | Published | פורסם | منشور |
| `municipal_review` | Рассмотрение | Municipal review | בבחינת העירייה | قيد نظر البلدية |
| `implemented` | Реализовано | Implemented | יושם | تم التنفيذ |
| `rejected` | Отклонено | Rejected | נדחה | مرفوض |
| `triage` | Принято | Received | התקבל | تم الاستلام |
| `in_progress` | В работе | In progress | בטיפול | قيد المعالجة |
| `resolved` | Решено | Resolved | טופל | تمت المعالجة |
| `review_required` | Нужна проверка | Needs review | דורש בדיקה | يتطلب مراجعة |
| `dispatch_task` | Назначен выезд | Field visit scheduled | נקבע ביקור בשטח | تم تحديد زيارة ميدانية |
| `field_in_progress` | Инспектор на месте | Inspector on site | פקח בשטח | المفتش في الموقع |
| `validated` | Нарушение подтверждено | Violation confirmed | ההפרה אושרה | تم تأكيد المخالفة |
| `merged`, `merged_with_existing_case` | Объединено с другим сообщением | Merged with another report | אוחד עם דיווח אחר | دُمج مع بلاغ آخر |
| `invalid` | Не подтвердилось | Not confirmed | לא אושר | لم يتم التأكيد |
| `validated_warning` | Вынесено предупреждение | Warning issued | ניתנה אזהרה | تم توجيه إنذار |
| `validated_fine` | Выписан штраф | Fine issued | ניתן קנס | تم فرض غرامة |
| `validated_no_action` | Закрыто без мер | Closed, no action | נסגר ללא צעדים | أُغلق دون إجراء |

Identity check statuses (resident app):

| Status key | RU | EN | HE | AR |
|---|---|---|---|---|
| `not_started` | Не начато | Not started | לא התחיל | لم يبدأ |
| `pending` | На проверке | Under review | בבדיקה | قيد المراجعة |
| `manual_review` | Проверяет сотрудник | Staff review | בבדיקת עובד | يراجعه موظف |
| `approved` | Подтверждено | Verified | אומת | تم التحقق |
| `rejected` | Отклонено | Rejected | נדחה | مرفوض |

The demo build corner ribbon reads Демо / Demo / הדגמה / تجريبي.

Report reliability values: `standard` — Обычная / Standard / רגילה / عادية;
`low_geo_confidence` — Место не подтверждено / Location not confirmed / המיקום לא אומת / الموقع غير مؤكد.

## Inspector work

| Concept | RU | EN | HE | AR |
|---|---|---|---|---|
| Incoming reports queue (was "triage queue") | новые сообщения | new reports | דיווחים חדשים | بلاغات جديدة |
| Field visits (was "dispatch") | выезды | field visits | ביקורים בשטח | زيارات ميدانية |
| Start a field visit | начать выезд | start field visit | התחלת ביקור בשטח | بدء الزيارة الميدانية |
| Report reliability (was "trust score") | надёжность сообщения | report reliability | אמינות הדיווח | موثوقية البلاغ |
| Location mismatch (was "geo mismatch") | место съёмки не совпадает с адресом | photo location doesn't match the address | מיקום הצילום לא תואם לכתובת | موقع التصوير لا يطابق العنوان |
| Coordinates | координаты | coordinates | קואורדינטות | الإحداثيات |
| Badge number | номер жетона | badge number | מספר תג | رقم الشارة |

## Dates and numbers

- Dates are numeric: RU and HE `12.05.2024`, EN and AR `12/05/2024`; Arabic uses Latin digits.
  No relative dates («3 дня назад»).
- Signature counts read "N of M": RU «128 из 500 подписей», EN "128 of 500 signatures",
  HE «128 מתוך 500 חתימות», AR «128 من 500 توقيع». Compact counters (attachments «2 / 5»,
  characters) keep the slash.
- Numbers, versions, phone numbers and IDs stay left-to-right inside Hebrew and Arabic text.

## Never in the interface

Developer words. The jargon scanner fails on any of them outside the allowed demo zones.

- Any language: mock, seed, beta, backend, KYC, OTP, snapshot, scaffold, stub, JSON, FCM,
  deep link, sensitive, secure, triage, dispatch, enforcement, SLA, APK, W1, W2, W3
- Russian: мок, бета, бэкенд, сид, снимок, стаб, заглушка, сессия, триаж
- Hebrew: בטא, מוק, סשן, טריאז׳, דיספאץ׳, בקאנד, סנאפשוט. Words with the stem מוקד (מוקד, מוקדן/ית: the city service centre and its staff) are allowed; the scanner skips a match that starts at that stem (`substringExceptions` in `tests/content/glossary.json`).
- Arabic: بيتا, موك, باكند, باك إند
- Russian, Hebrew and Arabic text: any Latin word not in "Names kept as is".

Not counted as interface words: email addresses (demo logins such as `moderator@gesher.mock`
stay as they are — they are credentials, not copy), numbers, versions and IDs (badge numbers
like `MOD-101`), and keyboard key names shown in `<kbd>` (j, k, Enter, Esc).
