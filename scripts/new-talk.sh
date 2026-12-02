#!/usr/bin/env bash
# Creates a new talk from talks/_template/index.qmd.
#
# Usage: scripts/new-talk.sh "My Talk Title" [--date YYYY-MM-DD]
#
# The talk goes in talks/<slug>/index.qmd, where <slug> is the title in lower case, with
# accents dropped and runs of anything but letters and digits turned into single hyphens.
# Its URL will be https://nikloynes.github.io/talks/<slug>/. The date defaults to today.
set -euo pipefail

usage() {
  echo "Usage: $0 \"My Talk Title\" [--date YYYY-MM-DD]" >&2
  exit 2
}

title=""
date=$(date +%F)
while (($#)); do
  case $1 in
    --date)
      (($# >= 2)) || usage
      date=$2
      shift 2
      ;;
    -h | --help) usage ;;
    -*) usage ;;
    *)
      [[ -z $title ]] || usage
      title=$1
      shift
      ;;
  esac
done
[[ -n $title ]] || usage
[[ $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || {
  echo "Date must look like YYYY-MM-DD, got: $date" >&2
  exit 2
}

repo_root=$(cd "$(dirname "$0")/.." && pwd)
template="$repo_root/talks/_template/index.qmd"

# Accented letters become plain ones where iconv can transliterate them (Ü -> U).
ascii_title=$(printf '%s' "$title" | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null || printf '%s' "$title")
slug=$(printf '%s' "$ascii_title" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')
[[ -n $slug ]] || {
  echo "Can't make a folder name from the title: $title" >&2
  exit 2
}
target="$repo_root/talks/$slug"
if [[ -e $target ]]; then
  echo "talks/$slug already exists: pick another title, or edit that talk." >&2
  exit 1
fi

# The title goes into a double-quoted YAML string, so escape backslashes and quotes.
yaml_title=${title//\\/\\\\}
yaml_title=${yaml_title//\"/\\\"}

mkdir -p "$target"
TITLE=$yaml_title DATE=$date awk '
  /^title: "TALK TITLE"$/ { print "title: \"" ENVIRON["TITLE"] "\""; next }
  /^date: TALK-DATE$/ { print "date: " ENVIRON["DATE"]; next }
  /^# Starter talk\./ { next }
  /^# \(Quarto never publishes this folder/ { next }
  { print }
' "$template" >"$target/index.qmd"

echo "Created talks/$slug/index.qmd"
echo "Preview it with: quarto preview talks/$slug/index.qmd"
