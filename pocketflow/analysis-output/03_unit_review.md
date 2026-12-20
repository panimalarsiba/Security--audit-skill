# Chapter 3: Unit review — the default full audit

Unit review audits a repository, or a part of one, as a set of small reviews.
A script divides the files into units. One read-only reviewer reads each unit completely.
A second script merges the results into one report and one baseline.
The reviewer executes no code.

## The pipeline

```
plan-units.cjs → one reviewer per unit → merge-units.cjs → baseline + findings
                                                        → second check (verify.md)
                                                        → cross-unit pass
                                                        → later passes advise.cjs listed
                                                        → final-report.cjs → FINAL-REPORT.md
```

## Step by step

1. Copy the skill. Use one copy of the whole skill directory for every step.
Do not mix files of two versions. When the skill directory is a link or a git tree that can change,
copy it with links resolved (`cp -rL`). `plan-units.cjs` warns about a link or uncommitted changes.
2. Advise. `node "$SKILL_DIR/advise.cjs" --repo <checkout>`. Show the user the steps, the estimate, and the questions.
3. Model and effort. Use the strongest model the budget allows, at effort `high`, for every agent.
Smaller models find much less in a unit. Effort `medium` cuts cost and time.
4. Plan, review, merge. `unit-review/plan-units.cjs` divides files into units of about 12 files.
It writes one review packet for each unit.
One agent with read-only tools reads each unit completely and returns one JSON object.
The units are independent. They run in parallel.
`unit-review/merge-units.cjs` checks each object.
It writes the report, the findings, and the baseline: the content id of each reviewed file and the findings.
5. Units not reviewed. When the merge says `INCOMPLETE`, run the reviewer again for each missing unit.
Do not report an incomplete audit as a result.
6. Second check. A fresh agent checks every finding. The checker is never the finder.
It removes false positives, fixes severity, and marks primitives.
A primitive is a real weakness that needs another defect to do harm.
`merge-units.cjs` writes the prompts for this check and puts the verdicts on the findings.
7. Cross-unit pass. `unit-review/cross-unit.cjs` gives the merged results to a few agents.
They read the whole repository. They resolve leads and open conditions.
They check the security properties that the documents of the repository state.
They group root causes. Round 2 may read repositories or dependency sources the user allows.
With `--history`, up to 3 agents look for the root cause of past security fixes in other places.
8. Later passes, in the order `advise.cjs` prints: dependency check, lifecycle pass, entry-point pass,
dependency parsers, history lens, variant search, chain step.
After each pass, run the second check on its new findings.
9. Final report. `unit-review/final-report.cjs` joins the reports of every step into `FINAL-REPORT.md`.
Run it after round 1, and again after each later pass. A session that ends early still leaves a report.
Exit status 3 means the report names gaps.

Each script prints the next step (`next:`). A step that you skip is a gap in the audit.
The report states the gap.

## The two passes inside each unit

Each reviewer makes two passes over its unit.

Pass one: from the inputs to the operations that they reach. Follow untrusted data into dangerous operations.
Pass two: from the controls that the code must have to the control that is absent,
or that one path does not apply.

## The baseline and the incremental audit

The baseline holds the content id of each reviewed file and each finding with its id.
The next unit review reads only the units whose files changed after the baseline (`--baseline --stale-only`).
A finding that is still present keeps its id. Findings of unchanged units are carried over.
In measured runs the incremental audit read about 13% of the units and used 16 to 20% of the tokens.

## The second unit pass and repeated runs

One run finds different defects than another run. One run finds roughly half of what repeated runs find in total.
The second unit pass runs inside one audit.
After the first pass, new reviewers read the third of the units that the first pass left most open, or all units.
`advise.cjs --second-pass` ranks the units. The merge takes a second `--results`.

To repeat every step, run a second full audit into another directory.
Merge both with `final-report.cjs --out <first dir> --also <second dir>`.
The merged report keeps one finding for each defect. It names the runs that found it.

## The final report

`FINAL-REPORT.md` has four sections:

1. Findings, ranked by the severity of the second check. Each finding has the attacker, the path through the code,
the missing control, the impact, a fix, and the verdict of the second check: `confirmed` or `unclear`.
A finding marked conditional holds if one fact outside the repository is true.
2. Primitives: real weaknesses that need another defect to do harm. The chain step looks for such pairs.
3. Facts for the owners: questions that only code or settings outside the repository can answer.
4. Refuted and not security, with the reason, so that you can check the checker.

The header says which steps ran, which did not, and every gap.

## Optional passes in one line each

- Lifecycle pass: for each stored state family (sessions, tokens, grants, codes), check end, expiry, races, binding, and identity change.
- Entry-point pass: map every entry point and its controls. Find the route that lacks the check of its peers.
- Variant search: for each confirmed finding of medium severity or above, find other places with the same root cause. Up to 10 findings.
- Dependency check: known defects of locked dependency versions that this code reaches. See Chapter 5 note in `UNIT-REVIEW.md`.
- Dependency parsers: parsers that handle untrusted data on a named path. Check super-linear time and missing limits.
- History lens: the root cause of a past security fix, searched in other places. Needs git history.
- Chain step: when the second checks found 2 or more primitives, look for an attack that joins them.

## Files to open next

- `skills/security-audit/UNIT-REVIEW.md` — steps, second check, incremental audit, limits.
- `skills/security-audit/unit-review/instructions.md` — the unit reviewer's rules and output contract.
- `skills/security-audit/unit-review/plan-units.cjs` and `merge-units.cjs` — the planner and the merge. Both have tests.

## Try it

Run `plan-units.cjs` on a small repo. Count the units and the packets.
Open one packet. Note the attack classes and the companion sections it holds.
