# Contribution matrix of frequentist net-meta

Percentage contribution of each study to each network estimate,
following the flow decomposition of the hat matrix (Papakonstantinou et
al., 2018, F1000Research 7:610), ported from
<https://github.com/esm-ispm-unibe-ch/flow_contribution>.

## Usage

``` r
studyCM_matrix(comp.all = NULL, nmt, model = c("random", "common"))
```

## Arguments

- comp.all:

  character vector of comparisons, written "trt1:trt2" with the
  treatment ids used in `nmt`. Default: all pairwise comparisons.

- nmt:

  results from model_netmeta function

- model:

  "random" (default; uses tau of `nmt`) or "common" (tau = 0)

## Value

A data.frame with one row per comparison in `comp.all` and one column
per study (in the order of `nmt$studies`); each row sums to 100.

## Details

To calculate the contribution matrix.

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

study.CM1 <- studyCM_matrix(name1, nmt1)
```
