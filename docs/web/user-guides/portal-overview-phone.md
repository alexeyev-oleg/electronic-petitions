# Overview, lists, cards and the phone view (Admin Web, stage 6.5)

The portal looks the same in four languages (he, ar, en, ru); the words below are the Russian ones.

## Overview (first page)

Every role opens **Обзор** after signing in. It is the first item of the menu.

- **Welcome banner**: the demo note and a «Скрыть» link. The choice is remembered for this staff member in this browser (`localStorage`, key `gesher_staff_banner_hidden_<staff id>`); other staff members still see the banner. Clearing site data brings it back.
- **Очереди**: one tile per queue, only for the sections the role may open. A tile is a link to its list with the filter already chosen. **The number on a tile is the number of rows of that list under that filter**: the tile, the filter chip and the table are counted by one function (`countListRows` in `js/ui.js`).

  | Tile | Opens |
  |------|-------|
  | Инициатив на проверке / Черновиков | Инициативы, filter «На проверке» / «Черновики» |
  | Новых жалоб / Жалоб в работе | Жалобы, filter «Принятые» / «В работе» |
  | Новых сообщений о нарушениях | Нарушения, filter «Принятые» |
  | Ждут выезда | Нарушения, filter «Назначен выезд» |
  | Ждут проверки адреса | Нарушения, filter «Нужна проверка» |

- **Последние действия**: the 5 newest records of the action log for the sections of the role. Shown only to the role that reads the log (the administrator, `RECENT_ACTIONS_ROLES` in `js/dashboard.js`); other roles see no such block.

## What each filter shows

A filter shows the records whose status is in its list; the status names are those of `docs/content/glossary.md` (rows 76–93). The numbers on the tiles and on the chips follow the same lists. Fixed on 18.12.2026 (stage 7.3b.3c) as the intended behaviour; `tests/e2e-web/specs/portal-counts-seed.spec.ts` counts the demo data by exactly these lists.

| Section | Filter | Statuses |
|---------|--------|----------|
| every list | Все | every record of the list, in any status |
| Инициативы | Черновики | `draft` |
| Инициативы | На проверке | `moderation_review` |
| Инициативы | Опубликованные | `published` |
| Инициативы | Рассмотрение | `municipal_review` |
| Инициативы | Реализованные | `implemented` |
| Инициативы | Отклонённые | `rejected` |
| Жалобы | Принятые | `triage` |
| Жалобы | В работе | `in_progress` |
| Жалобы | Решённые | `resolved` |
| Нарушения | Принятые | `triage` |
| Нарушения | Нужна проверка | `review_required` |
| Нарушения | Назначен выезд | `dispatch_task` only. `field_in_progress` is not in it: the inspector is already on site, nobody waits for a visit any more. The tile «Ждут выезда» is the same list |
| Нарушения | Закрытые | the final statuses, listed one by one: `validated`, `validated_warning`, `validated_fine`, `validated_no_action`, `invalid`, `merged`, `merged_with_existing_case` (glossary rows 88–93) |

A record in `field_in_progress` is therefore in «Все» only. The names of the filters are the ones on the screen; older texts called them «На модерации», «Триаж», «Проверка гео» and «В поле» (corrected 18.12.2026).

## Lists (Инициативы, Жалобы, Нарушения)

A list page has a title with a subtitle, the filter chips and the table. Each chip shows its number (rows under that filter). The address holds the section and the filter (`dashboard.html#enforcement/review_required`), so the back button, a bookmark and a tile link work. The menu has no numbers: a menu item opens the filter «Все».

On a phone the table becomes cards: title, a line of details (address or category, reliability or department, date), the status chip and the number. The whole card is one link.

## Cards

- **Печать** is on all three cards (initiative, complaint, violation). The printout drops the menu, the top bars, the back link and all buttons.
- **К списку …** above the title leads back to the list of the card's section.
- **Фото (N)** appears in a complaint or a violation card only when the demo data has a photo for it (`c1`, `e1`). Click a photo to open it full size in a new tab. Every photo has a text description in the language of the page.
- **Открыть на карте** stands next to the address when the item has coordinates (not for `e2`). It opens Google Maps in a new tab; the coordinates are sent to Google when the staff member clicks (see `docs/web/before-real-launch.md`).

## Phone view (up to 960 px wide)

- A dark top bar shows the logo, the page title and the **☰** button; the sidebar is gone.
- **☰** opens a panel (from the right in Hebrew and Arabic, from the left in English and Russian) with the sections, the name and role, the language switch and «Выйти». Keyboard: Enter or Space opens it, focus moves inside and stays there (Tab goes round), Esc or ✕ closes it and focus goes back to ☰. The page behind does not scroll while the panel is open.
- On a card the action buttons are full width, one under another.
