# Implementation Plan

## 1. Planning basis

- **Inputs:** `requirements.md`, `architecture.md`, `design-review.md`
- **Scope:** Implement the repository-side agentic SDLC workflow baseline described by the approved architecture.
- **Explicit exclusions:** No target application, framework, deployment platform, CI provider, executable workflow engine, secret-bearing configuration, or PR creation in this plan approval.
- **Gate:** This document requires explicit human approval of the dependency order before implementation begins.

## 2. Dependency order

The dependency order is:

1. **T01 — State and approval contract**
2. **T02 — Specialist agent role consistency**
3. **T03 — Repository artifact and evidence contract**
4. **T04 — Workflow documentation consistency**
5. **T05 — Focused validation**
6. **T06 — Gate evidence review**

No later task may begin until its prerequisite tasks are complete.

## 3. Prioritized tasks

### T01 — State and approval contract

- **Priority:** P0
- **Depends on:** Architecture approval, `requirements.md`, `architecture.md`, `design-review.md`
- **Deliverables:**
  - Make `.sdlc/run-state.json` and `.sdlc/approvals.md` rules consistent with architecture stages and gate names.
  - Define required fields and valid transition/checkpoint behavior in repository documentation or agent instructions.
- **Acceptance criteria:**
  - Every stage status is one of `NOT_STARTED`, `RUNNING`, `AWAITING_HUMAN`, `BLOCKED`, or `COMPLETE`.
  - `COMPLETE` requires its artifact and applicable approval.
  - Architecture approval and implementation-plan approval are independent records.
  - Ambiguous or missing human responses remain `AWAITING_HUMAN`.
- **Blocked prerequisites:** None; approved architecture and baseline inputs exist.
- **Verification:** Validate JSON syntax and inspect state/artifact/approval references by file and diff.
- **Requirement coverage:** FR-01, FR-02, FR-03, FR-14, NFR-03, NFR-05

### T02 — Specialist agent role consistency

- **Priority:** P0
- **Depends on:** T01
- **Deliverables:**
  - Keep the eight specialized/orchestrator definitions aligned with their responsibilities and stage output names.
  - Correct gaps in fail-closed behavior and mandatory gate reporting.
- **Acceptance criteria:**
  - Every agent name, artifact, and dependency matches the approved architecture.
  - No implementation or PR stage instruction permits silent approval.
  - Missing prerequisites produce `BLOCKED` or `AWAITING_HUMAN`, with evidence preserved.
- **Blocked prerequisites:** T01 state names and gate contract.
- **Verification:** Review all `.github/agents/*.agent.md` definitions for stage order, required artifacts, gate language, and prohibited silent approval.
- **Requirement coverage:** FR-01 through FR-14, NFR-05, NFR-06, NFR-07

### T03 — Repository artifact and evidence contract

- **Priority:** P1
- **Depends on:** T02
- **Deliverables:**
  - Keep primary artifacts at repository root.
  - Keep operational evidence under `.sdlc/` and document the code-review, verification, and PR evidence names.
  - Add privacy/redaction guidance to evidence-writing instructions.
- **Acceptance criteria:**
  - Requirements, architecture, design review, and implementation plan are root-level.
  - Operational review/verification/PR evidence paths are traceable and contain no secrets or unnecessary sensitive values.
  - Partial work remains visible after failure.
- **Blocked prerequisites:** T02
- **Verification:** Validate file layout and links; inspect evidence templates/files for secret-bearing content or fabricated success.
- **Requirement coverage:** FR-12, FR-14, NFR-02, NFR-04, NFR-10

### T04 — Workflow documentation consistency

- **Priority:** P1
- **Depends on:** T03
- **Deliverables:**
  - Update README/prompt documentation only where needed to reflect stage order, gate records, and resume behavior.
  - Keep an explicit dependency and approval summary visible to human reviewers.
- **Acceptance criteria:**
  - Documentation matches the agent definitions and run-state behavior.
  - No documentation claims implementation or PR completion before evidence exists.
  - Resume instructions point to repository artifacts and `.sdlc/` state.
- **Blocked prerequisites:** T03
- **Verification:** Documentation and link/content review; compare documented stage names to agent and state files.
- **Requirement coverage:** FR-13, NFR-01, NFR-08, NFR-10

### T05 — Focused validation

- **Priority:** P1
- **Depends on:** T01, T02, T03, T04
- **Deliverables:**
  - Run the smallest relevant repository checks available for Markdown, JSON, links, and agent instruction consistency.
  - Add focused scripts or tests only if the approved architecture/plan supports them; do not introduce a target runtime merely for validation.
- **Acceptance criteria:**
  - JSON parses.
  - Required stage artifacts and approval records exist.
  - Agent names and artifact paths referenced by documentation are present.
  - Validation output distinguishes pass, fail, and not-run checks.
- **Blocked prerequisites:** T04
- **Verification:** Commands and concise results will be recorded by the verification stage, not represented as passing in this planning artifact.
- **Requirement coverage:** FR-10, NFR-09, AC-11

### T06 — Gate evidence review

- **Priority:** P0
- **Depends on:** T05
- **Deliverables:**
  - Prepare a concise implementation-to-review evidence summary and route blocking findings back to implementation if required.
- **Acceptance criteria:**
  - No unresolved blocking code-review finding.
  - No secret or sensitive value in evidence.
  - Verification evidence is present and accurate.
  - PR work remains unstarted until separate verification and PR approval.
- **Blocked prerequisites:** T05
- **Verification:** Code review and verification are later stages; this task does not substitute for them.
- **Requirement coverage:** FR-09, FR-10, FR-11, FR-13

## 4. Cross-task acceptance criteria

- Implementation is limited to this plan and approved upstream artifacts.
- Human approval gates remain independent and visible.
- No commit or PR evidence is claimed without a real repository action.
- Tool/API failures stop downstream progress and preserve available evidence.
- No target technology, CI provider, secret, or external workflow service is introduced without later approval.

## 5. Approval request

**Requested human decision:** Approve or reject the dependency order above for PLAN-01.

The next explicit human approval should state one of:

- `approve dependency order`
- `reject dependency order` with requested changes

Until PLAN-01 is approved, implementation must not begin.
