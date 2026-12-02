#!/usr/bin/env bash
# Checks a pull request against the naming conventions in CONTRIBUTING.md:
#
#   1. every commit (merge commits excepted) is a Conventional Commit with a lower-case type;
#   2. the PR title is a Conventional Commit subject too;
#   3. the PR title releases the same level (none/patch/minor/breaking) as the commits taken
#      together, so a squash merge (which uses the title) and a merge commit (which uses
#      the commits) release the same version;
#   4. the branch is named <type>/<kebab-case-description>, with the PR title's type.
#
# Environment: BASE_SHA, HEAD_SHA, PR_TITLE, BRANCH; optionally PRE_COMMIT, the command
# that runs pre-commit (default: uvx pre-commit@4.7.0).
#
# Run locally, e.g.:
#   BASE_SHA=$(git merge-base origin/main HEAD) HEAD_SHA=$(git rev-parse HEAD) \
#   PR_TITLE="feat: add a talk" BRANCH=$(git branch --show-current) \
#   .github/scripts/check-pr-conventions.sh
set -euo pipefail

: "${BASE_SHA:?}" "${HEAD_SHA:?}" "${PR_TITLE:?}" "${BRANCH:?}"
PRE_COMMIT=${PRE_COMMIT:-uvx pre-commit@4.7.0}

# The types python-semantic-release understands. Keep in sync with .pre-commit-config.yaml.
TYPES="feat|fix|perf|build|chore|ci|docs|style|refactor|test"
SUBJECT_PATTERN="^($TYPES)(\([a-z0-9._/-]+\))?!?: [^ ].*$"
BRANCH_PATTERN="^($TYPES)/[a-z0-9]+(-[a-z0-9]+)*$"
BREAKING_SUBJECT_PATTERN="^[a-z]+(\([^)]*\))?!:"
LEVEL_NAMES=("nothing" "a patch" "a minor version" "a breaking change")

failed=0
fail() {
  echo "::error::$*"
  failed=1
}

# Prints the release level of a commit message: 0 none, 1 patch, 2 minor, 3 breaking.
release_level() {
  local message=$1
  local subject=${message%%$'\n'*}
  if [[ $subject =~ $BREAKING_SUBJECT_PATTERN ]] \
    || grep -qE '^BREAKING[ -]CHANGE: ' <<<"$message"; then
    echo 3
  elif [[ $subject =~ ^feat[\(:] ]]; then
    echo 2
  elif [[ $subject =~ ^(fix|perf)[\(:] ]]; then
    echo 1
  else
    echo 0
  fi
}

# 1. Commit messages
commits_level=0
message_file=$(mktemp)
trap 'rm -f "$message_file"' EXIT
for sha in $(git rev-list --no-merges "$BASE_SHA..$HEAD_SHA"); do
  git log -1 --format=%B "$sha" >"$message_file"
  subject=$(head -1 "$message_file")
  if ! hook_output=$($PRE_COMMIT run conventional-pre-commit --hook-stage commit-msg \
    --commit-msg-filename "$message_file" 2>&1) || ! [[ $subject =~ $SUBJECT_PATTERN ]]; then
    fail "Commit ${sha:0:7} is not a Conventional Commit (lower-case type, one of ${TYPES//|/, }): $subject"
    echo "$hook_output"
    continue
  fi
  level=$(release_level "$(cat "$message_file")")
  ((level > commits_level)) && commits_level=$level
done
echo "Commits release: ${LEVEL_NAMES[commits_level]}"

# 2. and 3. PR title
if ! [[ $PR_TITLE =~ $SUBJECT_PATTERN ]]; then
  fail "PR title is not a Conventional Commit subject (lower-case type, one of ${TYPES//|/, }): $PR_TITLE"
else
  title_type=${PR_TITLE%%[(!:]*}
  title_level=$(release_level "$PR_TITLE")
  echo "PR title releases: ${LEVEL_NAMES[title_level]}"
  if ((title_level != commits_level)); then
    fail "On a squash merge the PR title would release ${LEVEL_NAMES[title_level]}, but its commits release ${LEVEL_NAMES[commits_level]}. Make the title's type match the highest-impact commit (breaking > feat > fix/perf > anything else), with '!' for a breaking change."
  fi
fi

# 4. Branch name (Dependabot names its own branches)
if [[ $BRANCH == dependabot/* ]]; then
  echo "Branch: $BRANCH (Dependabot, not checked)"
elif ! [[ $BRANCH =~ $BRANCH_PATTERN ]]; then
  fail "Branch '$BRANCH' is not named <type>/<kebab-case-description> (type one of ${TYPES//|/, })"
elif [[ -n ${title_type:-} && ${BRANCH%%/*} != "$title_type" ]]; then
  fail "Branch '$BRANCH' has type '${BRANCH%%/*}', but the PR title has type '$title_type'"
fi

exit "$failed"
