# agent-edit — pi install

Copies the shared skill files into pi's user skills directory.

Destination base: `~/.pi/agent/` (skills live under `skills/`).

An agent (or human) applies `install-manifest.txt` — one `<source>::<dest>` pair
per line, sources relative to this directory, dests relative to the base — by
plain-copying each file (never symlinks).

The skill is markdown-only: no scripts, no executable bits to preserve, and no
runtime requirements beyond pi itself.
