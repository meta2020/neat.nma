# Risk of bias bar plot

To plot risk of bias result.

## Usage

``` r
RoB_plot(study.CM, rob.ind, lab.size, font.family = NULL)
```

## Arguments

- study.CM:

  contribution matrix

- rob.ind:

  risk of bias or indirectness

- lab.size:

  label size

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

data(assess)

study.CM1 <- studyCM_matrix(name1, nmt1)

p <- RoB_plot(study.CM1, assess$ROB, lab.size = 10)

p <- RoB_plot(study.CM1, assess$IND, lab.size = 10, font.family = "serif")
```
