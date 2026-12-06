# GRADE plot

A coloured table of the GRADE (CINeMA-type) ratings from
[`GRADE_table`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md),
for a frequentist or a Bayesian model: one row per comparison, one
column per domain and the overall confidence rating.

## Usage

``` r
GRADE_plot(
  RESULT,
  font.size = 4,
  lab.size = 12,
  font.family = NULL,
  title = NULL,
  treatments = NULL,
  colors = NULL,
  wrap.width = 12
)
```

## Arguments

- RESULT:

  the object returned by
  [`GRADE_table`](https://meta2020.github.io/neat.nma/reference/GRADE_table.md)
  (from a netmeta or a gemtc model).

- font.size:

  size of the text in the cells. Default 4.

- lab.size:

  size of the row and column labels. Default 12.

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

- title:

  optional title of the plot, e.g. `"Frequentist NMA"`.

- treatments:

  optional treatment table (columns `id` and `description`, e.g.
  `trt1`): row labels then show the treatment descriptions (`"AA:BB"`)
  instead of the ids (`"A:B"`).

- colors:

  colours of the ratings, as a named vector overriding any of the
  defaults: `"No concerns"`, `"Some concerns"`, `"Major concerns"`,
  `"Undetected"`, `"Suspected"`, `"Not applicable"`, `"Not assessed"`,
  `"High"`, `"Moderate"`, `"Low"`, `"Very low"`. Example:
  `colors = c(High = "darkgreen")`.

- wrap.width:

  column headers are wrapped onto several lines at about this many
  characters, so they do not overlap; `Inf` keeps them on one line.
  Default 12.

## Value

ggplot object

## Details

To plot GRADE result.

## Examples

``` r

data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

nmt1 <- model_netmeta(ldt1, trt1, reference = "A", outcome = "HR")
study.CM1 <- studyCM_matrix(nmt1)

data(assess)
RB.comp1 <- rep(0, nrow(study.CM1)) # 1 Yes, 0 no

## frequentist
RESULT.F1 <- GRADE_table(
  study.CM1,
  nmt = nmt1,
  rob = assess$ROB, ## define Rob per study
  ind = assess$IND, ## define Indirectness per study
  report.bias = RB.comp1,
  clinical.effect.size = 1.25
)
GRADE_plot(RESULT.F1, font.family = "sans")


## with treatment names and a title
GRADE_plot(RESULT.F1, title = "Frequentist NMA")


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
RESULT.B1 <- GRADE_table(
  study.CM1,
  bmt = bmt1,
  rob = assess$ROB,
  ind = assess$IND,
  report.bias = RB.comp1,
  clinical.effect.size = 1.25,
  nodesplit.args = list(n.adapt = 500, n.iter = 1000, thin = 2)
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
GRADE_plot(RESULT.B1, treatments = trt1, title = "Bayesian NMA")

```
