# Writing JS/TS Code

## Choose The Smallest Honest Shape

- Keep an obvious one-use expression inline when extracting it would hide the flow.
- Use a named pure function for a non-trivial transformation, calculation, validation rule, or domain decision.
- Use a factory when construction binds stable dependencies or configuration and callers need configured instances. If that need is plausible but not current, mention the factory only as an alternative with its concrete trigger; keep the implementation direct.
- Do not use a factory merely to group stateless functions; export the functions directly.
- Use a class only when identity, lifecycle, a stateful resource, or an established repository pattern makes it clearer than functions and closures.
- Introduce a new layer only when it owns policy, translation, orchestration, or an external boundary. A pass-through file is not a boundary.

## Function Shape

- Start with the smallest function that has one reason to change.
- Give every function a clear input/output contract.
- Prefer returning values over mutating arguments.
- Keep data mapping separate from I/O, navigation, storage, logging, and rendering side effects.
- If a function has multiple abstraction levels, split by responsibility, not by arbitrary line count.
- Keep the main path easy to scan. Extract meaningful concepts, not every few lines.

## Layer Boundaries

- UI, screens, and routes compose behavior and render results; they should not own transport mapping or domain rules.
- Domain and mapping code should prefer pure functions and explicit inputs.
- API, storage, navigation, logging, and platform code belong at adapter or runtime boundaries.
- Keep dependency creation near the composition root. Use a factory only when it makes those dependencies explicit and reusable.
- Do not move code into `shared`, `utils`, `services`, or a new layer only because it might be reusable someday.

## TypeScript

- Prefer precise object, union, and literal types over loose records.
- Use `unknown` at untrusted boundaries, then narrow.
- Avoid `any`; if unavoidable, isolate it near the boundary and explain why only when the reason is not obvious.
- Avoid `as` and non-null assertions unless the invariant is established immediately nearby.
- Prefer discriminated unions for multi-state flows instead of boolean combinations.
- Keep exported types stable and local types close to their implementation.

## Readability

- For a non-trivial flow, describe it in plain language before implementation. Keep the code in the same conceptual order: input, guards, main operation, result.
- Use names that explain domain intent, not implementation mechanics.
- Keep conditions positive when possible.
- Replace nested branching with early returns when it improves scanning.
- Prefer simple arrays/maps/reducers only when the transformation remains obvious.
- Avoid chaining so much logic that intermediate intent disappears.
- Prefer named intermediate values when they make intent visible.
- Keep one operation together unless an extracted function names a real concept or responsibility.
- Keep comments for non-obvious constraints, business rules, external quirks, or the reason an essential guard exists.

## Preserve Essential Complexity

- Simplify how a guarantee is expressed, not the guarantee itself.
- Before removing a queue, lock, revision check, abort signal, or similar coordination mechanism, identify the overlap or lifecycle transition it prevents.
- Remove such a mechanism only when the current contract makes that case impossible or the replacement preserves the same behavior more clearly.
- If essential complexity remains, make the invariant visible through naming, structure, or one concise why-comment.

## React And React Native

- Keep render functions mostly declarative.
- Move data fetching, mutations, and view-model shaping into hooks or feature `lib/model` when the repo pattern supports that.
- Do not duplicate server state in local component state.
- Do not create inline objects/functions only to satisfy style; optimize only when there is a real stability need or local pattern.
- Keep screen/route files thin: params, guards, layout, and composition.

## Side Effects

Allowed side-effect boundaries:

- API clients and mutation functions
- storage adapters
- logging/monitoring adapters
- navigation handlers
- app/bootstrap/provider runtime effects

Inside domain and mapping code, prefer pure functions.

## Error Handling

- Validate and normalize untrusted data at the boundary where it enters.
- Do not repeat the same defensive checks throughout trusted internal code.
- Catch an error only to recover, translate it into the layer's contract, add useful context, or perform required cleanup.
- Do not catch and rethrow the same error, silently swallow it, or return a made-up default.
- Handle states supported by the actual contract. Do not add branches for imagined future inputs.

## Natural Code

- Prefer ordinary language features and repository conventions over custom mini-frameworks.
- Use domain names that make the code read like the problem being solved.
- Avoid ceremonial wrappers, repeated type aliases, configuration objects with one fixed option, and comments that narrate syntax.
- If the implementation needs a long explanation, first check whether the code or its boundaries can be simpler.
