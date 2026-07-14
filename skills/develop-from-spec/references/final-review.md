# Final Review

## Verification order

Use project-provided commands when available. Prefer this order, adapting it to the repository:

1. Format or formatting check.
2. Lint and static analysis.
3. Type checking.
4. Focused tests for changed behavior.
5. Broader regression tests.
6. Build or packaging checks.
7. Safe execution, smoke test, or local startup when relevant.
8. Final diff review for scope, correctness, security, documentation, and accidental artifacts.

Do not perform destructive, production, deployment, publishing, or external communication actions unless separately authorized.

## Completion report

Before presenting the report, update `SPECIFICATION.md` with actual verification evidence, deviations, residual risks, and roadmap status. Keep the acceptance-criterion mapping durable in that file.

Report:

- implemented behavior and principal files or components changed;
- tests and checks with their actual outcomes;
- a mapping from each acceptance criterion to implementation and verification evidence;
- deviations from the approved plan and why they occurred;
- skipped checks, known limitations, and residual risks;
- concise instructions for the user to review or run the result.

If verification fails, diagnose and fix failures within the approved scope, then rerun the affected checks. Never present a known failing result as ready for final approval without clearly identifying the failure.
