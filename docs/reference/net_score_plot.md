# Network and SUCRA plots

To plot the network graph with SUCRA.

## Usage

``` r
net_score_plot(
  nmt,
  sucra,
  scl = 1,
  ofs = 0.05,
  lab,
  font.size,
  title.size,
  sucra.text.size,
  pos = 0.5,
  labels = "",
  font.family = NULL,
  net.scale = 1.1,
  plot.scale = 0.7
)
```

## Arguments

- nmt:

  results from model_netmeta function

- sucra:

  sucra results from SUCRA function

- scl:

  additional space added outside of edges in the net graph

- ofs:

  distance between edges in the net graph

- lab:

  an optional vector with treatment labels in the net graph

- font.size:

  font size

- title.size:

  sucra title size

- sucra.text.size:

  sucra text size

- pos:

  a \[0, 1\] specifying the position of the number of studies on the
  lines connecting treatments (edges)

- labels:

  label of the whole plots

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
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) instead. The
  network graph is drawn with base graphics; there NULL means "sans".

- net.scale:

  the scaled size of the net plot

- plot.scale:

  the scaled size of the sucra plot

## Value

a ggplot object

## Examples

``` r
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

sucra1 <- SUCRA(bmt1)

trt1$label <- paste0(trt1$id, "-", trt1$description)
ldt1$label <- factor(ldt1$treatment, labels = trt1$label)


nmt1 <- model_netmeta(
  long.data = ldt1,
  treatment = ldt1$treatment,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR"
)

# View(nmt1)

net_score_plot(
  nmt1, sucra1,
  lab = trt1$description,
  scl = 1.1, ofs = 0,
  font.size = 1,
  pos = 0.5,
  title.size = 10,
  sucra.text.size = 4,
  font.family = "sans",
  labels = ""
)

```
