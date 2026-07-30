---
title: Design for Unifying Logging in signalHistory.js
---

## Proposed Changes

### Centralized Logging Integration in `signalHistory.js`

We will modify `backend/services/signalHistory.js` to import the unified logger from `backend/logger.js`.

#### Rationale
- Standardizes log patterns across services.
- Leverages the logging configuration, colors, and file writing properties defined in `logger.js`.

#### File Changes
- **Modify** `backend/services/signalHistory.js`:
  - Require the logger module: `const logger = require('../logger');`
  - Remove the inline `log(level, message)` helper function.
  - Update all `log` calls to use the correct `logger` method depending on the log level:
    - `log('INFO', ...)` -> `logger.logInfo(...)`
    - `log('WARN', ...)` -> `logger.logWarning(...)`

## Decisions
- **Keep string formatting intact**: The existing log messages inside `signalHistory.js` are clear and structured. We will preserve their exact format but route them through `logger.logInfo` or `logger.logWarning`.
- **Maintain local tests**: The standard backend test suite must pass without regression. Since `signalHistory.js` does not have dedicated unit tests, we'll verify it manually or run existing integration tests to ensure no execution errors are introduced.
