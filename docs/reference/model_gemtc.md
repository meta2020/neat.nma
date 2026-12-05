# Bayesian net-meta model

This function is the warpper of mtc.network, mtc.model, mtc.run, and
relative.effect from gemtc package. R packgae gemtc and rjags are
required.

## Usage

``` r
model_gemtc(
  long.data,
  id.treatments,
  reference,
  outcome = c("MD", "HR", "RR"),
  mtc.n.adapt,
  mtc.n.iter,
  mtc.thin
)
```

## Arguments

- long.data:

  data.frame to be analyzed should be formatted in long format

- id.treatments:

  data.frame to specify the id and treatments

- reference:

  the referential id in the net-meta

- outcome:

  the outcome should be MD-mean difference, HR-hazard ratio, and RR-risk
  ratio

- mtc.n.adapt:

  the number of adaptation (or tuning, burn-in) iterations, default is
  5000, which means to discard 1-5000 of the iterations.

- mtc.n.iter:

  the number of simulation iteration, default is 10000, which means to
  perform 10000 simulations

- mtc.thin:

  default is 20, which means to extract 20th value; details in mtc.run
  from gemtc package

## Value

Summary list of the results

## Examples

``` r

data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

set.seed(1)
bmt1 <- model_gemtc(
  long.data = ldt1,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR",
  mtc.n.adapt = 500, mtc.n.iter = 1000, mtc.thin = 20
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
```
