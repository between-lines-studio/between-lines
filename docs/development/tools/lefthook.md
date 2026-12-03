# Lefthook

Lefthook installs and runs the repository's local Git hooks. From the repository root, install it and enable the configured hooks:

```powershell
lefthook --version
lefthook install
```

## Run the pre-commit checks

The pre-commit hook checks staged files. Its GDScript lint and format commands run only when staged `.gd` files match the configured globs.

```powershell
git add .\features\example\example.gd
lefthook run pre-commit
```

The hook runs `gdlint` and `gdformat --check` from the uv-installed GDScript Toolkit. Ensure uv's tool commands are on `PATH`; see [uv](./uv.md) if Lefthook cannot find them.

When you create a commit, Lefthook also runs the `commit-msg` check. To check a message without committing, use the `bls check` commands in [Commitizen](./commitizen.md).
