---
title: History Logging
capability: history-logging
---

## Feature: Unified Signal History Logging

**Scenario: A cache hit occurs for recent signals in Redis**
* Given the `signalHistory` service is requested to fetch recent signals
* And the signals exist in the Redis live list
* When the service retrieves the signals
* Then the system logs the Redis hit using the centralized logger's `logInfo` method with the prefix `[SignalHistory]`

**Scenario: A cache miss occurs and signals are fetched from PostgreSQL**
* Given the `signalHistory` service is requested to fetch signals
* And the signals are not found in the Redis cache
* When the service retrieves the signals from PostgreSQL
* Then the system logs the cache miss and the subsequent database load using the centralized logger's `logInfo` method with the prefix `[SignalHistory]`

**Scenario: An error occurs while fetching signals**
* Given the `signalHistory` service experiences an exception during fetch (e.g., database connection failure)
* When the error is caught
* Then the system logs the error using the centralized logger's `logWarning` method with the prefix `[SignalHistory]`
* And an empty array is returned
