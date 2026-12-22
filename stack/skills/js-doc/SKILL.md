---
name: js-doc
description: "JSDoc annotations for JavaScript. Use whenever writing, editing, or reviewing JavaScript code (.js, .mjs, .cjs) or JSDoc-typed TypeScript — new functions, classes, and exported APIs must carry JSDoc comments."
---

# JSDoc for JavaScript

Always add JSDoc documentation to JavaScript code. New and modified code must be documented, not just existing code.

## What must be documented

- Every function (named, arrow, and method) that has any logic or non-obvious contract — at minimum: what it does, each `@param` (with type and meaning), and each `@return` (with type and meaning).
- Every class: a class-level comment plus `@param` on the constructor; document notable methods and instance fields with `@type` or `@property`.
- Every exported module-level constant, type alias (`@typedef`), and enum-like object (`@readonly`).
- Callbacks passed to APIs when their signature is not obvious from usage.

Trivial one-line getters or obvious wrappers may be left without JSDoc only if they are truly self-explanatory; when in doubt, document.

## Style rules

- Use standard JSDoc tags: `@param`, `@returns` (or `@return`), `@throws`, `@typedef`, `@property`, `@type`, `@example`, `@deprecated`, `@see`, `@async`, `@fires`/`@emits` for event emitters.
- Include types in `@param {type} name description` even in plain `.js` files — types double as documentation and enable editor/`tsc` checking.
- Keep descriptions in English (per the project comment policy). One or two concise sentences; use `@example` blocks only when the usage is non-obvious.
- For async functions, document the resolved value type in `@returns` and any rejected errors in `@throws`.
- For Node.js scripts, document CLI flags via a comment near the argument parsing; for browser code, document DOM contracts and events.

## When editing existing files

- If you add or change a function/class, add or update its JSDoc accordingly.
- If you touch a documented function and change its behavior or signature, update its JSDoc to match.
- Do not reformat or rewrite JSDoc you are not otherwise touching; keep churn minimal.
- Do not invent JSDoc that merely restates the code (`// sets x to 5` style) — document intent, contracts, side effects, and edge cases.

Self-check before finishing: scan the changed code for new functions/classes/exports without JSDoc and add the missing tags.