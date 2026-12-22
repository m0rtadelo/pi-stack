# Discovery question checklist

Use as a guide, not a script. Ask **only what is blocking**, all in one batch, grouped, each with options and a proposed default. Skip questions already answered by the request or the existing code.

## Functional (all modes)

- What is the core problem/goal and what is explicitly out of scope?
- Who uses it and in what main flows/screens/commands?
- Key edge cases, error behavior, validation rules, and empty states.
- Data: what is stored, where, retention, sensitivity, sample/seed data.
- UX/UI expectations: platform, style, responsive, accessibility, language.
- What must NOT change (existing behavior/contracts)?

## Stack and architecture

- Language(s)/framework/runtime and package manager (or confirm detected stack).
- Persistence/storage and external services/APIs (if any).
- Architecture constraints: module boundaries, existing patterns to follow, integration points.
- Deployment/run environment and target OS/browsers.
- Dependency policy: are new dependencies allowed? Preferred libraries?

## Validation

- Exact verification commands (`test`, `lint`, `typecheck`, `build`, e2e) or permission to define them.
- Required test levels: unit, integration, e2e, manual.
- TDD choice if no `--tdd`/`--no-tdd` flag: test-first or implement-then-test?
- Acceptance evidence: automated tests only, screenshots, manual checklist?
- Git policy: commit per green task, branch/worktree, or leave uncommitted?

## Mode-specific

**Evolve (existing project)**
- Current behavior that must be preserved; compatibility constraints (APIs, data, UI).
- Migration needs for existing data/config/users.
- Affected modules/services and any risky areas.
- Existing tests that cover the area; known flaky areas.

**Fix (corrective)**
- Reproduction steps, frequency, environment/versions.
- Expected vs actual behavior; error messages/logs.
- When did it start / recent related changes (if known)?
- Workaround or severity; definition of "fixed".

**New project**
- Project name/location (current directory or subfolder?).
- MVP scope for this iteration vs future ideas.
- Tooling preferences (testing framework, linter/formatter, bundler).
