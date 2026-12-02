# Plan: Quarto talks, rendered and published by GitHub Actions

Goal: create a new talk with one command (or by adding one folder with one `index.qmd`), then
push. CI renders every PR and, on merge to `main`, publishes the site (a talk index page + each
talk as reveal.js slides) to GitHub Pages.

Two sources:

- **Mechanism** from [paddyroddy/talks](https://github.com/paddyroddy/talks): project layout,
  talk listing, CI. Only the mechanism is copied: none of his content, branding or personal
  tooling.
- **Look and feel** from [nikloynes/destiny-arcforum-slides](https://github.com/nikloynes/destiny-arcforum-slides)
  (itself based on the [UCL ARC Quarto slides template](https://github.com/UCL-ARC/assets-and-templates/tree/main/quarto-slides)):
  black background, ARC banner, title-slide partial, `style.css`. Only the template is
  copied: none of the DESTinY talk content.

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
| Slugify Lua filter + QR-code include | **Drop** (maybe later, chunk 5) |
| Jupyter execution + cache + `requirements.txt` | **Drop for now** (optional, chunk 5) |
| Vale, typos, prettier, pre-commit via his hooks repo, Renovate, add-to-project, lychee links | **Drop** (lightweight equivalents possibly in chunks 4–5) |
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

## Prerequisites (you, not a PR)

- [ ] **GitHub Pages on a private repo** needs GitHub Pro/Team/Enterprise. On GitHub Free,
      you can either make the repo public before chunk 3 goes live, or upgrade (e.g. GitHub
      Education). Note: even on Pro the *published site is public*; only the source stays
      private.
- [ ] After chunk 3 merges: Settings → Pages → Source = **GitHub Actions**. (I won't change
      repo settings.)

## Chunks (one PR each, in order)

### 0. This plan — `docs/plan`
- [ ] Add `plan.md`. Review and adjust the chunks before any work starts.

### 1. Quarto project skeleton — `feat/quarto-skeleton`
- [ ] `talks/_quarto.yml`: `project.type: website`, site title, navbar link to the repo,
      `format.revealjs` set to plain defaults for now (the ARC look comes in chunk 2).
- [ ] `talks/index.qmd`: table listing of talks (title, subtitle/event, date), newest first.
- [ ] `talks/404.qmd`.
- [ ] `.gitignore` for `_site/`, `.quarto/`, `*.quarto_ipynb`.
- [ ] README: how to preview locally (`quarto preview talks`) and the repo layout.
- Check: `quarto render talks` succeeds locally and produces `talks/_site/index.html`.

### 2. ARC talk template + scaffolding — `feat/talk-template`
- [ ] Port the ARC template's settings into `talks/_quarto.yml`, and its CSS, title-slide
      partial and images into `talks/_assets/` (paths resolved from the project root so every
      talk folder picks them up).
- [ ] Banner/logo choice as a single front-matter switch, banner by default.
- [ ] Style the listing page to match (dark).
- [ ] `talks/_template/index.qmd`: front matter (`title`, `subtitle`, `author`, `institute`,
      `date`) and a few placeholder slides (sections, columns, incremental list, helper
      classes, code block, mermaid, speaker notes).
- [ ] `scripts/new-talk.sh`: slugify the title, refuse to overwrite, copy the template,
      fill in the title and date.
- [ ] One placeholder talk made with the script, to prove the listing and rendering work end
      to end (delete it or mark it `draft: true` once a real talk exists).
- [ ] README: "Create a new talk" section.
- Check: the script runs; `quarto render talks` shows the talk in the listing, and its slides
  look like the DESTinY deck (title slide, banner, colours). Screenshots in the PR.

### 3. CI: render on PR, deploy on `main` — `ci/render-and-publish`
- [ ] `.github/workflows/publish.yml`:
  - triggers: `pull_request`, `push` to `main`, `workflow_dispatch`;
  - `build` job: checkout → `quarto-dev/quarto-actions/setup` → `quarto render talks` →
    `actions/upload-pages-artifact` (`talks/_site/`);
  - `deploy` job (only on `main`): `actions/deploy-pages`, `environment: github-pages`;
  - permissions: `contents: read` by default; `pages: write` + `id-token: write` on deploy
    only;
  - actions pinned to commit SHAs; `concurrency` group so deploys don't overlap.
- [ ] README: link to the published site and a note on the Pages setting.
- Check: the workflow passes on the PR (render only). After merge and the Pages setting,
  the site is live.

### 4. Repo hygiene — `chore/linting` (small)
- [ ] `.github/dependabot.yml` to keep the pinned action SHAs up to date.
- [ ] Optional: minimal pre-commit (end-of-file, trailing whitespace, yamllint) + a CI job.

### 5. Optional extras — one small PR each, only if wanted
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
2. No executable code for now (chunk 5, on demand).
3. Look and feel: the ARC template from `nikloynes/destiny-arcforum-slides`, banner style by
   default.

## Still open

- How to handle the private-repo Pages prerequisite: make the repo public, or upgrade?
  Needed before chunk 3 goes live, not before chunks 1–2.
