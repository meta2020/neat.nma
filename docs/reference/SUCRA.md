# SUCRA from Bayesian or frequentist models

The surface under the cumulative ranking curve (SUCRA) of each
treatment: 1 if it is surely the best, 0 if it is surely the worst.

- Bayesian models
  ([`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md),
  [`from_gemtc`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md)
  or a result of
  [`gemtc::mtc.run()`](https://rdrr.io/pkg/gemtc/man/mtc.run.html)):
  from the posterior rank probabilities,
  [`gemtc::rank.probability()`](https://rdrr.io/pkg/gemtc/man/rank.probability.html).

- Frequentist models
  ([`model_netmeta`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md),
  [`from_netmeta`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md)
  or a `netmeta` object): by default from rank probabilities simulated
  with
  [`netmeta::rankogram()`](https://rdrr.io/pkg/netmeta/man/rankogram.html);
  with `method = "P-score"`, the P-scores of
  [`netmeta::netrank()`](https://rdrr.io/pkg/netmeta/man/netrank.html),
  the frequentist analogue of SUCRA, computed without simulation.

## Usage

``` r
SUCRA(
  x,
  digits = 3,
  lower.better = TRUE,
  method = c("SUCRA", "P-score"),
  nsim = 1000,
  bmt = NULL
)
```

## Arguments

- x:

  the model: the result of
  [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md),
  [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md),
  [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md)
  or
  [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md),
  or a `netmeta` or `mtc.result` object.

- digits:

  digits of the result.

- lower.better:

  logical; TRUE (default) if lower values of the effect are better (e.g.
  a hazard ratio for death), FALSE if higher values are better.

- method:

  for frequentist models: `"SUCRA"` (default) or `"P-score"`. Ignored
  for Bayesian models.

- nsim:

  for frequentist SUCRA: the number of simulations, default 1000. Use
  [`set.seed()`](https://rdrr.io/r/base/Random.html) before for
  reproducible values.

- bmt:

  old name of `x`, kept for old code.

## Value

A data.frame with columns `id`, `treatment` (the description) and
`sucra`, one row per treatment, as used by
[`forest_SUCRA_plot`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md)
and
[`net_score_plot`](https://meta2020.github.io/neat.nma/reference/net_score_plot.md).

## Details

To calculate SUCRA from a Bayesian (gemtc) or frequentist (netmeta)
network meta-analysis.

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

## frequentist
nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
set.seed(1)
SUCRA(nmt1)
#>   id treatment sucra
#> 1  A        AA 0.879
#> 2  B        BB 0.834
#> 3  C        CC 0.190
#> 4  D        DD 0.487
#> 5  E        EE 0.534
#> 6  F        FF 0.561
#> 7  G        GG 0.390
#> 8  H        HH 0.438
#> 9  I        II 0.188
SUCRA(nmt1, method = "P-score")
#>   id treatment sucra
#> 1  A        AA 0.894
#> 2  B        BB 0.848
#> 3  C        CC 0.181
#> 4  D        DD 0.482
#> 5  E        EE 0.530
#> 6  F        FF 0.554
#> 7  G        GG 0.388
#> 8  H        HH 0.434
#> 9  I        II 0.188

## Bayesian
bmt1 <- model_gemtc(
  data = ldt1,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR",
  mtc.n.adapt = 5000, mtc.n.iter = 10000, mtc.thin = 20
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
SUCRA(bmt1)
#>   id treatment sucra
#> 1  A        AA 0.892
#> 2  B        BB 0.845
#> 3  C        CC 0.189
#> 4  D        DD 0.478
#> 5  E        EE 0.528
#> 6  F        FF 0.545
#> 7  G        GG 0.389
#> 8  H        HH 0.438
#> 9  I        II 0.197
```
