# Frequentist net-meta model

A wrapper of
[`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html)
(and [`meta::pairwise()`](https://rdrr.io/pkg/meta/man/pairwise.html))
that returns the netmeta object with a few extra elements used by the
plot and table functions of this package. The data can be given in any
of the forms netmeta itself accepts:

1.  long (arm-level) data, one row per study arm, converted with
    [`meta::pairwise()`](https://rdrr.io/pkg/meta/man/pairwise.html)
    (see `data` for the column names);

2.  the output of
    [`meta::pairwise()`](https://rdrr.io/pkg/meta/man/pairwise.html);

3.  contrast-level data with columns `TE`, `seTE`, `treat1`, `treat2`
    and `studlab`, as used by
    `netmeta(TE, seTE, treat1, treat2, studlab)`;

4.  a fitted `netmeta` object.

## Usage

``` r
model_netmeta(
  data = NULL,
  id.treatments = NULL,
  treatment = "treatment",
  reference = NULL,
  outcome = NULL,
  long.data = NULL,
  ...
)
```

## Arguments

- data:

  the data, in one of the four forms above. Long data must have a column
  `study` and, by outcome: `"MD"` `sampleSize`, `mean`, `std.dev`;
  `"OR"`/`"RR"` `responders`, `sampleSize`; `"HR"` `responders`,
  `exposure`.

- id.treatments:

  optional data.frame with columns `id` and `description` describing the
  treatments. If NULL, the treatment names in the network are used for
  both.

- treatment:

  for long data: the treatment of each row, as a vector or as the name
  of a column of `data` (default `"treatment"`). Ignored for the other
  forms.

- reference:

  the reference treatment (an id, or a treatment name used in the
  network). If NULL, netmeta's default (the first treatment) is used.

- outcome:

  `"MD"` mean difference, `"OR"` odds ratio, `"RR"` risk ratio or `"HR"`
  hazard ratio. Needed for long data; for the other forms it is taken
  from their summary measure (`sm`) if not given.

- long.data:

  deprecated name of `data`, kept for old code.

- ...:

  further arguments passed to
  [`netmeta::netmeta()`](https://rdrr.io/pkg/netmeta/man/netmeta.html),
  e.g. `method.tau`, `small.values` or `seq`. They override the defaults
  used here:
  `common = FALSE, random = TRUE, prediction = TRUE, all.treatments = TRUE, warn = FALSE`.

## Value

The `netmeta` object, with these extra elements: `outcome`,
`id.treatment` (treatment table), `ref.treatment` (its row for the
reference), `comp.order` (direct comparisons first, then indirect ones)
and `pairwise` (the pairwise data, when built here).

## Examples

``` r

## 1. long (arm-level) data
data(dat_d)
trt1 <- dat_d$trt1
ldt1 <- dat_d$ldt1
trt1$description <- factor(trt1$description, trt1$description)
ldt1$study <- factor(ldt1$study, unique(ldt1$study))

nmt1 <- model_netmeta(
  data = ldt1,
  treatment = "treatment",
  id.treatments = trt1,
  reference = "A",
  outcome = "HR"
)

## 2. a pairwise object, with your own pairwise() options
p1 <- meta::pairwise(
  treat = treatment, event = responders, time = exposure,
  studlab = study, data = ldt1, sm = "IRR"
)
nmt2 <- model_netmeta(p1, id.treatments = trt1, reference = "A", outcome = "HR")

## 3. contrast-level data, as for netmeta(TE, seTE, treat1, treat2, studlab),
##    with extra netmeta() arguments
data(Senn2013, package = "netmeta")
nmt3 <- model_netmeta(Senn2013, reference = "plac", outcome = "MD",
                      method.tau = "REML")

## 4. a fitted netmeta object
nm <- netmeta::netmeta(TE, seTE, treat1, treat2, studlab,
                       data = Senn2013, sm = "MD", reference.group = "plac")
nmt4 <- model_netmeta(nm)
```
