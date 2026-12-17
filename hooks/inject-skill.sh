#!/usr/bin/env bash
# Prints part N of the wrds-influence skill body, for a SessionStart hook.
# Usage: inject-skill.sh <part> <parts-declared-in-hooks.json>
set -euo pipefail

# Claude Code caps each hook's stdout at 10,000 characters; awk counts bytes, which is never fewer.
readonly max_bytes=9500

part=${1:?part number}
declared=${2:?number of parts declared in hooks.json}
root=${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
skill="${root}/skills/wrds-influence/SKILL.md"

awk -v want="${part}" -v declared="${declared}" -v max="${max_bytes}" '
  NR == 1 && /^---$/ { frontmatter = 1; next }
  frontmatter { if (/^---$/) frontmatter = 0; next }
  /^## / && section != "" { sections[++n] = section; section = "" }
  { section = section $0 "\n" }
  END {
    sections[++n] = section
    for (i = 1; i <= n; i++) {
      if (length(sections[i]) > max) {
        printf "wrds-influence: a section is %d bytes, over the %d-byte hook limit\n", length(sections[i]), max > "/dev/stderr"
        exit 2
      }
      if (chunk[parts] != "" && length(chunk[parts]) + length(sections[i]) > max) parts++
      if (parts == 0) parts = 1
      chunk[parts] = chunk[parts] sections[i]
    }
    if (parts > declared) {
      printf "wrds-influence: the skill needs %d hook parts but hooks.json declares %d\n", parts, declared > "/dev/stderr"
      exit 2
    }
    if (want > parts) exit 0
    printf "wrds-influence skill, part %d of %d. It applies to all code work in this session.\n\n%s", want, parts, chunk[want]
  }
' "${skill}"
