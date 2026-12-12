# Notifications

## What Notifications Are For
The `Notifications` screen shows important updates such as:
- petition status changes
- complaint updates
- enforcement report updates

## What You Can Do in This Stage
In the current stage, you can:
- open `Notifications`
- review notification items
- mark items as read by opening them

## Push Notifications (Beta Scaffold)
Push is prepared but not fully connected yet:
- enabling push in Settings generates a **mock device token**
- no real FCM/APNs delivery until backend integration
- the toggle validates UX and future wiring

## Where to Find It
1. Tap `Home` in the bottom menu.
2. Tap the bell in the top corner of `Home` (left in Hebrew and Arabic) for in-app messages. A number on the bell shows how many are unread; without unread ones the bell has no number.
3. Tap `Profile` in the bottom menu → the gear (`Settings`) → notification preferences for push toggle and mock token status.

## Opening an Item
Tapping an item with a link opens the initiative, complaint or violation report **on top of** the screen you came from. `Back` returns there: to `Notifications` when you came from the full list, to `Profile` when you came from the latest items in the profile.

## What a Row Looks Like
The `Notifications` screen and the latest items in the profile use the same row:
- at the start, the icon of its kind: a ballot for an initiative, a warning sign for a complaint, a police badge for a violation report or a field visit, a bell when it has no link
- the title, the text (only on the `Notifications` screen; the profile preview shows the title and the date) and the date
- a small dot while it is unread; opening the item removes it
- a chevron at the end when the item leads somewhere (it points along the reading direction: right in English and Russian, left in Hebrew and Arabic) because the jump stays inside the app

There is no envelope icon. Titles and texts are laid out in the direction of their own content, so an English sentence stays left to right in a Hebrew interface.

## Beta Notes
- Notification list data may come from mock sources.
- Created items persist on the device between app restarts in mock mode.
- Real push delivery requires backend + Firebase/APNs setup.

## What Will Change Later
In later stages, notifications will be extended with:
- backend-connected notification events
- real push notifications with deep links
- operator-generated status updates from the municipality
