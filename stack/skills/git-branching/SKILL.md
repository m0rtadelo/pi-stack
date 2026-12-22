---
name: git-branching
description: "Branch naming and PR workflow for GitHub projects. Use whenever creating branches, committing, pushing, or opening pull requests in any git repository with a GitHub remote."
---

# Git branching and PR workflow

Agreed convention for all GitHub projects. One branch = one issue = one PR.

## Branch names

Format: `type/number-slug` when a related issue exists, `type/slug` when it does not.

- **type** (maps 1:1 to issue labels): `feat`, `fix`, `chore`, `docs`, `refactor`, `test`.
- **number**: the issue number. Omitted entirely when there is no related issue (e.g. `docs/update-license`).
- **slug**: 2-4 words, kebab-case, lowercase, descriptive. No conventional-commit prefixes (`feat:`), no issue-repeat (`fix/1-fix`).

Examples:

```
fix/1-sigkill-fallback
feat/2-package-manifest
chore/5-add-license
docs/update-license          ← no ticket: no number, no Closes
```

## Commit messages

- English, imperative mood, subject ≤ ~72 chars (same style as the repo history).
- One logical change per commit; the body explains why, not what.
- Never include personal names/emails beyond the git author config; published files must stay handle-neutral (use `m0rtadelo` as copyright holder when needed).

## Pull requests

- Title: short imperative English summary (may match the commit subject).
- Body: start with `Closes #N` (or `Fixes #N`) when a related issue exists; omit the closing keyword entirely otherwise.
- Body explains: what changed, why, and any decision worth recording (e.g. license choice).
- Always `gh pr create` from the feature branch; never push feature work directly to the default branch.

## Flow

1. `git checkout -b type/number-slug` from an up-to-date default branch.
2. Commit (see above).
3. `git push -u origin <branch>`.
4. Open the PR referencing the issue (`Closes #N`).
5. Wait for review/merge; do not self-merge unless the user explicitly asks.
6. After merge, switch back to the default branch and `git pull`; delete the merged local branch.

## Issue labels

Use the same vocabulary as branch types: `bug`, `enhancement`, `chore`, `docs`, `test`. Create a label (with `gh label create`) if it does not exist yet.