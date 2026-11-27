# between-lines

## Commit messages

Run `npm install` after cloning to install Commitlint and activate the Husky hooks.
Use `type(scope): BLS-123 imperative summary`, for example
`feat(player): BLS-132 add double jump`.

Approved types are `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`,
`ci`, `art`, `audio`, `level`, and `ui`. Use a lowercase scope and start the
summary with an imperative verb. The summary can contain up to 71 characters
and cannot end with a period. Imperative wording is checked during review.

For breaking changes, use `type(scope)!: BLS-123 imperative summary`, a
`BREAKING CHANGE:` footer, or both. Separate the optional body and footer with
blank lines.

To preview validation without committing, pipe a message into Commitlint.

```sh
echo 'feat(player): BLS-132 add double jump' | npm run --silent commitlint
```

If PowerShell blocks the npm script shim, use `npm.cmd` in place of `npm`.
