# Specification Memory

## Location and authority

Use `SPECIFICATION.md` at the repository root. Search from the working directory to the repository root when necessary. If there is no repository, use the root of the user's project or working directory.

Read an existing file completely before analyzing the current request. Treat approved content as authoritative. When the current request differs, describe the delta and its consequences, then record it as a proposed amendment subject to Gate 1. Preserve unaffected approved content.

Never replace a detailed existing file with the template below. Adapt its current structure while ensuring the required information remains durable and traceable.

## Minimum contents

For a new file, use this compact structure and omit only sections that are genuinely irrelevant:

```markdown
# Project Specification

## Status

- Requirements: Draft
- Roadmap: Not started
- Last updated: YYYY-MM-DD

## Objective and user value
## Scope
### In scope
### Out of scope
## Requirements
## Non-functional requirements
## Constraints and dependencies
## Acceptance criteria
## Assumptions and open questions
## Architecture and technical decisions
## Roadmap
## Verification evidence
## Risks and deviations
## Decision log
```

Use stable identifiers such as `REQ-01`, `AC-01`, and `DEC-001`. Preserve identifiers across edits. Retire or supersede entries instead of renumbering or erasing their history.

For each material decision, record the date, status (`Proposed`, `Approved`, `Superseded`, or `Rejected`), decision, rationale, affected requirement or acceptance identifiers, and the approval gate when applicable. Use the current environment date; do not invent approval dates.

## Update discipline

- Write proposed requirement and acceptance changes before Gate 1 and label them clearly as draft or proposed.
- After Gate 1 approval, mark the affected specification content approved and record the approval. Do not change approved requirements or acceptance criteria later without returning to Gate 1.
- Write the implementation roadmap before Gate 2. After approval, mark it approved and record the decision.
- During implementation, update progress and factual evidence without rewriting approved intent.
- Record any material deviation as proposed and return to the gate governing the changed content.
- At Gate 3, record verification results and remaining risks. Record completion only after explicit approval.
- Never claim that chat messages, plans, or implementation code supersede `SPECIFICATION.md`. Synchronize the file first.

Avoid noisy logs of routine commands or minor coding choices. A decision is material when it affects observable behavior, scope, acceptance, architecture, compatibility, security, delivery, or how completion will be judged.
