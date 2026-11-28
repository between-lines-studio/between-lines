# Contributing to Between Lines

## Branching
- main: production
- dev: development
- feature-<description>: new features
- fix/*: bug fixes
- test/*: testing and experiments

## Local Git Hooks

With [Lefthook](https://lefthook.dev/installation/) and Python available on your `PATH`, run these commands from the repository root to install the `pre-commit` and `commit-msg` hooks:

```sh
python -m pip install "gdtoolkit==4.5.0"
lefthook install
```

The pre-commit hook runs `gdlint` and `gdformat --check` on staged GDScript files and checks the staged diff for whitespace errors and conflict markers. The checks do not reformat files. Fix any reported issues and stage your fixes before committing again.

## Commit Messages
Commitizen validates messages using `.cz.toml`. The required format is:

```text
<type>(<scope>): <JIRA-KEY> <description>
```

Example: `feat(combat): BLS-150 add parry timing window`

To reject invalid messages locally, install pre-commit and enable its Commitizen hook:

```sh
python -m pip install pre-commit
pre-commit install --hook-type commit-msg
```

You can also create a guided commit with `cz commit` after installing Commitizen. GitHub Actions checks every commit in a pull request and fails CI if a message does not match `.cz.toml`.

## Pull Requests
- When a PR description is empty, its branch prefix selects the template. A conventional PR title prefix (such as `test:`) is used if the branch has no recognized type.
- `feat` / `feature`, `art`, `audio`, `level`, and `ui` use `feature.md`.
- `fix`, `refactor`, `chore`, and `ci` use their matching templates.
- `perf` uses `refactor.md`; `test` and `docs` use `chore.md`.
- Explain the change.
- Describe testing performed.
- Include screenshots for relevant UI changes.
- Ensure CI passes.

## Code Quality
Follow AGENTS.md and the existing code conventions.
