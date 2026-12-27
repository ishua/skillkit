#!/bin/sh
# open-review.sh — open a revdiff review in an agterm overlay on top of the
# current agent session, block until the user closes it, and print whatever
# annotations the review produced.
#
# Usage:
#   open-review.sh [--follow] [--cwd DIR] [--pane left|right] [--target ID] \
#                  -- REVDIFF_ARGS...
#
# Output contract (stdout):
#   <source line> — annotations=<path> or recovered autosave: <file>
#   --- annotations --- — separator, then the annotation text
#   review closed (exit N): ... — ALWAYS the last line
#
# Annotation sources are mutually exclusive: a non-empty `-o` file is the only
# source; otherwise it is the newest autosave of this review under
# ~/.config/revdiff/history/<basename of --cwd>/, not strictly older than the
# marker created before the overlay opens, printed without its `## Diff`
# section.
#
# Exit codes:
#   0     — review closed
#   10    — annotations captured; they are printed to stdout
#   64    — bad usage
#   69    — missing dependency (agtermctl, revdiff) or not inside agterm
#   other — propagated from revdiff / the overlay

set -u

follow=0
cwd="$PWD"
pane=""
target="${AGTERM_SESSION_ID:-}"

usage() {
  echo "usage: open-review.sh [--follow] [--cwd DIR] [--pane left|right] [--target ID] -- REVDIFF_ARGS..." >&2
  exit 64
}

need_value() {
  [ "$#" -ge 2 ] || { echo "open-review.sh: $1 needs a value" >&2; exit 64; }
}

while [ $# -gt 0 ]; do
  case "$1" in
    --follow) follow=1; shift ;;
    --cwd)    need_value "$@"; cwd=$2; shift 2 ;;
    --pane)   need_value "$@"; pane=$2; shift 2 ;;
    --target) need_value "$@"; target=$2; shift 2 ;;
    --)       shift; break ;;
    -h|--help) usage ;;
    *) usage ;;
  esac
done
[ $# -gt 0 ] || { echo "open-review.sh: no revdiff arguments after --" >&2; exit 64; }

fail() { echo "open-review.sh: $*" >&2; exit 69; }

command -v agtermctl >/dev/null 2>&1 || fail "agtermctl not found on PATH"
[ "${AGTERM_ENABLED:-}" = "1" ] ||
  fail "not inside agterm (AGTERM_ENABLED unset) — give the user this command to run in their terminal: revdiff $*"
[ -n "$target" ] || fail "AGTERM_SESSION_ID is unset — pass --target <session-id>"
revdiff_bin="$(command -v revdiff 2>/dev/null)" ||
  fail "revdiff not found on PATH (brew install umputun/apps/revdiff)"

annotations="$(mktemp "${TMPDIR:-/tmp}/doc-review-annotations.XXXXXX")" ||
  fail "mktemp failed"
# Timestamp marker for the autosave search: its mtime is "this review started",
# so autosaves written by earlier reviews are ignored.
marker="$(mktemp "${TMPDIR:-/tmp}/doc-review-marker.XXXXXX")" || {
  rm -f "$annotations"
  fail "mktemp failed"
}

# The overlay shell gets the app's GUI PATH (no /opt/homebrew/bin), so revdiff
# must be launched by absolute path. The overlay runs the command via `sh -c`,
# so the whole line is built as ONE shell-safe argument.
quote() {
  printf "'"
  printf '%s' "$1" | sed "s/'/'\\\\''/g"
  printf "'"
}
cmd="$(quote "$revdiff_bin") -o $(quote "$annotations")"
for arg in "$@"; do
  cmd="$cmd $(quote "$arg")"
done

set -- agtermctl session overlay open "$cmd" --cwd "$cwd" --target "$target" --block
[ -n "$pane" ] && set -- "$@" --pane "$pane"
[ "$follow" -eq 1 ] && set -- "$@" --follow

status=0
"$@" || status=$?

# Print a text file with a newline after every line, including an unterminated
# last one, so our own closing line always starts on a fresh line.
print_body() {
  while IFS= read -r line || [ -n "$line" ]; do
    printf '%s\n' "$line"
  done < "$1"
}

# Newest revdiff autosave of this cwd written after the marker was created.
newest_autosave() {
  name="$(basename "$cwd")"
  hist=""
  for base in "${XDG_CONFIG_HOME:-$HOME/.config}/revdiff/history" "$HOME/.config/revdiff/history"; do
    if [ -d "$base/$name" ]; then
      hist="$base/$name"
      break
    fi
  done
  [ -n "$hist" ] || return 0
  newest=""
  for f in "$hist"/*; do
    [ -f "$f" ] || continue
    # `-nt` resolves to whole seconds on macOS, so an autosave written in the same
    # second the marker was created would look "not newer": skip only files that
    # are strictly older than the marker.
    if [ "$f" -ot "$marker" ]; then
      continue
    fi
    if [ -z "$newest" ] || [ "$f" -nt "$newest" ]; then
      newest="$f"
    fi
  done
  [ -n "$newest" ] && printf '%s\n' "$newest"
}

# Write the annotations part of an autosave to file $2: everything up to (not
# including) a line that is exactly `## Diff`, with leading and trailing blank
# lines trimmed. The diff itself is never written.
annotations_excerpt() {
  started=0
  blanks=0
  while IFS= read -r line || [ -n "$line" ]; do
    [ "$line" = "## Diff" ] && break
    if [ -z "$line" ]; then
      # Hold blank lines back until a non-blank line follows, so trailing
      # blanks never make it into the excerpt.
      [ "$started" -eq 1 ] && blanks=$((blanks + 1))
      continue
    fi
    started=1
    while [ "$blanks" -gt 0 ]; do
      printf '\n'
      blanks=$((blanks - 1))
    done
    printf '%s\n' "$line"
  done < "$1" > "$2"
}

# True when a file exists and holds at least one non-blank line.
has_content() {
  [ -s "$1" ] && grep -q '[^[:space:]]' "$1" 2>/dev/null
}

captured=0

if has_content "$annotations"; then
  # Annotations from the -o file win: the autosave is an alternative, not a
  # supplement, so it is not even looked at.
  echo "annotations=$annotations"
  echo "--- annotations ---"
  print_body "$annotations"
  captured=1
else
  rm -f "$annotations"
  recovered="$(newest_autosave)"
  if [ -n "$recovered" ]; then
    excerpt="$(mktemp "${TMPDIR:-/tmp}/doc-review-excerpt.XXXXXX")" || excerpt=""
    if [ -n "$excerpt" ]; then
      annotations_excerpt "$recovered" "$excerpt"
      if has_content "$excerpt"; then
        echo "recovered autosave: $recovered"
        echo "--- annotations ---"
        print_body "$excerpt"
        captured=1
      fi
      rm -f "$excerpt"
    fi
  fi
fi

rm -f "$marker"

if [ "$captured" -eq 1 ]; then
  echo "review closed (exit $status): annotations captured (see above)"
else
  echo "review closed (exit $status): no annotations captured"
fi

exit "$status"
