---
name: revdiff
description: >
  Opens an interactive revdiff review in an agterm overlay on top of the agent's own session: a
  document (a plan, a spec) for reading and annotating, or the current changes / diff of the working
  tree or a branch. Blocks until the owner closes the review, then prints its annotations to stdout.
when_to_use: >
  Trigger on: «открой план для ревью», «открой изменения», «открой изменения плана», «покажи диф»,
  open revdiff, show diff, show me the changes, review the plan, open this for review, open the plan
  for review, put these changes in front of me, let me annotate this plan, let me review my changes
  — or when the agent wants to put its own changes in front of the owner for review.
allowed-tools: Bash(agtermctl *), Bash(*scripts/open-review.sh *)
---

<!-- codex platform copy of the shared skill: same workflow as ../../SKILL.md, frontmatter in the
fields codex reads (when_to_use, allowed-tools). -->

# revdiff — open a review in an agterm overlay

<critical>
The review runs in an agterm overlay over YOUR OWN session (`$AGTERM_SESSION_ID`). Never open the
overlay on `active` — that is the session the USER selected, not yours. Do not paste diffs into the
chat instead of opening the review.
</critical>

## Requirements

- agterm running with this shell inside it (`AGTERM_ENABLED=1`, `AGTERM_SESSION_ID` set) and
  `agtermctl` on PATH. Without agterm print the equivalent `revdiff …` command for the user to run
  in their terminal and stop.
- `revdiff` (`brew install umputun/apps/revdiff`).

## Step 1 — figure out what to open

| The user asks | revdiff arguments |
|---|---|
| Open a document for review («открой план для ревью») | `--only <path>` — the document opens as-is; single-file markdown gets a TOC pane |
| Changes of a specific document («открой изменения плана») | `--only <path>` — the uncommitted diff of that file against the last commit |
| Changes, nothing specific («открой изменения») | On a branch: `<base>` (e.g. `master`) — the whole branch diff plus uncommitted changes. On master/main: no refs — uncommitted changes only |
| Explicit refs | Positional: `HEAD~2 HEAD`, `main feature`, `--staged` |

Notes:

- If the path was not named in the request and is not obvious from the current work, ask.
- For the branch base use `master`, or `main` when there is no `master`. If it is still unclear
  what to diff against what, ask — one short question instead of guessing.
- Add `--untracked` when agent-created files should be part of the review.
- Optional: `--description "<one line>"` gives the reviewer context in the info popup (`i`).

## Step 2 — open the overlay

The overlay never opens on your own initiative. Before running anything:

1. Explain what will be reviewed: what changed, which files, and what to look at.
2. Ask the owner whether to open the review.
3. Only after the owner's explicit go, run the helper script from the skill directory — in this
   repository `../../scripts/open-review.sh`, installed next to this `SKILL.md` as
   `scripts/open-review.sh` (resolve its absolute path at runtime):

```sh
scripts/open-review.sh -- \
  --only docs/plans/auth-redesign.md \
  --description "plan after the scope discussion"
```

- `--follow` only when the owner asked to see the review now — it switches them to the overlay.
  Never add it on your own to grab their attention.
- `--cwd DIR` (default: current directory) and `--pane left|right` (overlay one split pane, sibling
  stays live) are optional.

The script checks the environment, resolves revdiff to an absolute path, opens the overlay with
`--target "$AGTERM_SESSION_ID" --block`, and exits with revdiff's status. Its stdout carries the
result: the captured annotations are printed there, and the last line always states the outcome —
`review closed (exit N): annotations captured (see above)` or `review closed (exit N): no
annotations captured`.

Manual fallback (when the script is not available), same mechanics — note the whole command is ONE
argument because the overlay runs it via `sh -c`, and the overlay shell has the app's GUI PATH (no
`/opt/homebrew/bin`), so revdiff must be an absolute path:

```sh
prog="$(command -v revdiff)"
agtermctl session overlay open \
  "$prog --only docs/plan.md --description 'what changed and why'" \
  --cwd "$PWD" --target "$AGTERM_SESSION_ID" --block
```

## Step 3 — read the outcome

Read the command's printed stdout, not the exit code: revdiff exits 0 even when annotations were
saved via the quit prompt (observed live, twice) — the exit code does not signal annotations. The
authoritative signal is the final line, which is always printed:

- `review closed (exit N): annotations captured (see above)` — the annotations are above it, after
  the `--- annotations ---` separator line. Read them and treat every one as a change request:
  apply the changes, do not argue or explain.
- `review closed (exit N): no annotations captured` — report one line and move on.

The two source lines are alternatives, never both:

- `annotations=<path>` — annotations were captured; their content follows after the
  `--- annotations ---` separator line.
- `recovered autosave: <file>` — the review exited without writing its annotation file, so the
  script recovered the newest autosave of this review (revdiff autosaves every review on quit under
  `~/.config/revdiff/history/<cwd-basename>/`) and printed it after the same separator. It names the
  file it recovered.

If the launch or the review failed (a non-zero status with nothing printed above it), diagnose with
`agtermctl session overlay result --target "$AGTERM_SESSION_ID" --json` (exit `127` = non-absolute
path; `1` with stderr = bad arguments) and `agtermctl session overlay text` to see what the overlay
rendered.

## Pitfalls

1. **Always `--target "$AGTERM_SESSION_ID"`.** `active` resolves to the user's selected session;
   an overlay opened there is invisible to you and confusing to them.
2. **Absolute path only.** A bare `revdiff` exits 127 in the overlay (GUI PATH), the overlay flashes
   shut with no visible error.
3. **`--cwd` explicitly.** The default is the session's current directory, which may be stale or not
   the repo you mean.
4. **One overlay slot per session** (shared with the HUD): a second `overlay open` replaces whatever
   is running. Close with `agtermctl session overlay close --target "$AGTERM_SESSION_ID"`.
5. `session text` / `session copy` read the pane UNDER the overlay; the overlay itself is read via
   `session overlay text` / `session overlay copy`.
6. **Owner's explicit go first.** Opening the overlay without the owner's explicit confirmation
   (Step 2) is a process violation, not a convenience.
