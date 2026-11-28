# Contributing to Between Lines

## Commit messages

Install Python 3.10 or later and make sure `python --version` works in your terminal. Run this once per clone to activate the tracked Git hook.

```sh
git config --local core.hooksPath .githooks
```

Use the Jira-tagged commit format `type(scope): BLS-123 summary`.

```text
fix(puzzles): BLS-42 reset the timer
```

Allowed types are `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `ci`, `art`, `audio`, `level`, and `ui`. Start the scope with a lowercase letter or digit. The rest may also contain hyphens and underscores. Use `!` after the scope for a breaking change. Keep the summary under 72 characters, use an imperative verb, and omit the final period. Separate the header, optional body, and optional footer with blank lines.

GitHub Actions checks commits introduced by pull requests targeting `dev` or `main`. In the GitHub branch ruleset, require pull requests and the `Validate Commit Messages` check on both branches to block merges when validation fails.
