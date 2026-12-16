# Agentic SDLC Workflow Architecture

## 1. Architecture decision summary

This architecture uses GitHub Copilot custom agents as the component boundary and the repository as the system of record. A single orchestrator agent coordinates eight specialized agents in dependency order. It does not infer approval or test success.

The current recommendation is an **agent-prompt orchestration architecture**, implemented with the existing `.github/agents/*.agent.md` definitions and repository/terminal tools (C-01, OD-04). A repository state manifest and Markdown evidence records make gate state and stage results reviewable. Executable workflow automation is not required for the baseline and would be a later implementation decision.

Target application technology, deployment, framework, test framework, CI provider, and PR integration remain deferred (A-05, A-06, OD-05, OD-06). This document therefore governs the delivery workflow, not a target application's production design.

## 2. System decomposition

### 2.1 Components

| Component | Responsibility | Inputs | Outputs | Primary requirements |
|---|---|---|---|---|
| Orchestrator agent | Maintains ordered stage progression, prerequisite checks, gate state, blocked state, and explicit recovery decisions | Story/context, state manifest, required artifacts | Stage calls, state/evidence updates, human decision requests | FR-01, FR-02, FR-03, FR-13, FR-14, NFR-03, NFR-05 |
| Requirements agent | Clarifies supplied context, identifies ambiguities and stable requirement IDs, and creates the baseline | Sponsor story/context and repository content | `requirements.md` | FR-04, FR-02, C-06 |
| Architecture agent | Converts approved requirements into a traceable workflow/target architecture | `requirements.md` | `architecture.md` | FR-05, NFR-01 |
| Design-review agent | Reviews architecture against requirements and records severity/evidence/decision findings | `requirements.md`, `architecture.md` | `design-review.md` | FR-06, NFR-02, NFR-06 |
| Implementation-planning agent | Creates dependency-ordered tasks and test plans | Requirements, architecture, design review | `impl-plan.md` | FR-07, NFR-07 |
| Implementation agent | Applies only approved plan work and focused tests; handles repository/tool/API failures safely | Approved plan and source context | Source/test changes | FR-08, FR-13, NFR-04, NFR-07 |
| Code-review agent | Reviews changes for correctness, security, errors, tests, clarity, dependencies, and missing/Not Found behavior | Implementation diff and upstream artifacts | Severity-ordered findings | FR-09, NFR-06 |
| Verification agent | Runs smallest relevant tests first, expands appropriately, and preserves commands/results | Approved implementation and review resolution | `verification.md` evidence | FR-10, NFR-09 |
| Pull-request agent | Creates or updates a PR only when verification and PR approval are recorded | Verification, approval record, repository/remote state | PR description and PR reference | FR-11, C-05 |
| Repository + Git tooling | Persists artifacts, diffs, commits, human decisions, and PR evidence | Agent and human operations | Stable repository history and PR links | FR-12, NFR-02, NFR-10 |
| State and evidence store | Tracks run status, stage status, prerequisites, gates, findings, approvals, and external-failure evidence | Stage outputs and human decisions | `.sdlc/` state and evidence records | FR-14, NFR-02, NFR-03 |

### 2.2 Repository layout

Use the existing primary stage names at repository root:

```text
requirements.md
architecture.md
design-review.md
impl-plan.md
.sdlc/
  run-state.json
  approvals.md
  code-review.md
  verification.md
  pr.md
```

- `requirements.md`, `architecture.md`, `design-review.md`, and `impl-plan.md` remain the stable primary handoff artifacts required by FR-12.
- `.sdlc/run-state.json` is a machine-readable run register containing stage status and gate status.
- `.sdlc/approvals.md` records attributable, explicit human approval decisions.
- `.sdlc/code-review.md`, `.sdlc/verification.md`, and `.sdlc/pr.md` store evidence not already represented by source diffs or PR metadata.
- Source and test changes remain in their normal repository locations. There is no separate copy of implementation state (FR-12, NFR-10).

The exact layout for these names resolves OD-02. It may be adjusted only by an explicitly approved implementation-plan decision.

## 3. Technology and format choices

