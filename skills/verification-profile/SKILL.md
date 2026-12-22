---
name: verification-profile
description: Choose the lightest defensible verification for code, config, documentation, skill, or dependency changes.
---

# Verification Profile

## Goal

Verify the actual risk introduced by the change, not every possible risk in the repo.

## Workflow

1. Inspect `package.json` scripts and any repo-specific docs before choosing commands.
2. For implementation work, finish the readability pass on the changed flow before final checks. Compare it with the intended behavior, including failure, cancellation, and cleanup where applicable. Keep this pass local and lightweight.
3. Match the touched files to the smallest useful verification profile below.
4. Run the command from the repo root. If you simplify further, rerun the affected checks on the final code.
5. If the ideal command is unavailable or too expensive, choose the closest available command and state the residual risk.
6. Do not create new tests by default. Run existing tests only when they already cover the touched behavior or the user asked for tests.

## Risk Tiers

| Risk | Typical changes | Verification posture |
| --- | --- | --- |
| Low | docs, comments, local copy, isolated styling, non-behavioral skill text | placeholder/link sanity or lint only when relevant |
| Medium | JS/TS utility, component, hook, query, mutation, form, route params, generated client adapter | typecheck/lint plus a targeted existing test or smoke path when available |
| High | auth, permissions, storage, native config, app bootstrap, routing guards, build config, API contract, data migration | run the strongest available project command and state any unverified runtime/platform risk |

## Profiles

| Change type | Minimal verification |
| --- | --- |
| Skill or agent instructions | `quick_validate.py <skill-dir>` for new/changed skills, plus a placeholder scan across changed files |
| Docs only | Link/path sanity check with `rg` or render-specific tooling if the format needs rendering |
| Code health cleanup | Prefer repo scripts such as `yarn quality:deps`, `yarn quality:deps:strict`, `yarn quality:duplicates`, then `yarn quality:base`; otherwise re-run the same `knip` or `jscpd` command on the touched scope and the narrowest lint/typecheck/build command |
| Local TypeScript utility | Typecheck when available; otherwise lint or the narrowest build script |
| React component or hook | `lint` plus `typecheck` when available |
| React route or app provider | `typecheck`; add route generation/build if the router requires generated output |
| TanStack Query mutation/query/cache | `typecheck`; add existing targeted tests only if already present |
| API/OpenAPI schema/client | Repo API lint/generate script, then typecheck |
| Styling-only web change | `lint`; add build only if class extraction, Tailwind config, or bundling can break |
| React Native JS-only screen/component | `typecheck` and `lint` |
| Expo app config, native deps, permissions, plugins | `expo:doctor`, `expo:install-check`, and `typecheck` |
| React Native native folders | Platform build or smoke command if available; otherwise state that native build was not run |
| Dependency or lockfile change | Install/check command already used by repo, then lint/typecheck or build depending on affected surface |
| Build, Vite, Metro, Electron, or TS config | Build or typecheck command that exercises the changed config |

## Command Selection

- Prefer exact project scripts such as `npm run typecheck`, `npm run lint`, `npm run build`, `npm run expo:doctor`, or `npm run lint:types`.
- Respect the package manager implied by lockfiles and existing scripts.
- Avoid full builds for tiny docs or instruction-only changes unless the change affects build configuration.
- For long-running or flaky checks, run the narrow command first and report why broader verification was skipped.

## Reporting

State the command and result plainly:

- `npm run typecheck` passed.
- `npm run lint` failed on pre-existing files outside the touched scope.
- Not run: native iOS build, because the change was JS-only and no native files changed.
