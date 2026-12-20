# Chapter 1: Start here — install and first audit

This project is not an app you run. It is a skill folder you give to a coding agent.
The agent reads the instructions in the skill. The agent then audits a target repository for you.

## What you need

- A coding agent with sub-agents: OpenCode, Claude Code, Codex, or Pi / oh-my-pi.
- Node.js 18 or later. The scripts use Node built-ins only. They need no other packages.
- git.

Python is not needed to use the skill. Python is used only in `bench/` for the benchmark (Chapter 8).

## Install in four steps

1. Clone this repo.

```
git clone https://github.com/cloudflare/security-audit-skill.git ~/src/security-audit-skill
```

2. Copy the skill folder `skills/security-audit/` into the skills directory of your harness.
Copy the files. Do not link to the clone. A skill that changes during an audit mixes two versions.

| Harness | Skills directory |
|---|---|
| OpenCode | `~/.config/opencode/skills/` |
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.codex/skills/` |
| Antigravity (`agy`) | `~/.gemini/config/skills/` |
| Pi / oh-my-pi (`omp`) | `~/.omp/agent/skills/` |

```
SKILLS=~/.config/opencode/skills
mkdir -p "$SKILLS"
rm -rf "${SKILLS:?}/security-audit" && cp -rL ~/src/security-audit-skill/skills/security-audit "$SKILLS/security-audit"
ls "$SKILLS/security-audit/SKILL.md"   # check: the harness reads this file
```

3. Start a new agent session outside the target repository.
An agent that starts inside the target loads the target's own agent instructions and settings.
4. Ask for the audit. Give the path of the repository you want to check.

```
security audit this codebase
```

## Run it in a container

Run the agent in a disposable container or VM. The skill reads code you may not trust.
An agent can run commands as you. A container reduces the risk. A VM is stronger.
A container is not a hard boundary. It shares the host kernel.

`containers/` holds a small Docker or Podman setup:

```
docker build -f containers/Dockerfile -t security-audit --build-arg HARNESS_NPM=opencode-ai .
containers/run.sh ~/src/target ~/audits/target -- opencode
```

`run.sh` mounts the target repository read-only at `/audit/repo`.
It mounts one output directory read-write at `/audit/out`.
The session starts in an empty home directory, outside the repository.
Each start copies the skill, read-only, into the skills directory of each harness.
The image holds Node 22, git, and the skill in `/opt/security-audit`. It holds no credentials.
It sets `SECURITY_AUDIT_CONTAINER=1`, so `advise.cjs` does not warn that it runs on the host.

`run.sh` refuses a repository or output directory that is, or holds, your home directory.
It drops all Linux capabilities. It allows network access only to your model provider, if you set that up.
See `containers/README.md` for the full list.

## What to expect

The agent picks the workflow. The agent tells you the plan, the agent count, the time, and the cost.
The agent asks before it starts agents. The agent asks before it sends public package names to an advisory database.
The agent asks before it fetches dependency source. Your code goes only to the model provider of your harness.

- A full audit of a medium repository takes about 1 to 2.5 hours and costs $17 to $51 at effort `medium`.
- A small one takes 20 to 40 minutes.
- Findings are strong leads from reading code. The default audit runs no code. Confirm findings before you act.
- Two runs find different defects. For important code, run the audit twice and merge both runs.

## Files to open next

- `README.md` — the full user and agent guide. Start here.
- `containers/README.md` — build and run the container.
- `skills/security-audit/SKILL.md` — the skill instructions the agent loads.

## Try it

Copy the skill into one harness. Start a new session. Ask the agent which skills it has.
`security-audit` must be in the list.
