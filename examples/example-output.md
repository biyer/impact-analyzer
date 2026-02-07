## Impact Analysis Report: src/auth/middleware.ts

**Generated**: 2026-02-07T10:30:00Z
**Analyzed by**: impact-analyzer skill
**Risk Level**: HIGH (3/4)

---

### 1. Change Summary
The `authenticateRequest` middleware function in `src/auth/middleware.ts` is being modified to add JWT token refresh logic. This function is the primary authentication gate for all protected API endpoints. Changes to its signature or behavior affect every authenticated route in the application.

### 2. Direct Dependents (12 files)
| File | Relationship | Risk |
|------|-------------|------|
| `src/routes/users.ts` | Imports `authenticateRequest` as route middleware | Medium |
| `src/routes/orders.ts` | Imports `authenticateRequest` as route middleware | Medium |
| `src/routes/products.ts` | Imports `authenticateRequest` as route middleware | Medium |
| `src/routes/admin.ts` | Imports `authenticateRequest` and `requireAdmin` | High |
| `src/routes/webhooks.ts` | Imports `authenticateRequest` with bypass flag | High |
| `src/routes/index.ts` | Barrel re-export of auth middleware | Low |
| `src/middleware/index.ts` | Barrel re-export | Low |
| `src/utils/test-helpers.ts` | Mocks `authenticateRequest` for testing | Medium |
| `src/graphql/context.ts` | Uses `authenticateRequest` to build GQL context | High |
| `src/websocket/auth.ts` | Adapts `authenticateRequest` for WebSocket connections | High |
| `src/cron/auth-cleanup.ts` | References token validation logic | Low |
| `docs/api/authentication.md` | Documents the middleware behavior | Low |

### 3. Transitive Impact Chain
```
src/auth/middleware.ts
  -> src/routes/users.ts (imports authenticateRequest)
    -> src/routes/index.ts (re-exports)
      -> src/app.ts (mounts all routes)
  -> src/routes/orders.ts (imports authenticateRequest)
    -> src/services/order-service.ts (called by route handler)
      -> src/routes/orders.test.ts (tests order service)
  -> src/graphql/context.ts (builds auth context)
    -> src/graphql/resolvers/user-resolver.ts (uses context.user)
      -> src/graphql/resolvers/user-resolver.test.ts
    -> src/graphql/resolvers/order-resolver.ts (uses context.user)
  -> src/websocket/auth.ts (adapts for WS)
    -> src/websocket/handlers/chat.ts (requires auth)
    -> src/websocket/handlers/notifications.ts (requires auth)
  -> src/routes/admin.ts (imports authenticateRequest + requireAdmin)
    -> src/routes/admin.test.ts (tests admin routes)
```

### 4. Affected Tests

#### Directly Affected (5)
- `src/auth/middleware.test.ts` — Unit tests for `authenticateRequest` (32 test cases)
- `src/utils/test-helpers.test.ts` — Tests the mock implementation
- `src/routes/admin.test.ts` — Tests admin auth flow with `authenticateRequest`
- `src/graphql/context.test.ts` — Tests GraphQL auth context creation
- `src/websocket/auth.test.ts` — Tests WebSocket auth adaptation

#### Indirectly Affected (8)
- `src/routes/users.test.ts` — Integration tests use auth middleware
- `src/routes/orders.test.ts` — Integration tests use auth middleware
- `src/routes/products.test.ts` — Integration tests use auth middleware
- `src/graphql/resolvers/user-resolver.test.ts` — Uses mocked auth context
- `src/graphql/resolvers/order-resolver.test.ts` — Uses mocked auth context
- `src/websocket/handlers/chat.test.ts` — Tests authenticated WS connections
- `src/websocket/handlers/notifications.test.ts` — Tests authenticated WS connections
- `tests/e2e/auth-flow.test.ts` — End-to-end authentication tests

#### Recommended Test Command
```bash
npx jest --testPathPattern="(auth|middleware|context|admin|websocket)" --coverage
```

