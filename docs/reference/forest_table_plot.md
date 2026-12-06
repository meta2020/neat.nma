# Forest-table plot of net-meta model for MD, HR, RR, and OR

Forest plot with tables of estimates, and optionally a SUCRA panel, for
a network meta-analysis: Bayesian results from
[`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
(give `bmt`), frequentist results from
[`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
(give `nmt`), or both side by side (give both).

## Usage

``` r
forest_table_plot(
  bmt = NULL,
  nmt = NULL,
  x.lab = "",
  x1,
  x2,
  prediction = TRUE,
  show.sucra = FALSE,
  sucra = NULL,
  lower.better = TRUE,
  titles = NULL,
  digits = 2,
  line.col = c(bayes = "darkgrey", freq = "black", pi = "grey"),
  line.width = 1,
  text.col = "black",
  cap.width = 0.1,
  point.col = c(bayes = "darkgrey", freq = "black"),
  point.shape = NULL,
  point.size = 4,
  point.size.by = c("none", "precision"),
  point.size.range = c(2, 6),
  point.alpha = 0.6,
  est.mark = TRUE,
  est.mark.height = 0.1,
  est.mark.width = NULL,
  sucra.col = "red",
  title.size = 12,
  text.size = 4,
  sucra.text.size = text.size,
  rel.widths = NULL,
  labels = NULL,
  plot.scale = 0.9,
  font.family = NULL,
  type = NULL
)
```

## Arguments

- bmt:

  Bayesian net-meta result from
  [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
  or
  [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md):
  posterior mean and 95% credible interval (CrI)

- nmt:

  frequentist net-meta result from
  [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
  or
  [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md):
  random-effects estimate, 95% confidence interval (CI) and 95%
  prediction interval (PI)

- x.lab:

  label in the x-axis

- x1:

  the left xlim

- x2:

  the right xlim

- prediction:

  logical; show the 95% prediction interval (line and table column) when
  `nmt` is given. Default TRUE.

- show.sucra:

  logical; add a SUCRA panel on the right. Default FALSE.

- sucra:

  SUCRA values for the panel, a data.frame from
  [`SUCRA`](https://meta2020.github.io/neat.nma/reference/SUCRA.md). If
  NULL, computed with
  [`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md)
  from `bmt` if given, otherwise from `nmt`; for frequentist SUCRA use
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before for
  reproducible values.

- lower.better:

  passed to
  [`SUCRA()`](https://meta2020.github.io/neat.nma/reference/SUCRA.md)
  when `sucra` is NULL: TRUE (default) if lower values of the effect are
  better.

- titles:

  titles of the panels, as a named vector with any of `forest` (the
  forest plot), `bayes` (CrI column), `freq` (CI column), `pi` (PI
  column) and `sucra`; names left out keep their defaults, e.g.
  `titles = c(forest = "vs placebo", freq = "HR (95% CI)")`.

- digits:

  digits of the results

- line.col:

  colours of the interval lines, as a named vector with any of `bayes`
  (95% CrI), `freq` (95% CI) and `pi` (95% PI); defaults
  `c(bayes = "darkgrey", freq = "black", pi = "grey")`.

- line.width:

  widths of the interval lines: one number for all, or a named vector
  with any of `bayes`, `freq` and `pi`. Default 0.5.

- text.col:

  colour of the numbers in the tables: one colour for all (default
  `"black"`), or a named vector with any of `bayes`, `freq` and `pi`.

- cap.width:

  height of the short end lines (caps) of the interval bars, as a
  fraction of the space between rows. Default 0.1; 0 removes them.

- point.col:

  colours of the point estimates, as a named vector with any of `bayes`
  and `freq`; defaults `c(bayes = "darkgrey", freq = "black")`.

- point.shape:

  shapes of the point estimates: one number for all points, or a named
  vector with `bayes` and/or `freq`. Defaults: 23 (diamond) for Bayesian
  and 22 (square) for frequentist results alone, 24 and 25 (triangles)
  when both are shown; see
  <http://www.sthda.com/english/wiki/ggplot2-point-shapes>.

- point.size:

  sizes of the point estimates: one number for all points, or a named
  vector with `bayes` and/or `freq`. Default 4. Ignored when
  `point.size.by = "precision"`.

- point.size.by:

  `"none"` (default), all points of an estimate have the same size;
  `"precision"`, each point is sized by the precision of its estimate (1
  / variance: from the standard error in netmeta, from the posterior
  standard deviation in gemtc), like the weight-sized squares of a
  classic forest plot.

- point.size.range:

  the smallest and largest point size when
  `point.size.by = "precision"`. Default `c(2, 6)`.

- point.alpha:

  transparency of the points, from 0 (invisible) to 1 (opaque): one
  number for all, or a named vector with `bayes` and/or `freq`. Default
  0.6, so the interval line shows through.

- est.mark:

  logical; draw a short vertical line at each point estimate, in the
  colour of its point, so the exact value stays visible. Default TRUE.

- est.mark.height:

  height of that line, as a fraction of the space between rows. Default
  0.3.

- est.mark.width:

  line width of that mark: one number for all, or a named vector with
  `bayes` and/or `freq`. If NULL (default), 0.6 times the width of the
  estimate's interval line, so the mark is a little thinner than the
  error bar.

- sucra.col:

  colour of the SUCRA points, default `"red"`

- title.size:

  title font size

- text.size:

  font size of the tables

- sucra.text.size:

  font size of the SUCRA labels; default `text.size`

- rel.widths:

  relative widths of the panels, from left to right (forest plot,
  tables, SUCRA). If NULL, the forest plot is 2 (1.5 with SUCRA) and
  each other panel 1.

- labels:

  label of the whole plot

- plot.scale:

  the scaled size of the whole plot

- font.family:

  font family for all text in the plot, e.g. "serif", "sans", "mono", or
  a system font such as "Times New Roman" or "Arial". NULL (default)
  keeps the defaults (serif from `theme_tufte()` for the forest plot,
  the device default for the tables). The generic names "serif", "sans"
  and "mono" work on every graphics device. A system font name works
  with the ragg devices
  ([`ragg::agg_png()`](https://ragg.r-lib.org/reference/agg_png.html),
  or Graphics \> Backend: AGG in RStudio); on the default Windows device
  register it first, e.g.
  `windowsFonts("Times New Roman" = windowsFont("Times New Roman"))`,
  and for [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) use
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) instead.

- type:

  deprecated and no longer needed: the plot follows the models given
  (`bmt`, `nmt` or both). If set, `"bayesian"`, `"netmeta"` or `"all"`
  still selects which results to show.

## Value

ggplot object

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")

## frequentist: estimate, 95% CI and 95% PI
forest_table_plot(nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10)


## without the PI, with SUCRA, own titles, thicker lines,
## points sized by precision
set.seed(1)
forest_table_plot(
  nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10,
  prediction = FALSE,
  show.sucra = TRUE,
  titles = c(forest = "Versus AA", freq = "HR (95% CI)", sucra = "Ranking"),
  line.width = 1,
  point.size.by = "precision"
)


bmt1 <- model_gemtc(
  data = ldt1,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR",
  mtc.n.adapt = 500, mtc.n.iter = 1000, mtc.thin = 2
)
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 43
#>    Total graph size: 642
#> 
#> Initializing model
#> 

## Bayesian
forest_table_plot(bmt = bmt1, x.lab = "HR", x1 = 0, x2 = 40, font.family = "serif")


## both, with SUCRA and own shapes and colours
forest_table_plot(
  bmt = bmt1, nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 50,
  show.sucra = TRUE,
  point.shape = c(bayes = 23, freq = 22),
  point.size = c(bayes = 3, freq = 4),
  line.col = c(freq = "darkorange"),
  point.col = c(freq = "darkorange")
)

```
