#!/usr/bin/env bash
# File-status rendering, shared by gl (files in commits) and gs (working tree).
# Ports gs.rs status_colour / format_coloured_status.

# status::mark STATUS -> the status char, coloured (A green, M yellow, D/? red).
status::mark() {
  case "${1:0:1}" in
    A)   colour::green  A ;;
    M)   colour::yellow M ;;
    D)   colour::red    D ;;
    '?') colour::red    '?' ;;
    *)   printf '%s' "${1:0:1}" ;;
  esac
}

# status::render ROOT  < STATUS<TAB>REPO_PATH  -> PATH<TAB>COLOURED
# PATH is cwd-relative (and the fzf key); COLOURED is "<mark> <path>".
# Deduplicates by path.
#
# One awk pass rather than a bash loop: per-line $(…) subshells (path, mark)
# plus a string-scan dedupe made this O(n²) with ~3 forks per file, i.e.
# seconds for a few thousand changes. Same logic as path::rel_to_cwd and
# status::mark, which stay for single-item callers.
status::render() {
  awk -F"$TAB" -v root="$1" -v cwd="$(pwd -P)" '
    BEGIN {
      nb = split(cwd, b, "/")
      c["A"] = "\033[32mA\033[0m"; c["M"] = "\033[33mM\033[0m"
      c["D"] = "\033[31mD\033[0m"; c["?"] = "\033[31m?\033[0m"
    }
    $2 == "" { next }
    {
      nt = split(root "/" $2, t, "/")
      i = 1
      while (i <= nt && i <= nb && t[i] == b[i]) i++
      out = ""
      for (j = i; j <= nb; j++) out = out "../"
      for (j = i; j <= nt; j++) out = out t[j] "/"
      sub(/\/$/, "", out)
      if (out == "") out = "."
      if (out in seen) next
      seen[out] = 1
      ch = substr($1, 1, 1)
      printf "%s\t%s %s\n", out, (ch in c ? c[ch] : ch), out
    }'
}
