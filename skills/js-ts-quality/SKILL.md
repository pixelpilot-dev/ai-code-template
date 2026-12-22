---
name: js-ts-quality
description: Write, refactor, or review clear JavaScript and TypeScript without speculative abstraction.
---

# JS/TS Quality

## Goal

Make the main flow readable from top to bottom. A reader should be able to explain each decision and its effects without tracing unrelated implementation details.

## Workflow

1. Understand the local repo shape first. Use `repo-context` when the project is React, Vite, Expo, or React Native.
2. Load the relevant reference:
   - `references/writing-code.md` when writing or changing JS/TS code.
   - `references/refactoring.md` when simplifying or restructuring code.
   - `references/reviewing-ai-code.md` when reviewing a diff or AI-generated code.
3. Use `code-health-tools` when the work is driven by `knip`, `jscpd`, dead code, unused exports, unused dependencies, or duplication cleanup.
4. Prefer existing local patterns, naming, helpers, and data boundaries over a new personal style.
5. For non-trivial changes, explain the main flow in plain language before coding; make the implementation follow that order.
6. Apply the readability pass below to the affected flow, including bug fixes and incremental changes. Keep unrelated cleanup out of scope.
7. Use `verification-profile` on the final version.

## Readability Pass

- Read the caller and the changed function together. Put inputs and guards first, then the main action and result. Use early returns to flatten branches while preserving required side effects and cleanup.
- Name a compound decision in domain terms when the rule is hard to infer. Extract repeated property access into well-named locals close to use when the value is stable. Preserve live reads across asynchronous boundaries.
- Keep an obvious expression inline. Use a named predicate for a shared business rule and a focused function for a distinct operation. Keep related state updates and cleanup with the code that owns that state.
- Let React hooks coordinate lifecycle and UI actions. Move independent rules and transport details out of the hook when they obscure the flow. Reuse existing modules and keep related steps together.
- Remove redundant wrappers, type noise, and memoization that serves no consumer. Check callback identity, subscriptions, and effect dependencies first.
- Stop when the flow is clear. Avoid splitting files or extracting helpers just to reduce line counts.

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
