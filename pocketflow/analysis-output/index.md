# security-audit-skill — PocketFlow Codebase Tutorial

Source: https://github.com/cloudflare/security-audit-skill
Commit analyzed: `8304034de403082b389a20eeef0e19ad4bc2078c` (Merge pull request #231, privacy-registries)
Size: 636 files (excluding `.git`), 89 Markdown files, 39 CommonJS scripts (`.cjs`), 38 Python files, 454 JSON files.
License: MIT. Needs: Node.js 18 or later, git, and a coding agent with sub-agents. Python is used only by the benchmark.

## What this project is

This repo is a coding-agent skill. A skill is a folder of instructions and small scripts that a coding agent loads.
You ask the agent for a security audit. The agent follows the skill and audits code for security defects.

A security defect is a real weakness that crosses a trust boundary. A trust boundary is a line between trusted code and untrusted input.
The skill does not run the code under audit by default. It reads the code.
A second, independent agent checks each finding. This stops the finder from marking its own work as correct.

Cloudflare says this skill seeded its vulnerability discovery harness.
This skill is the single-repo starting point. The harness grew into a larger system.

## How it was made (PocketFlow method)

This tutorial follows the PocketFlow Tutorial Codebase Knowledge flow:

```
FetchRepo >> IdentifyAbstractions >> AnalyzeRelationships
          >> OrderChapters >> WriteChapters >> CombineTutorial
```

Steps 1 to 4 were done by hand on the cloned repo: fetch files,
find core ideas, map the links between them, order the chapters.
Step 5 writes one chapter per core idea. Step 6 is this index.

To re-run it with a live AI model, set `GEMINI_API_KEY` (or another
provider) in the PocketFlow folder, then run:

```
python main.py --repo https://github.com/cloudflare/security-audit-skill --include "*.py" --exclude "none/*"
```

## Picture of the whole system

```mermaid
flowchart TD
    USER["You<br/>human or CI pipeline"]
    AGENT["Coding agent<br/>OpenCode, Claude Code, Codex, Pi"]
    SKILL["Skill instructions<br/>skills/security-audit/SKILL.md"]
    ADVISE["advise.cjs<br/>plan and cost estimate"]
    UNIT["Unit review<br/>plan-units → reviewers → merge-units"]
    DIFF["Diff review<br/>build-packet → one reviewer → gate.cjs"]
    SIX["Six-phase audit<br/>recon, hunt, verify, report"]
    ATTACK["Attack-class files<br/>ATTACK-CLASSES.md + 10 companion files"]
    DEPS["Dependency check<br/>deps/scan-deps.cjs → OSV"]
    BENCH["Benchmark<br/>bench/ (451 cases, arms, graders)"]
    TARGET[("Code under audit<br/>read-only")]

    USER --> AGENT
    AGENT --> SKILL
    AGENT --> ADVISE
    ADVISE --> UNIT
    AGENT --> UNIT
    AGENT --> DIFF
    AGENT --> SIX
    UNIT --> ATTACK
    DIFF --> ATTACK
    SIX --> ATTACK
    UNIT --> DEPS
    UNIT --> TARGET
    DIFF --> TARGET
    SIX --> TARGET
    BENCH --> UNIT
    BENCH --> DIFF
```

## Chapters in reading order

1. [Start here: install and first audit](01_start_here.md) — copy the skill folder, start the agent outside the target repo, run it in a container.
2. [Choose the workflow](02_choose_workflow.md) — guidance, threat-model draft, diff review, unit review, six-phase audit. `SKILL.md` and `advise.cjs`.
3. [Unit review: the default full audit](03_unit_review.md) — split files into units, one reviewer per unit, merge, second check, cross-unit pass, final report.
4. [Diff review: one change in CI](04_diff_review.md) — one packet, one reviewer, one gate. The baseline stops repeat findings.
5. [Attack classes: what to look for](05_attack_classes.md) — the core class file, ten companion files, and how packets pick only the fitting sections.
6. [Validators and safe file reading](06_validators_safe_io.md) — `validate-findings.cjs`, `validate-coverage-ledger.cjs`, `target-files.cjs`, `safe-open.cjs`, `safe-git.cjs`. Zero dependencies.
7. [The six-phase audit](07_six_phase.md) — reconnaissance, hunting, candidate validation, structured output, independent verification, reporting.
8. [The benchmark](08_benchmark.md) — 451 cases from real advisories, arms, graders, and the scripts that prove the skill works.

## The core ideas in one line each

- Instructions first, scripts second: the skill is mostly Markdown prompts (`skills/security-audit/SKILL.md`).
- One design, three workflows: unit review, diff review, and the six-phase audit share reviewer rules and the finding contract.
- Advise before you spend: `advise.cjs` reads the repo and prints the steps, agent count, time, and questions.
- Split, review, merge: `plan-units.cjs` makes units of about 12 files; `merge-units.cjs` builds one report and a baseline.
- The baseline links the audits: the next run reads only changed units; diff review does not repeat known findings.
- A second agent checks each finding: the checker is never the finder.
- Only fitting attack classes go in a packet: `attack-classes.cjs` selects sections by code signals, capped by bytes.
- Safe reading of hostile code: tracked links stop the run (exit 11) until the user chooses.
- Dependency defects count only if reachable: `deps/scan-deps.cjs` asks OSV, then an agent judges reachability.
- Proof by benchmark: `bench/` measures detection, false alarms, and cost on real advisory cases.

Read the chapters in order. Each chapter ends with files to open and a small task to try.
