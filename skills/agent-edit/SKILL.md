---
name: agent-edit
description: |
  Author, edit, and improve agent-facing files: AGENTS.md, SKILL.md, and
  command prompt templates. Covers the full loop: map every place a rule
  lives, draft, self-check, submit one change at a time, apply after the
  owner's "ok". Use whenever the task is to create, change, or refine such
  a file, or to show such a change to the owner. Triggers: "edit AGENTS.md",
  "add a rule to AGENTS.md", "write a skill", "fix the prompt",
  «правь AGENTS.md», «создай скилл», «поправь промпт».
---

# Agent Edit

Edit agent-facing files — AGENTS.md, SKILL.md, command prompts and prompt
templates — through a loop: map → draft → self-check → submit → apply.
One owner-approved change at a time.

## Workflow

1. Map the rule: find every file that carries it; read each affected file
   in full; list the places to change. A contradiction between the places
   is a defect to fix, not to leave to "the stricter rule wins".
2. Gather facts read-only; mark every unknown fact with "?" and ask the
   owner; never invent a fact.
3. Check necessity: when existing instructions already cover the requested
   behavior, find why they were not followed — do not add a new rule
   beside an ignored one; a recommendation to change nothing is a valid
   outcome.
4. Draft the change by the drafting rules below.
5. Run the self-check; show its verdict together with the submission.
6. Submit the change in the submission format; wait for the owner.
7. On remarks: fix and resubmit the same change, full text again.
8. On "ok": apply — write the approved texts verbatim into the files.
9. Verify the applied change: compare the files against their state
   immediately before step 8. The difference must match exactly the
   approved change. On a mismatch, stop and report to the owner.
10. Next change: return to step 3; apply every lesson the owner has already
    given to each next proposal without a repeated explanation.

## Submission format

One change per submission; the owner confirms each before the next one.
One change is one logically coherent behavior change, even when it spans
several files: all of its edits are shown and approved together;
independent changes are separate submissions. Three blocks per place,
labels in the owner's conversation language («Сейчас» / «Будет» /
«Зачем» for a Russian-speaking owner):

- **Now** — the current text of the exact place being changed, in the
  file's language and in the owner's language (one version when they are
  the same; for a new file, state that it does not exist).
- **Will be** — the full final text of that place, in both languages the
  same way. Never shorten it: no "(as was)", no "...", no "the rest
  unchanged" — the owner does not reassemble text in their head or open
  files to compare.
- **Why** — 1–2 lines; lives in the submission only, never in the file.

When the owner references an agreement ("like in project X", "as we do
in Y"): read that project's AGENTS.md and follow its format; do not
invent one.

## Drafting rules

1. The language of an insertion equals the language of its file; an
   insertion in another language is a defect.
2. Changed meaning: rewrite the whole point as one thought; never stack a
   reinterpreting phrase on top of old text.
3. Rules hold actions only; "why" and "because" go to the Why block of
   the submission, not into the file.
4. An action sequence is a numbered list of steps, not prose with
   "before ...".
5. Define every referent before its first use; no list items without a
   subject, no repeated back-references ("this repo" twice).
6. The scope of the wording equals the scope of the rule: when the rule
   needs boundaries, name the exact items ("only in files A and B");
   never "outside file X" when X covers more than the rule.
7. One thought in one place; drop the duplicate (a heading "(read this
   first)" plus a bullet "Read this file in full" says it twice).
8. Write no rule for what a machine can compute; copy no list that a
   source already owns — point to the source.
9. Write a rule for its core case; do not append the cases where it does
   not apply.

## Self-check

Reread the draft as a cold reader — an agent of a fresh session without
this conversation's context. Check every item, then show an honest verdict
with the submission: "ready" or "doubts: ...".

1. The language of every insertion matches its file.
2. Every changed point reads as one whole thought; no stacked patches.
3. Actions only in the file; justifications live in the Why block.
4. Sequences are numbered steps.
5. A cold reader resolves every referent.
6. Boundaries, where the rule needs them, are named exactly.
7. No duplicated thought; no computed or copied lists; no case
   enumerations.
8. "Will be" is the complete final text.
9. Every place mapped in step 1 is covered consistently.
