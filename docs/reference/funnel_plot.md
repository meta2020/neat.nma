# Funnel plot from frequentist net-meta

To plot the funnel plot from frequentist net-meta

## Usage

``` r
funnel_plot(
  nmt,
  font.size,
  text.size,
  text.x.position,
  cap,
  x1,
  x2,
  font.family = NULL
)
```

## Arguments

- nmt:

  results from model_netmeta function

- font.size:

  font size

- text.size:

  text size

- text.x.position:

  text position

- cap:

  caption

- x1:

  left xlim

- x2:

  right xlim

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

plot and ggplot objects

## Examples

``` r
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1

trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))


trt1$label <- paste0(trt1$id, "-", trt1$description)
ldt1$label <- factor(ldt1$treatment, labels = trt1$label)

trt1$label <- paste0(trt1$id, "-", trt1$description)
ldt1$label <- factor(ldt1$treatment, labels = trt1$label)

nmt.lab1 <- model_netmeta(
  long.data = ldt1[, -2],
  treatment = ldt1$label,
  id.treatments = trt1,
  reference = trt1$label[1],
  outcome = "HR"
)

funnel_plot(
  nmt.lab1,
  font.size = 10,
  text.size = 4,
  text.x.position = 0,
  x1 = -1,
  x2 = 3,
  cap = "HR",
  font.family = "serif"
)


```
