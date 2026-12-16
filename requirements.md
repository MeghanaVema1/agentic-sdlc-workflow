# Agentic SDLC Capstone — Requirements Baseline

> **Baseline status:** Complete for planning purposes, with ambiguities recorded below as assumptions or open decisions.
>
> **Sources:** `.github/agents/README.md`, `.github/agents/agentic-sdlc-orchestrator.agent.md`, and the specialized agent definitions under `.github/agents/`.

## 1. Scope

### 1.1 In scope

The system is an agent-coordinated software delivery workflow with eight ordered stages:

1. Requirements
2. Architecture
3. Design review
4. Implementation planning
5. Implementation
6. Code review
7. Verification
8. Pull request

The workflow must coordinate specialized agents, preserve human approval decisions, retain stage inputs and outputs in the repository, and prevent a stage from being skipped or from obtaining implicit approval. This baseline covers pipeline behavior and its required evidence; it does not define a production application design or implementation.

### 1.2 Out of scope

- Designing or implementing the target application's production architecture
- Selecting technologies or implementation details beyond what later stages require
- Writing production code or modifying the architecture without an approved decision
- Treating agent recommendations or test passes as human approval
- Performing a pull request handoff before verification and explicit human approval

## 2. Actors

| Actor | Responsibility |
|---|---|
| Human sponsor/requester | Supplies the source story or context and reviews required checkpoints |
| Human approver/reviewer | Explicitly approves requirements, architecture, implementation dependencies, verification, and the PR handoff as required |
| Agentic SDLC orchestrator | Executes the ordered pipeline, preserves gates, and prevents skipping or silent approval |
| Requirements agent | Produces and records `requirements.md` |
| Architecture agent | Produces traceable `architecture.md` |
| Design-review agent | Produces `design-review.md` and records review decisions |
| Implementation-planning agent | Produces dependency-ordered `impl-plan.md` |
| Implementation agent | Implements approved scope and focused tests |
| Code-review agent | Produces severity-ordered implementation findings |
| Verification agent | Executes verification and preserves test evidence |
| Pull-request agent | Prepares or updates a PR only after successful verification and approval |
| Repository and CI tooling | Stores stage artifacts and supplies revision, test, or PR capabilities |

## 3. Functional requirements

### FR-01 — Ordered orchestration

The orchestrator shall execute the stages in this order: requirements, architecture, design review, implementation planning, implementation, code review, verification, and pull request.

- **Related acceptance criteria:** AC-01

### FR-02 — Human approval checkpoints

The orchestrator shall stop and await explicit human approval or response at:

1. Requirements clarification and baseline approval
2. Architecture approval
3. Implementation-plan dependency-order approval
4. Pull-request approval after successful verification

The system shall not infer approval from silence or from an agent's own output.

- **Related acceptance criteria:** AC-02, AC-09

### FR-03 — No stage skipping

The orchestrator shall not begin or mark complete a downstream stage unless all prerequisite stage conditions for that stage have been satisfied.

- **Related acceptance criteria:** AC-01, AC-03

### FR-04 — Requirements stage

The requirements agent shall read the supplied story or project context, identify requirements and ambiguities, and produce `requirements.md` containing functional requirements, non-functional requirements, constraints, assumptions, acceptance criteria, and open decisions/resolutions.

- **Related acceptance criteria:** AC-04

### FR-05 — Architecture stage

After requirements are accepted, the architecture agent shall produce `architecture.md` covering recommended components, technology choices, responsibilities, interfaces, data flow, deployment, observability, and security, with recommendations traceable to requirement identifiers.

- **Related acceptance criteria:** AC-05

### FR-06 — Design-review stage

The design-review agent shall compare `architecture.md` against `requirements.md` and produce `design-review.md` containing requirement gaps, security/privacy risks, reliability/scalability risks, dependency risks, operational gaps, ambiguities, findings with severity/evidence/recommendation, and agreed decisions.

The architecture may be changed only after an explicitly approved review decision requires it.

- **Related acceptance criteria:** AC-06

### FR-07 — Implementation-planning stage

The implementation-planning agent shall read `requirements.md`, `architecture.md`, and `design-review.md`, then produce `impl-plan.md` containing prioritized tasks, dependency order, deliverables, acceptance criteria, blocked tasks/prerequisites, and proposed verification for every task.

