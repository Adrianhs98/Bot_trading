---
title: History Service Testing Specs
capability: history-service-testing
---

## Feature: Signal History Unit Testing Suite

**Scenario: Get recent signals returns signals from Redis live list**
* Given the Redis client contains trading signals in the recent list key `signals:recent`
* When `getRecentSignals` is invoked
* Then the Redis client's `lRange` method is called with key `signals:recent`
* And the returned array contains the parsed signals up to the requested limit
* And PostgreSQL is not queried

**Scenario: Get recent signals falls back to Postgres when Redis live list is empty but cache has data**
* Given the Redis client's `lRange` returns an empty array
* And the static cache key for the pair contains signals
* When `getRecentSignals` is invoked
* Then the static cache key is fetched
* And the returned array contains the signals from the cache
* And PostgreSQL is not queried

**Scenario: Get recent signals queries PostgreSQL when Redis cache misses**
* Given both Redis live list and static cache are empty
* When `getRecentSignals` is invoked
* Then a query is run against PostgreSQL to fetch signals
* And the loaded signals are saved to the Redis cache
* And the returned array contains the database rows

**Scenario: Cache invalidation deletes the correct key**
* Given the Redis cache contains history data
* When `invalidateCache` is called for a specific pair
* Then the Redis client deletes the cache key corresponding to that pair
