# Tracing feature

**Project home:** `features/tracing/` for execution scripts and trace tests. This guide owns the constrained card language, compilation, interpretation, and execution events.

## Architecture

- Compile the ordered Work Queue cards into program lines.
- Validate structure before execution. Report an unmatched END, OTHERWISE without an open CHECK, or unclosed block on the offending card.
- Interpret only the constrained card language. Never execute arbitrary source code.
- Emit line, variable, and call events. Gameplay/world/UI consumers use these events to synchronize Pip, the variable board, highlights, and status.
- Keep the trace deterministic and sufficiently detailed to explain which card caused a visible action.

## Comparison contract

Evaluation is based on observable behavior, not exact card text. Relevant outcomes include the printer destination, final `sent` value, deliveries, and the Director message. Keep evaluator expectations aligned with puzzle target data; do not make presentation code decide correctness.

## Change checklist

Add or update unit tests in `features/tracing/tests/` for parsing, validation, state transitions, and event order. Keep language translation/display separate from runtime semantics. Confirm malformed queues fail safely and identify a useful source card.
