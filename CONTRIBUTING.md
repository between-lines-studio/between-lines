# Contributing to Between Lines

## Branching
- main: production
- dev: development
- feature-<description>: new features
- fix/*: bug fixes
- test/*: testing and experiments

## Local Git Hooks

Install [Lefthook](https://lefthook.dev/installation/) and run `lefthook install` from the repository root. On Windows, use Git for Windows, which includes the shell used by the `commit-msg` hook.

The `pre-commit` hook checks staged files for whitespace errors and conflict markers. For staged GDScript files, it also runs lint and formatting checks. Install GDScript Toolkit for those checks with `python -m pip install "gdtoolkit==4.5.0"`. Fix any reported issues and stage your fixes before retrying the commit.

## Commit Messages
Follow the commit message format defined in `.cz.toml`.

```text
<type>(<scope>): <JIRA-KEY> <description>
```

Example: `feat(combat): BLS-150 add parry timing window`

Lefthook checks each new local commit with `tools/validate-commit.sh`. Use a summary of up to 71 characters without a trailing period, and leave a blank line between the header and any body. You can use `cz commit` to create a guided commit if you have Commitizen installed.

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
