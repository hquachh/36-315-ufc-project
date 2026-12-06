# What Decides a UFC Fight?

36-315 (Statistical Graphics & Visualization) final project — Carnegie Mellon, Fall 2026.

**Sam Ethan Mathew · Meera Rajendran · Jacob Quan · Harrison Quach**

Given only what is known before the opening bell, how much of a UFC fight can
actually be predicted? We answer that through four questions, one per group
member, each isolating a single pre-fight factor across
**7,177 fights from March 2010 to March 2026**.

## Read it

| | |
|---|---|
| **Report** | [report.html](https://samethanmathew.github.io/36-315-ufc-project/report.html) |
| **Slides** | [slides.pdf](https://samethanmathew.github.io/36-315-ufc-project/slides.pdf) |
| **Team handbook** | [team-handbook.html](https://samethanmathew.github.io/36-315-ufc-project/team-handbook.html) |

## Research questions

| # | Question | Lead | Status |
|---|---|---|---|
| 1 | Do the eleven weight divisions sort into a few distinct fight-length profiles, and does that ordering track weight all the way up? | Sam | Complete |
| 2 | How has the mix of fight finishes changed across eras, and does it differ by division? | Jacob | In progress |
| 3 | How does the predictive accuracy of betting odds vary with fighter experience and matchup competitiveness? | Harrison | In progress |
| 4 | Does the younger fighter win more often as the age gap grows, and does that depend on division? | Meera | In progress |

## Headline finding so far

Weight division predicts fight length well — the share of bouts reaching the
final bell falls from **67%** (women's strawweight) to **38%** (heavyweight) —
but the prediction **saturates at the top**. Light heavyweight and heavyweight
are statistically indistinguishable (two-sample KS test, D = 0.047, p = 0.63),
so the weight ordering holds across nine divisions and then stops.

The effect is also narrower than it looks: finishes in rounds two and three are
nearly constant across all eleven divisions, so essentially the whole signal is
*finishing in round one* versus *going the distance*.

## Repository layout

```
_shared.R            data loading, shared theme, palette, division order
report.qmd           the report; renders to report.html
slides.qmd           the deck; renders to slides.pdf (Beamer)
team-handbook.html   deadlines, checklists and rubric rules for the team
graphs/
  sam_g1.R           survival curves by division        (Weeks 1-7)
  sam_g2.R           clustered heat map of timing bins  (Weeks 8-14)
  jacob_g1.R         mosaic of finish type by era       (Weeks 1-7)
  jacob_g2.R         yearly series, 3-year moving avg   (Weeks 8-14)
  meera_g1.R         win rate by age-gap bin            (Weeks 1-7)
  meera_g2.R         heat map over both fighters' ages  (Weeks 8-14)
docs/                the published GitHub Pages site
```

## Running it

Requires R with `tidyverse`, `viridis`, `patchwork` and `dendextend`, plus
Quarto. The dataset is **not** committed — `_shared.R` downloads it from
TidyTuesday on first run and caches it locally.

```sh
quarto render report.qmd --to html
quarto render slides.qmd --to beamer
```

The deck uses the **moloch** Beamer theme (the maintained fork of Metropolis)
and the Fira Sans family. If LaTeX cannot find them, install them once:

```sh
tlmgr install moloch fira
```

## Adding your section

1. Write your graph code in `graphs/<yourname>_g1.R` and `graphs/<yourname>_g2.R`.
   End each file leaving the finished plot in an object named `g1` / `g2`.
2. Source nothing yourself — `_shared.R` has already run. Use `ufc`, `div_order`,
   `pal_div` and `theme_315()` so all eight graphs share one visual system.
3. Fill the `TODO` blocks in `report.qmd` and delete `#| eval: false` from your
   chunks.
4. One graph from Weeks 1–7, one from Weeks 8–14. At most two 1D graphs across
   the whole report, and no pie charts.

See [team-handbook.html](https://samethanmathew.github.io/36-315-ufc-project/team-handbook.html)
for deadlines, the uniqueness matrix and what each rubric item is worth.

## Data

[TidyTuesday, week of 2026-07-07](https://github.com/rfordatascience/tidytuesday/blob/main/data/2026/2026-07-07/readme.md)
— UFC athletes and fight data, compiled by the `fightr` R package from UFCStats,
the Octagon API and Kaggle sources. One row is one fight.
