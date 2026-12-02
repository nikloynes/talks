# Contributing

## Workflow

- `main` is the integration branch. It is protected: nobody pushes to it directly.
- **One piece of work → one branch → one PR into `main`.** Work follows the chunks in
  [`plan.md`](plan.md) while it lasts. Keep each PR to a single chunk, or less.
- Fill in the PR template. CI must pass before review.
- **Humans merge PRs, once they are approved. Agents never merge PRs.**
- Address review feedback with **new commits** on the same branch (no force-push during
  review), and reply in each review comment's thread.
- `main`'s ruleset requires the **most recent reviewable push** (one that changes the PR's
  diff) to be approved by someone other than whoever pushed it. So if the reviewer pushes a
  content change to a PR themselves (for example an edit in GitHub's web editor), they can
  no longer approve it. Instead, ask the PR's author to make the change, or have them push a
  further content change before approving. Rewording or re-authoring commits doesn't help,
  because a push that leaves the diff unchanged isn't a reviewable push.
- Edits in GitHub's web editor skip the local hooks, and the editor suggests "Update <file>"
  as the message. Replace it with a Conventional Commit message, e.g. `docs: …`.

## Naming

| Thing | Format | Example |
| --- | --- | --- |
| Branch | `<type>/<kebab-case-description>` | `feat/arc-talk-template` |
| Commit | [Conventional Commit](https://www.conventionalcommits.org/), imperative mood, subject ideally ≤ 72 characters | `feat: add ARC talk template` |
| PR title | A Conventional Commit subject, with the branch's type | `feat: add ARC talk template` |

Types (lower case): `feat`, `fix`, `perf`, `build`, `chore`, `ci`, `docs`, `style`,
`refactor`, `test`. A scope is optional: `fix(arc-forum-2026): correct a date`.

All of this is **enforced**:

- locally, by the `commit-msg` pre-commit hook (see [Local setup](#local-setup));
- in CI, on every PR, by [`check-pr-conventions.sh`](.github/scripts/check-pr-conventions.sh):
  - every commit message (merge commits excepted) is a Conventional Commit;
  - the PR title is one too, and its type matches the branch's;
  - the PR title releases the same level as the commits (breaking > `feat` > `fix`/`perf` >
    anything else). This matters because a squash merge uses the PR title as the commit
    message, while a merge commit keeps the individual commits; either way the same
    version is released.

## Versioning and releases

Releases are automatic, using
[python-semantic-release](https://python-semantic-release.readthedocs.io/), and happen
**only from `main`**. When a PR is merged, the `Release` workflow reads the Conventional
Commit messages since the last tag and decides the next version:

| Commits since the last release | Release | Typical change here |
| --- | --- | --- |
| `fix:` or `perf:` | patch (`0.1.0` → `0.1.1`) | correct a slide, fix a style or a link |
| `feat:` | minor (`0.1.0` → `0.2.0`) | add a talk, add a site or template feature |
| breaking change (`feat!:` or a `BREAKING CHANGE:` footer) | minor while we are on 0.x (`major_on_zero = false`); `1.0.0` is a deliberate decision | rename or move a talk (its URL changes) |
| only `build:`, `chore:`, `ci:`, `docs:`, `refactor:`, `style:`, `test:` | no release | README, workflows, tooling |

It then tags the merge commit `vX.Y.Z` and creates a GitHub Release with the release notes.
**The version lives only in git tags and GitHub Releases**: there is no version file and no
`CHANGELOG.md`, so the release job never needs to push a commit to the protected `main`.
The [Releases page](../../releases) is the changelog.

Each PR gets a **Version preview** comment showing the version it would release.

So **choose commit types carefully**: they decide the version. Never create `v*` tags or
releases by hand. To check locally what would be released from `main`:

```bash
uvx --from python-semantic-release==10.7.0 semantic-release -c .releaserc.toml --noop version --print
```

## Local setup

You need [uv](https://docs.astral.sh/uv/) (or install pre-commit any other way).

```bash
uvx pre-commit@4.7.0 install    # installs both the pre-commit and commit-msg hooks
```

Before pushing, run what CI runs:

```bash
uvx pre-commit@4.7.0 run --all-files
```
