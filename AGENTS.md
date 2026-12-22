# Between Lines - AI Development Instructions

## Project Overview
Between Lines is a Godot game development project.

## Technology Stack
- Godot 4.x
- GDScript
- GUT for automated testing
- GDScript or shell for development tools; no Python files in this repository
- Git and GitHub
- GitHub Actions for CI/CD

## General Rules
- Follow the installed Godot version and its documentation.
- Use Godot 4 syntax. Never generate Godot 3 syntax.
- Prefer GDScript for native game functionality.
- Do not introduce unnecessary dependencies.
- Preserve the existing project architecture.
- Never modify project settings without explaining the reason.
- Do not commit generated build artifacts or .godot cache files.
- Never expose credentials, tokens, or secrets.

## Architecture Rules
- features/ groups feature-owned scenes, scripts, assets, content, resources, and tests together.
- core/ contains systems shared across multiple features, including autoloads and project data.
- shared/ contains assets used by multiple features.
- tools/ contains development and validation utilities.
- docs/ contains project documentation.
- Keep a feature's implementation and tests inside that feature when practical.
- Put cross-feature behavior in core/ only when multiple features depend on it.

## Coding Rules
- Use snake_case for variables and functions.
- Use PascalCase for classes and node types.
- Use descriptive names.
- Avoid unnecessary global singletons.
- Keep scripts focused on one responsibility.
- Use signals for appropriate event-driven communication.
- Prefer typed GDScript where practical.

## Testing Rules
- Run GDScript linting after modifying GDScript.
- Run gdformat checks.
- Add GUT tests for appropriate game logic.
- Validate puzzle execution and expected results.
- Do not claim tests passed unless they were actually executed.

## Git Rules
- Follow Commitizen commit conventions.
- Use feature branches for development.
- develop is the integration branch.
- main is the production branch.
- Never push directly to main.
- Use pull requests for integration.

## AI Agent Rules
- Inspect existing files before modifying them.
- Explain significant architectural decisions.
- Do not invent APIs or project functionality.
- Ask before introducing major dependencies.
- Prefer minimal, maintainable changes.
- Update relevant documentation when architecture changes.