| Choice | Recommendation | Rationale and traceability |
|---|---|---|
| Agent format | VS Code `.agent.md` custom agents | Matches C-01 and the existing `.github/agents/` role definitions. |
| Orchestration | Conversational/prompt-driven orchestrator | Lowest complexity for the baseline; OD-04 is resolved as prompt-first, without claiming automated enforcement. |
| Artifact format | Markdown for human-authored requirements and evidence | Supports repository review and traceability (NFR-01, NFR-06). |
| State format | JSON for `.sdlc/run-state.json` | Provides unambiguous machine-readable status and prerequisite values while remaining editable in Git. |
| Source control | Git repository and normal diffs/commits | Supplies revision context and durable evidence (NFR-02). |
| Tool boundary | Existing VS Code search/edit/terminal capabilities and optional GitHub/Git/CI tools | No target-specific framework or provider is assumed (A-05, A-06). |
| Approval format | Markdown record plus Git/PR conversational evidence | Satisfies attributable explicit human approval under A-02 and OD-01. |

The state manifest is metadata and not a substitute for approved artifacts. State may record `COMPLETE` only when the required artifact and gate exist.

## 4. Workflow and state model

The ordered stages are:

`Requirements → Architecture → Design review → Implementation planning → Implementation → Code review → Verification → Pull request`

Each stage and gate has an explicit state:

| State | Meaning |
|---|---|
| `NOT_STARTED` | Prerequisites or artifact inputs do not permit the stage yet |
| `RUNNING` | An agent is performing the stage |
| `AWAITING_HUMAN` | Explicit clarification or gate approval is required |
| `BLOCKED` | Missing input, invalid context, tool/API failure, or unresolved blocking finding prevents progress |
| `COMPLETE` | Required artifact/output exists and any stage gate prerequisites pass |

Valid transitions are controlled by the orchestrator:

1. `NOT_STARTED → RUNNING` only after all prerequisites exist.
2. `RUNNING → COMPLETE` only after a complete required output exists.
3. `RUNNING → AWAITING_HUMAN` when a mandatory approval or clarification is needed.
4. `RUNNING → BLOCKED` on missing input, invalid input, empty repository, external failure, or unresolved blocking review.
5. `AWAITING_HUMAN` or `BLOCKED → RUNNING` only after a valid human response or recovery decision.
6. `COMPLETE` stages are not silently downgraded or repeated; a newly approved architecture decision or corrective work creates a visible retry/revision entry.

Downstream stages cannot read a prerequisite as present merely because earlier prose claims success. Completion requires the named artifact and, where applicable, the approval record.

## 5. Human approval gates

| Gate | Position | Required evidence | Progress after approval |
|---|---|---|---|
| Requirements clarification/baseline | After requirements | `requirements.md`, resolution of/explicit approval for open ambiguity, and approval identity/response | Architecture |
| Architecture approval | After architecture | `architecture.md`, requirement traceability, explicit approval | Design review |
| Implementation-plan dependency approval | After implementation planning | `impl-plan.md`, dependency order, and explicit approval | Implementation |
| PR handoff | After verification | Successful `verification.md`, no unresolved blocking finding, PR content, and explicit approval | Pull request creation/update |

Architecture changes after design review require an approved architecture review decision (FR-06). Blocking code-review findings require implementation reroute and resolution or an approved exception (A-07). No approval may be delegated or inferred; silence, elapsed time, passing tests, and agent output are not approval (FR-02, OD-08).

The approval record shall contain a gate ID, approver/identity, timestamp or repository reference, decision, artifact(s) approved, and optional rationale. Ambiguous natural-language responses must be converted into no decision until the human confirms them.

## 6. Interfaces and data flow

### 6.1 Agent interfaces

All specialized agents use repository files rather than private conversational state:

1. Requirements agent reads sponsor/context input and writes `requirements.md`.
2. Architecture agent reads approved requirements and writes `architecture.md`.
3. Design-review agent reads requirements and architecture and writes `design-review.md`.
4. Implementation-planning agent reads the approved requirements, architecture, and design-review decisions and writes `impl-plan.md`.
5. Implementation agent reads the approved plan subset and repository state, then writes scoped source/test changes.
6. Code-review agent reads the diff and approved upstream artifacts, then writes `code-review.md`.
7. Verification agent reads the implementation/review state and writes commands plus pass/failure evidence.
8. Pull-request agent reads verification and approval evidence and creates or updates PR metadata.

