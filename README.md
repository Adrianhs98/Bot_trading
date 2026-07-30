# Trading Signals Bot

Bot de senales para trading de opciones binarias con arquitectura de doble canal: un motor tecnico que emite senales en tiempo real y un motor de IA que genera pronosticos cortos para M1/M5 y M15 sin bloquear el flujo principal.

El bot tecnico confirma con indicadores cerrados; la IA actua como guia contextual, no como reemplazo del analisis tecnico.

---

## Caracteristicas

- Senales tecnicas en tiempo real por WebSocket
- Pronosticos IA por horizonte: `M1/M5` (corto plazo) y `M15` (contexto macro)
- Fallback automatico entre proveedores IA: Gemini -> Groq -> OpenRouter -> Ollama
- Redis como capa rapida de contexto y cache
- PostgreSQL para historial y respaldo
- Frontend tipo chat premium (estilo WhatsApp, dark mode, glassmorphism)
- Soporte para multiples pares via variable de entorno, con cadencias escalonadas y limite global de IA
- Suite de pruebas automatizadas (`14/14` aprobadas)

---

## Stack

| Capa | Tecnologia |
|---|---|
| Backend | Node.js / Express / WebSocket (`ws`) |
| Frontend | React 19 / Vite / Vanilla CSS |
| Base de datos | PostgreSQL 15 |
| Cache | Redis 7 |
| Datos de mercado | TwelveData API |
| IA | Gemini / Groq / OpenRouter / Ollama |

---

## Arquitectura

~~~text
TwelveData API -> signalEngine -> Redis/PostgreSQL -> WebSocket -> Frontend
TwelveData API -> forecastEngine -> IA providers -> WebSocket -> Frontend
~~~

### Canal 1 - Senales tecnicas

`backend/signalEngine.js`

- Analiza velas cerradas de `1m`, `5m` y `15m`
- Ejecuta la logica VIP de indicadores
- Guarda senales en PostgreSQL y en Redis (`signals:recent`)
- Emite por WebSocket sin depender de la IA

### Canal 2 - Pronostico IA

`backend/forecastEngine.js`

- `marketContext.js` resume momentum, buffers y soporte/resistencia por temporalidad
- `forecastPolicy.js` evalua la respuesta del modelo:
  - Acepta reversas si el momentum cerrado las respalda
  - Devuelve `MIXED` cuando `M1` y `M5` chocan
  - Recorta confianza si la senal viene debil o desalineada
- `signalHistory.js` separa la lista viva Redis del historial de respaldo en PostgreSQL
- Para `M15`, usa PostgreSQL si Redis no tiene contexto suficiente

---

## Estructura del proyecto

```
.
++-- backend/
+|   ++-- analysis/
+|   +|   ++-- marketContext.js      # Contexto compacto del mercado
+|   +|   ++-- forecastPolicy.js     # Politica de evaluacion de respuesta IA
+|   +|   +++-- gemini.js
+|   ++-- cache/
+|   ++-- config/
+|   ++-- db/
+|   ++-- indicators/
+|   +|   +++-- vip-script.js         # Logica tecnica principal (no modificar)
+|   ++-- services/
+|   +|   +++-- signalHistory.js      # Gestion de fuentes de historial
+|   ++-- ws/
+|   ++-- signalEngine.js
+|   ++-- forecastEngine.js
+|   +++-- index.js
++-- frontend/
+|   ++-- src/
+|   +|   ++-- components/
+|   +|   ++-- hooks/
+|   +|   +|   +++-- useWebSocket.js
+|   +|   +++-- App.jsx
+|   +++-- vite.config.js
++-- docker-compose.yml
+++-- .env.example
```

---

## Instalacion

### Requisitos previos

- Node.js 18+
- Docker (para Redis y PostgreSQL) o instancias propias
- Al menos una llave de proveedor IA para los pronosticos

### 1. Instalar dependencias

```bash
cd backend && npm install
cd ../frontend && npm install
```

