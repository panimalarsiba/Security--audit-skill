# Chapter 2: Choose the workflow

The skill has four modes. The agent chooses from your request and from the code.
`SKILL.md` (`Choose a workflow`) gives the rules. `advise.cjs` prints the steps and the estimate for a full audit.

## The four modes

| Mode | Use | Agents | Output |
|---|---|---|---|
| Guidance | A security question or a focused review | None required | An answer. No audit files |
| Threat-model draft | Ask for a threat model file | One read-only pass | One draft `THREAT-MODEL.md` |
| Diff review | Review one change: diff, branch, pull request, merge request | One reviewer | SARIF or a merge request comment, pipeline status |
| Unit review | The default full audit of a codebase or a part of one | One reviewer per unit, in parallel | `FINAL-REPORT.md`, `final.json`, `findings.json`, SARIF, `baseline.json` |
| Six-phase audit | A deeper audit with sandbox reproduction and a coverage ledger | 120 to 150 agents, 6 to 9 hours | `REPORT.md`, `FINDINGS-DETAIL.md`, `NEEDS-VALIDATION.md`, `findings.json`, `coverage-ledger.json` |

Diff review and unit review are one pair. They share the reviewer rules, the finding contract, and the threat model.
Unit review reads the code that exists.
Diff review reads each change against the baseline that unit review wrote.

## How the agent decides

1. The request is one change: diff review.
2. The request is a security question or a focused review: guidance mode.
3. The request is a full audit: unit review, then the second check, then the cross-unit pass.
4. The owners need reproduced findings, a coverage ledger, or the six-phase files: six-phase audit.
5. If the request could mean guidance or a full audit, the agent asks one focused question first.

Loading the skill does not authorize a full audit. Guidance mode creates no files.

## advise.cjs: ask before you spend

Run `advise.cjs` before a full audit:

```
node "$SKILL_DIR/advise.cjs" --repo <checkout>
```

It reads the repository only. It runs no code of the repository. It fetches nothing.
It runs the unit planner into a temporary directory.
It prints the steps to run, the estimate of agents and hours, and the warnings.
It prints the questions to ask the user. Show that output to the user with the plan.

Options: `--request audit|change|deep`, `--scope <path>`, `--exclude <path>`, `--json`.
`--request deep` means the owners need reproduced findings or the six-phase files.

`advise.cjs` also detects signals in the code.
It reports lockfiles (for the dependency check), stored access states (for the lifecycle pass),
many routes (for the entry-point pass), and git history (for the history lens).
Each signal adds a step to the plan.

## Which setup to use

| When | Run | Cost |
|---|---|---|
| Each merge request or pull request | Diff review, with the baseline of the last audit | 1 agent |
| Each push to the default branch, or each night | Incremental audit: unit review with `--baseline` and `--stale-only` | About 13% of units, 16 to 20% of tokens |
| Before a release, after a large feature, or each week | Full audit | Measured below |
| High-stakes code | Full audit with a second unit pass, or two full audits merged with `--also` | Up to 2 times a full audit |
| One part of the repository | Full audit with `--scope` | In proportion to the scope |

Measured full audits at effort `medium`: about $17 and 1 to 1.7 hours for 47 units;
about $20 and 2 hours for 65 units; about $31 and 2.6 hours for 56 units with much session code;
225 agents, about $51 and 2.5 hours for 183 units.

Start with a full audit. It writes the baseline that diff review and the incremental audit use.
Keep the report and the baseline private. They list defects that are not fixed yet.

## Files to open next

- `skills/security-audit/SKILL.md` — `Choose a workflow` and `Operating modes`.
- `skills/security-audit/advise.cjs` — the planner script. `advise.test.cjs` tests it.
- `skills/security-audit/DELEGATION.md` — how to start sub-agents in each harness.

## Try it

Run `advise.cjs` on this repo itself. Read the steps it prints.
Then run it with `--request change`. Compare the two plans.