The orchestrator is the only component authorized to assert stage transitions. Specialized agents remain responsible for their artifacts and must return `COMPLETE`, `AWAITING_HUMAN`, or `BLOCKED`.

### 6.2 Data flow

```text
Sponsor/context
  -> Requirements agent -> requirements.md -> requirements gate
  -> Architecture agent -> architecture.md -> architecture gate
  -> Design-review agent -> design-review.md -> approved review decisions
  -> Implementation-planning agent -> impl-plan.md -> plan gate
  -> Implementation agent -> scoped source/tests
  -> Code-review agent -> code-review.md
  -> implementation retry for blocking findings
  -> Verification agent -> verification.md
  -> PR approval gate
  -> Pull-request agent -> PR description/reference
```

At each handoff, the orchestrator verifies source artifact presence and any gate record before allowing the next agent to run.

## 7. Repository integration boundaries

- **Human-readable artifacts:** Requirements, architecture, design review, and implementation plan remain at repository root to match FR-12.
- **Operational evidence:** `.sdlc/` contains state, approval, review, verification, and PR records.
- **Implementation scope:** The implementation agent edits only files and tasks identified by the approved plan. It does not modify requirements or architecture on its own.
- **Architecture changes:** Only an explicitly approved design-review decision may cause a requirement or architecture revision.
- **External boundaries:** Git remotes, PR APIs, CI, and external application services are optional integrations. Failure is reported and dependency progress stops.
- **No conversational memory dependency:** Resumption uses repository artifacts and state; conversational context is not a substitute (NFR-10).

## 8. Security and privacy

- Agents shall not embed, log, transmit, commit, or copy credentials or sensitive values (FR-08, NFR-04).
- Evidence shall preserve commands and summarized outcomes but redact tokens, secrets, personal data, environment dumps, and unnecessary payloads.
- Repository access remains least-privilege and uses existing VS Code/PR credentials; the architecture adds no credential store.
- Git diffs and `.sdlc/` records shall be treated as reviewable but potentially sensitive repository content.
- Pull-request descriptions shall contain no secret values or inferred verification/approval claims.
- Tool/API failures shall not cause fallback behavior that fabricates a successful operation.

These controls establish repository and agent boundaries; target-application authentication, authorization, data protection, and secret rotation remain future decisions in the application's architecture.

## 9. Scalability

The baseline is repository-bounded and assumes one active delivery run at a time. State keys can use stable run IDs in future to support concurrent runs without redesigning the artifact model. Scalability requirements are:

- Stage work is sequential and gated; there is no hidden parallel approval bypass.
- Implementation tasks may be executed incrementally only after plan approval.
- Verification starts with the smallest relevant suite and expands only when appropriate (FR-10).
- Large repositories require repository-native filtering and diff/changed-file scoping rather than loading unrelated content.
- A later stateful runner may execute multiple runs, but must preserve explicit gates and repository evidence.

This design intentionally trades high concurrency for auditability and control (NFR-02, NFR-03).

## 10. Reliability and failure recovery

Failure classes and behavior:

| Failure | Required behavior |
|---|---|
| Missing prerequisite artifact | Stop/`BLOCKED`, identify the artifact and prerequisite, preserve available evidence |
| Empty repository | Stop with recovery instructions; do not invent source or downstream artifacts |
| Invalid story/context or required input | AWAIT clarification or BLOCKED, with rationale |
| Tool, terminal, Git, CI, or API failure | Stop dependent progress, preserve command/error class without sensitive detail, await recovery |
| Verification failure | Remain BLOCKED or route corrective implementation; do not proceed to PR |
| Blocking code-review finding | Route to implementation and rerun review; no approval or verification bypass |

Evidence for partial work remains in the repository. Retry records are append-only where practical and include reason, failed operation, and recovery decision. Re-execution of an earlier stage may revise a prior artifact but must leave a visible revision and approval trail.

## 11. Observability and auditability

Each run exposes:

- A current stage and state in `.sdlc/run-state.json`.
- Human gate decisions in `.sdlc/approvals.md`.
- Stage artifact links and relevant Git revisions.
- Code-review findings with severity, evidence, and file/line references.
- Verification commands, scope, pass/failure results, and timestamp or repository reference.
- PR reference and PR description.