### 5. API Surface Changes
**All authenticated endpoints are potentially affected.** The middleware change alters request handling for:

- **REST API**: 23 endpoints across 5 route files use `authenticateRequest`
- **GraphQL API**: All authenticated queries/mutations flow through `graphql/context.ts`
- **WebSocket**: All authenticated WS connections flow through `websocket/auth.ts`

**Breaking change risk**: If the token refresh adds new headers or changes the `req.user` shape, all downstream handlers need verification.

**OpenAPI spec**: `docs/openapi.yaml` documents auth headers — verify it matches new behavior.

### 6. Configuration & Infrastructure
- `JWT_SECRET` and `JWT_REFRESH_SECRET` env vars — new `JWT_REFRESH_SECRET` may be required
- `docker-compose.yml` — May need new env var added
- `.env.example` — Should document the new variable
- `src/config/auth.ts` — Token expiry configuration may need updating
- **Redis**: If refresh tokens are stored in Redis, check connection config

### 7. Database Impact
- No direct schema changes detected
- **However**: If refresh tokens are stored in a database table, a new migration may be needed for the `refresh_tokens` table
- Check `src/models/token.ts` for any ORM model changes

### 8. Risk Assessment
| Factor | Score | Details |
|--------|-------|---------|
| Blast radius | 3 | 12 direct dependents, 20+ transitive files affected |
| API breakage | 3 | All authenticated endpoints affected, new header behavior |
| Test coverage | 2 | 72% coverage on auth middleware, some integration gaps |
| Data risk | 2 | New refresh token storage may be needed |
| Reversibility | 2 | Can revert commit, but tokens issued with new logic may need invalidation |
| **Overall** | **3** | **HIGH — Thorough review and staged rollout recommended** |

### 9. Recommended Actions
- [ ] **Review token refresh logic** for edge cases (expired refresh tokens, concurrent requests)
- [ ] **Update `req.user` TypeScript interface** if the user object shape changes
- [ ] **Add `JWT_REFRESH_SECRET`** to `.env.example`, `docker-compose.yml`, and deployment configs
- [ ] **Update OpenAPI spec** (`docs/openapi.yaml`) with new auth headers
- [ ] **Run full test suite**: `npx jest --testPathPattern="(auth|middleware|context|admin|websocket)" --coverage`
- [ ] **Run E2E tests**: `npx playwright test tests/e2e/auth-flow.test.ts`
- [ ] **Update test mocks** in `src/utils/test-helpers.ts` to include refresh token behavior
- [ ] **Notify frontend team** — they may need to handle new refresh token headers
- [ ] **Staged rollout**: Deploy behind feature flag, monitor auth error rates
- [ ] **Update docs**: `docs/api/authentication.md`

### 10. Dependency Graph
```mermaid
graph TD
  middleware["src/auth/middleware.ts"]
  users["src/routes/users.ts"] --> middleware
  orders["src/routes/orders.ts"] --> middleware
  products["src/routes/products.ts"] --> middleware
  admin["src/routes/admin.ts"] --> middleware
  webhooks["src/routes/webhooks.ts"] --> middleware
  gqlctx["src/graphql/context.ts"] --> middleware
  wsauth["src/websocket/auth.ts"] --> middleware
  testhelp["src/utils/test-helpers.ts"] --> middleware
  cron["src/cron/auth-cleanup.ts"] --> middleware

  userres["src/graphql/resolvers/user-resolver.ts"] --> gqlctx
  orderres["src/graphql/resolvers/order-resolver.ts"] --> gqlctx
  chat["src/websocket/handlers/chat.ts"] --> wsauth
  notif["src/websocket/handlers/notifications.ts"] --> wsauth
  app["src/app.ts"] --> users
  app --> orders
  app --> products
  app --> admin

  style middleware fill:#ff6b6b,stroke:#333,color:#fff
  style admin fill:#ffa94d,stroke:#333
  style gqlctx fill:#ffa94d,stroke:#333
  style wsauth fill:#ffa94d,stroke:#333
```
