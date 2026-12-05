#!/usr/bin/env bash
# Deploy skill/ to the Alexa-hosted skill's development stage.
# skill/ is tracked by this repo; .skill-git/ is the separate git dir that pushes to Amazon's CodeCommit repo.
# Run outside the Claude sandbox (ask/git credentials live in ~/.ask).
set -euo pipefail
cd "$(dirname "$0")/.."
G=(git --git-dir=.skill-git --work-tree=skill)
SKILL_ID=$(python3 -c "import json;print(json.load(open('skill/.ask/ask-states.json'))['profiles']['default']['skillId'])")

"${G[@]}" add -A
if ! "${G[@]}" diff --cached --quiet; then
  "${G[@]}" commit -qm "Deploy from main repo $(git rev-parse --short HEAD)"
fi
(cd skill && git --git-dir=../.skill-git --work-tree=. push origin master)

# The hosted build only builds en-US; upload every other locale's model.
for f in skill/skill-package/interactionModels/custom/*.json; do
  loc=$(basename "$f" .json)
  [ "$loc" = en-US ] && continue
  ask smapi set-interaction-model -s "$SKILL_ID" -l "$loc" --interaction-model "file:$f" 2>&1 | grep -v "trust settings" | grep -v "^\[Warn\]" || true
done
echo "Deployed. Status: ask smapi get-skill-status -s $SKILL_ID"
