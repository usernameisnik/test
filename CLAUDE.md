# Working Practices

These practices exist to prevent a specific failure mode observed in this project:
a long, multi-feature session (e.g. the V13.0 refactor) exhausted the context
window **mid-integration** — a component was being wired into a larger view when
auto-summarisation/compaction triggered, and the in-flight integration state
(step rendering, state management, footer button logic) was lost even though the
rest of the session's work was sound (14/14 backend tests green, other features
shipped).

The root cause was not a planning or tool-use failure. It was a resource
constraint: work was held in conversation context instead of being durably
checkpointed, so when the token budget ran out the unfinished integration
vanished. The rules below make that class of loss impossible.

## 1. Checkpoint before you can lose work, not after

- Commit each self-contained unit the moment it is complete and coherent
  (a passing test file, a finished component, one wired-in integration step).
  Do not batch many features into one giant pending change.
- Before starting a **multi-component integration** (wiring a component into a
  larger view, touching rendering + state + control flow together), first write
  the plan to `PROGRESS.md` (see below). Treat the file — not the conversation —
  as the source of truth for "where am I."

## 2. Keep a durable progress ledger

When a task spans more than one component or more than a few steps, maintain a
`PROGRESS.md` at the repo root with:

- **Goal** — one line.
- **Done** — checked items, each mapped to a commit if possible.
- **In progress** — the *single* current step, with enough detail to resume cold
  (file paths, what's half-wired, what's left: e.g. "MacroControlStep: render +
  state done; footer button enable/disable logic NOT done").
- **Next** — the ordered remaining steps.

Update it as you go. If the context is compacted or the session restarts, this
file lets the next turn resume exactly where the last one stopped instead of
re-deriving (or silently dropping) the work.

## 3. Scope sessions to fit the budget

- Break large refactors (many features in one session) into independently
  shippable slices. Finish, commit, and verify one slice before opening the next.
- Prefer "implement + verify + commit one component" over "implement five
  components, then verify everything." The former is overflow-resilient; the
  latter loses everything past the cutoff.
- When approaching context limits, stop at the **next** clean checkpoint —
  commit and update `PROGRESS.md` — rather than pushing one more change that may
  be cut off half-written.

## 4. Integrations are the highest-risk step — make them atomic and resumable

A component integration (the exact thing that was interrupted) involves several
coupled edits. Do them in this order and commit at the first coherent stopping
point:

1. Render the component / step in its parent.
2. Wire its state in/out.
3. Wire control-flow (navigation, footer/enable-disable button logic).

After each numbered step, the tree should still be coherent enough to commit.
Never leave an integration spread across only the conversation buffer.
