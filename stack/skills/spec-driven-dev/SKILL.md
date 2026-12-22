---
name: spec-driven-dev
description: "Spec-driven development workflow for building new projects or evolving/fixing existing ones: analyze the request, ask blocking questions, write SPEC.md, plan tasks with todo, implement, validate, and run acceptance tests. Use only when the user explicitly invokes /skill:spec-driven-dev or /dev."
disable-model-invocation: true
---

# Spec-Driven Development

End-to-end workflow to take a request from idea to validated result. Works for **new projects**, **evolutions** (new/changed behavior in an existing codebase), and **fixes** (correctives/bugs).

## Invocation and options

- Invoked explicitly with `/dev <request>` or `/skill:spec-driven-dev <request>`.
- Optional flags in the request:
  - `--tdd`: test-first mode (RED → GREEN → REFACTOR).
  - `--no-tdd`: implementation-first mode; tests/verification still required after implementing.
  - If neither flag is given, ask the user during discovery (one question, with a recommended default).
- Detect the work mode during inspection: **new** (greenfield project/module), **evolve** (change/add behavior in existing code), **fix** (corrective/bug). Adapt the phases and documents to the mode.

## Hard rules (non-negotiable)

- **No source code edits before the SPEC is approved.** (Read-only inspection and reproduction of a bug are fine.)
- **Never claim "done" without running verification and showing real output.** Never fabricate test results, command output, or evidence.
- **Do not silently change acceptance criteria.** If scope or criteria change, update the SPEC with a visible note and get approval.
- **Max 3 attempts on the same failure**, then stop, explain the cause/options, and ask. Do not loop blindly.
- Ask before adding dependencies outside the agreed stack or touching out-of-scope areas.
- Keep SPEC and task statuses up to date when decisions change.
- Do not commit, create branches, or rewrite history unless the user asked for it or approved it in discovery.
- Delegate broad read-only research to the `explorer` subagent and self-contained implementation tasks to `builder`; run final review with `reviewer`. They inherit the session model and reasoning level: do not override models. Keep the main session context lean.
- When delegating, provide a complete, self-contained task: relevant SPEC extracts, affected files, constraints, verification command, and expected report.
- Talk to the user in their language. Write SPEC/docs in the user's language unless existing project docs use another; follow project conventions for code comments.

## Phase 0 — Intake and discovery

1. **Understand the request.** Restate the goal, scope, and non-goals.
2. **Inspect before asking** when the project exists: repo layout, manifests, README/AGENTS/SPEC, existing stack and conventions, test/lint/typecheck/build commands, git status, and the code area involved. Use cheap reads/bash; delegate wide exploration to `explorer`.
3. **Summarize** in a few lines: detected mode (new / evolve / fix), what exists, assumptions, and unknowns.
4. **Ask all blocking questions in one single batch**, grouped and each with concrete options plus a proposed default (so the user can reply "go with defaults"). Use `references/questions-checklist.md` as a guide. Include:
   - functional scope, edge cases, data, UX expectations;
   - stack and architecture (or, in existing projects, compatibility and integration constraints);
   - validation requirements and exact verification commands;
   - TDD choice if no `--tdd`/`--no-tdd` flag was given (recommended default: TDD for behavior/logic changes; `--no-tdd` is acceptable for docs/config/spikes/non-testable work — tests/verification are still required).
   - For **fix** mode: reproduction steps, expected vs actual behavior, environment, and known constraints.
   - For **evolve** mode: current behavior to preserve, migration/compatibility needs, affected users/APIs.
5. **Stop and wait for answers** (or an explicit "use defaults") before writing the SPEC or implementing. Do not implement in the same turn as asking.

## Phase 1 — SPEC.md

- **Single living SPEC:** `SPEC.md` (or `docs/SPEC.md` if the project already keeps it there) is the single source of truth. Never create a parallel spec per change and never delete the existing one; update it in place. For an existing project without a SPEC, create a **change-focused** spec (not a full rewrite of the system), marked `Scope: change-focused (baseline not fully specified)`, and reference existing docs.
- Use `references/spec-template.md` and adapt the content to the mode:
  - **new:** complete spec (vision, scope, architecture, requirements, acceptance criteria, verification).
  - **evolve:** preserve unaffected sections; describe current vs proposed behavior, compatibility, impacted areas; append new FR/AC; update architecture/data/interfaces only where affected; add non-regression checks.
  - **fix:** do not rewrite the whole spec. Change documented expected behavior only if the original spec was wrong or ambiguous (record the reason in the change log); keep unaffected FR/AC intact; always add a regression AC.
