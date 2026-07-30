---
title: Design for Unit Testing Suite for signalHistory.js
---

## Proposed Changes

### Unit Tests Implementation in `backend/test/signalHistory.test.js`

We will create a new test file `backend/test/signalHistory.test.js` using Node's standard `node:test` framework.

#### Mocking Strategy
Since `signalHistory.js` imports `backend/cache/redis` and `backend/db/postgres` directly using `require`, we will monkey-patch the exported functions from these modules in our test file.
We will store references to the original functions and restore them in an `afterEach` or `after` hook to ensure other tests are not affected.

Specifically, we will mock:
- `redisCache.getClient`
- `redisCache.get`
- `redisCache.set`
- `redisCache.del`
- `db.query`

#### Scenarios to Implement
1. **Redis Live List Hit**: `redisCache.getClient` returns a mocked client where `lRange` returns list of raw signals. PostgreSQL `query` is mocked to throw if called (ensuring it's not called).
2. **Static Cache Hit (Redis Live List Empty)**: `lRange` returns `[]`. `redisCache.get` returns a list of serializable signals.
3. **Database Fallback (Cache Miss)**: `lRange` returns `[]`, `redisCache.get` returns `null`. `db.query` returns mocked db rows. `redisCache.set` is called to cache the results.
4. **Cache Invalidation**: `invalidateCache` calls `redisCache.del` with the correct cache key format.

## Decisions
- **Monkey-patching exports**: We will monkey-patch the exports of `./cache/redis` and `./db/postgres` directly in the test file since the test suite runs within the same Node process and `require` caches modules. This avoids complex mocking library dependencies or experimental flags.