- **Related acceptance criteria:** AC-07

### FR-08 — Implementation stage

The implementation agent shall implement only the approved scope or next approved task from `impl-plan.md`, follow approved requirements and design artifacts, add or update focused unit and integration tests, handle missing files, empty repositories, invalid input, and API failures, and shall not commit secrets or expose sensitive values.

- **Related acceptance criteria:** AC-08

### FR-09 — Code-review stage

The code-review agent shall review implementation changes against `requirements.md`, `architecture.md`, and `impl-plan.md`. Findings shall cover correctness, security, error handling, test coverage, code clarity, DRY violations, dependency safety, happy paths, missing fields, and Not Found behavior, and shall be ordered by severity with file and line references.

Blocking findings shall prevent further progression until routed to implementation and resolved.

- **Related acceptance criteria:** AC-10

### FR-10 — Verification stage

The verification agent shall run the smallest relevant test suite first and expand to broader unit/integration verification when appropriate. It shall verify implemented behavior, happy and missing-field/Not Found cases, API and file failure handling, requirements coverage, code quality, and final document structure/content.

The agent shall preserve commands and concise pass/failure evidence.

- **Related acceptance criteria:** AC-11

### FR-11 — Pull-request stage

The pull-request agent shall create or update a production-ready PR only after verification succeeds and human approval is recorded. The PR description shall include:

- 2–3 sentence summary
- Changes made and reasons
- Test evidence
- Known limitations
- Reviewer checklist

The agent shall not claim verification or approval that did not occur.

- **Related acceptance criteria:** AC-12

### FR-12 — In-repository stage artifacts

The orchestrator shall keep the following stage inputs and outputs in-repository:

| Stage | Primary artifact |
|---|---|
| Requirements | `requirements.md` |
| Architecture | `architecture.md` |
| Design review | `design-review.md` |
| Implementation planning | `impl-plan.md` |
| Implementation | Approved source and test changes |
| Code review | Recorded severity-ordered findings |
| Verification | Test and validation evidence |
| Pull request | PR description and PR reference |

- **Related acceptance criteria:** AC-13

### FR-13 — Explicit human-review reporting

When implementation or any later stage encounters a decision requiring human approval, the agent shall report the decision and the reason it cannot be self-approved without altering it silently.

- **Related acceptance criteria:** AC-14

### FR-14 — Failure and retry handling

The workflow shall stop or mark a stage blocked when required inputs are missing, a repository is empty, input is invalid, or an external tool/API fails. It shall preserve available evidence and await a valid input or explicit recovery decision.

- **Related acceptance criteria:** AC-15

## 4. Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-01 — Traceability | Requirements shall have stable identifiers and stage artifacts shall reference applicable requirement IDs. |
| NFR-02 — Auditability | The repository shall retain stage outputs and enough context to determine what was reviewed, approved, changed, or blocked. |
| NFR-03 — Integrity | A stage shall not be represented as complete unless its required artifact and gate conditions exist. |
| NFR-04 — Safety and privacy | Agents shall not commit, embed, log, or transmit secrets or sensitive values. Stage evidence shall exclude credentials and unnecessarily sensitive data. |
| NFR-05 — Reliability | Failure of a stage or tool shall stop dependent progress rather than silently continue or fabricate evidence. |
| NFR-06 — Reviewability | Findings, decisions, and approvals shall be clear, attributable, and actionable. |
| NFR-07 — Scoped change control | Implementation agents shall make only approved, plan-aligned changes. |
| NFR-08 — Maintainability | Stage artifacts and code changes shall be clear enough for another human or agent to understand, review, and reproduce. |
| NFR-09 — Verification quality | Test evidence shall identify commands, scope, and concise pass/failure results; passing results shall not be inferred from missing output. |
| NFR-10 — Repository availability | Stage inputs and outputs shall remain accessible from the repository and shall not depend exclusively on conversational memory or external private state. |

## 5. Constraints

- C-01: GitHub Copilot custom agents and repository files are the intended execution environment unless a future decision defines otherwise.
- C-02: Human approvals are mandatory at the orchestrator-defined gates.
- C-03: `.github/agents/` contains the specialized role definitions and `.github/agents/README.md` provides the stage catalog.
- C-04: The implementation must not bypass approved requirements or design artifacts.
- C-05: The workflow must not claim that verification, review, or approval occurred unless evidence exists.
- C-06: No architecture or implementation work is to begin while requirements ambiguity remains unresolved unless explicitly scoped as an assumption and approved.

