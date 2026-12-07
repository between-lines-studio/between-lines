# Contributing to Between Lines

## Branching

### Long-lived branches

| Branch | Purpose |
| --- | --- |
| `main` | Production and shipped builds; keep stable. |
| `develop` | Integration branch for the next release. |
| `release/<major>.<minor>.<patch>` | Stabilize a release, for example `release/1.2.0`. |

### Short-lived branches

Use this format for short-lived branches:

```text
<type>/<JIRA-KEY>[-<JIRA-KEY>...]-<short-description>/<author>
```

Examples: `feature/BLS-1-double-jump-mechanic/kaillouss`, `ci/BLS-8-BLS-10-auto-assignment-branch-validation/dainzt`

| Type | Use for | Example |
| --- | --- | --- |
| `feature` | New gameplay, mechanics, or systems | `feature/BLS-142-double-jump-mechanic/kaillouss` |
| `fix` | Bug fixes | `fix/BLS-310-camera-clipping-wall/kaillouss` |
| `bugfix` | Non-urgent bug fixes | `bugfix/BLS-310-camera-clipping-wall/kaillouss` |
| `hotfix` | Urgent production fixes | `hotfix/BLS-455-save-file-corruption/kaillouss` |
| `refactor` | Code cleanup without behavior changes | `refactor/BLS-305-input-event-system/kaillouss` |
| `perf` | Performance optimization | `perf/BLS-318-reduce-draw-calls/kaillouss` |
| `docs` | Documentation | `docs/BLS-335-development-setup-guide/kaillouss` |
| `test` | Tests | `test/BLS-330-combat-unit-tests/kaillouss` |
| `chore` | Maintenance and dependencies | `chore/BLS-340-update-pinned-packages/kaillouss` |
| `ci` | Pipeline and workflow changes | `ci/BLS-323-github-actions-nightly/kaillouss` |
| `art` | Models, textures, VFX, or animation | `art/BLS-201-boss-model-lod/kaillouss` |
| `level` | Level design and scenes | `level/BLS-178-forest-blockout-design/kaillouss` |
| `ui` | HUD and menus | `ui/BLS-190-inventory-screen-layout/kaillouss` |
| `audio` | Sound effects and music | `audio/BLS-233-footstep-sound-effects/kaillouss` |

### Branch naming rules

| Rule | Requirement |
| --- | --- |
| Casing | Use lowercase for the type, description, and author; preserve the Jira key's uppercase project prefix. |
| Separators | Use hyphens in descriptions; do not use spaces or underscores. |
| Description | Keep it to 3-5 hyphen-separated words. |
| Jira issues | Include one or more uppercase Jira keys before the description, separated by hyphens. |
| Author | Put the author's GitHub username in the final segment, especially for shared repositories. |
| Cleanup | Delete short-lived branches after merging. |
| Validation | Lefthook checks the current branch before pushing; GitHub Actions checks pull requests as a backstop before merge. |

## Local Git Hooks

Install [Lefthook](https://lefthook.dev/installation/) and run `lefthook install` from the repository root. On Windows, use Git for Windows, which includes the shell used by the `commit-msg` hook. See the [development setup guide](docs/development/setup.md) for installation steps and the [Lefthook guide](docs/development/tools/lefthook.md) for commands.

| Hook | Runs when | Checks |
| --- | --- | --- |
| `pre-commit` | Before a commit | Whitespace and conflict markers in staged files; lint and formatting for staged GDScript files. |
| `commit-msg` | When a commit message is created | Validates the message with `tools/validate-commit.sh`. |
| `pre-push` | Before a push | Runs `tools/validate-branch-name.sh` to validate the current branch name. |

See the [GDScript Toolkit guide](docs/development/tools/gdtoolkit.md) for installing and running the GDScript checks. Fix reported issues, stage your fixes, and retry the commit.

## Commit Messages
Use the format defined in `.cz.toml`:

```text
<type>(<scope>): <JIRA-KEY> <description>
```

Example: `feat(combat): BLS-150 add parry timing window`

| Part | Requirement |
| --- | --- |
| Type and scope | Use a type and lowercase scope allowed by `.cz.toml`. |
| Jira key | Include an uppercase key such as `BLS-150`. |
| Description | Use an imperative summary of at most 71 characters; do not end it with a period. |
| Body | If adding a body, leave a blank line after the header. |
| Validation | Lefthook checks each local commit. Use `cz commit` for the guided prompt or see the [Commitizen guide](docs/development/tools/commitizen.md) for manual checks. |

## Pull Requests
The workflow selects a template by branch or PR title; a `template:*` label overrides the selection. It fills or updates the description while preserving edited content under matching headings.

| Branch or title type | Template |
| --- | --- |
| `feat`, `feature`, `art`, `audio`, `level`, `ui` | `feature.md` |
| `fix`, `bugfix`, `hotfix` | `fix.md` |
| `refactor`, `perf` | `refactor.md` |
| `chore`, `test`, `docs` | `chore.md` |
| `ci` | `ci.md` |

| PR checklist item | What to include |
| --- | --- |
| Change | Explain what changed and why. |
| Testing | Describe tests and validation performed. |
| Screenshots | Include them for relevant UI changes. |
| CI | Ensure required checks pass. |

## Code Quality

| Area | Guidance |
| --- | --- |
| Project conventions | Follow [AGENTS.md](AGENTS.md) and existing code conventions. |
| GDScript | Run lint and format checks; see the [GDScript Toolkit guide](docs/development/tools/gdtoolkit.md). |
| Tests | Add GUT tests for appropriate game logic and report the results. |
| Generated files | Do not commit generated build artifacts or `.godot` cache files. |
