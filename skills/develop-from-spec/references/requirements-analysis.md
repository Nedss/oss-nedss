# Requirements Analysis

## Required specification update

Create or update `SPECIFICATION.md` with these sections, omitting only genuinely irrelevant ones:

1. Objective and user value.
2. In-scope and out-of-scope behavior.
3. Functional requirements.
4. Non-functional requirements: security, performance, reliability, accessibility, observability, and maintainability.
5. Constraints and dependencies.
6. Proposed acceptance criteria expressed as observable outcomes.
7. Assumptions and open questions.
8. Challenges and recommendations, including alternatives and tradeoffs.
9. Proposed language and rationale.

Use stable requirement identifiers such as `REQ-01` and acceptance identifiers such as `AC-01` so the plan and final review can trace back to them.

When `SPECIFICATION.md` already exists, preserve its approved content and identifiers. Express additions, conflicts, or changes from the current request as explicit proposed amendments. Never maintain a separate chat-only requirements brief.

Ask only questions whose answers materially affect scope, architecture, safety, or acceptance. Provide a recommended resolution when possible. Never hide an assumption inside the plan.

For changes to an existing system, identify compatibility expectations, existing behavior that must remain unchanged, data migrations, deployment constraints, and likely regression areas.
