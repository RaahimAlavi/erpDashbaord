# ERP Dashboard — Backend

Express + JWT REST API. Currently running on an **in-memory dummy dataset**
(`src/repositories/dummyData.js`) so the whole stack works end-to-end before
the real SQL schema is available.

## Setup

```bash
cd backend
npm install
cp .env.example .env   # already done for you in this delivery
npm run dev             # nodemon, restarts on change
# or
npm start
```

Server runs at `http://localhost:4000`. Health check: `GET /health`.

## Test users (password for all: `Password123!`)

| Email | Role | Branch | Notes |
|---|---|---|---|
| admin@example.com | admin | all | Sees data across both branches |
| userA@example.com | manager | Karachi (1) | Only sees branch 1 data |
| userB@example.com | manager | Lahore (2) | Only sees branch 2 data |

Try it:

```bash
curl -X POST http://localhost:4000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"userA@example.com","password":"Password123!"}'

# copy the token from the response, then:
curl http://localhost:4000/api/v1/dashboard/summary \
  -H "Authorization: Bearer <token>"
```

## Switching to the real database

1. Send the SQL schema/dump — table names, columns, relationships.
2. Set `USE_DUMMY_DATA=false` in `.env` and fill in `DATABASE_*` vars.
3. Update `src/config/database.js` if the engine isn't MySQL (swap `mysql2`
   for `pg`/`mssql`/etc — nothing else needs to change).
4. Rewrite the query bodies inside `src/repositories/*.js` to run real SQL.
   The function signatures (`findUserByEmail`, `getSummary`, `findOrders`,
   etc.) are what the rest of the app depends on — keep them the same and
   nothing above the repository layer needs to change.

## Project layout

```
src/
├── config/database.js       # DB pool (inactive while USE_DUMMY_DATA=true)
├── middleware/               # auth, authorization, validation, errors
├── controllers/               # thin HTTP layer
├── services/                  # business logic (branch scoping, date calcs)
├── repositories/              # data access — dummy now, real SQL later
├── routes/
└── app.js
server.js                      # entrypoint
```

## Known placeholders to revisit once schema is known

- **Profit** is currently a flat 30% of sales (`dashboardRepository.js`) —
  replace with whatever real profit calculation/column the DB has.
- **Refresh tokens** aren't implemented — access tokens just expire
  (`JWT_EXPIRES_IN`, default 1h) and the user re-logs in. Easy to add later.
- **Change password** endpoint isn't built yet (Flutter Profile screen has a
  placeholder for it) — needs the real `users` table shape first.
