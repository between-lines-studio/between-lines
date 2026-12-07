# ⚙️ CI / Workflow Pull Request

## Description

<!-- Describe the workflow change, why it is needed, and what problem it solves. -->

## Jira Issue

<!-- Link the related Jira issue, for example: https://between-lines-studio.atlassian.net/jira/browse/BLS-123 -->

- [BLS-123](https://between-lines-studio.atlassian.net/jira/browse/BLS-123)

## Workflow Details

### Affected Workflows

<!-- List the workflow files changed, e.g. .github/workflows/ci.yml. -->

-

### Changes Made

- [ ] Added or modified a workflow
- [ ] Updated workflow triggers or branch filters
- [ ] Added, removed, or modified jobs or steps
- [ ] Updated Godot setup, import, test, or export steps
- [ ] Updated dependency or cache handling
- [ ] Updated permissions, secrets, or environment configuration
- [ ] Updated artifacts or build outputs
- [ ] Updated workflow documentation

### Implementation Details

<!-- Explain the workflow logic, trigger conditions, job dependencies, and important configuration decisions. -->

## Testing / Validation

- [ ] Workflow YAML syntax and configuration are valid
- [ ] Workflow ran successfully for the relevant event (push / pull request / manual run)
- [ ] Relevant branches and branch filters were verified
- [ ] Godot project imports successfully, if the workflow performs an import
- [ ] Relevant automated tests or validation steps passed
- [ ] Build or export completed successfully, if applicable
- [ ] Required PR status checks remain enabled and enforceable
- [ ] No secrets or sensitive values appear in logs or artifacts

### Test Results

<!-- Link workflow runs and summarize passed, failed, skipped, or untested jobs. Explain any intentional skips. -->

- Workflow run:
- Result:
- Notes / limitations:

## Screenshots / Videos / Logs

<!-- Attach relevant workflow screenshots or link to GitHub Actions runs. Redact secrets and sensitive values. -->

## Checklist

- [ ] Workflow triggers only for the intended events and branches
- [ ] Permissions follow the principle of least privilege
- [ ] Secrets are referenced securely and are not hardcoded
- [ ] Required validation jobs were not unintentionally bypassed or weakened
- [ ] No unrelated workflow or project changes
- [ ] Documentation updated where necessary
