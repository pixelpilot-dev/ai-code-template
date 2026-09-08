---
name: js-ts-quality
description: Write, refactor, or review clear JavaScript and TypeScript without speculative abstraction.
---

# JS/TS Quality

## Goal

Make AI-written JavaScript and TypeScript look like careful human code: small, clear, typed, locally coherent, and boring in the right places.

## Workflow

1. Understand the local repo shape first. Use `repo-context` when the project is React, Vite, Expo, or React Native.
2. Load the relevant reference:
   - `references/writing-code.md` when writing or changing JS/TS code.
   - `references/refactoring.md` when simplifying or restructuring code.
   - `references/reviewing-ai-code.md` when reviewing a diff or AI-generated code.
3. Use `code-health-tools` when the work is driven by `knip`, `jscpd`, dead code, unused exports, unused dependencies, or duplication cleanup.
4. Prefer existing local patterns, naming, helpers, and data boundaries over a new personal style.
5. For non-trivial changes, explain the main flow in plain language before coding; make the implementation follow that order.
6. Keep the change smaller than the surrounding problem unless the user explicitly asks for broader cleanup.
7. Use `verification-profile` before claiming the work is complete.

## Default Behavior

- Prefer the simplest correct direct code; do not trade away contracts, lifecycle, concurrency, or failure behavior to shorten it.
- Keep functions pure by default; put side effects at explicit boundaries.
- Keep related steps together, but split code when one unit mixes responsibilities or abstraction levels.
- Choose a pure function for calculation, mapping, validation, or a domain rule that does not need identity or lifecycle.
- Choose a factory only when creation binds real dependencies or configuration, or when multiple configured instances are required.
- Keep error handling at the boundary that can recover, translate, or add useful context.
- Write types that express the domain, not types that hide uncertainty.
- Make invalid states hard to represent when that is local and cheap.
- Avoid broad refactors while fixing narrow bugs.
- Leave the codebase more predictable, not just more abstract.
- Treat code-health tool output as a signal that requires reading the owning code path.

## Refusal Points

Do not introduce:

- a helper with one call site unless it names a real concept or removes meaningful complexity
- a generic utility with no clear owner
- a factory around stateless logic that is clearer as a pure function
- a pass-through service, use-case, adapter, or hook that adds no policy, translation, or ownership
- a new state layer for derived or server-owned data
- `any`, type assertions, or non-null assertions as shortcuts
- `try/catch` that only rethrows, hides the error, or invents a fallback outside the contract
- defensive branches for states that cannot enter through the current boundary
- comments that explain confusing code instead of making the code clearer
- comments or documentation that narrate obvious syntax
- large rewrites that are not needed for the current task
- deletions based only on `knip` output without checking entrypoints and dynamic usage
- abstractions based only on `jscpd` output without proving shared domain meaning
