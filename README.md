# Flutter ERP / Business Analytics Dashboard

```
Flutter App  →  REST API / JSON  →  Node.js + Express  →  SQL Queries  →  SQL Database
```

## What's in here

- **`backend/`** — Express + JWT REST API. Currently serves realistic
  **dummy data** (in-memory, ~90 days of orders across 2 branches) so the
  full stack runs end-to-end today. See `backend/README.md` for setup and
  test login credentials.
- **`flutter_app/`** — Material 3 mobile app (Riverpod state management,
  go_router, fl_chart). Talks only to the backend's REST API — never touches
  SQL directly. See `flutter_app/README.md` for setup.

## Quick start

```bash
# Terminal 1 - backend
cd backend
npm install
npm run dev

# Terminal 2 - Flutter app
cd flutter_app
flutter pub get
flutter run
```

Log in with `userA@example.com` / `Password123!` (see `backend/README.md`
for the full list of test users and roles).

## What's built so far (Phases 1–4 from the original plan)

- ✅ Project setup, folder structure (both sides)
- ✅ Authentication: login, JWT, secure token storage, session restore,
  logout, 401 → auto-logout
- ✅ Authorization: backend enforces branch-scoped data access server-side
  (never trusts a client-supplied user/branch ID)
- ✅ Dashboard: stat cards, 30-day sales trend chart, recent orders, top
  products, pull-to-refresh, background polling (45s default, pauses when
  app is backgrounded)
- ✅ Orders, Customers, Products screens: search, filters, pagination /
  infinite scroll, loading/error/empty states throughout
- ✅ Profile screen with logout

## Still open (Phases 5–8)

- **Real database.** Everything above runs on dummy data. Send the SQL
  schema/dump and I'll rewire `backend/src/repositories/*.js` to run real
  queries — the API contract the Flutter app depends on won't need to change.
- **Fine-grained permissions** beyond admin-vs-branch-manager, if your real
  roles need more granularity.
- **WebSockets** for real-time updates instead of polling (architecture is
  already set up so this is a swap, not a rewrite — see
  `dashboardControllerProvider` in the Flutter app).
- **Change password** endpoint + screen wiring.
- **Production hardening**: refresh tokens, structured logging, rate-limit
  tuning, release build signing, CI.

## A note on how this was built

I couldn't run `flutter pub get` / `flutter analyze` in this environment
(no Flutter SDK installed here), so the Flutter side hasn't been compiled or
analyzed yet — only hand-reviewed. The **backend was fully installed and
smoke-tested** here (login → JWT → branch-scoped dashboard data →
pagination → 401 rejection, all verified against a live running server).
Run `flutter pub get` first thing on your machine to catch anything that
needs adjusting for your exact Flutter SDK version.
