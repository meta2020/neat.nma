# GRADE table

To calculate the GRADE table.

## Usage

``` r
GRADE_table(
  study.CM,
  bmt,
  nmt,
  rob,
  ind,
  report.bias,
  effect.size = c("diff", "ratio"),
  clinical.effect.size,
  model = c("Bayes", "Freq"),
  imput.global.p = FALSE
)
```

## Arguments

- study.CM:

  contribution matrix from sutdyCM_matrix

- bmt:

  result from bayesian net-meta model_gemtc

- nmt:

  result from frequentist net-meta model_netmmeta

- rob:

  risk of bias

- ind:

  indirectness

- report.bias:

  reported bias

- effect.size:

  two types: "diff": difference; "ratio": ratio

- clinical.effect.size:

  clinical effect size

- model:

  "Bayes": Bayesian net-meta model or

- imput.global.p:

  whether to impute p value of inconsistency

## Value

GRADE table matrix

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

nmt1 <- model_netmeta(
  long.data = ldt1,
  treatment = ldt1$treatment,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR"
)

name1 <- NULL
for (i in 1:(length(trt1$id) - 1)) {
  name1 <- c(name1, paste0(trt1$id[i], ":", trt1$id[-(1:i)]))
}

study.CM1 <- studyCM_matrix(name1, nmt1)

data(assess)

RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no


RESULT.F1 <- GRADE_table(
  study.CM1,
  bmt = bmt1,
  nmt = nmt1,
  rob = assess$ROB,
  ind = assess$IND,
  report.bias = RB.comp1,
  effect.size = "ratio",
  clinical.effect.size = 1.25,
  model = "Freq"
)

RESULT.B1 <- GRADE_table(
  study.CM1,
  bmt1,
  nmt1,
  rob = assess$ROB, ## define Rob per study
  ind = assess$IND, ## define Indirectness per study
  report.bias = RB.comp1,
  effect.size = "ratio",
  clinical.effect.size = 1.25,
  model = "Bayes"
)
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
#> Compiling model graph
#>    Resolving undeclared variables
#>    Allocating nodes
#> Graph information:
#>    Fully observed stochastic nodes: 34
#>    Unobserved stochastic nodes: 44
#>    Total graph size: 856
#> 
#> Initializing model
#> 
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
