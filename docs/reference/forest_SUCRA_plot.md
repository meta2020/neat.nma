# Forest-SUCRA plot of net-meta model for MD, HR, and RR

To give the forest plot with SUCRA of bayesian results from model_gemtc

## Usage

``` r
forest_SUCRA_plot(
  bmt,
  sucra,
  x.lab,
  x1,
  x2,
  digits,
  point.size = 4,
  point.shape = 23,
  title.size,
  table.text.size,
  sucra.text.size,
  labels = NULL,
  font.family = NULL,
  plot.scale = 0.9
)
```

## Arguments

- bmt:

  bayesian net-meta result from model_gemtc

- sucra:

  SUCRA values

- x.lab:

  label in the x-axis

- x1:

  the left xlim

- x2:

  the right xlim

- digits:

  digits of the results

- point.size:

  point size

- point.shape:

  point shape see:
  <http://www.sthda.com/english/wiki/ggplot2-point-shapes>

- title.size:

  title font size

- table.text.size:

  table text size

- sucra.text.size:

  sucra text size

- labels:

  label od the whole plot

- font.family:

  font family for all text in the plot, e.g. "serif", "sans", "mono", or
  a system font such as "Times New Roman" or "Arial". NULL (default)
  keeps the defaults (serif from `theme_tufte()` for axes and titles,
  the device default for the table and SUCRA labels). The generic names
  "serif", "sans" and "mono" work on every graphics device. A system
  font name works with the ragg devices
  ([`ragg::agg_png()`](https://ragg.r-lib.org/reference/agg_png.html),
  or Graphics \> Backend: AGG in RStudio); on the default Windows device
  register it first, e.g.
  `windowsFonts("Times New Roman" = windowsFont("Times New Roman"))`,
  and for [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) use
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) instead.

- plot.scale:

  the scaled size of the whole plot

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

sucra <- SUCRA(bmt1)

forest_SUCRA_plot(
  bmt = bmt1,
  sucra = sucra,
  x.lab = "X caption",
  x1 = 0,
  x2 = 40,
  digits = 2,
  title.size = 12,
  table.text.size = 4,
  sucra.text.size = 4,
  labels = "Title",
  font.family = "sans",
  plot.scale = 0.9
)

```
