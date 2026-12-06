# Contribution matrix of a network meta-analysis

Percentage contribution of each study to each network estimate,
following the flow decomposition of the hat matrix (Papakonstantinou et
al., 2018, F1000Research 7:610), ported from
<https://github.com/esm-ispm-unibe-ch/flow_contribution>.

For a frequentist model (`netmeta`) the hat matrix of the fitted model
is used. A Bayesian model (`gemtc`) has no hat matrix, so the same
network is refitted with
[`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html)
using the posterior median of the between-study standard deviation
(`sd.d`) of the gemtc model as fixed heterogeneity (0 for a fixed-effect
model), and its hat matrix is decomposed: the studies are weighted as in
an inverse-variance model with the Bayesian heterogeneity.

## Usage

``` r
studyCM_matrix(x = NULL, comp.all = NULL, model = NULL, nmt = NULL, bmt = NULL)
```

## Arguments

- x:

  the model: the result of
  [`model_netmeta()`](https://meta2020.github.io/neat.nma/reference/model_netmeta.md),
  [`from_netmeta()`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md),
  [`model_gemtc()`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
  or
  [`from_gemtc()`](https://meta2020.github.io/neat.nma/reference/from_gemtc.md),
  or a `netmeta` or `mtc.result` object.

- comp.all:

  optional character vector of comparisons, written `"t1:t2"` with
  treatment ids (either direction). If NULL (default), all pairs of
  treatments, in the order of the treatment table:
  `"A:B", "A:C", ..., "H:I"`.

- model:

  `"random"` or `"common"`; if NULL, as in the fitted model
  (`random`/`common` in netmeta, `linearModel` in gemtc).

- nmt, bmt:

  old ways to give the model (`studyCM_matrix(nmt = ...)`); use `x`
  instead.

## Value

A data.frame with one row per comparison (row names `"t1:t2"`) and one
column per study; each row sums to 100.

## Details

To calculate the contribution matrix.

## Examples

``` r

data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

## frequentist
nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
study.CM1 <- studyCM_matrix(nmt1)
round(study.CM1[1:3, ], 1)
#>     Ful20 Ras20 Rat20 Rus20 Bar20 Hel20 Pie20 Her20 Hom20 Sta20 Vag20 Piee20
#> A:B     0   0.0     0     0   0.0   0.0   0.0  23.9  18.9  21.6  24.3   11.4
#> A:C     0   0.0     0     0   0.0   0.0  33.3   8.0   6.3   7.2   8.1    3.8
#> A:D     0   1.2     1     0   2.3   4.5  30.3   7.2   5.7   6.5   7.4    3.5
#>     Hell20 Bir20 Hir20 Mat20 Home20
#> A:B    0.0   0.0   0.0   0.0    0.0
#> A:C    0.0   0.0   0.0  14.3   19.1
#> A:D   15.1   8.4   6.8   0.0    0.0

## only some comparisons
studyCM_matrix(nmt1, comp.all = c("A:B", "B:C"))
#>     Ful20 Ras20 Rat20 Rus20 Bar20 Hel20 Pie20    Her20    Hom20    Sta20
#> A:B     0     0     0     0     0     0     0 23.86059 18.86963 21.56191
#> B:C     0     0     0     0     0     0    50  0.00000  0.00000  0.00000
#>        Vag20   Piee20 Hell20 Bir20 Hir20    Mat20   Home20
#> A:B 24.27121 11.43665      0     0     0  0.00000  0.00000
#> B:C  0.00000  0.00000      0     0     0 21.40203 28.59797

## Bayesian
bmt1 <- model_gemtc(
  data = ldt1,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR",
  mtc.n.adapt = 500, mtc.n.iter = 100, mtc.thin = 2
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
study.CM.B1 <- studyCM_matrix(bmt1)
```
