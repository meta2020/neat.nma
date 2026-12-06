# Bayesian net-meta model

A wrapper of `mtc.network()`, `mtc.model()`, `mtc.run()` and
`relative.effect()` from the gemtc package (which needs JAGS and the
rjags package). The data can be given as:

1.  long (arm-level) data, one row per study arm (gemtc's `data.ab`);

2.  wide data, one row per comparison with columns `treat1`, `treat2`
    and arm-level columns ending in 1 and 2 (e.g. `event1`, `n1`,
    `event2`, `n2`), such as the output of
    [`meta::pairwise()`](https://rdrr.io/pkg/meta/man/pairwise.html); it
    is turned back into arm-level data;

3.  contrast-level data with columns `TE`, `seTE`, `treat1`, `treat2`
    and `studlab` (as for `netmeta()`); it is turned into gemtc's
    relative-effect format (`data.re`), including multi-arm studies;

4.  an `mtc.network` object.

## Usage

``` r
model_gemtc(
  data = NULL,
  id.treatments = NULL,
  reference = NULL,
  outcome = NULL,
  mtc.n.adapt = 500,
  mtc.n.iter = 100,
  mtc.thin = 2,
  treatment = "treatment",
  long.data = NULL,
  ...
)
```

## Arguments

- data:

  the data, in one of the four forms above. Long data must have a column
  `study`, a treatment column (see `treatment`) and, by outcome: `"MD"`
  `sampleSize`, `mean`, `std.dev`; `"OR"`/`"RR"` `responders`,
  `sampleSize`; `"HR"` `responders`, `exposure`. Wide data uses the
  `pairwise()` names: `event`, `n`, `mean`, `sd`, `time`, each with
  suffix 1 and 2, and `studlab` (or `study`).

- id.treatments:

  optional data.frame with columns `id` and `description`. If NULL, the
  treatment names in the data are used for both. gemtc allows only
  letters, digits and underscores in ids.

- reference:

  the reference treatment: an id, or a description in `id.treatments`.
  If NULL, the first treatment.

- outcome:

  `"MD"` mean difference, `"OR"` odds ratio, `"RR"` risk ratio or `"HR"`
  hazard ratio. Needed for long and wide data; for contrast-level data
  it is taken from an `sm` column or the `pairwise()` attribute if not
  given.

- mtc.n.adapt:

  the number of adaptation (burn-in) iterations, default 500.

- mtc.n.iter:

  the number of iterations after burn-in, default 100.

- mtc.thin:

  thinning interval, default 2 (keep every 2nd draw); details in
  `mtc.run()` from gemtc.

- treatment:

  for long data: the name of the treatment column (default
  `"treatment"`) or a vector with one treatment per row.

- long.data:

  deprecated name of `data`, kept for old code.

- ...:

  further arguments passed to
  [`gemtc::mtc.model()`](https://rdrr.io/pkg/gemtc/man/mtc.model.html),
  e.g. `linearModel = "fixed"`, `n.chain`, `hy.prior` or `om.scale`.
  They override the defaults `type = "consistency"`,
  `linearModel = "random"`.

## Value

A list with `mtc.net`, `mtc.model`, `mtc.run`, `relative.effect`
(summary of the effects against the reference), `outcome`, `treatment`
(treatment table) and `ref.treatment`. Effects of ratio outcomes (OR,
RR, HR) are on the log scale.

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1
trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

## 1. long (arm-level) data
set.seed(1)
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


## 2. wide data, e.g. from meta::pairwise()
p1 <- meta::pairwise(
  treat = treatment, event = responders, time = exposure,
  studlab = study, data = ldt1, sm = "IRR"
)
bmt2 <- model_gemtc(p1, trt1, reference = "A", outcome = "HR")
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

## 3. contrast-level data (as for netmeta), with a fixed-effect model
data(Senn2013, package = "netmeta")
bmt3 <- model_gemtc(Senn2013,
  reference = "plac", outcome = "MD",
  linearModel = "fixed"
)
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 26
#>    Unobserved stochastic nodes: 9
#>    Total graph size: 440
#> 
#> Initializing model
#> 
```
