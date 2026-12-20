# Security Audit Skill — Local Setup

Repo: https://github.com/cloudflare/security-audit-skill

## What is installed
- Clone: `~/src/security-audit-skill`
- Skill: `~/.config/opencode/skills/security-audit/SKILL.md`
- Harness: OpenCode (already installed on this machine)

## Run the setup again (or apply an update)
```bash
bash ~/Downloads/security-audit-localsetup.sh opencode
```
Other harnesses: `claude`, `codex`, `antigravity`, `copilot`, `omp`.

## Requirements
- Node.js 18 or later (found: v26.15.0)
- git (found: 2.53.0)
- No Docker, no env keys, no `sudo` needed for the skill install.

## How to use
Start your coding agent OUTSIDE the target repo, give it the path, then ask:
```
security audit this codebase
find security vulnerabilities in ./src
security review of this branch against main
```
The agent runs `advise.cjs` first and shows the steps and cost before it starts.

## Optional: containerized run
See `~/src/security-audit-skill/containers/README.md` for the Docker variant.

## Keep results private
Reports list unfixed defects. Do not commit them.
