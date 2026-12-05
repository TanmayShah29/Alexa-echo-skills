# Room Intelligence — SPEC

Turn a stock Echo Dot (5th gen) into a room-sensing system: log occupancy and temperature from the Echo's built-in sensors, store them, and make them queryable by voice and on a web dashboard. Zero cost; no hardware beyond the Echo; no always-on laptop.

## Confirmed facts (2026-12-05, from the Alexa app)
- Device: "Living room Echo Dot", Gandhinagar, IST, wake word **"Computer"**, languages English/Hindi (skill locale `en-IN`).
- Routine triggers available on this Dot: **Temperature** ("above/below X") and **Occupancy** ("occupancy state changes"). Presence Detection is on.
- Alexa exposes no API to read these sensors directly. The only way out is: **sensor → Alexa Routine → an action that reaches our backend.**

## Architecture
```
Echo sensors ──► Alexa Routine ──► action ──► our endpoint ──► Postgres ──► dashboard (Vercel)
                                                                      └──► custom skill "room stats" (voice queries)
```

### Decision needed: how a routine reaches our backend
| Option | How | Cost | Risk |
|---|---|---|---|
| **A. Smart Home skill (recommended)** | Virtual switches ("RS occupied", "RS vacant", "RS temp 28+"…). Routine action = turn on switch → Alexa sends a directive to our Lambda → Lambda forwards to Vercel. | Free tier, but **needs an AWS account** (India sign-up asks for a card; ₹2 verification, refunded). Alexa-hosted skills cannot be Smart Home skills. | Low; this is the standard pattern. Adds OAuth account linking (good portfolio material). |
| B. Custom skill launched by routine | Routine action = "open room logger" skill. One skill launch per event type. | ₹0, Alexa-hosted. | Each launch may speak aloud; only one event type per skill without workarounds. Spike first. |

Phases 2+ assume **A**; if A is refused, Phase 1 spikes B and the spec is revised.

## Data model (Postgres, Vercel Marketplace free tier: Neon)
- `events(id, kind ['occupied','vacant','temp_above','temp_below'], value_c numeric null, at timestamptz default now(), source text)`
- Derived views: `sessions` (occupied→vacant pairs, duration), `temp_bands` (latest band per hour).
- Temperature arrives as **threshold crossings**, not continuous readings: routines at 22/24/26/28/30 °C above and below give a banded series.

## Phases (each: tests pass → commit "Phase N: …" → deploy → verify live)
1. **Event ingest API** — `POST /api/events` (shared-secret bearer auth), Postgres via Neon, zod validation.
   Done when: unit tests for validation/auth (one valid, one rejected for each); `curl` to prod inserts a row; unauthenticated request returns 401.
2. **Event path from Alexa** (Option A): OAuth 2.0 server on Vercel (`/oauth/authorize`, `/oauth/token`) + Smart Home Lambda (Discovery, PowerController, AcceptGrant) forwarding to `/api/events`.
   Done when: skill account-links in the Alexa app; virtual switches appear in Devices; saying "Computer, turn on RS occupied" creates a row.
3. **Routines wired**: occupancy changes + temperature bands each trigger a switch.
   Done when: walking into the room creates an `occupied` row within 2 min; leaving creates `vacant`; one temperature crossing recorded.
4. **Dashboard** at `/` — today's occupancy timeline, time-in-room per day (7 days), temperature bands chart, all in IST.
   Done when: screenshot of dashboard showing real data; page builds with no client-side secrets.
5. **Voice queries** — custom skill "room stats": "how long was I in the room today", "what's the room temperature band", "when did I last leave".
   Done when: simulator returns correct answers against seeded data; works on the Echo.
6. *(Stretch)* **Patterns & alerts** — usual arrival/leave times; anomaly ("no presence since 6 pm on a weekday") announced via notification.

## Non-goals
Continuous temperature readings, multi-room, other users, publishing to the Skills Store (possible later).

## Risks / open questions
- Routine re-firing: does a routine turn on an already-on virtual switch? Mitigation: Lambda reports switches back to OFF after each event; verify in Phase 2.
- Occupancy trigger latency and false positives (ultrasound): measure in Phase 3.
- Neon free tier limits: fine for < 10k events/month.
