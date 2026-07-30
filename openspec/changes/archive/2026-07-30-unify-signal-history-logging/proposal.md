---
title: Unify logging in signalHistory.js
---

## Summary
Replace the inline custom logger in `backend/services/signalHistory.js` with the centralized application logger `backend/logger.js` to ensure consistent formatting, routing, and console/file output across the backend services.

## Motivation
- `signalHistory.js` currently relies on an isolated `console.log`-based `log(level, message)` function.
- The centralized `logger.js` includes advanced features like color coding and file persistence (`logs/twelvedata-debug-YYYY-MM-DD.log`), which are currently being bypassed for signal history events.
- Unifying logging is a low-risk, high-value improvement that ensures a standardized debugging experience.

## Capabilities
- `history-logging`: Signal history operations output structured logs using the centralized application logger instead of raw `console.log`.

## Constraints
- **Zero logical changes**: The behavior of cache lookups, database queries, and signal parsing remains entirely unchanged.
- **Dependency**: The `logger.js` module must be properly imported in `signalHistory.js`.
