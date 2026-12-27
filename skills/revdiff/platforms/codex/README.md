# revdiff — codex install

Copies the skill files into the codex plugin agent's skills directory.

Destination base: `~/.o3-cli/o3_plugin_agent/codex/` (skills live under `skills/`).

An agent (or human) applies `install-manifest.txt` — one `<source>::<dest>` pair
per line, sources relative to this directory, dests relative to the base — by
plain-copying each file (never symlinks).

This platform ships its own `SKILL.md`: it carries the frontmatter fields codex
reads (`name`, `description`, `when_to_use`, `allowed-tools`) and the same body
as the shared `../../SKILL.md`, with the helper-script path noted for this
layout. `VERSION` and `scripts/open-review.sh` are taken from the skill root
(`../../`).

After install, verify `scripts/open-review.sh` kept its executable bit:

```sh
chmod +x ~/.o3-cli/o3_plugin_agent/codex/skills/revdiff/scripts/open-review.sh
```

Runtime requirements on the machine: agterm + `agtermctl`, `revdiff`.
