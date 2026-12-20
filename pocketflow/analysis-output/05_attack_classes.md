# Chapter 5: Attack classes — what to look for

An attack class is a kind of security defect.
The skill holds the classes as Markdown text. Every workflow applies the same text.
This is the knowledge the agent uses to hunt.

## The core file

`ATTACK-CLASSES.md` holds the ordinary classes. Every reviewer applies these:

- Injection
- Access control
- Resource and file handling
- Cryptography and secrets
- Business logic
- Feature abuse and data leakage
- Chained vulnerabilities and trust boundaries
- Absent and uneven controls

The last class is important. A missing control matters only if a real boundary fails because of it.
A defense-in-depth gap is not a vulnerability. If one layer prevents the attack, the missing second layer is a hardening note.
Severity needs impact: likelihood times impact, not deviation from a checklist.

## The ten companion files

Each companion file covers one domain. A packet includes only the sections that fit the code.

| File | Domain |
|---|---|
| `AI-AND-LLM.md` | Prompt injection, agent and tool trust, output handling |
| `CLIENT-SIDE.md` | DOM injection, messaging trust, UI redress, prototype pollution |
| `CLOUD-AND-DEPLOYMENT.md` | IAM, infrastructure as code, containers, serverless, ingress, runtime settings |
| `DATA-ISOLATION-AND-LIFECYCLE.md` | Tenant isolation, cache, search, export, backup, migration, deletion, restore |
| `DESKTOP-MOBILE-AND-LOCAL-IPC.md` | Native apps, deep links, webviews, exported components, local IPC |
| `MEMORY-SAFETY-AND-BINARY.md` | Bounds, lifetimes, concurrency, FFI, binary loading, kernel interfaces |
| `PROTOCOLS-RPC-AND-MESSAGING.md` | Framing, RPC identity, broker isolation, replay, ordering |
| `RESOURCE-EXHAUSTION-AND-AVAILABILITY.md` | Amplification, accumulation, quotas, failure and recovery |
| `SUPPLY-CHAIN-AND-RELEASE.md` | Dependencies, build inputs, CI, release, signing, updates, plugins |
| `WEB-PROTOCOL-AND-AUTH.md` | HTTP framing, cache, routing agreement, authentication, federated identity, MFA, passkeys |

Each companion file has the same shape: a core discipline section,
domain attack-class sections, a `More attack classes` section,
`Universal moves`, and `Validation rules` that apply before reporting any finding in that domain.

## How a packet selects sections

`attack-classes.cjs` reads the class files at each run. So every workflow applies one text.

- A name that starts with `## ` is a whole section.
- Another name is a bold block: from one bold heading to the next bold block or section, or a bold bullet.
- The module exports the ordinary classes (always included) and the lifecycle blocks (for the lifecycle pass).

For each unit or change, the packet builder picks the companion sections whose signal words match the code.
It caps the extra text at about 6 KB per packet. It keeps the ordinary classes always.

Two more selectors work the same way:

- `framework-defaults.cjs` reads `FRAMEWORK-DEFAULTS.md`. A packet gets the section of each framework
whose configuration files appear in the unit or the change. At most 2 frameworks, at most 3,072 bytes.
- `org-context.cjs` reads an optional organisation context file (`.security-audit/context.md` in the repo,
format in `ORG-CONTEXT-TEMPLATE.md`). A packet gets the topics whose `Signals:` words match the code.
At most 2,048 bytes. Without the file, nothing changes.

`prompt-parts.md` holds the rules, scales, and finding fields that more than one prompt shares.
The scripts put each part into the prompts in the place of `{{NAME}}`.

## Files to open next

- `skills/security-audit/ATTACK-CLASSES.md` — the ordinary classes.
- `skills/security-audit/attack-classes.cjs` — the selector. `attack-classes.test.cjs` tests it.
- `skills/security-audit/framework-defaults.cjs`, `org-context.cjs` — the two extra selectors.

## Try it

Open `ATTACK-CLASSES.md`. Read the `Absent and uneven controls` section.
Then find one section in a companion file, for example `WEB-PROTOCOL-AND-AUTH.md`.
Note the same shape: core discipline, classes, universal moves, validation rules.