## 6. Assumptions

- A-01: “In-repository” includes tracked or otherwise persistent repository artifacts and PR evidence available to project collaborators.
- A-02: Human approval is represented by an explicit response or recorded repository decision, not by the passage of time or an agent response.
- A-03: The orchestrator may be conversational, automated, or tool-assisted, provided it follows the stage and gate rules.
- A-04: The project repository may initially be empty or contain only pipeline configuration.
- A-05: The target application, programming language, framework, external services, and deployment environment are not provided and will remain open until subsequent architecture decisions.
- A-06: No specific test framework or CI provider is assumed beyond one being selected or approved in later stages.
- A-07: Blocking code-review findings require resolution or an approved exception before verification and PR progression.

## 7. Acceptance criteria

| ID | Acceptance criterion |
|---|---|
| AC-01 | The workflow exposes and executes all eight stages exactly once per run in the specified order, unless a gate prevents progression. |
| AC-02 | The workflow has no silent approval path; a stage output cannot itself approve that stage or an approval checkpoint. |
| AC-03 | No downstream stage begins after an unresolved prerequisite, missing required artifact, failed prerequisite gate, or blocking review finding. |
| AC-04 | `requirements.md` exists and includes scope, actors, functional requirements, non-functional requirements, constraints, assumptions, acceptance criteria, and open decisions. |
| AC-05 | `architecture.md` exists after approval and contains the architecture dimensions named in FR-05, with requirement references. |
| AC-06 | `design-review.md` exists after the architecture review and records findings and any approved decisions affecting architecture. |
| AC-07 | `impl-plan.md` exists, is dependency ordered, covers task prerequisites and verification, and receives explicit human approval before implementation proceeds. |
| AC-08 | Implementation changes are limited to approved scope and include focused tests appropriate to the implementation. |
| AC-09 | Architecture, dependency-order, requirements, and PR approvals are independently visible and attributable in repository or human-review evidence. |
| AC-10 | Blocking code-review findings are recorded with severity, evidence, and file/line references and are resolved or explicitly decided before progression. |
| AC-11 | Verification records commands and concise pass/failure evidence for the relevant behavior and edge cases and reports failure rather than success. |
| AC-12 | A PR is created or updated only after verification and explicit approval, and its description includes every required PR section. |
| AC-13 | The repository contains or links to the stage inputs/outputs, including code and test changes, review findings, verification evidence, and PR information. |
| AC-14 | Decisions requiring human review are explicitly reported with their rationale and are not silently resolved. |
| AC-15 | Missing inputs, empty repositories, invalid input, and API failures produce a blocked or stopped status with preserved evidence and no fabricated downstream artifact. |

## 8. Open decisions

| ID | Open decision | Current disposition / resolution | Approval owner |
|---|---|---|---|
| OD-01 | Where approvals must be persisted beyond the repository artifacts | Assumed: repository or linked human-review records are sufficient; final format remains open. | Human approver |
| OD-02 | What repository path or format will store code-review findings and verification evidence | Unresolved; FR-12 requires the evidence to be in-repository, but naming is deferred to implementation planning. | Human approver |
| OD-03 | Which source story formats are supported beyond JIRA, Confluence, or Word | Assumed: pipeline should handle missing or invalid supplied context safely; full format support is deferred. | Human sponsor |
| OD-04 | Whether the orchestrator is implemented as an agent prompt only or as runnable automation | Unresolved; architecture stage must decide. | Human approver |
| OD-05 | Target programming language, framework, application architecture, and deployment platform | Open; no valid project-specific decision is present in the source artifacts. | Human approver / architecture stage |
| OD-06 | Exact CI, test, linting, and PR tooling | Open; dependent on target technology and repository capabilities. | Human approver |
| OD-07 | Definition and format of a blocking code-review or verification finding | Assumed: blocking means progression cannot be safely or legitimately approved; severity/report format remains open. | Human approver |
| OD-08 | Whether any human approval may be delegated or represented through configured automation | Not approved by this baseline; explicit human approval is required. | Human approver |

