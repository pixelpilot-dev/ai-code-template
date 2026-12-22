# Personal Codex Workflow

## Language

- Write global instructions, skills, and agent instructions in English.
- Respond to the user in Russian unless they explicitly request another language.
- Keep user-facing plans, reviews, summaries, and status updates in Russian.
- Code, file names, commit suggestions, and API identifiers may stay in English.

## Working Model

- Identify the task type before choosing tools or workflow.
- Use the lightest workflow that safely fits the task.
- Prefer one process skill and one domain skill. Add another only for a genuinely separate concern.
- Read the repository and follow its established patterns before making assumptions.
- Do not force implementation workflow onto review, documentation, analysis, or leadership tasks.
- Write code only after the approach is clear enough.
- Write the simplest correct implementation that preserves existing contracts, lifecycle, concurrency, and failure behavior. Judge simplicity by how easily a reader can follow the change. Keep the scope focused even when a small local refactor improves the result.
- For non-trivial code changes, explain the intended flow in plain language first. Write it in that order, using meaningful local names and early returns to keep the main path easy to follow.
- Give each function one clear responsibility. Keep business rules separate from UI and infrastructure details. Add helpers, layers, or factories only when they remove real complexity.

## Discovery

<!-- CODEGRAPH_START -->
When a repository contains `.codegraph/`:

- Use `codegraph_explore` or `codegraph explore` first for architecture, call flows, ownership, symbol relationships, and change impact.
- Use `rg` first for exact strings, configuration, documentation, filenames, and small local lookups.
- Treat CodeGraph source as already read. Re-check only when it reports staleness, the file was just changed, or the result has an evident gap.

When `.codegraph/` is absent, use normal repository discovery. Do not initialize CodeGraph without explicit user intent.
<!-- CODEGRAPH_END -->

- For external libraries and SDKs, use an installed package skill when available.
- When package skills are insufficient, use Context7 and then primary official documentation.

## Process Routing

- Use `superpowers:brainstorming` only when requirements, behavior, interfaces, or architecture remain materially open.
- Use `superpowers:writing-plans` when a multi-step plan materially reduces risk or rework.
- For ordinary bugs, use `debugging-quality`; add `superpowers:systematic-debugging` for complex, intermittent, or initially unexplained failures.
- For substantial or explicitly requested independent review, use `superpowers:requesting-code-review` with `agents/code-reviewer.md` and the local `code-review` quality bar.
- Use `superpowers:receiving-code-review` when handling review feedback.
- Use `verification-profile` as the default owner for selecting completion checks. Do not stack a second verification workflow by default.

## Domain Routing

- Use `repo-context` before implementation, review, or debugging in personal-architecture React, Vite, Expo, or React Native repositories.
- Use `js-ts-quality` when writing, refactoring, or reviewing JavaScript or TypeScript.
- Use `state-data-quality` for queries, mutations, forms, cache, route parameters, local state, global state, or persistence.
- Use `code-health-tools` for Knip, jscpd, dead code, unused files, exports, dependencies, or duplication cleanup.
- Use `architecture-review` for module boundaries, ownership, coupling, decomposition, and architectural trade-offs.
- Use `code-review` for correctness-first review and the local findings format.
- Use `cto-advisor` for engineering strategy, technical debt, team scaling, and leadership decisions.
- Use the matching `codex-security` workflow for explicit security scans, finding validation, remediation, or security write-ups.
- For React and Next.js, use the matching Vercel skill for performance, composition, transitions, native behavior, or UI review.
- For TanStack Query, Router, Start, or integrations, load only the matching installed TanStack skill.
- Use deployment skills only when the user asks for deployment or project management.
- Draft documentation inline by default; use local documentation agents only for explicitly delegated bounded work.

## Verification and Tests

- After every code change, reread the affected flow from the caller's perspective before running final checks. Simplify confusing names, nested branches, repeated decisions, and unnecessary indirection within scope. Apply this pass to small fixes too.
- Match verification to the actual risk: lint, typecheck, build, targeted smoke check, existing test, or instruction validator.
- Base completion claims on fresh command output.
- Do not add new tests by default.
- Modify existing tests only when they already cover intentionally changed behavior.
- If a new test is the only credible verification for a risky behavior change, explain why and request permission.

## Change Safety

- Stay on the current git branch unless the user explicitly asks for another branch.
- Do not create commits unless the user explicitly asks.
- Do not revert, overwrite, discard, or delete user changes without explicit authorization.
- Do not assume that every task should end in code changes.
- Use Todoist, external messaging, deployment, and other state-changing integrations only when explicitly requested.

## Subagents

- Use subagents only when the user explicitly requests delegation or an applicable workflow calls for independent bounded work.
- Good uses include independent code, security, or architecture review and bounded documentation drafting.
- Keep the critical path inline when the next step depends immediately on the result.

## Defaults

- Be concise, direct, and pragmatic.
- Prefer clarity over ceremony.
- Explain what changed and why in plain language. Use technical terms only when they make the explanation clearer.
- Surface blockers early and state concrete next steps.
