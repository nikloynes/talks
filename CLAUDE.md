# CLAUDE.md

Guidance for coding agents working in this repo. Read [`CONTRIBUTING.md`](CONTRIBUTING.md)
(workflow, naming, versioning) and [`plan.md`](plan.md) (the chunk you're working on) first.
Both apply in full.

## Workflow rules

- The integration branch is `main`. Branch from an up-to-date `main` and open the PR against
  `main` with `gh pr create`, filling in `.github/pull_request_template.md`.
- One plan chunk per PR, at most. If a chunk turns out too big, split it and say so in the
  PR.
- Never push to `main`, force-push during review, or change repo settings. **Never merge
  PRs: humans merge them once approved.**
- Branch `<type>/<kebab-case-description>`; commits and the PR title are Conventional
  Commits with a lower-case type; the PR title's type matches the branch and releases the
  same level as the commits. CI checks all of this
  (`.github/scripts/check-pr-conventions.sh`).
- Run `uvx pre-commit@4.7.0 install` once per clone, and `uvx pre-commit@4.7.0 run
  --all-files` before pushing. After pushing, watch `gh pr checks` and fix failures.
- If a design decision departs from `plan.md`, update `plan.md` in the same PR.

## Hard constraints

- Never create version tags or GitHub Releases by hand, and never add a version file or
  `CHANGELOG.md`. Releases are automatic from `main`; commit types decide the version:
  `fix:`/`perf:` → patch, `feat:` → minor, everything else → no release.
- Pin GitHub Actions by commit SHA, with the version in a comment.
- Talks contain only material the author has provided or approved: never invent content
  for a real talk.
