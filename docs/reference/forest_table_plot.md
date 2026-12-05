# Forest-table plot of net-meta model for MD, HR, and RR

To give the forest plot with table of bayesian results from model_gemtc
or combined forest plot of bayesian results, frequentist results, and
prediction interval from model_gemtc and model_netmeta.

## Usage

``` r
forest_table_plot(
  type = c("bayesian", "all"),
  bmt,
  nmt = NULL,
  digits = 2,
  x1,
  x2,
  x.lab,
  title.size,
  text.size,
  point.size = 4,
  labels = NULL,
  plot.scale = 0.9,
  font.family = NULL
)
```

## Arguments

- type:

  the type of plots, bayesian-bayesian result; all-bayesian, freq, and
  prediction interval

- bmt:

  bayesian net-meta result from model_gemtc

- nmt:

  frequentist net-meta result from model_nemeta

- digits:

  digits of the results

- x1:

  the left xlim

- x2:

  the right xlim

- x.lab:

  label in the x-axis

- title.size:

  title size

- text.size:

  font size

- point.size:

  point size

- labels:

  label of the whole plot

- plot.scale:

  the scaled size of the whole plot

- font.family:

  font family for all text in the plot, e.g. "serif", "sans", "mono", or
  a system font such as "Times New Roman" or "Arial". NULL (default)
  keeps the defaults (serif from `theme_tufte()` for the forest plot,
  the device default for the tables). The generic names "serif", "sans"
  and "mono" work on every graphics device. A system font name works
  with the ragg devices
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

forest_table_plot(
  type = "bayesian",
  bmt = bmt1,
  x.lab = "X caption",
  x1 = 0,
  x2 = 40,
  title.size = 12,
  text.size = 4,
  digits = 2,
  font.family = "serif"
)


nmt1 <- model_netmeta(
  long.data = ldt1,
  treatment = ldt1$treatment,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR"
)

# View(nmt1)

forest_table_plot(
  type = "all",
  bmt = bmt1,
  nmt = nmt1,
  x.lab = "X caption",
  x1 = 0,
  x2 = 50,
  title.size = 12,
  text.size = 4,
  digits = 2
)

```
