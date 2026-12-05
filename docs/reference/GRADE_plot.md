# GRADE plot

To plot GRADE result.

## Usage

``` r
GRADE_plot(RESULT, font.size, lab.size, font.family = NULL)
```

## Arguments

- RESULT:

  GRADE matrix result

- font.size:

  font size

- lab.size:

  text size

- font.family:

  font family for all text in the plot, e.g. "serif", "sans", "mono", or
  a system font such as "Times New Roman" or "Arial". NULL (default)
  keeps the defaults. The generic names "serif", "sans" and "mono" work
  on every graphics device. A system font name works with the ragg
  devices
  ([`ragg::agg_png()`](https://ragg.r-lib.org/reference/agg_png.html),
  or Graphics \> Backend: AGG in RStudio); on the default Windows device
  register it first, e.g.
  `windowsFonts("Times New Roman" = windowsFont("Times New Roman"))`,
  and for [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) use
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) instead.

## Value

ggplot object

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

GRADE_plot(RESULT.B1, font.size = 4, lab.size = 12, font.family = "sans")

```
