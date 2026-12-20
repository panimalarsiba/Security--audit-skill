#!/bin/bash
# Runs the "Try it" command of each chapter of SecurityAuditSkill_PocketFlow_Tutorial.pdf
# one by one. Output goes to ~/Downloads/security-audit-pocketflow-output.
set -uo pipefail

REPO="$HOME/src/security-audit-skill"
SKILL="$REPO/skills/security-audit"
OUT="$HOME/Downloads/security-audit-pocketflow-output"
DEMO="/tmp/sa-demo"
SYM="/tmp/sa-sym"
mkdir -p "$OUT"

command -v node >/dev/null || { echo "Node.js 18+ is required"; exit 1; }
command -v git  >/dev/null || { echo "git is required"; exit 1; }

if [ ! -d "$REPO/.git" ]; then
  git clone https://github.com/cloudflare/security-audit-skill.git "$REPO"
fi

echo "### CH1: Start here - install and first audit"
SKILLS="$HOME/.config/opencode/skills"
mkdir -p "$SKILLS"
rm -rf "${SKILLS:?}/security-audit"
cp -rL "$REPO/skills/security-audit" "$SKILLS/security-audit"
ls "$SKILLS/security-audit/SKILL.md" && echo "skill installed"

echo "### CH2: Choose the workflow - advise.cjs"
node "$SKILL/advise.cjs" --repo "$REPO" > "$OUT/ch2-advise-audit.txt" 2>&1
echo "advise audit exit=$?"
node "$SKILL/advise.cjs" --repo "$REPO" --request change > "$OUT/ch2-advise-change.txt" 2>&1
echo "advise change exit=$?"
echo "--- audit plan ---"; head -20 "$OUT/ch2-advise-audit.txt"
echo "--- change plan ---"; head -12 "$OUT/ch2-advise-change.txt"

echo "### Make a small demo repo for CH3, CH4, CH6, CH7"
rm -rf "$DEMO" "$SYM"; mkdir -p "$DEMO/src"
git -C "$DEMO" init -q
git -C "$DEMO" config user.email demo@example.com
git -C "$DEMO" config user.name demo
printf '%s\n' "const express = require('express');" "const app = express();" "app.get('/user', (req, res) => { res.send('hello ' + req.query.name); });" "module.exports = app;" > "$DEMO/src/app.js"
printf '%s\n' "function checkToken(req) { return req.headers.authorization === 'secret'; }" "module.exports = { checkToken };" > "$DEMO/src/auth.js"
printf '%s\n' "# Demo app" > "$DEMO/README.md"
git -C "$DEMO" add -A && git -C "$DEMO" commit -qm init

echo "### CH3: Unit review - plan-units.cjs"
rm -rf "$OUT/units"
node "$SKILL/unit-review/plan-units.cjs" --repo "$DEMO" --out "$OUT/units" > "$OUT/ch3-plan-units.txt" 2>&1
echo "plan-units exit=$?"; cat "$OUT/ch3-plan-units.txt"; ls "$OUT/units/packets"
P=$(ls "$OUT/units/packets"/*.md | head -1)
echo "--- packet sections ---"; grep -n -E '^## |^### ' "$P" | head -20

echo "### CH4: Diff review - build-packet.cjs on one change"
printf '%s\n' "function checkToken(req) { return true; }" "module.exports = { checkToken };" > "$DEMO/src/auth.js"
git -C "$DEMO" add -A && git -C "$DEMO" commit -qm "change auth"
node "$SKILL/diff-review/build-packet.cjs" --repo "$DEMO" --base HEAD~1 --head HEAD \
  --out "$OUT/ch4-packet.md" --meta "$OUT/ch4-meta.json" > "$OUT/ch4-build.txt" 2>&1
echo "build-packet exit=$?"; cat "$OUT/ch4-build.txt"
grep -n -E '^## (Attack classes|Threat model|Diff)' "$OUT/ch4-packet.md"

echo "### CH5: Attack classes - read sections"
grep -n -i "Absent and uneven controls" "$SKILL/ATTACK-CLASSES.md" | head -3
grep -n -E '^## ' "$SKILL/WEB-PROTOCOL-AND-AUTH.md" | head -4

echo "### CH6: Validators - tracked symlink stops advise.cjs (exit 11)"
mkdir -p "$SYM"; git -C "$SYM" init -q
git -C "$SYM" config user.email demo@example.com
git -C "$SYM" config user.name demo
printf '%s\n' "secret outside" > /tmp/outside-secret.txt
ln -s /tmp/outside-secret.txt "$SYM/leak.txt"
printf '%s\n' "console.log('hi')" > "$SYM/app.js"
git -C "$SYM" add -A && git -C "$SYM" commit -qm init
node "$SKILL/advise.cjs" --repo "$SYM" > "$OUT/ch6-advise-stop.txt" 2>&1
echo "advise exit=$? (expected 11)"; cat "$OUT/ch6-advise-stop.txt"
node "$SKILL/advise.cjs" --repo "$SYM" --skip-symlinks > "$OUT/ch6-advise-skip.txt" 2>&1
echo "advise --skip-symlinks exit=$?"; head -3 "$OUT/ch6-advise-skip.txt"

echo "### CH7: Six-phase audit - plan units only"
node "$SKILL/unit-review/plan-units.cjs" --repo "$DEMO" --out "$OUT/ch7-units" > "$OUT/ch7-plan.txt" 2>&1
echo "plan-units exit=$?"; cat "$OUT/ch7-plan.txt"
echo "Full six-phase audit needs a coding agent and a sandbox. Use the OpenCode agent."

echo "### CH8: Benchmark - count case kinds"
python3 - "$REPO/bench/cases" <<'PY'
import json, glob, collections, sys, os
c = collections.Counter()
for f in glob.glob(os.path.join(sys.argv[1], '*.json')):
    c[json.load(open(f)).get('kind', '?')] += 1
print(dict(c), 'total', sum(c.values()))
p = os.path.join(sys.argv[1], 'a2ui-f7wq-added-fixed.json')
if os.path.exists(p):
    d = json.load(open(p))
    print('example:', d.get('id'), d.get('kind'), d.get('advisory', {}).get('severity'))
PY

echo "Done. Outputs are in $OUT"
