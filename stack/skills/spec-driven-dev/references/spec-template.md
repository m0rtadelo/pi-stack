# SPEC Template

`SPEC.md` (or `docs/SPEC.md`) is the single living spec. Update it in place; never create a parallel spec per change or delete it. Adapt sections to the mode, remove placeholders that do not apply, keep it concise and testable. Rules for versioning, change log, and stable IDs are in the skill (`SKILL.md`, Phase 1).

## Header

- **Title:**
- **Version:** `x.y.z` (semver: major = scope/architecture/breaking, minor = feature/evolution, patch = fix/clarification)
- **Status:** draft | approved | implemented
- **Mode:** new | evolve | fix
- **Scope:** full | change-focused (baseline not fully specified)
- **Date created / last updated:**
- **Related docs/issues:**

## Change log

Most recent first. One entry per approved change. Never remove old entries.

| Date | Version | Type | Summary | FR/AC affected |
|------|---------|------|---------|----------------|
| YYYY-MM-DD | 1.0.0 | new | Initial spec | all |
| ... | ... | feature/fix | ... | added FR-n / superseded AC-m by AC-k |

## 1. Goal and scope

- **Problem / motivation:**
- **Goal:**
- **Out of scope:**
- **Assumptions:**

## 2. Current state (evolve/fix) / Context (new)

- Existing behavior / architecture summary (or "new project").
- Relevant files, modules, commands.
- For **fix**: reproduction steps, expected vs actual, logs/evidence, root cause or hypothesis, whether the original spec was wrong/ambiguous.
- For **evolve**: behavior to preserve, compatibility/migration constraints.

## 3. Functional requirements

| ID | Status | Requirement |
|----|--------|-------------|
| FR-1 | active | ... |
| FR-2 | active | ... |

Status: `active` | `superseded` (replaced by another FR) | `obsolete`. Never delete or renumber old IDs.

## 4. Acceptance criteria

Each criterion must be verifiable and traceable to FR(s). Never delete or renumber old IDs.

| ID | FR | Status | Criterion (Given/When/Then or explicit check) | Verification method |
|----|----|--------|-----------------------------------------------|---------------------|
| AC-1 | FR-1 | active | ... | automated test / script / manual |
| AC-2 | ... | active | ... | ... |

Status: `active` | `superseded` (replaced by another AC) | `obsolete`.

## 5. Non-functional requirements

- Performance, reliability, security, accessibility, compatibility, observability, etc. (or "none beyond project conventions").

## 6. Stack and technical constraints

- Language/runtime/framework/package manager:
- Dependencies allowed/forbidden:
- Environment/deployment:
- Conventions to follow (from existing repo or new):

## 7. Architecture and design

- Components/modules and responsibilities.
- Data model/storage.
- Interfaces/APIs/events and contracts.
- Key flows (brief).
- File/module layout.
- Important decisions and trade-offs (ADRs inline if useful).

## 8. Edge cases and error handling

- ...

## 9. Testing and verification strategy

- TDD: yes | no (rationale if no).
- Test levels and frameworks.
- Exact verification commands:

```sh
# test
# lint
# typecheck
# build
```

- Regression/non-regression checks (evolve/fix):
- Manual/visual validation (if applicable):

## 10. Task plan summary

Link to tasks (`TASKS.md` / `todo` tool) and ordering for the latest change.

## 11. Open decisions and risks

- ...

## 12. Implementation status

- Per-change/version status at close: requirements covered, acceptance matrix result, deviations. Keep previous close summaries (do not overwrite history).
