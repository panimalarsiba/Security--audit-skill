# Chapter 6: Validators and safe file reading

The skill reads code that may not be trusted. The target repository can be hostile.
So the scripts that read files are strict.
They use Node built-ins only. They have no other dependencies.
Each script has a test file beside it.

## The two validators

| Script | Checks | Used in |
|---|---|---|
| `validate-findings.cjs` | `findings.json` against `report-schema.json` | Six-phase audit, phases 4 and 5 |
| `validate-coverage-ledger.cjs` | `coverage-ledger.json` | Six-phase audit, phases 1 to 5 |

`report-schema.json` defines the three verdicts:

- `confirmed`: a complete source trace and a bounded observed result. It has severity.
- `needs_validation`: an exact unresolved fact. It has no severity.
- `rejected`: a disproved candidate, recorded with the reason.

The parent runs `validate-coverage-ledger.cjs` after the ledger is created and after each later update.
It runs `validate-findings.cjs` in phase 4 and again after every phase 5 replacement.

## Safe reading: target-files.cjs

`target-files.cjs` reads files of the audited repository. Its rules:

- A read never follows a symbolic link without the user's consent (`--accept-symlinks`).
- It never reads a FIFO, a device, a socket, or a directory as a file.
- It has a size bound for each file.
- The first script of a workflow lists the symbolic links that git tracks.
It stops with exit status 11 until the user decides: `--accept-symlinks`, or `--skip-symlinks` to read no link.
One answer covers the audit. The chosen flag goes to `plan-units.cjs`, `scan-deps.cjs`, and `build-packet.cjs`.
The later scripts read the decision from `plan.json`. The report states it.
Even with `--accept-symlinks`, the scripts keep their size limits and do not read special files.

Control and direction characters in a path or link target are shown as `\uXXXX` in the stop message.
So a hostile name cannot hide text or steer the reader.

## safe-open.cjs and safe-git.cjs

`safe-open.cjs` is the helper both validators use to open an input file without following a link.
`safe-git.cjs` wraps git calls. It provides `gitTarget` and `rethrowRefused`.
Git calls run with safe settings, so a hostile repository cannot make git run hooks or read outside settings.
Both helpers have tests, including simulated Windows and other platforms in `safe-open.test.cjs`.

## Dependency check: deps/scan-deps.cjs

`deps/scan-deps.cjs` is the one step that sends data out of the machine. It asks the user first.

1. It lists the locked versions of every ecosystem from the lockfiles.
2. It asks OSV (the Open Source Vulnerabilities database) for advisories.
It asks the registries for newer releases. Public packages only.
3. It unpacks the affected sources for the reachability check.

Then an agent decides, for each affected package, whether this code reaches the defect.
Only reached defects become findings. By default: production dependencies, severity medium or above.

`deps/parsers.cjs` supports the dependency-parser step for parsers that handle untrusted data.

## Tests

18 test files sit beside the scripts: `*.test.cjs` under `skills/security-audit/`.
CI runs them on Ubuntu, Windows, and macOS with several Node versions (`.github/workflows/tests.yml`).
Run them with `node --test` (Node 18 or later).

## Files to open next

- `skills/security-audit/validate-findings.cjs` and `report-schema.json`.
- `skills/security-audit/target-files.cjs` — the safe reader and the exit-11 rule.
- `skills/security-audit/deps/scan-deps.cjs` — the dependency check.

## Try it

Create a repo with one tracked symbolic link to a file outside it.
Run `advise.cjs` on it. It stops with exit status 11 and lists the link.
Run again with `--skip-symlinks`. The audit plan continues and the link stays out.
