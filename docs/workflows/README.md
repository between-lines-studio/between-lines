# GitHub Actions Workflows

Workflow definitions live in [`.github/workflows/`](../../.github/workflows/). This guide summarizes when each workflow runs and what it does; the YAML files remain the source of truth.

Lefthook's local `pre-push` hook blocks ordinary pushes with invalid branch names. The GitHub Actions workflow checks pull requests as a backstop, catching invalid branch names before merge if the local hook was skipped or bypassed.
Keep the branch pattern passed by the caller aligned with the [local pre-push validator](../../tools/validate-branch-name.sh).

| Workflow | Triggers | Purpose and result |
| --- | --- | --- |
| [CI Validation](../../.github/workflows/ci.yml) | Push to any branch; pull requests targeting `develop` or `main`; reusable call; manual dispatch. | Imports the Godot project, runs GDScript lint and format checks, and runs GUT when the add-on and tests are present. Produces a validation status, not a build artifact. |
| [PR Branch Name Validation](../../.github/workflows/pr-branch-name-validation.yml) | Pull request opened, synchronized, reopened, or marked ready for review. | Calls the [shared reusable workflow](https://github.com/between-lines-studio/.github/blob/main/docs/workflows/branch-name-validation.md) with this repository's branch naming pattern. Invalid names fail the check; `main`, `develop`, and `release/<major>.<minor>.<patch>` are allowed. |
| [Development Build](../../.github/workflows/dev-build.yml) | Push to `develop` or `test/**`; manual dispatch. | Runs CI, then exports and packages a Windows debug build if the Windows export preset exists. Uploads the `between-lines-dev` artifact for 14 days. If the preset is absent, export is skipped with a warning. |
| [Production Build](../../.github/workflows/production-build.yml) | Push to `main`; manual dispatch. | Runs CI, requires the Windows export preset, exports and packages a Windows release candidate, then uploads `between-lines-production` for 90 days. |
| [Steam Publish](../../.github/workflows/steam-publish.yml) | Manual dispatch with a production build run ID. | Downloads that run's production artifact, verifies its checksum, and publishes it using SteamCMD. |
| [PR Assignment](../../.github/workflows/pr-assignment.yml) | Pull request opened, reopened, or marked ready for review. | Calls the [shared reusable workflow](https://github.com/between-lines-studio/.github/blob/main/docs/workflows/pr-assignment.md) to assign the PR author and request reviewers. |
| [PR Template by Branch](../../.github/workflows/pr-template-by-branch.yml) | PR opened, template label added, branch synchronized, or title edited. | Selects a template by branch or title (`template:*` labels override), filling or updating the description while preserving matching edited sections. |

## Build and publish flow

1. CI validation runs for pushes and applicable pull requests; the development and production build workflows also depend on it passing.
2. Development builds are optional until a Windows export preset is configured; without it, the workflow reports a warning and skips the export.
3. Production builds fail if the Windows export preset is missing. A successful build uploads the production artifact with its SHA-256 checksum.
4. Steam publishing is started manually with the run ID of a production build. It verifies the downloaded artifact before uploading.

## Steam publishing configuration

Configure these values in GitHub Actions settings. Store secret values only as GitHub secrets; do not put them in the repository or logs.

| Name | GitHub setting | Used for |
| --- | --- | --- |
| `STEAM_APP_ID` | Repository variable | Steam application ID for the upload. |
| `STEAM_DEPOT_ID` | Repository variable | Steam depot receiving the build. |
| `STEAM_USERNAME` | Secret | SteamCMD account login. |
| `STEAM_CONFIG_VDF_BASE64` | Secret | Encoded Steam authentication configuration. |
| `steam-publishing` | Environment | Environment protection and deployment controls for Steam publishing. |

## Version note

The CI, development-build, and production-build workflows currently pin Godot 4.2.2, while `project.godot` declares Godot 4.7 features. Local and CI results may differ until the workflow versions are aligned.
