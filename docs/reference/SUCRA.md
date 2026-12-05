# SUCRA from bayesian model

To calculate SUCRA from bayesian model.

## Usage

``` r
SUCRA(bmt, digits = 3)
```

## Arguments

- bmt:

  result from model_gemtc

- digits:

  digits of the result

## Value

SUCRA result

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

bmt1 <- model_gemtc(
  long.data = ldt1,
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

# View(bmt1)

SUCRA(bmt1)
#>   id treatment sucra
#> 1  A        AA 0.886
#> 2  B        BB 0.839
#> 3  C        CC 0.195
#> 4  D        DD 0.485
#> 5  E        EE 0.530
#> 6  F        FF 0.549
#> 7  G        GG 0.387
#> 8  H        HH 0.438
#> 9  I        II 0.192
```
