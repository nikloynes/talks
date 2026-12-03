# talks

Slides for some talks I have given, built with [Quarto](https://quarto.org) as
[reveal.js](https://revealjs.com) presentations.

**Published at <https://nikloynes.github.io/talks/>.**

## Create a new talk

```bash
scripts/new-talk.sh "My Talk Title"                     # dated today
scripts/new-talk.sh "My Talk Title" --date 2026-05-19
```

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

## Thanks

The way these talks are rendered and published is based on
[paddyroddy/talks](https://github.com/paddyroddy/talks). Thanks!
