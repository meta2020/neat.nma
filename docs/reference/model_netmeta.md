# Frequentist net-meta model

This function is the warpper of netmeta and pairwise functions from
netmeta package.\
R packgae netmeta is required.

## Usage

``` r
model_netmeta(
  long.data,
  id.treatments,
  treatment,
  reference,
  outcome = c("MD", "OR", "HR", "RR")
)
```

## Arguments

- long.data:

  data.frame to be analyzed should be formatted in long format "MD"
  needs treat, n, mean, sd; "RR" needs treat, event, n "HR" needs treat,
  event, time

- id.treatments:

  data.frame to specify the id and treatments

- treatment:

  treatment names or labels

- reference:

  the referential id in the net-meta

- outcome:

  the outcome should be MD-mean difference, HR-hazard ratio, and RR-risk
  ratio

## Value

Summary list of the results

## Examples

``` r


data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1
trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

trt1$label <- paste0(trt1$id, "-", trt1$description)
ldt1$label <- factor(ldt1$treatment, labels = trt1$label)

set.seed(1)
nmt.lab1 <- model_netmeta(
  long.data = ldt1[, -2],
  treatment = ldt1$label,
  id.treatments = trt1,
  reference = "A",
  outcome = "HR"
)

#
```
