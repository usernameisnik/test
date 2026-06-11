# Asset Fidelity — User-Provided Assets Are the Canonical Source of Truth

These practices exist to prevent a specific failure mode observed in this project:

> The user was iteratively building a D&D RPG inventory/world system around their
> **own 512×512 card images**. The agent repeatedly ignored those images and
> substituted its **own** UI primitives instead — emoji icons, a collapsible
> "catalog picker", a generic `+ Item toevoegen` button — designing around
> invented placeholders rather than the assets the user actually supplied. The
> user had to correct this multiple times ("heb ik toch mijn eigen afbeeldingen
> voor avatar 512x512 gebruik je weer je eigen" — *I have my own 512×512 images
> for avatar, you're using your own again*), burning interaction cycles before
> the agent realigned.

The root cause was **not** a tool-use or rendering bug. It was a planning
failure: the agent never internalized the constraint *"the user's assets are the
source of truth"* and so kept regenerating solutions around its own defaults. The
rules below make that class of drift detectable and avoidable.

## 1. Treat user-provided assets as canonical — never substitute

When the user supplies concrete assets (images, icons, sprites, data files,
copy, color tokens, fixtures), those assets **are** the design. Your job is to
integrate them, not to approximate them.

- **Do** wire the user's actual files in as the rendered content (e.g. an
  `<img src="…/avatar_512.png">`, a card backed by the user's 512×512 PNG).
- **Do NOT** swap in emoji, icon-font glyphs, stock/placeholder art, a
  component-library widget, or a generated equivalent "for now." A placeholder
  that ships is a substitution the user did not ask for.
- If an asset is missing or you cannot locate it, **ask or stop** — do not paper
  over the gap with your own art and move on. A visible "asset not found" is
  better than a silent substitution.

## 2. Record the asset-source constraint in the plan, explicitly

Before building any UI that displays user content, write down — in the plan or
`PROGRESS.md` — one line naming the canonical asset source, e.g.:

> Canonical assets: user's `cards/*.png` (512×512). All item/avatar visuals
> render these directly. No emoji, no catalog picker art, no generated icons.

If you cannot state that line, you do not yet understand the task — clarify
before generating UI. Re-read this line at the start of every turn that touches
the relevant views, so it survives compaction and multi-turn drift.

## 3. A correction is a hard constraint, not a one-off nudge

The first time the user says "use my images, not your own," that is not feedback
on a single screen — it is a **standing constraint** for the whole feature.

- Restate the constraint back to the user in your own words and apply it
  everywhere it could recur, not just the spot they pointed at.
- Never re-propose the rejected pattern (emoji icons, generic `+ Item` button,
  catalog picker) in a later turn. Repeating a corrected mistake is the exact
  failure this document exists to stop.

## 4. Substitution-drift checklist (run before proposing UI for user content)

Ask yourself, every time:

1. **Whose assets am I rendering?** If the answer is "mine / a library's /
   generated" while the user has provided their own — **stop**, that is drift.
2. **Am I introducing a picker, placeholder, or icon set the user never asked
   for?** If yes, justify it against the canonical-source line in the plan, or
   drop it.
3. **Did the user already correct this once?** If yes, the rejected pattern is
   forbidden — do not reintroduce it under a new name.
4. **Could I render the user's real file here instead of an approximation?** If
   yes, do that.

If any answer reveals a substitution, fix the design before writing code, not
after the user catches it.
