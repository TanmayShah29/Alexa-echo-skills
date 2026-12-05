# Alexa project

Custom Echo Dot (5th gen, Indian account) project. Usage still being decided.

## Layout
- `web/` — Next.js 16 app on Vercel (team "Tanmay's projects"). Cache Components is on: no `dynamic`/`revalidate` route exports; call `await connection()` for per-request handlers.
- `skill/` — Alexa-hosted custom skill "hello tanmay" (skill id in `skill/.ask/ask-states.json`). It is its own git repo (ignored by the root repo); `git push` inside `skill/` deploys to the development stage.

## Gotchas
- The Echo uses locale **en-IN**. The hosted build only builds en-US, so after changing `skill/skill-package/interactionModels/custom/en-IN.json` also run:
  `ask smapi set-interaction-model -s <skill-id> -l en-IN --interaction-model file:skill-package/interactionModels/custom/en-IN.json`
- `ask` commands must run outside the sandbox (they write `~/.ask`).
- `next build` must not fetch Google Fonts (sandbox blocks it); keep fonts local/system.

## Checks
`.claude/check.sh` (typecheck, lint, vitest in `web/`). Deployed health: `GET /api/health` returns `{status:"ok", deployment}`.
