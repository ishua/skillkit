# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
### Changed
### Fixed
### Removed

---

## [0.2.0] — 2026-12-27

### Added

- codex platform (`platforms/codex/`): codex-flavored `SKILL.md` with the
  frontmatter fields codex reads (`when_to_use`, `allowed-tools`) and the shared
  body, plus install manifest and instructions — dest base
  `~/.o3-cli/o3_plugin_agent/codex/`

### Changed

- `scripts/open-review.sh` now prints the captured annotations to stdout: their
  content follows the `annotations=<path>` line after a `--- annotations ---`
  separator, and stdout always ends with an explicit outcome line
  (`review closed (exit N): annotations captured (see above)` /
  `review closed (exit N): no annotations captured`)
- `scripts/open-review.sh`: annotation sources are now mutually exclusive — a
  non-empty `-o` file is the only source; when it is empty or absent, the
  script recovers the newest revdiff autosave of this review (under
  `~/.config/revdiff/history/<basename of --cwd>/`, picked by a time marker
  created before the overlay opens) and prints only its annotations part —
  the `## Diff` section is never printed
- `scripts/open-review.sh`: header comment trimmed to usage, purpose, output
  contract, annotation-source order, and exit codes
- `SKILL.md` step 3 rewritten: revdiff exits 0 even when annotations were saved
  via the quit prompt (observed live, twice), so the exit code is no longer
  trusted — the printed `review closed (exit N): …` line is the authoritative
  signal, and `annotations=` / `recovered autosave:` are alternatives, never
  both
- `SKILL.md` step 2: the review opens only after the owner's explicit
  confirmation — first explain what will be reviewed, then ask, then run the
  script once the owner says go

### Fixed
### Removed

- quiet-proactive mode from `SKILL.md` step 2 (opening the overlay without
  `--follow` and saying one line): the overlay never opens on the agent's own
  initiative anymore


---

## [0.1.0] — 2026-09-18

### Added

- `revdiff` skill: opens a revdiff review in an agterm overlay over the agent's
  own session — a document for review (`--only`), uncommitted changes of a
  file, a whole-branch diff against the base branch, or explicit refs
- `scripts/open-review.sh`: environment checks (agterm, agtermctl, revdiff),
  absolute-path launch, `--target`/`--cwd`/`--pane`/`--follow` handling, and
  annotation-file plumbing (`-o`) with exit-code propagation
- Install manifests and instructions for pi, omp, and opencode under
  `platforms/`
### Changed
### Fixed
### Removed


---