- **Versioning (semantic, in the header `Version`):**
  - `1.0.0` — initial approved spec (or first change-focused spec for an existing project).
  - **minor** (`1.0.0 → 1.1.0`) — feature/evolution adding or changing behavior.
  - **patch** (`1.0.0 → 1.0.1`) — fix of behavior already expected, or documentation/regression-criterion update that adds no new behavior.
  - **major** (`1.0.0 → 2.0.0`) — scope/architecture change or breaking behavior.
  - Before overwriting a `major` version (or when the user asks), archive the previous file as `docs/specs/archive/SPEC-<old-version>.md`.
- **Change log is mandatory:** append one row/entry per approved change with date, version, type (`new` | `feature` | `fix`), summary, and FR/AC added, modified, superseded, or obsoleted. This is the history even without git.
- **Stable IDs:** never renumber `FR-n` or `AC-n`; append new ones at the end. Requirements/criteria that stop applying are never deleted silently: mark them `superseded`/`obsolete` (with replacement ID) and note it in the change log. Wording clarifications that do not change behavior may edit in place and be noted in the change log.
- Every AC must be verifiable (Given/When/Then or an explicit check) and traceable to at least one FR.
- Include **exact verification commands** for the project (`test`, `lint`, `typecheck`, `build`, or equivalents). Reuse existing scripts in existing projects; define the commands for new projects.
- End with open decisions, risks, and out-of-scope items.
- **History with git:** when the user approves committing, commit each approved spec change with a message referencing the version, e.g. `docs(spec): <summary> (SPEC 1.1.0)`. Never commit without permission (see hard rules).
- **Gate:** present a concise SPEC summary to the user (including the new version and what changed) and ask for approval or edits. Stop. Do not plan/implement until approved.

## Phase 2 — Task plan

- Break the work into small vertical tasks. Each task: id, description, requirements/AC covered, files/areas, verification command, dependencies.
- Register the tasks with the `todo` tool (rpiv-todo) to track progress visibly; update statuses as you go (`pending`, `in_progress`, `done`).
- If the project has no task file and the work has many tasks (or the user asks), optionally write `TASKS.md` using `references/tasks-template.md`. Otherwise `todo` + the SPEC acceptance matrix is enough.
- Order tasks so each green task leaves the project in a verifiable state.

## Phase 3 — Implementation loop

Work one task at a time, verifying before moving on. Update the `todo` status and keep changes scoped to the task.

**TDD mode (`--tdd` or chosen):**
1. **RED** — write the smallest behavior-level test for the task/AC first and run it; capture the real failure. A missing runner or non-testable change is recorded explicitly, with proportionate alternative verification (do not fake RED).
2. **GREEN** — implement the minimum behavior; run the focused test and see it pass.
3. **REFACTOR** — clean up without changing behavior; run the task checks and the project's full verification commands.

**Standard mode (`--no-tdd` or chosen):**
- Implement the task, then add/adjust automated tests or acceptance checks for the new/changed behavior, and run the verification commands. Tests are still required for behavior changes unless a criterion is explicitly non-testable; in that case document the manual/scripted evidence used.

**All modes:**
- If a check fails, diagnose and fix within the task; re-run all relevant checks. Use real command output as evidence.
- For **fix** mode, first reproduce the bug deterministically (in TDD, with a failing regression test; otherwise a repro command/script), then fix and verify the original repro plus the full suite.
- For **evolve** mode, check existing behavior/tests still pass (non-regression).
- If new information invalidates the SPEC: stop, report options, and update the SPEC only with user approval.

## Phase 4 — Validation and acceptance

- Confirm every `AC-i` has concrete evidence: a test, script, Playwright check, or explicit manual verification with recorded result. For UI/visual work, use Playwright screenshots (see project/global Playwright notes) and inspect images with `read`.
- Run the complete verification suite (all relevant tests, lint, typecheck, build).
- Produce the **acceptance matrix**: `AC → FR → test/command → PASS/FAIL → evidence`.
- Any FAIL must be fixed and re-run. Never finish with failing checks; if genuinely blocked, state it clearly with cause and options.

## Phase 5 — Review and close

- For non-trivial changes, run the `reviewer` subagent on the diff (give it the changed files/diff scope and SPEC references), address actionable findings, and re-run verification.
- Update SPEC statuses (version/changelog entry was set when the change was approved; update implementation status and mark todos done). Final report (in the user's language):
  1. What was built/changed and why.
  2. Files touched.
  3. Verification commands run and their results.
  4. Acceptance matrix summary.
  5. How to run/use it.
  6. Deviations, known limitations, and suggested next steps.

## Stopping rules

Stop and ask the user (with concise options) when:
- the same error/failure persists after 3 fix attempts;
- critical information is missing or requirements conflict;
- the environment blocks verification (missing runtime/tooling, unreachable services);
- the implementation reveals out-of-scope work or a SPEC change is needed;
- the user's request is ambiguous enough that guessing would risk the wrong product.

## References

- `references/questions-checklist.md` — question bank for discovery.
- `references/spec-template.md` — SPEC.md structure for new/evolve/fix.
- `references/tasks-template.md` — optional TASKS.md structure.
