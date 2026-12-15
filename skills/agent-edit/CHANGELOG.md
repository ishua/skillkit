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

## [0.1.1] — 2026-12-15

### Added
### Changed
- Workflow: necessity check before drafting — when existing instructions
  already cover the requested behavior, find why they were not followed;
  a recommendation to change nothing is a valid outcome
- Workflow: verification after apply — the files are compared against
  their state immediately before the apply; on a mismatch, stop and
  report to the owner
- Submission format: "one change" defined as one logically coherent
  behavior change, possibly spanning several files; related edits are
  submitted together, independent changes separately
### Fixed
### Removed


---

## [0.1.0] — 2026-12-15

### Added

- `agent-edit` skill: authors, edits, and improves agent-facing files
  (AGENTS.md, SKILL.md, command prompt templates) through a loop — map →
  draft → self-check → submit → apply — one owner-approved change at a time
- Install manifest and instructions for pi under `platforms/pi/`
### Changed
### Fixed
### Removed


---
