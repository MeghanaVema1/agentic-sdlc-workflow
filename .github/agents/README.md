# Agentic SDLC Agents

This folder contains one specialized custom agent for each phase of the GitHub Copilot capstone workflow:

| Stage | Agent | Primary output |
|---|---|---|
| 1. Requirements | `requirements-agent` | `requirements.md` |
| 2. Architecture | `architecture-agent` | `architecture.md` |
| 3. Design review | `design-review-agent` | `design-review.md` |
| 4. Implementation planning | `implementation-planning-agent` | `impl-plan.md` |
| 5. Implementation | `implementation-agent` | Approved code and tests |
| 6. Code review | `code-review-agent` | Review findings |
| 7. Verification | `verification-agent` | Test and validation evidence |
| 8. Pull request | `pull-request-agent` | PR description and PR |

Use `agentic-sdlc-orchestrator` to coordinate the stages. A convenient entry prompt is available at `.github/prompts/run-agentic-sdlc.prompt.md`.

## Gate and evidence contract

- Stage state is tracked in `.sdlc/run-state.json`.
- Independent human decisions are tracked in `.sdlc/approvals.md`.
- Code-review findings, verification evidence, and PR evidence are stored in `.sdlc/code-review.md`, `.sdlc/verification.md`, and `.sdlc/pr.md`.
- `COMPLETE` requires the stage artifact and any applicable explicit human approval.
- Missing inputs, tool/API failures, blocking findings, and unresolved decisions produce `BLOCKED` or `AWAITING_HUMAN`, never fabricated success.
