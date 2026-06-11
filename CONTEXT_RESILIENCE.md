# Context-Resilience Guidelines for Long Agent Sessions

> Mitigation for the observability finding:
> **"Context overflow interrupts mid-implementation component integration."**

## What went wrong

During a large multi-feature session, an agent began integrating a component
(`MacroControlStep` → `ApprovalWizard.jsx`) and the conversation hit its token
budget **mid-implementation**. Context compaction (`auto_summarisation_reached`)
then discarded the in-flight state — step rendering, state management, and
footer-button wiring — even though the rest of the session succeeded (14/14
backend tests passing, zero tool errors).

This was **not** a planning or tool-use bug. It was a resource constraint: too
much *uncommitted, mid-implementation* state lived only in the volatile context
window, so compaction destroyed it.

## Root cause

Mid-implementation progress that exists *only* in the conversation context is
lost the moment the context window is compacted or exhausted. The longer and
more multi-feature a session, the higher the probability of hitting that limit
while something is half-done.

## The rule: never hold in-flight work only in context

Make progress durable *outside* the context window so any post-compaction
session can resume deterministically.

### 1. Decompose before you start
Break a multi-feature refactor into independently shippable units. Each unit
should be small enough to finish and commit well inside a single context budget.
Integrating one component is one unit — not a sub-step of "do everything."

### 2. Commit incrementally — finish-and-commit, not batch-at-end
Commit each completed unit immediately. A committed component integration
survives compaction; an uncommitted one does not. Prefer many small commits
over one large end-of-session commit.

### 3. Checkpoint before the budget runs out
When approaching context limits **before** finishing a unit, write a checkpoint
that captures resumable state, then commit it:

- the target unit (e.g. "integrate `MacroControlStep` into `ApprovalWizard.jsx`")
- exactly what is done vs. remaining (rendering / state / footer buttons)
- the next concrete step

Use the template in `.checkpoint.template.md`.

### 4. Order risky integration first
Do the work most likely to be interrupted (cross-component integration) early in
the session while context budget is highest, not last.

## Resume protocol

A session that starts after a compaction or hand-off must:

1. `git log` to see the last durable state.
2. Read any `CHECKPOINT.md` for the remaining steps.
3. Continue from the recorded next step — do not restart completed units.
