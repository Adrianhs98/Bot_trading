---
title: Unit Test Suite for signalHistory.js
---

## Summary
Create a comprehensive unit testing suite for `backend/services/signalHistory.js` using Node.js's native `node:test` framework. This will ensure that cache retrieval, database fallback, and cache invalidation mechanics function correctly without needing manual verification.

## Motivation
- The `signalHistory.js` service is a critical path for serving trading signals, prioritizing Redis cache (live list and static cache) before querying PostgreSQL.
- Currently, there are no automated tests guarding its logic.
- We need to confidently refactor or extend this service in the future, knowing that caching priority and fallback queries behave exactly as expected.

## Capabilities
- `history-service-testing`: The testing suite validates Redis cache hits, PostgreSQL fallback logic, and cache invalidation inside `signalHistory.js`.

## Constraints
- **Framework**: Must use the native `node:test` module and `node:assert/strict`.
- **Mocking**: Redis and PostgreSQL clients must be mocked so the tests can run without actual database connections.
- **Zero source changes**: This change should only add `backend/test/signalHistory.test.js` without altering `backend/services/signalHistory.js`.
