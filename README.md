# talks

Slides for some talks I have given, built with [Quarto](https://quarto.org) as
[reveal.js](https://revealjs.com) presentations and published as one small website: a page
listing every talk, plus each talk's slides.

## Layout

```text
.                         repo tooling: README, CONTRIBUTING, plan.md, .github/
└── talks/                the Quarto project, which is also the site root
    ├── _quarto.yml       settings shared by every page and talk
    ├── index.qmd         the list of talks (a table, newest first)
    ├── 404.qmd
    └── <slug>/index.qmd  one folder per talk → https://nikloynes.github.io/talks/<slug>/
```

A talk's `index.qmd` needs only front matter and slides: it renders as reveal.js slides with
the shared settings from `_quarto.yml`. The listing uses its `title`, `subtitle` (shown as
the event), `author` and `date`.

```markdown
---
title: My Talk
subtitle: Some Conference 2026
author: Nik Loynes
date: 2026-05-19
---

## First slide
```

## Preview locally

Install [Quarto](https://quarto.org/docs/get-started/), then from the repo root:

```bash
quarto preview talks    # live preview in the browser, re-renders on save
quarto render talks     # full build into talks/_site/
```

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md) for how changes are named, checked and released,
and [`plan.md`](plan.md) for the work in progress.
