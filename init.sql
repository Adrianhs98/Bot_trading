-- =====================================================
-- Trading Signals Bot — Schema de Base de Datos
-- Compatible con el backend Node.js del proyecto
-- =====================================================

-- Velas OHLCV (M1, M5, M15)
CREATE TABLE IF NOT EXISTS candles (
  id          SERIAL PRIMARY KEY,
  pair        VARCHAR(20)   NOT NULL,
  timeframe   VARCHAR(5)    NOT NULL,
  open_time   TIMESTAMPTZ,
  open        DECIMAL(10,5),
  high        DECIMAL(10,5),
  low         DECIMAL(10,5),
  close       DECIMAL(10,5),
  created_at  TIMESTAMPTZ   DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_candles_pair_tf ON candles (pair, timeframe);
CREATE INDEX IF NOT EXISTS idx_candles_open_time ON candles (open_time DESC);

-- Valores de indicadores calculados por vela
CREATE TABLE IF NOT EXISTS indicator_values (
  id                SERIAL PRIMARY KEY,
  candle_id         INT REFERENCES candles(id) ON DELETE CASCADE,
  ma_cross          VARCHAR(10),
  support_level     DECIMAL(10,5),
  resistance_level  DECIMAL(10,5),
  fib_382           DECIMAL(10,5),
  fib_500           DECIMAL(10,5),
  fib_618           DECIMAL(10,5),
  sma30             DECIMAL(10,5),
  sma50             DECIMAL(10,5),
  created_at        TIMESTAMPTZ DEFAULT NOW()
);

-- Señales emitidas y validadas por Gemini
-- IMPORTANTE: columnas exactas que usa index.js en el INSERT
CREATE TABLE IF NOT EXISTS signals (
  id             SERIAL PRIMARY KEY,
  pair           VARCHAR(20)   NOT NULL,
  direction      VARCHAR(10)   NOT NULL,  -- 'BUY' | 'SELL'
  score          INT,                     -- Score de confluencia del motor (0-6)
  ai_score       INT,                     -- Score dado por Gemini (0-10)
  reasoning      TEXT,                    -- Razonamiento de Gemini en español
  indicator_data JSONB,                   -- Análisis completo del script VIP (JSON)
  timeframe      VARCHAR(5),              -- 'M1' | 'M5'
  created_at     TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_signals_created_at ON signals (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_signals_pair ON signals (pair);
CREATE INDEX IF NOT EXISTS idx_signals_direction ON signals (direction);
