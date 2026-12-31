#!/usr/bin/env bash
# Installs the plugins in plugins.txt and the skills in skills.txt from their original authors.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

MARKETPLACE_REPO="https://github.com/notchanakan/chanakan-skills.git"

usage() {
  cat <<'USAGE'
Usage: ./install.sh [options]

  --list               Show plugin categories and skill sources
  --plugins CAT[,CAT]  Install plugins from these categories ("all" for every one)
  --skills SRC[,SRC]   Install skills from these sources ("all" for every one)
  --dry-run            Print the commands without running them
  -h, --help           Show this help

Example: ./install.sh --plugins design,writing --skills anthropics/skills
USAGE
}

sections() { sed -n 's/^\[\(.*\)\]$/\1/p' "$1"; }

# Print the entries of one [section], skipping blanks and comments.
entries() {
  awk -v want="[$2]" '/^\[/ { on = ($0 == want); next } on && NF && !/^#/ { print $1 }' "$1"
}

list() {
  local s
  echo "Plugin categories:"
  while read -r s; do printf '  %-20s %s\n' "$s" "$(entries plugins.txt "$s" | wc -l)"; done < <(sections plugins.txt)
  echo "Skill sources:"
  while read -r s; do printf '  %-42s %s\n' "$s" "$(entries skills.txt "$s" | wc -l)"; done < <(sections skills.txt)
}

# Expand "a,b" or "all" to section names, one per line; fail on unknown names.
resolve() {
  local file=$1 want=$2 s
  if [[ $want == all ]]; then sections "$file"; return; fi
  while read -r s; do
    [[ -z $s ]] && continue
    if ! sections "$file" | grep -Fxq -- "$s"; then
      echo "Unknown name: $s (see ./install.sh --list)" >&2
      return 1
    fi
    echo "$s"
  done < <(tr ',' '\n' <<<"$want")
}

need() { command -v "$1" >/dev/null || { echo "Missing required command: $1" >&2; exit 1; }; }

DRY=0
FAILED=()
run() {
  printf '+ %s\n' "$*"
  ((DRY)) && return 0
  "$@" </dev/null
}

PLUGINS="" SKILLS=""
[[ $# -eq 0 ]] && { usage; echo; list; exit 0; }
while [[ $# -gt 0 ]]; do
  case $1 in
    --list) list; exit 0 ;;
    --plugins) PLUGINS=${2:?--plugins needs a value}; shift 2 ;;
    --skills) SKILLS=${2:?--skills needs a value}; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -n $PLUGINS ]]; then
  cats=$(resolve plugins.txt "$PLUGINS") || exit 2
  need claude
  run claude plugin marketplace add "$MARKETPLACE_REPO" || exit 1
  # Ships with Claude Code; adding it again is harmless.
  run claude plugin marketplace add anthropics/claude-plugins-official || true
  while read -r c; do
    while read -r p; do
      run claude plugin install "$p" || FAILED+=("$p")
    done < <(entries plugins.txt "$c")
  done <<<"$cats"
fi

if [[ -n $SKILLS ]]; then
  srcs=$(resolve skills.txt "$SKILLS") || exit 2
  need npx
  while read -r s; do
    mapfile -t names < <(entries skills.txt "$s")
    ((${#names[@]})) || continue
    run npx -y skills add "$s" --skill "${names[@]}" -g -a claude-code -y || FAILED+=("skills from $s")
  done <<<"$srcs"
fi

if ((${#FAILED[@]})); then
  echo
  echo "Failed (${#FAILED[@]}):"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
((DRY)) && exit 0
echo "Done. Restart Claude Code to load everything."
