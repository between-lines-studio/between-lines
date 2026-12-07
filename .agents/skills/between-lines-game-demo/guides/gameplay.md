# Gameplay feature

**Project home:** `features/gameplay/` (main/level scenes and orchestration). This guide owns the play session lifecycle and the relationships between player, queue, run, and result. It does not own puzzle definitions, world geometry, interpreter semantics, or UI styling.

## Core loop

Observe a target outcome → investigate office evidence → assemble a program from Work Queue cards → run it → compare the observed behavior → revise and learn.

The player reverse-engineers what the program does; the brief gives the requested outcome, not the rule or solution. A run should make execution observable and keep the office, runtime trace, and result aligned.

## Session flow

1. Present the Director's request and evidence.
2. Let the player investigate, gather cards, and build a queue.
3. Permit optional prediction without penalty where implemented.
4. Run the validated queue and drive visible actions from execution events.
5. Compare behavior against the challenge's target behavior.
6. Show approval or the first meaningful divergence and allow another attempt.

Do not script a successful or failed outcome independently of the executed program. Keep orchestration thin: challenge data belongs to `features/puzzles/`, execution belongs to `features/tracing/`, office behavior to `features/world/`, controls to `features/player/`, and presentation to `features/ui/` / `between-lines-ui`.

## Demo boundaries

The defined demo has exactly two short challenges. Do not add a third, timers, heavy scoring, answer-revealing hints, free-form code input, or an office-management layer as incidental gameplay changes.

## Change checklist

When changing session flow, identify which feature emits and consumes each event, preserve retry behavior, and update the relevant feature tests/docs. Avoid putting puzzle-specific branches into general session orchestration.
