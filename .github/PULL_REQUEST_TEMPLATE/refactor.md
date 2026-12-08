# ♻️ Refactor Pull Request

## Description

<!-- Describe what is being restructured, why the refactor is needed, and what improvement it provides. -->

## Jira Issue

<!-- Link the related Jira issue, for example: https://between-lines-studio.atlassian.net/jira/browse/BLS-123 -->

- [BLS-123](https://between-lines-studio.atlassian.net/jira/browse/BLS-123)

## Refactor Scope

- [ ] GDScript organization or structure
- [ ] Scene or node hierarchy
- [ ] Reusable components or systems
- [ ] Signals, events, or communication between nodes
- [ ] Resource or data organization
- [ ] UI or gameplay code organization
- [ ] Other

## Motivation

<!-- Explain the existing problem (e.g. duplication, tight coupling, unclear responsibilities) and why the refactor is beneficial. -->

## Changes Made

<!-- List the main structural changes. Do not describe intended gameplay changes here; a refactor should preserve existing behavior. -->

-

### Implementation Details

<!-- Explain the new structure, important design decisions, and affected scripts, scenes, nodes, or resources. -->

## Behavior Preservation

<!-- Describe the existing behavior that must remain unchanged and how you checked it. -->

- Expected behavior to preserve:
- Relevant scenes / systems:
- Any intentional behavior change (if applicable, explain why this should not be classified as a refactor):

## Testing / Validation

- [ ] Tested affected scenes in the Godot Editor
- [ ] Tested affected gameplay using the Godot runtime
- [ ] Compared relevant behavior before and after the refactor
- [ ] Passed relevant automated tests
- [ ] Verified affected signals, node references, and resource paths
- [ ] Godot project imports successfully
- [ ] Checked for errors or warnings in the debugger
- [ ] Verified save/load or data compatibility, if affected

### Test Results

<!-- Explain the scenarios tested and confirm whether existing behavior was preserved. -->

## Screenshots / Videos / Logs

<!-- Attach evidence when the refactor affects visible scenes or UI. Otherwise, leave this section blank. -->

## Checklist

- [ ] No intended gameplay or user-facing behavior changes
- [ ] Existing callers, signals, and dependencies were updated where necessary
- [ ] No broken scene, node, or resource references
- [ ] No unnecessary generated files or `.godot/` cache files
- [ ] No unrelated changes
- [ ] Documentation updated where necessary
