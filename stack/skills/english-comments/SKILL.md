---
name: english-comments
description: "Code comments in English. Use whenever writing, editing, or reviewing any code file (JS, TS, Python, Go, Rust, CSS, HTML, YAML, shell, config) — new comments and comments you touch must be in English."
---

# English code comments

Always write code comments in English, regardless of the user's language, the project's language, or the language of the UI. Every human-readable comment inside code files must be English.

Applies to all of the following:

- Inline comments (`//`, `#`, `--`, `;`) and block comments (`/* */`, `<!-- -->`)
- Doc comments: JSDoc, TypeDoc, GoDoc, Rust/Python doc comments
- Comments in HTML, CSS, SCSS, YAML, TOML, JSONC, shell, and build/config files

What must NOT be translated:

- User-facing strings and content: UI labels, menus, buttons, error messages, game text, README, docs, commit messages — keep the project's language.
- Code identifiers and API keys (variable names, function names, config keys) — keep whatever the project uses.
- Vendorized or third-party files (e.g. anything under `vendor/`) — never rewrite or translate comments in those; leave them as-is.

When editing existing files:

- If you add, change, or reformat a line that has a comment, write or rewrite that comment in English.
- Do not rewrite comments you are not touching, and do not add comments purely to translate them elsewhere; keep comments minimal.
- If the file has a documented language policy (e.g. docs intentionally in the user's language), follow it — do not "fix" user-facing text; only code comments go to English.

Self-check before finishing:

1. Grep the changed files for comments and confirm none are in another language (e.g. scan for typical non-English keywords/accents).
2. Verify no comment appeared in non-English text in newly written code.
