# Chapter 7: The six-phase audit

The six-phase audit is the deep workflow. It uses isolated agents for hunting, critics for coverage,
and fresh verifiers for each candidate. It can reproduce findings in a sandbox.
It costs 120 to 150 agents and 6 to 9 hours on measured targets.
Use it when the owners need reproduced findings, a coverage ledger, or independent verification of each record.
Use it with a scope: the parts with high findings or open items from a unit review.

Without a sandbox for execution, no finding can reach `confirmed` by reproduction.
Most results then stay `needs_validation`. On measured targets it found fewer known defects than unit review,
at several times the cost. Unit review is the default for a reason.

## The six phases

1. Reconnaissance: map architecture, trust boundaries, input surfaces, and prior evidence
in `architecture.md` and `coverage-ledger.json`. Prompts in `RECONNAISSANCE.md`.
2. Coverage-led hunting: assign isolated hunters from ledger units. Record their checks.
Coverage critics find gaps. Method in `HUNTING.md`.
3. Candidate validation: give every unique candidate to a fresh verifier that tries to disprove it.
4. Structured output: write `confirmed`, `needs_validation`, and `rejected` records to `findings.json`.
Validate against `report-schema.json` with `validate-findings.cjs`.
5. Independent record verification: fresh agents verify final source claims.
Material replacements receive another independent verifier.
6. Target-neutral reporting: derive `REPORT.md`, `FINDINGS-DETAIL.md`, and `NEEDS-VALIDATION.md`
from the verified records and the coverage ledger.

Rules in `VALIDATION-AND-REPORTING.md` cover phases 3 to 6.

## Write isolation

The parent agent is the only writer of shared run files:
`run-metadata.json`, `architecture.md`, `coverage-ledger.json`, `findings.json`,
`REPORT.md`, `FINDINGS-DETAIL.md`, `NEEDS-VALIDATION.md`.

Each hunter or verifier gets a unique directory under `<output-dir>/agents/<agent-id>/`.
It has separate `scratch/` and `artifacts/` folders.
The agent and every target-controlled process may write only to `scratch/`.
The `artifacts/` folder is parent-owned. The sandbox never sees it.
Trusted parent-side code promotes allowlisted files from `scratch/` to `artifacts/` after the sandbox ends.
The promotion procedure in `SKILL.md` checks each file: no links, regular file, one link count, byte limits.
It never copies recursively. It never extracts an archive into `artifacts/`.

Output directory: a new directory outside the target, default `~/security-audit-skill/<repo-name>/run-<N>`.
Inside the target only if the user selects it and version control ignores the whole directory.

## Profiles and budget

Profiles change breadth and redundancy. They never change the evidence bar.

- `quick`: coarse units, one hunter wave, one final coverage critic, one verifier per candidate.
- `standard`: the workflow as written. This is the default.
- `deep`: split units per subsystem and lifecycle mode, critic waves to a clean pass,
separate verifiers for candidate validation and final verification.

A scoped run seeds units only for in-scope surfaces. Everything else is `out_of_scope`, never `covered`.
A scoped or `quick` run presents itself as partial coverage.

Budget: one unit is roughly one hunter assignment. One surviving candidate is one or two verifier assignments.
The parent reserves critics and validation before hunting.
If the budget cannot fund reconnaissance and the reserves, no agent starts.
The run is recorded as `incomplete` with the reason.

## Prior runs

If prior runs exist, read every compatible `coverage-ledger.json` and `findings.json` before planning.
A prior `confirmed` record carries over only if its source and conditions are unchanged.
Changed or unresolved records become current work again.
A prior `rejected` record suppresses only the unchanged failed claim. It does not suppress coverage of its unit.

## Target text in prompts

The target can hold text addressed to the agents. This is prompt injection through the code under audit.
`prompt-parts.md` holds `DATA_RULE` and `SECRET_RULE`. The parent copies them verbatim into every agent prompt.
Other agents' text goes below an `=== AUDIT DATA ===` marker.
The parent does not copy text addressed to an AI system into `architecture.md` or the ledger.
Agent results get the same treatment.

## Universal execution safety

Run target-controlled builds, tests, processes, browsers, and fuzzers only in an OS sandbox with all four controls:

- no external network,
- an empty environment from an explicit allowlist, with scratch-local `HOME` and caches,
- a read-only target, writes only to the assigned `scratch/`,
- explicit CPU, memory, process, file-size, disk, and wall-clock limits.

If one control cannot be enforced, do not execute target code.
Report the missing capability as a `needs_validation` blocker with a safe validation plan.
Use dummy principals, fixtures, and secrets. Do not probe deployed endpoints or production data.

## Files to open next

- `skills/security-audit/SKILL.md` — setup, write isolation, profiles, budget, phases.
- `skills/security-audit/RECONNAISSANCE.md`, `HUNTING.md`, `VALIDATION-AND-REPORTING.md`.
- `skills/security-audit/validate-coverage-ledger.cjs`, `validate-findings.cjs`.

## Try it

Run a unit review on a small repo first. Take one high finding.
Ask for a six-phase audit with that scope. Read the new `coverage-ledger.json` units for it.
