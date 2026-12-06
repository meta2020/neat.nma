# Forest-SUCRA plot of net-meta model

Calls
[`forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md)
with `show.sucra = TRUE`; all its options (titles, line widths, point
shapes and sizes, sizing by precision, ...) can be passed through `...`.

## Usage

``` r
forest_SUCRA_plot(
  bmt = NULL,
  nmt = NULL,
  sucra = NULL,
  x.lab = "",
  x1,
  x2,
  title.size = 12,
  table.text.size = 4,
  sucra.text.size = table.text.size,
  ...
)
```

## Arguments

- bmt:

  Bayesian net-meta result from
  [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
  or
  [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md)

- nmt:

  frequentist net-meta result from
  [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
  or
  [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md)

- sucra:

  SUCRA values, a data.frame from
  [`SUCRA`](https://meta2020.github.io/neat.nma/reference/SUCRA.md); if
  NULL, computed from `bmt` if given, otherwise from `nmt`

- x.lab:

  label in the x-axis

- x1:

  the left xlim

- x2:

  the right xlim

- title.size:

  title font size

- table.text.size:

  table text size (`text.size` of
  [`forest_table_plot()`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md))

- sucra.text.size:

  SUCRA label size

- ...:

  further arguments of
  [`forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md),
  e.g. `prediction`, `titles`, `digits`, `line.col`, `line.width`,
  `point.col`, `point.shape`, `point.size`, `point.size.by`,
  `sucra.col`, `lower.better`, `labels`, `font.family`, `plot.scale`

## Value

ggplot object

## Details

Forest plot with tables and a SUCRA panel: a shortcut for
`forest_table_plot(..., show.sucra = TRUE)`, kept for old code.

## See also

[`forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md)

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1
trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
set.seed(1)
forest_SUCRA_plot(
  nmt = nmt1, x.lab = "HR", x1 = 0, x2 = 10,
  title.size = 12, table.text.size = 4, sucra.text.size = 4
)

```
