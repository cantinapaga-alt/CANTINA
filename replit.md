# Cantina Virtual

A school cafeteria management web app for Brazilian schools with three user roles: cafeteria attendant (tia), parent/guardian (responsável), and student (aluno).

## Run & Operate

- `pnpm --filter @workspace/api-server run dev` — run the API server (port 5000)
- `pnpm --filter @workspace/cantina run dev` — run the frontend
- `pnpm run typecheck` — full typecheck across all packages
- `pnpm run build` — typecheck + build all packages
- `pnpm --filter @workspace/api-spec run codegen` — regenerate API hooks and Zod schemas from the OpenAPI spec
- `pnpm --filter @workspace/db run push` — push DB schema changes (dev only)
- Required env: `DATABASE_URL` — Postgres connection string, `SESSION_SECRET` — session signing secret

## Stack

- pnpm workspaces, Node.js 24, TypeScript 5.9
- Frontend: React + Vite + shadcn/ui + Tailwind + wouter + TanStack Query
- API: Express 5 + express-session (cookie-based auth)
- DB: PostgreSQL + Drizzle ORM
- Validation: Zod (`zod/v4`), `drizzle-zod`
- API codegen: Orval (from OpenAPI spec)
- Build: esbuild (CJS bundle)

## Where things live

- `lib/api-spec/openapi.yaml` — API contract (source of truth)
- `lib/db/src/schema/` — DB tables: users, menu_items, orders, student_balances, transactions
- `artifacts/api-server/src/routes/` — Route handlers: auth, menu, orders, balance, cantina
- `artifacts/cantina/src/pages/` — Frontend pages: login, cantina, responsavel, aluno
- `artifacts/cantina/src/components/layout.tsx` — Shared nav/header layout

## Architecture decisions

- Session-based auth with express-session and HTTP-only cookies
- Role-based routing: login redirects to /cantina, /responsavel, or /aluno based on role
- Student balance stored in separate `student_balances` table (tied to user id)
- PIX recharge is simulated (generates a fake PIX code, confirms immediately)
- Orders store items as JSONB for flexible order line items without a junction table

## Product

- **Tia da Cantina**: dashboard with revenue summary, pending kitchen queue, menu management
- **Responsável (parent)**: view child's balance, recharge via PIX simulation, transaction history
- **Aluno (student)**: view balance, browse menu, add to cart, place order, order history

## Demo credentials

| Role       | Username | Password |
|------------|----------|----------|
| Cantina    | tia      | 123      |
| Responsável| pai      | 456      |
| Aluno      | aluno    | 789      |

## User preferences

_Populate as you build — explicit user instructions worth remembering across sessions._

## Gotchas

- `customFetch` has `credentials: "include"` to send session cookies
- After changes to `lib/*`, run `pnpm run typecheck:libs` before leaf package checks
- Sessions are stored in memory (not persisted across server restarts in dev)

## Pointers

- See the `pnpm-workspace` skill for workspace structure, TypeScript setup, and package details
