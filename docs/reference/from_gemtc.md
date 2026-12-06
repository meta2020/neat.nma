# Use a gemtc model run elsewhere

Turns a Bayesian network meta-analysis run with
[`gemtc::mtc.run()`](https://rdrr.io/pkg/gemtc/man/mtc.run.html) into
the same list that
[`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md)
returns, so it can be used with the plot and table functions of this
package
([`forest_table_plot`](https://meta2020.github.io/neat.nma/reference/forest_table_plot.md),
[`SUCRA`](https://meta2020.github.io/neat.nma/reference/SUCRA.md),
[`forest_SUCRA_plot`](https://meta2020.github.io/neat.nma/reference/forest_SUCRA_plot.md),
...).

## Usage

``` r
from_gemtc(x, id.treatments = NULL, reference = NULL, outcome = NULL)
```

## Arguments

- x:

  the result of
  [`gemtc::mtc.run()`](https://rdrr.io/pkg/gemtc/man/mtc.run.html) for a
  consistency model.

- id.treatments:

  optional data.frame with columns `id` and `description`. If NULL, the
  treatment table of the network is used.

- reference:

  optional reference treatment (an id or a description). If NULL, the
  first treatment.

- outcome:

  optional; `"MD"`, `"OR"`, `"RR"` or `"HR"`. If NULL, taken from the
  model's likelihood and link (normal/identity = MD, binom/logit = OR,
  binom/log = RR, poisson/log or binom/cloglog = HR). Needed for a
  network of relative effects (`data.re`), whose scale cannot be told
  from the model.

## Value

A list with `mtc.net`, `mtc.model`, `mtc.run`, `relative.effect`,
`outcome`, `treatment` and `ref.treatment`, as from
[`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md).

## See also

[`model_gemtc`](https://meta2020.github.io/neat.nma/reference/model_gemtc.md),
[`from_netmeta`](https://meta2020.github.io/neat.nma/reference/from_netmeta.md)

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

net <- gemtc::mtc.network(data.ab = ldt1, treatments = trt1)
mod <- gemtc::mtc.model(net, likelihood = "poisson", link = "log", linearModel = "random")
set.seed(1)
res <- gemtc::mtc.run(mod, n.adapt = 500, n.iter = 100, thin = 2)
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

bmt <- from_gemtc(res, reference = "A")
bmt$outcome
#> [1] "HR"
SUCRA(bmt)
#>   id treatment sucra
#> 1  A        AA 0.888
#> 2  B        BB 0.849
#> 3  C        CC 0.187
#> 4  D        DD 0.494
#> 5  E        EE 0.517
#> 6  F        FF 0.547
#> 7  G        GG 0.362
#> 8  H        HH 0.442
#> 9  I        II 0.214
```
