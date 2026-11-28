
# Between Lines - AI Development Environment Bootstrap
# Run from the repository root:
# .\tools\bootstrap-ai.ps1

$ErrorActionPreference = "Stop"

Write-Host "`nInitializing AI development environment..." -ForegroundColor Cyan

# Directories
$directories = @(
    ".codex/rules",
    ".codex/agents",
    ".claude/rules",
    ".claude/agents",
    ".claude/skills",
    ".gemini",
    ".cursor/rules",
    "docs/ai",
    "docs/architecture",
    "docs/development"
)

foreach ($directory in $directories) {
    New-Item -ItemType Directory -Force -Path $directory |
        Out-Null
}

# Create files only if they do not already exist.
function New-ProjectFile {
    param(
        [string]$Path,
        [string]$Content
    )

    if (-not (Test-Path $Path)) {
        Set-Content -Path $Path -Value $Content -Encoding utf8
        Write-Host "Created: $Path" -ForegroundColor Green
    }
    else {
        Write-Host "Preserved: $Path" -ForegroundColor Yellow
    }
}

# Main shared AI instructions
New-ProjectFile "AGENTS.md" @'
# Between Lines - AI Development Instructions

## Project Overview
Between Lines is a Godot game development project.

## Technology Stack
- Godot 4.x
- GDScript
- GUT for automated testing
- Python for development and validation tools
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
- features/ groups feature-owned scenes, scripts, assets, content, resources, and tests.
- core/ contains systems shared across multiple features, including autoloads and project data.
- shared/ contains assets used by multiple features.
- tools/ contains development and validation utilities.
- docs/ contains project documentation.
- Keep feature implementation and tests together when practical.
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
- dev is the development branch.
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
'@

# Claude Code instructions
New-ProjectFile "CLAUDE.md" @'
# Between Lines - Claude Code Instructions

@AGENTS.md

## Claude-Specific Guidelines
- Inspect the relevant scene and scripts before editing.
- Explain the expected impact of changes.
- Prefer small, verifiable implementation steps.
- Use project documentation as the source of truth.
'@

# Gemini instructions
New-ProjectFile "GEMINI.md" @'
# Between Lines - Gemini CLI Instructions

@./AGENTS.md
'@

# Codex project configuration
New-ProjectFile ".codex/config.toml" @'
# Between Lines - Codex project configuration
# Add project-scoped Codex settings here when needed.
# Shared coding instructions are maintained in AGENTS.md.
'@

# Gemini configuration
New-ProjectFile ".gemini/settings.json" @'
{
  "context": {
    "fileName": ["AGENTS.md"]
  }
}
'@

# Claude configuration
New-ProjectFile ".claude/settings.json" @'
{
  "permissions": {
    "defaultMode": "default"
  }
}
'@

# Cursor project rules
New-ProjectFile ".cursor/rules/godot.mdc" @'
---
description: Between Lines Godot development conventions
globs: "**/*.gd,**/*.tscn,**/*.tres"
alwaysApply: false
---

Follow the repository instructions in AGENTS.md.

Use Godot 4.x syntax and the project's installed Godot version.

Preserve the existing architecture and naming conventions.

Run appropriate GDScript linting and tests after modifications.
'@

# Project design documentation
New-ProjectFile "DESIGN.md" @'
# Between Lines - Game Design Document

## Overview
Describe the game's concept, purpose, and target audience.

## Core Gameplay
Document the primary gameplay loop.

## Game Mechanics
Document player interactions and mechanics.

## Educational Design
Document learning objectives, programming concepts,
puzzle progression, and feedback mechanisms.

## User Experience
Document navigation, accessibility, and interface behavior.

## Progression
Document difficulty, levels, and player progression.

## Audio and Visual Direction
Document artistic and audio direction.

## Open Design Decisions
Track unresolved design questions.
'@

# Architecture documentation
New-ProjectFile "ARCHITECTURE.md" @'
# Between Lines - Technical Architecture

## Overview
Describe the technical architecture.

## Technology Stack
- Godot
- GDScript
- GUT
- Python development tools
- GitHub Actions

## Directory Responsibilities
Document the responsibilities of each project directory.

## Scene Architecture
Document major scenes and their relationships.

## Script Architecture
Document core systems and their responsibilities.

## Data Architecture
Document puzzle data, progression, and persistence.

## Testing Architecture
Document unit, integration, and puzzle validation.

## Build and Deployment
Document CI/CD and production export procedures.
'@

# Contribution guidelines
New-ProjectFile "CONTRIBUTING.md" @'
# Contributing to Between Lines

## Branching
- main: production
- dev: development
- feature/*: new features
- fix/*: bug fixes
- test/*: testing and experiments

## Commit Messages
Follow Commitizen commit conventions.

## Pull Requests
- Explain the change.
- Describe testing performed.
- Include screenshots for relevant UI changes.
- Ensure CI passes.

## Code Quality
Follow AGENTS.md and the existing code conventions.
'@

Write-Host "`nAI environment initialized successfully!" -ForegroundColor Green
Write-Host "Review generated files before committing." -ForegroundColor Cyan