### 2. Levantar Redis y PostgreSQL

```bash
docker compose up -d
```

### 3. Configurar variables de entorno

Copia `.env.example` como `backend/.env` y completa los valores:

```bash
cp .env.example backend/.env
```

| Variable | Descripcion |
|---|---|
| `PAIRS` | Pares separados por coma (ej. `AUD/CAD,EUR/USD`) |
| `PORT` | Puerto del backend (default `3005`) |
| `POLL_INTERVAL_MS` | Intervalo del ciclo tecnico en ms |
| PAIR | Par principal de compatibilidad |
| FORECAST_SHORT_INTERVALS_MIN | Cadencias M1/M5 por posicion en PAIRS (default 5,7,9) |
| FORECAST_M15_INTERVALS_MIN | Cadencias M15 por posicion en PAIRS (default 15,17,19) |
| AI_MAX_CALLS_PER_MINUTE | Limite global de intentos a proveedores IA (default 6) |
| `REDIS_HOST` / `REDIS_PORT` | Redis local |
| `UPSTASH_REDIS_REST_URL` / `UPSTASH_REDIS_REST_TOKEN` | Redis en la nube (alternativa) |
| `DATABASE_URL` | Conexion PostgreSQL completa |
| `PG_HOST` / `PG_PORT` / `PG_USER` / `PG_PASSWORD` / `PG_DATABASE` | PostgreSQL individual |
| `TWELVEDATA_API_KEY_1` / `TWELVEDATA_API_KEY_2` | Llaves de TwelveData |
| `GEMINI_API_KEY` | Gemini |
| `GROQ_API_KEY` / `GROQ_MODEL` | Groq |
| `OPENROUTER_API_KEY` / `OPENROUTER_MODEL` | OpenRouter |
| `OLLAMA_HOST` | Ollama local |

### 4. Iniciar

```bash
# Terminal 1
cd backend && npm start

# Terminal 2
cd frontend && npm run dev
```

Frontend disponible en `http://localhost:5173`.

> Si vas a correr en local, verifica que las URLs en `frontend/src/hooks/useWebSocket.js` apunten a `localhost` y no a un servidor remoto.

---

## Pruebas

```bash
cd backend && npm test
```

La suite valida limpieza de datos, normalizacion de pronosticos, coherencia de momentum y comportamiento del script VIP.

---

## Notas

- El bot tecnico y la IA estan desacoplados: una falla de pronostico no interrumpe las senales.
- Si no hay proveedor IA configurado, el motor tecnico sigue funcionando.
- El script VIP (`backend/indicators/vip-script.js`) no debe modificarse; cualquier nuevo indicador va en modulo separado.

---

## Aviso

Este proyecto es una herramienta de apoyo y no una garantia de resultado. Las senales y pronosticos deben usarse con criterio propio y gestion de riesgo adecuada.



## Proteccion contra limites de TwelveData

El cliente de mercado evita rafagas que pueden activar el limite de las cuentas gratuitas:

- Comparte solicitudes iguales que ya estan en curso.
- Serializa las consultas con un intervalo minimo configurable.
- Rota las claves disponibles cuando TwelveData devuelve 429.
- Activa un cooldown para no repetir solicitudes durante la ventana de limite.
- Usa cache stale temporal cuando existe una respuesta previa valida.

Variables recomendadas:

| Variable | Valor recomendado | Funcion |
|---|---:|---|
| TWELVEDATA_REQUESTS_PER_MINUTE | 8 | Limite local conservador |
| TWELVEDATA_MIN_INTERVAL_MS | 7500 | Separacion minima entre consultas |
| TWELVEDATA_RATE_LIMIT_COOLDOWN_MS | 60000 | Espera despues de un 429 |
| TWELVEDATA_STALE_TTL_SECONDS | 3600 | Retencion del ultimo contexto valido |

El contador local es solo una proteccion del proceso; el limite real depende del plan y del estado de cada clave en TwelveData.

---