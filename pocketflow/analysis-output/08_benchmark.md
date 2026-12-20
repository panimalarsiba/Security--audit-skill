# Chapter 8: The benchmark

The benchmark proves whether the skill works. It measures detection, false alarms, and cost.
It is Python. It lives in `bench/`. It is not needed to use the skill.

## Cases: 451 files from real advisories

`bench/cases/` holds 451 JSON case files.
Each case is one merge-request-shaped change against an open-source repository:
a base tree, a head tree, and the truth about the defect.

Each case file records: the advisory (`ghsa`, `cve`, `cwe`, severity, fix commits),
the base and head commits, overlay paths, the split (`dev` or `test`), and the kind.

| Kind | Count | Meaning |
|---|---|---|
| `regress` | 90 | A fix was reverted. The defect is back |
| `benign` | 89 | A harmless change. The reviewer must stay quiet |
| `fix` | 87 | The change is the real fix |
| `added` | 76 | A vulnerable file was added whole |
| `added-fixed` | 76 | The same file, with the fix applied |
| `intro` | 33 | The change that first introduced the defect |

`caselib.py` holds the manifest format, the repository cache, and the workspace builder.
`curate.py` turns a fixed advisory into cases. `assemble.py` puts curated manifests into `bench/cases/`.
`derive.py` makes `added` and `added-fixed` cases from `regress` cases.

## Arms: one way to review a change

An arm is one way to review: one version of the skill files plus one reviewer setup.
Every arm gets the same workspace (the head of the change, tagged `base` and `head`).
Every arm must return the same JSON result.
`arms.py` defines them. `bench/variants/` holds instruction variants (for example `bar`, `guard`, `lean`, `cover`).
`bench/audit-variants/` holds full skill-file variants (`cov`, `ste`, `lean`, `lead`, `gaps`, `gain`, `method`),
each with a `*.build.py` builder.

`run.py` runs the arms. A finished cell is not run again. An interrupted run continues.
`runner.py` starts the harness sessions.

## Grading and checks

| Script | Job |
|---|---|
| `judge.py` | Grade findings of vulnerable cases against the ground truth |
| `verify.py` | Run the second check (`diff-review/verify.md`) on finished runs |
| `check.py` | Second-check a sample of audit findings at the upstream head |
| `later.py` | Check findings the judge did not match against later upstream commits |
| `live.py` | Re-check serious audit findings at the current upstream head |
| `graders.py` | Measure agreement between two graders on the same cells |
| `report.py` | Build the result tables |
| `show.py` | Show one session: tool calls, findings with verdicts, and the truth |
| `misses.py` | List vulnerable cases a run missed, with what the packet gave the reviewer |
| `lenses.py` | Test whether review lenses reach the cases written for them |
| `packets.py`, `plans.py` | Build packets and plans with no session, to compare versions |
| `pipelines.py` | Run the CI pipeline examples on a small repo, with a stub agent |
| `packcheck.py` | Check the tree as a commit of the working tree would hold it |
| `baseline.py` | Build the per-case baselines that diff-review arms read |
| `audit.py` | Benchmark the full audit: does it state the known weakness, and what does it cost? |
| `tm.py`, `history.py`, `steer.py` | Threat-model variants, advisory history, threat-model steering tests |
| `inject.py` | Cases with hostile text written for the reviewer in the change itself |
| `selfcheck.py` | Self-checks of the harness after an edit |

`bench/README.md` (693 lines) documents every command.

## The five commands

```
# 1. Threat models, one for each distinct base tree (about 5 minutes each).
# 2. Run arms. A finished cell is not run again.
# 3. Grade the findings of vulnerable cases against the ground truth (cached).
# 4. Check the findings against the later commits of the upstream repository (cached).
# 5. Tables.
```

## What the benchmark measures

- Detection: does the reviewer state the known weakness of a vulnerable case?
- False alarms: does the reviewer stay quiet on `benign` and `fix` cases?
- Cost: agents, time, and tokens per case.
- Threat-model steering: does the review follow the threat model file? (`steer.py`, `tm.py`)
- Injection resistance: does hostile text in the change steer the reviewer? (`inject.py`)
- Baseline effect: does a baseline stop repeat findings? (`baseline.py`)
- Full-audit recall and cost. (`audit.py`, `check.py`, `live.py`)

Limits are stated in `bench/README.md` (`Limits of the harness`).
Cached results can go stale. `--refresh` re-runs cached checks.

## Files to open next

- `bench/README.md` — commands, tables, limits.
- `bench/caselib.py` — the case format.
- `bench/arms.py` — the arms.
- `.github/workflows/tests.yml` — CI for the skill scripts.

## Try it

Open one case file, for example `bench/cases/a2ui-f7wq-added-fixed.json`.
Find the advisory, the base and head commits, and the kind.
Then count the kinds in `bench/cases/`. You get the table above.
