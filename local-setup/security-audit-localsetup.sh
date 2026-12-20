#!/bin/bash
# Local setup for cloudflare/security-audit-skill
# Usage: bash security-audit-localsetup.sh [opencode|claude|codex|antigravity|copilot|omp]
set -euo pipefail

HARNESS="${1:-opencode}"
REPO_DIR="${HOME}/src/security-audit-skill"
REPO_URL="https://github.com/cloudflare/security-audit-skill.git"

case "$HARNESS" in
  opencode)    SKILLS="${HOME}/.config/opencode/skills" ;;
  claude)      SKILLS="${HOME}/.claude/skills" ;;
  codex)       SKILLS="${HOME}/.codex/skills" ;;
  antigravity) SKILLS="${HOME}/.gemini/config/skills" ;;
  copilot)     SKILLS="${HOME}/.copilot/skills" ;;
  omp)         SKILLS="${HOME}/.omp/agent/skills" ;;
  *) echo "Unknown harness: $HARNESS"; exit 1 ;;
esac

echo "=== Security Audit Skill Local Setup ($HARNESS) ==="

command -v git  >/dev/null || { echo "git is missing. Install git first."; exit 1; }
command -v node >/dev/null || { echo "node is missing. Install Node.js 18 or later."; exit 1; }

if [ ! -d "${REPO_DIR}/.git" ]; then
  echo "Cloning repository into ${REPO_DIR}..."
  mkdir -p "$(dirname "$REPO_DIR")"
  git clone "$REPO_URL" "$REPO_DIR"
else
  echo "Updating existing clone..."
  git -C "$REPO_DIR" pull --ff-only
fi

echo "Installing skill into ${SKILLS}/security-audit ..."
mkdir -p "$SKILLS"
rm -rf "${SKILLS:?}/security-audit"
cp -rL "${REPO_DIR}/skills/security-audit" "${SKILLS}/security-audit"

test -f "${SKILLS}/security-audit/SKILL.md" || { echo "SKILL.md not found"; exit 1; }
echo "Check OK: ${SKILLS}/security-audit/SKILL.md"

echo "Running validator tests..."
(cd "${SKILLS}/security-audit" && node --test diff-review/build-packet.test.cjs diff-review/gate.test.cjs > /tmp/security-audit-tests.log 2>&1) \
  && tail -8 /tmp/security-audit-tests.log \
  || { echo "Tests failed. See /tmp/security-audit-tests.log"; exit 1; }

echo ""
echo "Setup complete."
echo "Start your coding agent OUTSIDE the target repo and ask: \"security audit this codebase\""
