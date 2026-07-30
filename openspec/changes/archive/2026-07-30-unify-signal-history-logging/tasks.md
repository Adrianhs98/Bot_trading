# Tasks

## 1. Setup and Import
- [x] Import `logger` in `backend/services/signalHistory.js` <!-- id: 1.1 -->
- [x] Remove the local `log` helper function from `backend/services/signalHistory.js` <!-- id: 1.2 -->

## 2. Refactor Log Calls
- [x] Replace `log('INFO', ...)` calls with `logger.logInfo(...)` <!-- id: 2.1 -->
- [x] Replace `log('WARN', ...)` calls with `logger.logWarning(...)` <!-- id: 2.2 -->

## 3. Verification
- [x] Run existing backend test suite to ensure zero syntax or import errors <!-- id: 3.1 -->
