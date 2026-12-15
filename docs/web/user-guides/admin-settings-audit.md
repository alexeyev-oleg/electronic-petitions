# Admin Settings and Audit Log (Admin Web)

## Access

Sign in as `admin@gesher.mock` / `staff123` and open **Администрирование**.

## Sections

### Сотрудники

Read-only list of mock staff users from `shared/mock/seed.json`.

### Настройки

| Setting | Purpose |
|---------|---------|
| Режим обслуживания | Demo maintenance flag |
| Публичные инициативы | Gate for future public web (W2) |
| OTP для действий | Staff action confirmation |
| Подсказка mock OTP | Show `123456` in OTP dialog |
| Язык по умолчанию | Language for a staff member who has not chosen their own (עברית, العربية, English, Русский; in the demo: עברית). A personal choice made with the language switch always wins. The setting does not change status names: they follow the interface language. |

Save and dangerous actions require OTP **`123456`**.

### Language

The portal speaks Hebrew, Arabic, English and Russian (stage 6.4). The language switch is in the top bar and on the sign-in page, in this order: עברית, العربية, English, Русский. A choice applies at once, without a reload or sign-out, and is remembered in the browser (`gesher_staff_locale`, separate from the public site). Hebrew and Arabic read right to left, the whole page is mirrored. Without a personal choice the portal uses the **Язык по умолчанию** setting. Titles, descriptions and addresses of the demo data are shown in the chosen language; dates and numbers follow the language (Latin digits in Arabic).

### Audit log

Shows sensitive staff actions from:
- W1.1 petitions moderation
- W1.2 complaints operator queue
- W1.3 enforcement oversight
- W1.4 settings and system actions

Filter by entity type: initiatives, complaints, enforcement, system.

## Danger zone

- **Сбросить mock-данные** — restores petitions, complaints, enforcement, settings, and audit log from seed (session kept).
- **Очистить audit log** — removes entries; a new system entry records the clear action.

## Persistence

Settings and audit log live in `gesher_mock_data` (`localStorage`). Bump seed version or use reset to return to defaults.
