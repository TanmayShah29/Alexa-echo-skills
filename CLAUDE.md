# Alexa project

Custom Echo Dot (5th gen, Indian account) project. Usage still being decided.

## Layout
- `web/` — Next.js 16 app on Vercel (team "Tanmay's projects"). Cache Components is on: no `dynamic`/`revalidate` route exports; call `await connection()` for per-request handlers.
- `skill/` — Alexa-hosted custom skill "hello tanmay" (id in `skill/.ask/ask-states.json`, local only). Tracked here; `.skill-git/` (ignored) is the separate git dir that pushes to Amazon. Deploy: `scripts/deploy-skill.sh` (outside the sandbox; also uploads the en-IN model).

## Gotchas
- The Echo uses locale **en-IN**. The hosted build only builds en-US, so after changing `skill/skill-package/interactionModels/custom/en-IN.json` also run:
  `ask smapi set-interaction-model -s <skill-id> -l en-IN --interaction-model file:skill-package/interactionModels/custom/en-IN.json`
- `ask` commands must run outside the sandbox (they write `~/.ask`).
- `next build` must not fetch Google Fonts (sandbox blocks it); keep fonts local/system.

## Checks
`.claude/check.sh` (typecheck, lint, vitest in `web/`). Deployed health: `GET /api/health` returns `{status:"ok", deployment}`.
