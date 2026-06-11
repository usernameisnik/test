# Context-Resilience Guidelines for Long Agent Sessions

> Mitigation for the observability finding:
> **"Context overflow interrupts mid-implementation component integration."**

## What went wrong

During a large multi-feature session (V13.0 refactoring), an agent began
integrating a component (`MacroControlStep` → `ApprovalWizard.jsx`). The
conversation hit its token budget **mid-implementation** and context compaction
(`auto_summarisation_reached`) discarded the in-flight state — step rendering,
state management, and footer-button wiring — even though the rest of the session
succeeded (14/14 backend tests passing, 415 tool calls, zero tool errors).

This was **not** a planning or tool-use bug. The agent had the capability and was
actively implementing. It was a resource constraint: too much *uncommitted,
mid-implementation* state lived only in the volatile context window, so
compaction destroyed it.

## Root cause

Mid-implementation progress that exists *only* in the conversation context is
lost the moment the context window is compacted or exhausted. The longer and
more multi-feature a session, the higher the probability of hitting that limit
while something is half-done. Nothing forced the in-flight integration to be
persisted to durable storage (git) before the budget ran out.

## The rule: never hold in-flight work only in context

Make progress durable *outside* the context window so any post-compaction
session can resume deterministically.

### 1. Decompose before you start
Break a multi-feature refactor into independently shippable units. Each unit
should be small enough to finish and commit well inside a single context budget.
Integrating one component is one unit — not a sub-step of "do everything."

### 2. Commit incrementally — finish-and-commit, not batch-at-end
Commit each completed unit immediately. A committed component integration
survives compaction; an uncommitted one does not. Prefer many small commits over
one large end-of-session commit.

### 3. Checkpoint before the budget runs out
When approaching context limits **before** finishing a unit, write a checkpoint
that captures resumable state, then commit it:

- the target unit (e.g. "integrate `MacroControlStep` into `ApprovalWizard.jsx`")
- exactly what is done vs. remaining (rendering / state / footer buttons)
- the next concrete step

Use the template in [`.checkpoint.template.md`](.checkpoint.template.md).

### 4. Order risky integration first
Do the work most likely to be interrupted (cross-component integration) early in
the session while context budget is highest, not last.

## Resume protocol

A session that starts after a compaction or hand-off must:

1. `git log` to see the last durable state.
2. Read any `CHECKPOINT.md` for the remaining steps.
3. Continue from the recorded next step — do not restart completed units.
4. Delete `CHECKPOINT.md` once the unit is finished and committed.

## Verification

`scripts/verify_context_resilience.sh` asserts these guardrails are present and
that the checkpoint template carries every section a resuming session needs. Run
it with `make verify` or directly.
