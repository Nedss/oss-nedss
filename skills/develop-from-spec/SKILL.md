---
name: develop-from-spec
description: Transform a prompt, specification document, or GitHub/GitLab ticket into reviewed, tested, and documented software while maintaining SPECIFICATION.md as the project's canonical memory and roadmap through three strict human approval gates. Use when Codex must analyze or revise requirements, acceptance criteria, and project decisions; produce an implementation plan; implement or modify a web application, API, Python program, Rust program, Bash script, or similar software; and verify the result without skipping explicit user validation between phases.
---

# Develop from Spec

Turn a specification into working software while keeping the user in control at three mandatory approval gates.

## Maintain the project memory

Before interpreting a new request, look for `SPECIFICATION.md` at the repository root. Read [specification-memory.md](references/specification-memory.md) and follow it throughout the workflow.

- If the file exists, read it first and treat it as the canonical source for project scope, requirements, acceptance criteria, constraints, decisions, and roadmap. Treat the new request as a proposed amendment when it conflicts with or extends the file; never silently override the recorded specification.
- If the file does not exist, create it during Phase 1 from the available source material before requesting Gate 1 approval.
- Record every material product, scope, requirements, architecture, compatibility, delivery, and verification decision in the file. Keep stable identifiers and decision history so later invocations can reconstruct why the project took its current direction.
- Make every specification or acceptance-criterion change in `SPECIFICATION.md`. Do not keep a competing requirements brief only in chat or another file.
- Keep proposals visibly distinct from approved content. Update approval state and the decision log only after explicit user approval at the relevant gate.

Use chat to summarize changes, questions, and approval requests; use `SPECIFICATION.md` as the durable record.

## Preserve the gates

Treat every gate as a hard stop. Accept only an explicit user approval such as “approved”, “validated”, or an unambiguous equivalent. Do not infer approval from silence, partial feedback, or a request for clarification.

- Gate 1: approve the requirements before planning.
- Gate 2: approve the implementation plan before modifying code.
- Gate 3: approve the verified implementation before declaring the workflow complete.

When feedback changes an artifact, revise it and request approval again at the same gate. Do not combine gates.

## Establish the source and context

After checking `SPECIFICATION.md`, read the prompt or provided document. For a GitHub or GitLab ticket, use an available connector or authenticated CLI to retrieve the ticket and relevant linked material; ask the user for the content only when it cannot be accessed.

Inspect the repository before making recommendations. Read applicable agent instructions, manifests, dependency files, conventions, tests, and relevant existing code. Preserve unrelated user changes and keep the work within the requested scope.

## Phase 1: analyze requirements

Read [requirements-analysis.md](references/requirements-analysis.md) and create or revise the requirements sections in `SPECIFICATION.md`. Separate facts from assumptions. Challenge unclear, contradictory, risky, infeasible, or unnecessarily complex requirements. Identify missing acceptance criteria, constraints, compatibility needs, security concerns, migrations, and operational expectations.

Recommend a language using this order of evidence:

1. Existing repository architecture and conventions.
2. Explicit technical constraints in the specification.
3. User preference, favoring Python, Rust, or Bash when suitable.
4. The simplest maintainable choice for the task.

Offer alternatives and tradeoffs when the choice is not obvious. Summarize the proposed `SPECIFICATION.md` changes in chat. End with **Gate 1 — Requirements approval** and wait for explicit approval. Once approved, mark the affected requirements and acceptance criteria approved and append the decision to the file's history.

## Phase 2: plan implementation

Only after Gate 1, read [implementation-planning.md](references/implementation-planning.md) and write a concrete plan into the roadmap section of `SPECIFICATION.md`, tied to the approved acceptance criteria. Cover architecture, files or components, data changes, tests, documentation, validation commands, risks, and rollback or compatibility concerns when relevant. Record material planning decisions and their rationale in the decision log.

Do not edit implementation files during this phase. Summarize the roadmap changes in chat. End with **Gate 2 — Plan approval** and wait for explicit approval. Once approved, mark the roadmap approved and append the approval to the decision history.

## Phase 3: implement

Only after Gate 2, implement the approved plan. If Python is selected, announce and use `$python`. For any other language or framework, use its matching skill when available. If no matching skill exists, state that briefly and follow the repository conventions plus the language’s established formatter, linter, test, typing, documentation, security, and error-handling practices.

Keep changes focused and conform to the approved `SPECIFICATION.md`. Add or update tests and user-facing or developer documentation as required by the approved plan. Do not silently expand scope. Return to the appropriate earlier gate and update `SPECIFICATION.md` first if a discovered constraint materially changes the requirements, acceptance criteria, or plan.

## Phase 4: verify and review

Read [final-review.md](references/final-review.md). Run the safest relevant formatter, static checks, tests, builds, and execution or smoke checks available. Review the final diff and map evidence to every acceptance criterion. Do not claim a check passed unless it ran successfully. Clearly report skipped or failed checks and residual risks.

Write verification evidence, deviations, residual risks, and roadmap status into `SPECIFICATION.md`. Present a concise completion report, then end with **Gate 3 — Final implementation approval**. Wait for explicit approval before declaring the work complete. After approval, record the outcome and date in the decision history. Apply requested corrections, update the file, repeat affected verification, and request Gate 3 approval again.
