# talks

Slides for some talks I have given, built with [Quarto](https://quarto.org) as
[reveal.js](https://revealjs.com) presentations.

**Published at <https://nikloynes.github.io/talks/>.**

## Layout

```text
.                           repo tooling: README, CONTRIBUTING, plan.md, .github/
├── scripts/new-talk.sh     creates a new talk from the template
└── talks/                  the Quarto project, which is also the site root
    ├── _quarto.yml         settings shared by every talk (the ARC look)
    ├── _assets/            CSS, title-slide partial and ARC images
    ├── _template/          the starter talk (never published)
    ├── index.qmd           the list of talks (a table, newest first)
    ├── 404.qmd
    └── <slug>/index.qmd    one folder per talk → https://nikloynes.github.io/talks/<slug>/
```

## Create a new talk

```bash
scripts/new-talk.sh "My Talk Title"                     # dated today
scripts/new-talk.sh "My Talk Title" --date 2026-05-19
```

This creates `talks/my-talk-title/index.qmd` from
[`talks/_template/index.qmd`](talks/_template/index.qmd), with the title and date filled in.
Edit its front matter (`subtitle` is the event; the listing shows it with `title`, `author`
and `date`), replace the example slides, and put images in the talk's own folder.

Every talk gets the look of the UCL ARC Quarto slides template, as in
`destiny-arcforum-slides`, from the shared `talks/_quarto.yml`: black background, the ARC
banner across the top, bullets one at a time, slide numbers and `:emoji:` shortcodes. So a
talk's `index.qmd` holds only front matter and slides, with no `format:` block. To use the
ARC logo in the corner instead of the banner, uncomment the two lines for it in the talk's
front matter. Anything else can be overridden per talk under `format: revealjs:`.

The template shows the helper classes from
[`talks/_assets/css/style.css`](talks/_assets/css/style.css): `.compressed-list`,
`.no-bullet`, `.fade-dim`, `.small-caption`, `.vcenter` and `.mermaid-slide`.

## Preview locally

Install [Quarto](https://quarto.org/docs/get-started/), then from the repo root:

```bash
quarto preview talks    # live preview in the browser, re-renders on save
quarto render talks     # full build into talks/_site/
```

## Publishing

[`.github/workflows/publish.yml`](.github/workflows/publish.yml) renders the site on every
PR, so a talk that doesn't build fails the PR. On every merge to `main` it deploys
`talks/_site/` to GitHub Pages (Settings → Pages → Source = **GitHub Actions**). It pins the
Quarto version, so bump it there deliberately.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md) for how changes are named, checked and released,
and [`plan.md`](plan.md) for the work in progress.
