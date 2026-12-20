# Chapter 4: Diff review — one change in CI

Diff review reviews one change: a diff, a branch, a pull request, a merge request, or uncommitted work.
It is made for CI. One agent does one bounded read-only pass.
A gate script checks the result and sets the pipeline status.

## The pipeline

```
build-packet.cjs → one reviewer → gate.cjs → comment + SARIF, pipeline status
```

1. `diff-review/build-packet.cjs` builds one prompt.
The packet holds the review rules, the attack classes with the companion sections that the changed files select,
the repository's threat model, the diff, and with `--baseline` the findings the last unit review listed in the changed files.
2. One agent with read-only tools does one bounded pass and returns one JSON object.
The output must match `diff-review/review-schema.json`.
3. `diff-review/gate.cjs` checks that object.
It writes a merge request comment and SARIF or Code Quality reports.
It sets the pipeline status from the gate policy.

## The threat model file

Diff review is guided by a threat model file that the owners keep in the repository.
See `THREAT-MODEL.md` for the format. The file states:

- who can attack the system,
- which properties must hold,
- which defects the owners want found,
- which defects they do not act on,
- what a finding must show.

The threat model is strong guidance. It is not a hard filter.
The reviewer goes against it when the code contradicts it, or when a defect is serious enough, and says so.
Without a threat model file the review runs and states the attacker that it assumes.
`THREAT-MODEL.md` also gives the steps to write a first draft. The draft is not trusted until an owner reads it.

Every workflow reads the same threat model file: unit review, diff review, and the six-phase audit.

## Known findings and the baseline

With the baseline of the last unit review, the reviewer does not report again a defect
that the audit already listed in the files of the change.
And it never blocks a merge on one.
The first full audit writes the baseline. Diff review and the incremental audit both use it.

## Gate policy

`DIFF-REVIEW.md` (`Gate policy`) decides what blocks a merge.
In short: a new, confirmed defect at or above the blocking severity blocks.
A known finding from the baseline does not block.
A finding marked conditional or `needs_validation` does not block on its own.
The gate also has a diff budget: a change that is too large for one bounded pass is reported as such, not silently passed.

## Optional second check

`diff-review/verify.md` is the optional second check of the blocking findings of one change.
A fresh agent tries to disprove each blocking finding.
`bench/verify.py` runs this check on finished benchmark runs.

## Pipeline safety

`DIFF-REVIEW.md` (`Pipeline safety`) lists rules for CI use.
The reviewer runs read-only. It writes no audit artifacts in the repository.
The pipeline example definitions live in `diff-review/examples/` for GitHub Actions and GitLab CI.
They set up: the diff review on each merge request, the incremental unit review on each push,
and a full unit review on a schedule. The unit review examples do not run the second check or the later passes.
Add those from `UNIT-REVIEW.md`.

Keep the report and the baseline private. They list defects that are not fixed yet.

## Files to open next

- `skills/security-audit/DIFF-REVIEW.md` — steps, gate policy, pipeline safety, limits.
- `skills/security-audit/diff-review/build-packet.cjs` — the packet builder. `build-packet.test.cjs` tests it.
- `skills/security-audit/diff-review/gate.cjs` — the gate. `gate.test.cjs` tests it.
- `skills/security-audit/diff-review/examples/github-actions.yml` — a ready CI example.

## Try it

Make a small change in a test repo. Run `build-packet.cjs` on it.
Open the packet. Find the diff, the threat model part, and the selected attack classes.
