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

## Check branch names before pushing

The `pre-push` hook runs [`tools/validate-branch-name.sh`](../../../tools/validate-branch-name.sh) and blocks a normal push when the current branch name does not follow the convention in [CONTRIBUTING.md](../../../CONTRIBUTING.md). Test it without pushing by setting `BRANCH_NAME` to a sample:

```powershell
$env:BRANCH_NAME = "ci/BLS-10-branch-name-validation/dainzt"
lefthook run pre-push --force
```

This valid example exits successfully. To verify rejection, try a short-lived branch with only two description words:

```powershell
$env:BRANCH_NAME = "ci/BLS-10-branch-validation/dainzt"
lefthook run pre-push --force
$env:BRANCH_NAME = $null
```

After changing `lefthook.yml`, run `lefthook install` again to install the configured hooks. Git hooks can be bypassed with `git push --no-verify`. GitHub Actions checks pull requests as a remote backstop before merge; it does not prevent branch pushes.
