---
name: run-agentic-sdlc
description: Start or continue the agentic SDLC capstone workflow
---

Use `agentic-sdlc-orchestrator` to run or resume the complete workflow.

Start with the provided user story or attached source document. Continue stage by stage, stopping at each human approval checkpoint:
1. requirements.md
2. architecture.md
3. design-review.md
4. impl-plan.md
5. implementation
6. code review
7. verification
8. pull request

Do not proceed past a stage gate until the human explicitly approves the stage or instructs you to continue.

Before starting a stage, inspect `.sdlc/run-state.json` and `.sdlc/approvals.md`.
Preserve partial evidence and stop fail-closed on missing prerequisites or tool/API failures.
