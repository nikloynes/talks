# Plan: Quarto talks, rendered and published by GitHub Actions

Goal: create a new talk with one command (or by adding one folder with one `index.qmd`), then
push. CI renders every PR and, on merge to `main`, publishes the site (a talk index page + each
talk as reveal.js slides) to GitHub Pages.

Three sources:

- **Mechanism** from [paddyroddy/talks](https://github.com/paddyroddy/talks): project layout,
  talk listing, CI. Only the mechanism is copied: none of his content, branding or personal
  tooling.
- **Look and feel** from [nikloynes/destiny-arcforum-slides](https://github.com/nikloynes/destiny-arcforum-slides)
  (itself based on the [UCL ARC Quarto slides template](https://github.com/UCL-ARC/assets-and-templates/tree/main/quarto-slides)):
  black background, ARC banner, title-slide partial, `style.css`. Only the template is
  copied: none of the DESTinY talk content.
- **Versioning and commit conventions** from
  [ucl-ai/lab-meeting-transcript-tools](https://github.com/ucl-ai/lab-meeting-transcript-tools):
  enforced Conventional Commits and automatic semantic-version releases from `main`.

## Repo layout and URLs

The Quarto project lives in `talks/`, not at the repo root. The site root is `talks/`, so
nothing doubles up in the URL:

```text
talks/                          ← repo root (README, plan.md, LICENSE, .github/, scripts/)
└── talks/                      ← Quarto project root = site root
    ├── _quarto.yml             shared settings for every talk
    ├── _assets/                css, title-slide partial, ARC images
    ├── _template/index.qmd     starter talk (never published: `_` prefix)
    ├── index.qmd               the talk listing page
    ├── 404.qmd
    └── my-talk/index.qmd       ← https://nikloynes.github.io/talks/my-talk/
```

(GitHub Pages serves a project repo at `https://<user>.github.io/<repo>/`. If the project sat at
the repo root with talks in a `talks/` sub-folder, URLs would be `.../talks/talks/my-talk/`.)

## What we take from the mechanism reference, and what we drop

| paddyroddy/talks has | Here |
| --- | --- |
| Quarto `website` project; shared reveal.js defaults in `_quarto.yaml` | **Keep** (settings from the ARC template instead of his) |
| One folder per talk: `<slug>/index.qmd` with front matter | **Keep** (inside `talks/`) |
| Root `index.qmd` listing all talks in a table, sorted by date | **Keep** |
| `404.qmd` | **Keep** |
| Publish via his composite action → `quarto publish gh-pages` (needs a hand-made `gh-pages` branch and `contents: write`) | **Replace** with the official `actions/upload-pages-artifact` + `actions/deploy-pages` (no extra branch, least privilege) |
| Render on PRs, publish only on `main` | **Keep** |
| GoatCounter analytics, human.json, his logo/SCSS, hide-title-slide JS | **Drop** |
| Slugify Lua filter + QR-code include | **Drop** (maybe later, chunk 6) |
| Jupyter execution + cache + `requirements.txt` | **Drop for now** (optional, chunk 6) |
| Vale, typos, prettier, pre-commit via his hooks repo, Renovate, add-to-project, lychee links | **Drop** (basic pre-commit hooks in chunk 1; link checking possibly in chunk 6) |
| All talks, figures, extensions | **Not copied** |

## What we take from the ARC template

| destiny-arcforum-slides has | Here |
| --- | --- |
| `_quarto.yml` reveal.js settings (incremental, slide numbers, margin, black bg/white text, mermaid `neutral`, `markdown+emoji`) | **Keep**, moved into the shared `talks/_quarto.yml` |
| `css/style.css` (title size, inverted banner/logo, helper classes: `.compressed-list`, `.no-bullet`, `.vcenter`, `.small-caption`, `.fade-dim`, mermaid/table fixes) | **Keep** → `talks/_assets/css/style.css` |
| `templates/title-slide.html` partial, including the credit line to the ARC template | **Keep** → `talks/_assets/templates/title-slide.html` |
| `images/arc-banner.svg`, `images/arc-logo.svg`, `images/placeholder.svg` | **Keep** → `talks/_assets/images/` |
| Two entry files (`banner-slides.qmd`, `logo-slides.qmd`) that `include` a shared `_content.qmd` | **Simplify**: one `index.qmd` per talk; banner is the default, logo is a front-matter switch (see below) |
| `_content.qmd`, `_deet-*.qmd`, `sagar_map.py`, talk images, `package.json` | **Not copied** |

### Simplified template logic

- All shared settings, CSS, the title-slide partial and the ARC images are wired up once in
  `talks/_quarto.yml`. A talk's `index.qmd` holds only its front matter and slides; no
  per-talk `format:` block is needed.
- The banner style is the default. A talk that wants the logo style sets one front-matter
  key; anything else can still be overridden per talk.
- `talks/_template/index.qmd` is a commented starter talk with placeholder slides that show
  the helper classes. Quarto ignores `_`-prefixed paths, so it is never published.
- `scripts/new-talk.sh "My Talk Title"` creates `talks/<slug>/index.qmd` from the template,
  with the title and today's date filled in. It refuses to overwrite an existing talk.

## Versioning and conventions

Taken from `lab-meeting-transcript-tools`. Only the versioning and commit-message mechanism is
copied, not its Python tooling (ruff, tests, coverage and so on).

### Naming

| Thing | Format | Example |
| --- | --- | --- |
| Branch | `<type>/<short-kebab-description>` | `feat/arc-talk-template` |
| Commit | Conventional Commit, imperative, subject ≤ 72 chars | `feat: add ARC talk template` |
| PR title | Same as a commit subject: it becomes the commit message on a squash merge | `feat: add ARC talk template` |

Types: `feat`, `fix`, `perf`, `docs`, `ci`, `chore`, `test`, `refactor`, `style`, `build`.
The branch type matches the PR's main commit type.

### What the commit types mean for a talks repo

| Commits since the last release | Release | Typical change here |
| --- | --- | --- |
| `fix:` / `perf:` | patch (`0.1.0` → `0.1.1`) | correct a slide, fix a broken style or link |
| `feat:` | minor (`0.1.0` → `0.2.0`) | add a talk, add a site/template feature |
| `feat!:` or a `BREAKING CHANGE:` footer | minor while on 0.x (`major_on_zero = false`); `1.0.0` is a deliberate decision | rename/move a talk (its URL changes) |
| only `docs:`, `ci:`, `chore:`, `test:`, `refactor:`, `style:`, `build:` | no release | README, workflows, tooling |

### Enforcement

- **Locally:** pre-commit with the `conventional-pre-commit` hook at the `commit-msg` stage
  (`pre-commit install` installs both stages), plus basic file hygiene hooks.
- **In CI, on every PR:**
  - every commit in the PR is checked against Conventional Commits (as in the reference);
  - the PR title is checked the same way (squash merges are allowed here), and must release
    the same level as the commits (breaking > `feat` > `fix`/`perf` > anything else), so a
    squash merge and a merge commit release the same version;
  - the branch name must match `<type>/…`, with the PR title's type;
  - pre-commit runs on all files.
- **Version preview:** a sticky PR comment shows the current version and the version that
  merging the PR would release (as in the reference).

### Releases: tags and GitHub Releases only

Same tool as the reference
([python-semantic-release](https://python-semantic-release.readthedocs.io/)), run on every
push to `main`. It reads the commits since the last `vX.Y.Z` tag, decides the next version, then
**creates the tag and a GitHub Release with grouped release notes**.

The difference from the reference is deliberate. There, the release job commits a version bump
and `CHANGELOG.md` straight to `main`. Here, the ruleset on `main` requires a PR and has no
bypass actors, so that push would be refused. Tags aren't covered by the ruleset. So:

- the version lives only in git tags (there is no version file to bump);
- the changelog is the list of GitHub Releases, not a `CHANGELOG.md` file;
- versions start at `0.x`. With no tags yet, semantic-release makes a baseline `v0.0.0`
  ("Initial Release") on the first push to `main` after chunk 1, and the first `feat:` then
  gives `v0.1.0`.

If you later want a `CHANGELOG.md` in the repo, it needs a GitHub App that is allowed to
bypass the ruleset, as the reference describes. That is a settings change for you to make.

Tooling for a repo that isn't a Python package: python-semantic-release is configured in a
small config file (no `pyproject.toml` version to manage). It runs through its GitHub Action,
pinned by SHA so Dependabot can update it. pre-commit runs locally with `uvx pre-commit` (or a
global install). Exact flags (tag-only, no commit) get verified in chunk 1's PR.

## Prerequisites (you, not a PR)

- [x] **GitHub Pages needs a public repo on GitHub Free.** Decided: the repo is public
      (2026-12-02).
- [ ] Before chunk 4 merges: Settings → Pages → Source = **GitHub Actions**. (I won't change
      repo settings.)

## Chunks (one PR each, in order)

### 0. This plan — `docs/plan`
- [x] Add `plan.md`. Review and adjust the chunks before any work starts. (`docs:` → no
      release.)

### 1. Conventional commits and automatic releases — `ci/conventional-commits-and-releases`
- [x] `.pre-commit-config.yaml`: `conventional-pre-commit` (commit-msg stage, limited to
      the types semantic-release understands), plus trailing-whitespace, end-of-file,
      line-ending, check-yaml/toml, merge-conflict and large-file (2 MB) hooks.
- [x] `.github/workflows/ci.yml`: pre-commit on all files; on PRs,
      `.github/scripts/check-pr-conventions.sh` checks every commit message, the PR title
      (format and release level) and the branch name.
- [x] `.github/workflows/release.yml`: python-semantic-release on push to `main` → tag and
      GitHub Release (no commit to `main`), `contents: write` on that job only.
- [x] `.github/workflows/version-preview.yml`: sticky "Version preview" comment on each PR.
- [x] semantic-release config (`.releaserc.toml`): `tag_format = "v{version}"`, `allow_zero_version = true`,
      `major_on_zero = false`, releases only from `main`.
- [x] `.github/pull_request_template.md`, `CONTRIBUTING.md` (workflow, naming, versioning
      tables above) and a repo `CLAUDE.md` for agents (rules: never bump versions or tag by
      hand, never merge, one chunk per PR).
- Check: CI passes on the PR; deliberately bad commit/title/branch examples fail the hook
  and CI locally (shown in the PR); the version preview comment appears. Because there are
  no tags yet, it shows the baseline `v0.0.0`; after that, `ci:`/`docs:` PRs show "no
  release".

### 2. Quarto project skeleton — `feat/quarto-skeleton`
- [x] `talks/_quarto.yml`: `project.type: website`, site title, `site-url` (so the 404
      page's links work under `/talks/`), navbar link to the repo, `format.revealjs` set to
      plain defaults for now (the ARC look comes in chunk 3). `revealjs` is the *only*
      project format, so talks need no `format:` key; listing `html` there as well would
      render each talk twice to the same `index.html`. The listing and 404 pages set
      `format: html` themselves.
- [x] `talks/index.qmd`: table listing of talks (date, title, subtitle as "Event", author),
      newest first.
- [x] `talks/404.qmd`.
- [x] `.gitignore` for `_site/`, `.quarto/`, `*.quarto_ipynb`.
- [x] README: how to preview locally (`quarto preview talks`) and the repo layout.
- Check: `quarto render talks` succeeds locally and produces `talks/_site/index.html`.
  On merge this is the first `feat:`, so the first release is `v0.1.0`.

### 3. ARC talk template + scaffolding — `feat/arc-talk-template`
- [x] Port the ARC template's settings into `talks/_quarto.yml`, and its CSS, title-slide
      partial and images into `talks/_assets/`. CSS and partial use project-absolute paths
      (`/_assets/…`). The banner is reveal.js's `parallax-background-image`, which reveal.js
      reads at runtime: Quarto neither rewrites nor copies it, so it's a path relative to the
      talk (`../_assets/…`, every talk is one folder deep) and listed under
      `project.resources`.
- [x] Banner by default. Logo style: **two** commented front-matter lines in the template
      (`logo: …` and `parallax-background-image: ""`), not the single switch planned. A
      single key would need a Lua filter that sets format options, which isn't worth it for
      a two-line, documented toggle.
- [x] Listing and 404 pages dark (`darkly`).
- [x] `talks/_template/index.qmd`: front matter (`title`, `subtitle`, `author`,
      `institute`, `date`, optional title image and logo style) and placeholder slides
      showing the helper classes, mermaid, code, a table, a quote and speaker notes.
- [x] `scripts/new-talk.sh "Title" [--date YYYY-MM-DD]`: slugify the title (accents
      transliterated), refuse to overwrite, copy the template, fill in the title (YAML-
      escaped) and date.
- [x] `talks/example-talk/`, made with the script, to prove the listing and rendering work
      end to end. It will be public once chunk 4 publishes the site: delete it, or mark it
      `draft: true`, once a real talk exists.
- [x] README: "Create a new talk" section.
- Check: the script runs (including tricky titles and error cases); `quarto render talks`
  lists the example talk, and its slides have the banner, CSS, title-slide partial and
  mermaid. The logo style and a title image were checked in a scratch talk. No screenshots:
  headless Chromium can't run on this machine without installing system libraries.

### 4. CI: render on PR, deploy on `main` — `ci/render-and-publish`
- [x] `.github/workflows/publish.yml`:
  - triggers: `pull_request`, `push` to `main`, `workflow_dispatch`;
  - `render` job: checkout → `quarto-dev/quarto-actions/setup` (Quarto pinned to 1.11.9) →
    `quarto render talks` → on `main` only, `actions/upload-pages-artifact`
    (`talks/_site/`);
  - `deploy` job (only on `main`): `actions/deploy-pages`, `environment: github-pages`;
  - permissions: `contents: read` by default; `pages: write` + `id-token: write` on deploy
    only;
  - actions pinned to commit SHAs; `concurrency` per ref, cancelling superseded PR renders
    but never a deployment.
- [x] README: link to the published site and a "Publishing" section.
- [x] Repo made public (decision: public instead of a paid plan).
- [ ] Settings → Pages → Source = **GitHub Actions** (Nik, before merging).
- Check: the workflow passes on the PR (render only). After merge, the site is live at
  <https://nikloynes.github.io/talks/>.

### 5. Dependabot — `chore/dependabot` (small)
- [x] `.github/dependabot.yml`: weekly, grouped updates with a 7-day cooldown for the pinned
      GitHub Actions (`ci(deps): …`) and the pre-commit hook revisions (`chore(deps): …`).
      These messages pass the CI naming checks and never release on their own.
- [x] Added: `check-jsonschema` pre-commit hooks validating the workflows and
      `dependabot.yml` against their schemas (catches e.g. a missing `runs-on`).
- Not covered by Dependabot, so bump by hand: the Quarto version in `publish.yml`, and the
  pre-commit version run through `uvx`.

### 6. Optional extras — one small PR each, only if wanted
- [ ] **Executable code cells.** Quarto can *run* code in a slide at render time (e.g. a
      Python block that draws a chart with matplotlib; its output, not the code, ends up on
      the slide). That needs Python and the packages installed in CI, plus caching so renders
      stay fast. Plain code shown as text needs none of this. Not needed for the ARC template
      as it stands; add it when a talk needs it.
- [ ] QR code slide include that links to the talk's published URL.
- [ ] Link checking (lychee) on PRs.
- [ ] PR preview deployments.

## Decisions

1. Talks live under `talks/`, which is also the Quarto project root, so URLs are
   `https://nikloynes.github.io/talks/<slug>/` (no `talks/talks/`).
2. No executable code for now (chunk 6, on demand).
3. Look and feel: the ARC template from `nikloynes/destiny-arcforum-slides`, banner style by
   default.
4. Versioning: enforced Conventional Commits (commits, PR titles, branch names) and automatic
   semantic-version releases from `main`, as tags + GitHub Releases.
5. Hosting: GitHub Pages from the now-public repo.

## Still open

- Do you want a `CHANGELOG.md` file in the repo as well as GitHub Releases? That needs a
  GitHub App allowed to bypass the `main` ruleset (your settings change). Default: no.