The architecture uses repository history and Markdown state rather than a metrics system. For later automation, the next compatible additions are structured logs and CI summaries, but they must not become the sole evidence source (NFR-10).

## 12. Testing and verification architecture

Testing responsibility belongs to implementation and verification:

- Implementation adds focused unit/integration tests for approved behavior.
- Code review validates tests, missing fields, Not Found behavior, API/file failure paths, and coverage quality.
- Verification starts with relevant focused tests and expands to broader unit/integration suites where appropriate.
- Final verification also validates requirements coverage and document structure/content.
- Evidence records commands and concise pass/failure output rather than claiming success from absence of output.

No test framework is fixed by this architecture. The implementation plan must select the target repository's appropriate framework/CI command after the target technology is approved (A-06, OD-06).

## 13. Deployment and runtime assumptions

- Runtime is VS Code with GitHub Copilot custom-agent support and repository access (C-01).
- Agents execute with search/edit/terminal/PR capabilities as defined in their role files.
- The repository is the runtime state store. GitHub/CI/PR availability is an integration, not a prerequisite for document stages unless a PR stage specifically requires it.
- Human approvers interact through conversational responses and/or repository/PR decisions that can be recorded without inferring consent.
- There is no always-on service, queue, database, or external workflow engine in the baseline.
- Prompt/agent upgrades require artifact and state compatibility checks before use.

## 14. Traceability view

| Requirement area | Architectural response |
|---|---|
| FR-01, FR-03, AC-01, AC-03 | Explicit ordered component sequence and prerequisite validation in run state |
| FR-02, FR-13, AC-02, AC-09, AC-14 | Independent approval records and `AWAITING_HUMAN` state |
| FR-04–FR-12 | Specialized custom-agent components and primary artifacts |
| FR-14, AC-15 | `BLOCKED` state and preserved evidence for missing, invalid, or failed operations |
| NFR-01 | Stable requirement IDs and downstream artifact requirement references |
| NFR-02, NFR-10, AC-13 | Git-based artifact/evidence repository and PR references |
| NFR-03, AC-05, AC-10, AC-11 | Completion tied to artifacts, gate evidence, and explicit pass/fail records |
| NFR-04 | Redaction and no-secret rules at implementation and evidence boundaries |
| NFR-05 | Fail-closed transitions and no fabricated downstream success |
| NFR-06 | Structured findings and attributable approvals |
| NFR-07 | Implementation limited to approved plan tasks |
| NFR-08 | Markdown artifacts, focused diffs, and revision/audit trail |
| NFR-09 | Verification command, scope, and concise result recording |

## 15. Alternatives considered

### 15.1 Central executable workflow engine

An orchestrator implemented in application code could enforce transitions with stronger automation and state validation.

- **Rejected for baseline:** C-01 favors existing custom agents; no target language or runtime is approved; and OD-04 leaves automation unresolved.
- **Reconsider later when:** multiple unattended runs, concurrency, or reliable automated gate enforcement is required.

### 15.2 Pure conversational orchestration without state

The orchestrator could rely only on chat history.

- **Rejected:** violates NFR-10 and weakens NFR-02/NFR-03 because conversational memory cannot provide durable prerequisite and approval evidence.

### 15.3 Separate artifact repository or external workflow database

Artifacts could live outside the source repository or in a workflow SaaS.

- **Rejected:** the baseline requires repository accessibility and makes no approved external system decision (A-01, C-01).

### 15.4 Fully automatic approvals

Test pass, agent completion, or time elapsed could be treated as approval.

- **Rejected:** explicitly prohibited by FR-02, C-02, and OD-08.

## 16. Trade-offs

The recommended design favors:

- **Auditability over automation:** Markdown and Git evidence are reviewable now but do not provide a strong executable state machine.
- **Safety over throughput:** Sequential stages and mandatory gates reduce speed but prevent skipping and silent approval.
- **Low coupling over integrated tooling:** Optional CI/GitHub operations keep the architecture usable in empty or minimally configured repositories.
- **Prompt orchestration over a new runtime:** It fits the existing Copilot environment but depends on agent instructions and human adherence.

These trade-offs are deliberate under C-01, C-02, C-05, and NFR-03. A later approved automation decision should add enforceable state validation while preserving the same repository evidence and human gates.
